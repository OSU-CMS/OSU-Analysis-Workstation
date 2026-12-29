---
name: cmssw-crab-jobs
description: Submitting, checking on, and resubmitting the CMSSW (MiniAOD) version of the displaced leptons analysis with CRAB -- Analysis/scripts/crab_submit.py and crab_status.py, the submission state file, the check 20 minutes after submission and every 2 hours after that, resubmitting failed jobs with the site blacklist, running the last few failed jobs of a task interactively, deciding when a task is complete, and merging and normalizing the finished output with Analysis/scripts/postprocess.py. Use whenever a task submits a DisplacedLeptons/Analysis/test/*_cfg.py job with CRAB, checks on or resubmits its tasks, postprocesses or hadds its output, or touches Analysis/test/crab_projects, ~/nobackup/claude/crab, postprocess.py or histfile.py.
---

# Running CMSSW analysis jobs with CRAB

The CMSSW version of the analysis lives in
`~/nobackup/test/CMSSW_15_0_10/src/DisplacedLeptons/` on the LPC. It is not mounted, so
everything here goes over `ssh cmslpc-claude`. Jobs are cmsRun configs in
`Analysis/test/*_cfg.py`, run over the datasets in `Configuration/data/datasets.yaml`
with CRAB.

Generic CRAB mechanics (exit codes, `crab report`, recovery tasks, running leftover
files locally, `getlog`/`getoutput` quirks) come from `lpc-crab`. The proxy check comes
from `lpc-remote-session`. Read both first if you haven't this session.

A **submission** is everything one `crab_submit.py` call submits: one cfg, one
`--version`, any number of datasets, one CRAB task per dataset.

`<crab dir>` below is `~/nobackup/claude/crab/<cfg name>_v<N>/`, one per submission.
Create it before submitting. Only `crab_projects/` is written in `Analysis/test`.

## Environment

Every command runs from `Analysis/test` in a login shell with the CMSSW and CRAB
environment:

```bash
ssh cmslpc-claude "bash -lc 'cd ~/nobackup/test/CMSSW_15_0_10/src && eval \$(scram runtime -sh) && source /cvmfs/cms.cern.ch/common/crab-setup.sh >/dev/null 2>&1; cd DisplacedLeptons/Analysis/test && <command>'"
```

- The login shell (`bash -lc`) picks up the user's `X509_USER_PROXY`. Check the proxy
  as in `lpc-remote-session` before submitting or resubmitting.
- Use `python3`, not `python`.
- If every crab command fails with "Problems delegating My-proxy", CRAB's stored
  credential has under 14 days left. Renewing it asks for the certificate passphrase,
  so the user has to run one `crab` command themselves. Report it and stop.

## Submitting

1. **Test the cfg locally** on one file of one dataset, unless the user says the cfg is
   already tested:

   ```bash
   dasgoclient -query "file dataset=<miniaod dataset>" | head -1
   cmsRun <cfg> dataset=<key> inputFiles=<LFN> maxEvents=1000 histFile=$HOME/nobackup/claude/scratch/<cfg name>/test_hists.root
   ```

   `dataset` is a key in `datasets.yaml`. The cfg options (`dataset`, `channels`,
   `histFile`, `maxEvents`, `inputFiles`) are defined in
   `Configuration/python/options.py`. Create the scratch folder first.
2. **Dry run** with exactly the options for the real submission and check the printed
   configs:

   ```bash
   python3 ../scripts/crab_submit.py <cfg> --version <N> [filters] --site-blacklist T2_US_MIT T2_DE_DESY --dry-run
   ```

3. **Check `--version`:** no `crab_projects/crab_<cfg name>[_<channels>]_*_v<N>`
   directory may already exist.
4. **Submit in tmux**, since it takes about 10 seconds per task:

   ```bash
   ssh cmslpc-claude "tmux new -d -s <cfg name>-v<N> -c ~/nobackup/test/CMSSW_15_0_10/src/DisplacedLeptons/Analysis/test"
   ssh cmslpc-claude "tmux send-keys -t <cfg name>-v<N> 'cmsenv && source /cvmfs/cms.cern.ch/common/crab-setup.sh && python3 ../scripts/crab_submit.py <cfg> --version <N> [filters] --site-blacklist T2_US_MIT T2_DE_DESY 2>&1 | tee <crab dir>/submit.log' Enter"
   ```

   It ends with "Submitted X of Y tasks" and lists any that failed. Close the tmux
   session once it has finished.
5. **Write the state file** (see State file) with every submitted task.
6. **Create the check-ins** (see Checking in), then report and stop.

## Options and defaults

| Option | Meaning |
|---|---|
| `cfg` | `*_cfg.py` in `Analysis/test` |
| `--version` | Required. Request names are `<cfg name>[_<channels>]_<dataset key>_v<N>` |
| `--datasets`, `--samples`, `--campaigns`, `--eras` | Filters on `datasets.yaml`. At least one is required |
| `--channels` | Passed to the cfg as `channels=`. Default: all for MC, the primary dataset's channel for data |
| `--units-per-job` | Default 200 lumis for data, 15 files for MC |
| `--max-memory` | `maxMemoryMB`, default 2000 |
| `--max-runtime` | `maxJobRuntimeMin`, default 300 |
| `--site-blacklist` | Sites jobs must not run at. No default in the script |
| `--work-area` | Default `crab_projects` |
| `--out-lfn-dir` | Default `/store/user/<username>` |
| `--dry-run` | Print the configs without submitting |

**Always pass `--site-blacklist T2_US_MIT T2_DE_DESY`** unless the user says otherwise.

**Filters are never applied on your own.** Use exactly the datasets, samples,
campaigns or eras the user names.

Datasets whose `miniaod` entry is an EOS path (`/store/...`, currently only private
signal MC) run over an explicit file list with the site whitelist in the script.
Central datasets get their sites from DBS.

## Output layout

| Path | Contents |
|---|---|
| `Analysis/test/crab_projects/crab_<request>/` | CRAB project dir, the `-d` of every crab command |
| `Analysis/test/crab_projects/crab_<request>/results/` | Written by `crab report` |
| `<crab dir>/submit.log` | Submission log. Resubmit logs go here too |
| `<crab dir>/state.yaml` | State file |
| `<crab dir>/local_jobs/` | Output and logs of jobs run locally |
| `~/nobackup/claude/results/<cfg name>_v<N>/` | Postprocessed files |
| `/store/user/<username>/<primary dataset>/<request>/<timestamp>/000N/` | Job output on EOS. Each `000N/` holds up to 1000 jobs |

Resubmitted jobs write into the same timestamp directory. A recovery task is a new
request and gets its own directory. CRAB never overwrites finished output, so nothing
needs a backup.

## State file

`<crab dir>/state.yaml`, one per submission. It holds what CRAB does
not track: resubmit rounds, sites added to the blacklist and jobs run locally. Read it
at the start of every check and write every resubmit and local job to it right away. Write it over ssh with a
heredoc.

```yaml
submission: d0_correction_v1
cfg: d0_correction_cfg.py
pattern: crab_d0_correction_*_v1
submitted: 2026-12-22 03:20 pm EST
blacklist: [T2_US_MIT, T2_DE_DESY]
status: running            # running | finished
cleaned: null              # date, once cleaned up
tasks:
  d0_correction_DYto2E-4Jets_MLL-50_2024_v1:
    status: running        # running | local | done | stopped
    rounds: 0              # resubmits so far, at most 3
    extra_blacklist: []
    local_jobs: []         # job ids run interactively, output on EOS
    notes: ""
```

`pattern` is the `--pattern` for `crab_status.py`. If it also matches tasks that are
not in this submission (e.g. a channel-tagged submission with the same cfg and
version), report only the tasks listed in the state file.

## Checking in

Two schedules are created at submission with `CronCreate`:

- **20 minutes after submission**, one-off (`recurring: false`, pinned to that time).
  It only looks and reports; it never resubmits. It checks that every task reached
  the server (no `SUBMITFAILED`, none stuck in `NEW`), that jobs exist and are idle or
  running, and whether anything has failed already. If jobs are already failing, give
  the exit codes and the `--verboseErrors` message, since early failures across a task
  usually mean a cfg or input problem.
- **Every 2 hours**, recurring, at an off-minute. It runs until every task is `done`
  or `stopped`, then is deleted with `CronDelete`.

Both live only in this Claude session and fire only while it is idle. Recurring ones
expire after 30 days. When resuming in a new session, read the state file and create
the 2-hour check again.

Each 2-hour check:

1. Read the state file.
2. Check the proxy (`voms-proxy-info -timeleft`). Under 24 hours left goes in the
   report as needing the user.
3. Get every task's state:

   ```bash
   python3 ../scripts/crab_status.py --pattern '<pattern>'
   ```

   It queries all tasks in parallel (about 10 seconds for 20 tasks). `--pattern` is
   required.
4. For each task with failed jobs, run `crab status -d crab_projects/crab_<request>`
   and read the "Error Summary" block for exit codes. If the task has 10 or fewer jobs
   not `finished`, or is already `local`, run its failed jobs locally (see Running the
   last jobs locally). Otherwise resubmit it (see Resubmitting).
5. Mark tasks complete (see When a task is done).
6. Write the state file and report.

If a tool call errors on the permission check (an error, not a denial), retry it a few
times within the check, then end the check. The next check picks up from the state
file. Never delete the schedule because of such errors.

### Check-in report

Report every check in this format (made-up example):

```
1:17 pm EST

Running
- DYto2Mu-4Jets_MLL-10to50_2024 · 1441/2652 finished · 8 failed (50664) · resubmitted, round 1/3
- DYto2L-4Jets_MLL-50_2023postBPix · 313/334 finished
- DYto2Tau-4Jets_MLL-50_2025 · 2871/2879 finished · 8 run locally (6 done)

Done
- DYto2E-4Jets_MLL-50_2024 · 1830 jobs
- EGamma0_Run2024C · 412 jobs

Stopped
- none

Needs you: proxy has 20 hours left.

Next check around 3:17 pm.
```

A section with no tasks holds `- none`. Leave out `Needs you` when nothing needs the
user. Jobs in `cooloff` are CRAB's own automatic retries and are not counted as
failed.

## Resubmitting

At every 2-hour check, resubmit every task that has failed jobs, whatever the exit
code. Jobs still idle or running in the same task do not block it; `crab resubmit`
only reruns failed jobs.

```bash
crab resubmit -d crab_projects/crab_<request> --siteblacklist=T2_US_MIT,T2_DE_DESY[,<extra sites>]
```

- **Always pass the full blacklist**: the submission's `blacklist` plus the task's
  `extra_blacklist`. A resubmit without `--siteblacklist` falls back to the blacklist
  in the original config, and one with it replaces the list for the jobs it reruns,
  so any site added earlier is allowed again unless it is passed every time.
- **Adding a site:** if most of a task's failed jobs ran at one site
  (`crab status --long -d ...` shows the site per job), add it to that task's
  `extra_blacklist` and mention it in the report, except:
  - The failure is at the destination, not the site: 60322 with a 403 from cmseos
    in `--verboseErrors`. Blacklisting the site where the job ran does not help.
  - The site holds the only disk copy of the input
    (`dasgoclient -query "site dataset=<dataset>"`). Report it instead.
- **Jobs already in flight ignore a new blacklist.** `--siteblacklist` applies only to
  the jobs that are `failed` when you resubmit. Jobs idle, running or in `cooloff` at
  that point keep their old site list for all their automatic retries, so some may
  still land at the site just added and fail there. That does not mean the blacklist
  failed, and it is not a reason to add more sites.
- **Rounds:** each `crab resubmit` on a task is one round. Increment `rounds` right
  after it. At most 3 rounds per task. Do not raise `--maxmemory` or `--maxjobruntime`
  on your own.
- **8001/8901 (cmsRun exception, unexpected termination):** resubmit as usual, since
  these sometimes succeed on retry. If most of a task's failures have the same such
  code, put the `crab status --verboseErrors` message for it in the report, so a real
  bug shows up before the rounds are used up.
- **After round 3,** if the task still has more than 10 jobs not `finished`, set it to
  `stopped` and stop resubmitting it. Report the jobs left and their exit codes. The
  next step is `crab report` and then a recovery task (in `lpc-crab`). The user
  decides.

## Running the last jobs locally

When a task has 10 or fewer jobs left that are not `finished`, run its failed jobs
interactively instead of resubmitting. From then on the task is never resubmitted,
since that would rerun jobs that already ran locally. Set its status to `local`. Jobs
still running or in `cooloff` are left alone, and any that later fail are run locally
the same way.

For each failed job N:

1. `crab report -d crab_projects/crab_<request>` (once per task). In `results/`,
   `input_files.tar.gz` has `job_input_file_list_<N>.txt` (a JSON list of LFNs) and
   `run_and_lumis.tar.gz` has `job_lumis_<N>.json`.
2. One at a time in tmux from `Analysis/test`:

   ```bash
   cmsRun <cfg> dataset=<key> [channels=<as submitted>] inputFiles=<comma-separated LFNs> histFile=<crab dir>/local_jobs/<request>/hists_<N>.root [lumiMask=job_lumis_<N>.json]
   ```

   `lumiMask` is required for data. Without it the job uses the full golden JSON
   and processes lumis that other jobs already did.
3. `xrdcp -f <crab dir>/local_jobs/<request>/hists_<N>.root root://cmseos.fnal.gov/<task output dir>/<timestamp>/000<N // 1000>/hists_<N>.root`,
   then delete the local file.
4. Add N to the task's `local_jobs` in the state file.

`crab status` keeps showing these jobs as failed.

## When a task is done

A task is `done` when every job is either `finished` or listed in `local_jobs`.
`crab_status.py` counts tasks with every job `finished` as fully finished.

When every task is `done` or `stopped`: delete the 2-hour check, set `status:
finished` in the state file, and report one line per task (jobs, done or stopped,
anything left). Postprocessing is a separate step, started only when the user asks.

## Postprocessing

`Analysis/scripts/postprocess.py` hadds the cmsRun outputs of **one dataset** into one
file, scales MC by xsec * lumi / sum of gen weights, and writes that dataset's metadata.
The per-dataset files are then combined with a plain `hadd`.

```bash
python3 ../scripts/postprocess.py <dir>/<dataset key>.root `xrdfs root://cmseos.fnal.gov ls -R /store/user/<username>/<primary dataset>/<request> | grep "/hists_.*\.root$" | sed "s|^|root://cmseos.fnal.gov/|"`
hadd <dir>/<name>.root <dir>/*.root
```

- Inputs are any list of files. The CRAB layout is only how they are listed. Use
  `xrdfs ls -R` plus the `sed` above, not `xrdfs ls -u`, which prints
  `cmseosmgm01.fnal.gov:1094` URLs that bypass the redirector.
- One dataset is at most about 2500 files, well under the 2 MB argument limit.
- **Give every file of the dataset in one call.** The scale uses the gen weight sum of
  the files given, so leaving files out silently normalizes a subset. If the dataset
  has a recovery task, list both request directories in the same call.
- Run it in tmux for large datasets. About 340 files took about a minute.
- `<dir>` is `~/nobackup/claude/results/<cfg name>_v<N>/` unless the user says otherwise.

The script reads the dataset key and sample from the merged file and takes campaign,
process, xsec and lumi from `datasets.yaml`, `Configuration/python/xsecs.py` and
`lumis.py`. It exits if the output exists, if the inputs hold more than one dataset or
sample, if the sample disagrees with `datasets.yaml`, if `isMC` disagrees with whether
`genWeightSum` is present, if the MC gen weight sum is not positive, or if any input
was already postprocessed (the merged file is then deleted).

### File layout

```
<hist module>/<sample>/<dataset>/<hist>        one module per WeightedHistFiller, i.e. per selection
<hist module>/<sample>__<sub>/<dataset>/...    subsamples (DY flavors), same scale as the parent
genWeightSum/<sample>/<dataset>/sum_genweights MC only, every event, never scaled
metadata/<sample>/<dataset>/info               written by postprocess.py: JSON with campaign, isMC, xsec_pb, lumi_pb, sum_genweights, scale
metadata/<sample>/<dataset>/postprocessed      written by postprocess.py: TParameter<int> = 1
```

The cmsRun job writes only the hist modules and `genWeightSum`. Everything keyed by
dataset means datasets never collide in `hadd`. `hadd` adds the `postprocessed` flags,
so a dataset merged in twice (two pieces postprocessed separately, or the same file
given twice) ends up with flag 2.

`Analysis/scripts/histfile.py` (`HistFile`) reads the combined file and refuses it if
it has no `metadata`, if any dataset's flag is not 1, or if any dataset under a hist
module has no metadata (a raw cmsRun file hadded in). `HistFile.get_hist` with
`samples=None` adds the parent sample and its subsamples together, so pass samples
explicitly.

## Cleaning up

Offer this once a submission is `finished` and its combined file passes the checks below.
Never start it on your own, and never run it as part of a check-in.

| What | Where |
|---|---|
| Raw CRAB output | `/store/user/<username>/<primary dataset>/<request>/` on EOS |
| CRAB project folders | `Analysis/test/crab_projects/crab_<request>/` |
| Intermediate merged files | Per-dataset and partial `.root` files in `~/nobackup/claude/results/<cfg name>_v<N>/` |
| Logs and local job files | Everything in `<crab dir>` except `state.yaml` |
| Scratch | `~/nobackup/claude/scratch/<topic>/` folders made for this submission |

Always keep the combined file, corrections, plots, plotting scripts and `state.yaml`.

### Checks before deleting

1. Every task in the state file is `done`. If one is `stopped`, ask the user first, since
   deleting its project folder rules out `crab report` and a recovery task.
2. Each request, including recovery tasks, has one raw output file per job on EOS. Explain
   any that are missing (e.g. a job that passed no events) before going on.
3. The combined file opens with `HistFile` and its `metadata` lists every dataset in the
   submission.
4. The combined file is newer than every raw and per-dataset file that went into it.
5. No other submission or running job uses the files.

`HistFile` does not know how many raw files went into a dataset, so check 3 does not
replace check 2. If the output is not histograms (e.g. `nn_export`), ask the user which
file is the final one and how to check it. If any check fails, delete nothing and report it.

### Deleting

1. Build the list from the request names in the state file, never from a wildcard. Save it
   as `<crab dir>/cleanup.txt`, one full path per line.
2. Show the user the number of folders and the total size for each row of the table, the
   path of the file being kept, and anything unexpected. Wait for approval. Approval
   covers only that list.
3. Delete one path at a time, skipping any that does not end in a request name or file
   from the list. On EOS:

   ```bash
   eos root://cmseos.fnal.gov rm -r /store/user/<username>/<primary dataset>/<request>
   ```

   Delete only the `<request>` folder. Other submissions share `<primary dataset>`.
   Run long lists in tmux.
4. Delete the raw output first, then the project folders, intermediate files and scratch.
5. Check that every path is gone and the combined file still opens. Then delete the
   `<crab dir>` files, with `cleanup.txt` last.
6. Set `cleaned: <date>` in the state file and report the space freed and any failures.

## Resuming

To find unfinished submissions:

```bash
ssh cmslpc-claude "grep -l '^status: running' ~/nobackup/claude/crab/*/state.yaml"
```

`d0_correction_validation_v1` and `nn_export_v1` predate this layout. Their state files
are in `Analysis/test/runs/` until they finish.

Read the file, run one check, then create the 2-hour check again.

## Gotchas

- **CRAB's default wall-clock limit is 1250 minutes.** A d0 correction job averaging
  9 minutes once ran 20 h 50 min before being killed with 50664. That is why
  `--max-runtime` defaults to 300.
- **`crab_status.py` shows the scheduler status**, so a task with all jobs ended and
  any failed shows `FAILED` even though `crab resubmit` still works on it.
