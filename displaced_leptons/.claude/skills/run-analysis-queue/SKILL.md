---
name: run-analysis-queue
description: Running displaced_leptons analysis jobs over several channels or samples on the FNAL LPC as one supervised run -- one output folder per channel/sample, a fixed number of condor submissions kept running, a run_state.yaml on the LPC, recurring check-ins that keep going overnight, and the per-channel merge at the end. Use whenever a task runs a config over more than one channel or sample, resumes or checks on such a run, or touches run_state.yaml.
---

# Multi-sample analysis runs

A run here is a queue of units, one per channel and sample, run through
`scripts/run_lpc.py`. This skill covers the queue, how many submissions run at
once, the state file and the check-ins. Everything about a single submission
(launching in tmux and `./shell`, options, output layout, resubmit rounds, backups,
iterative resubmits) comes from `run-analysis-jobs`; read it first.

## Starting a run

Ask the user for each of these and do not start until all are given. None of them
have defaults in this skill:

- **Run name**, e.g. `pcr_summary_v1`. The run lives in `output/<run>/`, which must
  not already exist.
- **Channels and configs**, e.g. ee with `configs/specific/config_ee_pcr_summary.py`.
- **Samples** per channel, in the order to run them, or "all samples in the config".
- **Workers per submission**: the `-s` passed to every dask submission.
- **Condor slots**: how many dask submissions run at once.
- **Merge at the end**: whether to merge each channel when everything is done.

Chunk sizes follow `run-analysis-jobs` (data and MC differ) unless the user gives
others. Then:

1. Check the grid proxy as in `run-analysis-jobs`.
2. Create `output/<run>/` and write `run_state.yaml` with every unit `queued`.
3. Create the recurring check-in (see Check-ins).
4. Fill the slots from the front of the queue.

## Layout

```
output/<run>/
  run_state.yaml
  <channel>_<sample>/                 the -o of that unit's submissions
  backups/<channel>_<sample>_backup_<YYYYMMDD>[_N]/
  <channel>_output_all.coffea         merged at the end
```

- Each unit gets its own folder, so failure records and resubmits of one unit
  never touch another, and units can run side by side.
- The folder name carries the channel because condor logs go to
  `$HOME/pocketcoffea_dask_logs/<last folder of -o>/`. Nested `ee/QCDEle` and
  `mumu/QCDEle` folders would share one log folder.
- Backups go in `backups/`, not next to the unit folder as in `run-analysis-jobs`,
  so the merge glob cannot pick them up.
- Never run two submissions in one unit folder at the same time.

## Units and slots

A unit is one channel and one sample: `--cfg <channel config>
-o output/<run>/<channel>_<sample> --filter-samples <sample>`.

- A unit holds a slot while it runs on dask, in its first pass or a dask resubmit.
  When its first pass ends, the slot passes straight to its own dask resubmit.
- Iterative resubmits run on the login node and do not hold a slot. When a unit
  goes iterative, start the next queued unit at once. Keep at most 2 iterative runs
  per login node.
- Whenever a slot is free and the queue is not empty, start the next unit. Never
  leave a slot empty while units are queued.
- Each unit has its own tmux session, named `<run>-<channel>-<sample>`. Enter
  `./shell` in one new session at a time, waiting for the prompt before starting
  the next.
- If the user changes the workers per submission or the slot count mid-run, update
  `run_state.yaml`. New submissions use the new values; running ones are not
  restarted unless the user asks.

## run_state.yaml

Lives at `<analysis-dir>/output/<run>/run_state.yaml` on the LPC so it can be read
from anywhere. It is the source of truth: every check starts by reading it, and
every launch, finish, backup and resubmit is written to it right away.

```yaml
run: pcr_summary_v1
status: running              # running | finished
workers_per_submission: 60
condor_slots: 3
check_interval_min: 20
merge_at_end: true
updated: 2026-10-29 03:10 CDT
units:
  ee_TTbar:
    config: configs/specific/config_ee_pcr_summary.py
    sample: TTbar
    chunksize: 75000
    status: running          # queued | running | done | failed
    round: 2                 # 0 = first pass
    executor: iterative      # dask | iterative
    session: pcr_summary_v1-ee-TTbar
    node: cmslpc373.fnal.gov
    started: 2026-10-29 02:50 CDT
    failed_ranges: 70
    failed_datasets: []
    backups: [backups/ee_TTbar_backup_20261029]
    notes: ""
```

