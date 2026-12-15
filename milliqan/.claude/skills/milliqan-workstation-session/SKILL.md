---
name: milliqan-workstation-session
description: Working on the shared milliqan analysis workstation (ascphy-nc267985) -- where code, scratch, and read-only T3 data live, which Python to use, tmux and Kerberos-ticket handling for long jobs, per-user resource limits, and the no-data-on-laptops rule. Use whenever Claude is running on that workstation (hostname ascphy-nc267985) or a student asks how to work there, log in, find data, run a script, view a plot, or keep a job running. This is the default place milliqan students work; use osu-t3-remote-session only for things that genuinely have to run on cms-t3 itself.
---

# milliQan Workstation Sessions

The milliqan workstation is where students do their analysis. Claude normally runs *on*
it (started by the student from `~/OSU-Analysis-Workstation/milliqan`), so commands
here are local -- no `ssh cms-t3 "..."` wrappers. Check with `hostname`
(`ascphy-nc267985`); if Claude is instead on a laptop, don't fetch data to it (see the
rule below) -- tell the student to log in and start Claude on the workstation.

Setup and admin details (how the machine was provisioned, what ASC IT manages) are in
`milliqan/workstation/README.md`; the student-facing version of this skill is
`milliqan/workstation/STUDENT_GUIDE.md`. Point students at the guide rather than
re-explaining login setup from scratch.

## The rule: no data or results leave the workstation

The whole point of this machine is that milliQan data never lands on personal laptops.
Never `scp`/`rsync`/`xrdcp` data, ROOT files, plots, or tables to a laptop or any
outside service, and don't suggest it -- including as a "quick way to look at a plot".
Show plots by having the student open them in VS Code (Remote-SSH), which displays
them from the workstation. If a student asks to download something, explain the rule
and suggest they ask Matt.

## Where things are

| What | Path | Notes |
| --- | --- | --- |
| Home | `~` | Kerberos NFS, 100 GB, backed up 30 days. Code, scripts, plots. |
| Working area | `~/MilliqanWorkstation/` | `milliqanOffline/` checkout, `tutorial/` scripts -- see `milliqan-t3-working-area-setup` |
| Scratch | `$MQ_SCRATCH` = `/var/scratch/$USER` | Local disk, **not backed up**, no ticket needed. Long-job output. |
| T3 data | `$T3DATA` = `/t3data` | Read-only sshfs mounts of T3 paths, same path with `/t3data` prefixed |
| Shared env | `$MILLIQAN_ENV` = `/opt/milliqan/miniforge3/envs/milliqan` | Read-only, installed by admin |

T3 path translation: a `cms-t3` path `P` is `/t3data$P` here, e.g.
`/abyss/users/mjoyce/MilliQan_skims/beamOn/...` ->
`/t3data/abyss/users/mjoyce/MilliQan_skims/beamOn/...`. Only the directories listed in
`milliqan/workstation/config.sh` (`T3_MOUNTS`) are mounted; anything else on the T3
isn't reachable here. The mounts appear on first access, so a short delay on the
first `ls` is normal. If `/t3data/...` gives "Permission denied", the user isn't in
`phy-hill-group`; if it hangs or errors for a group member, the mount is down --
report it to Matt rather than working around it.

## Python

- `mqpython script.py` runs a script with the shared env; `mqenv` activates it in the
  current shell. Both come from `/etc/profile.d/milliqan.sh` (bash login shells).
  Plain `python3` is the system Python, without uproot etc.
- Students can't modify the shared env. Don't `pip install` into it (it fails) and
  don't suggest `pip install --user` (mixes packages into every env they use). For a
  missing package, tell the student to ask Matt; changes go through
  `milliqan/workstation/environment.yml` and are recorded in `environment.lock.txt`.
- Versions (2026-12-15): Python 3.11, uproot 5.5.1, awkward 2.7.1 (pinned), numpy
  2.4.6, pandas 3.1.2, matplotlib 3.11.2, hist 2.12.1, ROOT 6.40.04.
- Draw in batch mode (`matplotlib.use("Agg")`, `ROOT.gROOT.SetBatch(True)`) and save
  to files; there's no display.
- PyROOT: keep the `TFile` in a variable before `Get()`-ing objects from it.
  `ROOT.TFile(path).Get("t").GetEntries()` segfaults (the temporary file is closed and
  deletes the tree) -- confirmed on this machine.

## Long-running work

- Anything longer than a few minutes runs in tmux, named for the task:
  `tmux new -d -s <name> "bash run_job.sh"`. Check `tmux ls` first and reuse a session
  for the same job; never kill a session you didn't start for this task. Peek with
  `tmux capture-pane -t <name> -p`. The login shell here is bash, so redirects inside
  the tmux command work (unlike tcsh on cms-t3).
- **Kerberos**: home is Kerberos NFS. Tickets last ~8 h (renewable to ~12 days with
  `kinit -R`). A job still writing to `~` after its ticket expires can fail with
  permission errors. Send long jobs' output to `$MQ_SCRATCH`, and check `klist`
  before starting anything that will run for hours. Never run `kinit` with a password
  yourself -- that's the student's step.
- **Limits**: each user's processes together get at most ~6 GB RAM, 4 CPU cores, 2048
  tasks (systemd user slice). A job over the memory limit is killed by the OOM killer
  -- if a job dies with "Killed" and no traceback, that's the likely cause; reduce
  `step_size`/batch sizes or process fewer files at once. Use `num_workers` <= 4 in
  `uproot.iterate`. The machine has 15 GB RAM in total, shared by everyone.
- Bigger-than-tutorial processing belongs on T3 HTCondor, which isn't wired up from
  the workstation yet -- tell the student, don't improvise a workaround.

## Don't

- Don't use `sudo` or ask the student for admin rights; account, login, and system
  changes go through Matt (who has the admin account) or ASC IT.
- Don't set up key-based login *to* the workstation (`authorized_keys`) -- login is
  ASC-managed (password/Kerberos via the jump host), and a key login gets no Kerberos
  ticket, so the home directory isn't accessible in that session.
- Don't put large files in home when they don't need backing up; 100 GB fills fast.