`failed` means the resubmit rounds are used up and failures remain.

Write it over ssh, never through the `mnt/` mount, which can go stale overnight:

```bash
ssh <alias> "cat > <analysis-dir>/output/<run>/run_state.yaml" <<'EOF'
...
EOF
```

When the run ends, set `status: finished` and keep the file as the record of the
run.

## Check-ins

Use one recurring schedule (`CronCreate`), created once when the run starts, every
`check_interval_min` minutes. Do not chain one-off wake-ups, where each check has
to schedule the next: one missed or failed call ends the chain, and overnight that
has cost hours twice.

This one check covers every unit and replaces the per-job check described in
`run-analysis-jobs`: do not create or delete a check per unit. It is deleted only
when the whole run is finished.

Each check:

1. Read `run_state.yaml`.
2. For each running unit, check it as in `run-analysis-jobs` (pane, `logfile.log`,
   outputs, failure records), on the node recorded for it.
3. Act on finished units: backup, resubmit or iterative pass, or mark `done` /
   `failed` and close its session.
4. Fill free slots from the queue.
5. Write `run_state.yaml` and report in the format below.

### Check-in report

Report every check in exactly this format (made-up example):

```
10:51 am EST

On condor (240 jobs: 224 running, 0 held)
- emu_SingleTop · first pass · 32/40 datasets · 3 failed so far
- emu_Diboson · resubmit 1/2 · retrying 6 failed ranges
- emu_QCDEle · resubmit 2/2 · retrying 9 failed ranges

Iterative
- emu_WJets · resubmit 2/2 · retrying 14 failed ranges
- emu_TTbar · extra resubmit · retrying 4 failed ranges

Finished
- emu_ZZ · 0 failed ranges
- emu_WW · 0 failed ranges
- emu_DY · 30 failed ranges

Queued
- emu_QCDMu

Needs you: a decision on another emu_DY pass.

Next check around 11:10 am.
```

- The stage comes from `round`: 0 is `first pass`, 1 is `resubmit 1/2`, 2 is
  `resubmit 2/2`, anything past that is `extra resubmit`.
- In a first pass, give datasets done out of the unit's total and the failed ranges
  so far. In a resubmit, give the number of failed ranges it started with.
- Finished units give only their failed ranges left.
- A section with no units holds `- none`. Leave out the `Needs you` line when
  nothing needs a decision.

If a tool call errors on the permission check (an error, not a denial), retry it a
few times within the check, then end the check. The next check picks up from the
state file. Never stop the schedule because of such errors.

The schedule lives only in this Claude session, fires only while the session is
idle, can run up to half an interval late, and expires after 7 days. Recreate it
when resuming in a new session or when a run passes 7 days. Delete it (`CronDelete`)
once the run is finished.

## Finishing the run

When every unit is `done` or `failed`:

1. If `merge_at_end` is true, merge each channel (see `merge-coffea`):

   ```bash
   python3 scripts/merge_coffea.py 'output/<run>/<channel>_*/output_*.coffea' -o output/<run>/<channel>_output_all.coffea
   ```

   Check that the number of datasets in each merged file matches the channel's
   dataset list.
2. Set `status: finished` in `run_state.yaml` and delete the recurring check-in.
3. Report one table per channel: samples done, samples failed, and failed ranges
   left.

## Resuming

To find an unfinished run:

```bash
ssh <alias> "grep -l 'status: running' <analysis-dir>/output/*/run_state.yaml"
```

Read the file, confirm each running unit's tmux session on its recorded node, then
recreate the recurring check-in.

## Gotchas

- **A unit never gets workers:** `run_lpc.py` waits for the first condor worker with
  no time limit, so a submission whose jobs never start keeps its slot. If the pane
  still says "Waiting for the first job to start..." across several checks and
  `condor_q` shows its jobs idle, report it instead of relaunching.
