# milliQan workstation: student guide

All milliQan analysis work happens on a shared workstation, `ascphy-nc267985`. You log
in to it from your laptop, and everything -- code, data, plots, Claude -- stays on that
machine. Your laptop is only a window onto it.

**The one rule: no milliQan data or results on your laptop.** Don't copy, download, or
sync data files, ROOT files, plots, or tables to your own machine (no `scp`, no
VS Code "Download...", no cloud sync). If you need to share a plot, ask Matt how.

## 1. Before your first login (once)

1. **Get access.** Matt arranges two things with ASC IT for you: membership in the
   `phy-hill-group` group and access to the ASC jump host. You log in with your normal
   OSU username (`name.#`) and password.
2. **Off campus:** install and connect the OSU VPN (Cisco Secure Client).
3. **Install VS Code** and its **Remote - SSH** extension (by Microsoft).
4. **Add the workstation to your SSH config.** Create or edit the file
   `~/.ssh/config` (Windows: `C:\Users\<you>\.ssh\config`) and add, with your own
   username in both places:

   ```text
   Host milliqan-ws
       HostName ascphy-nc267985
       User name.#
       ProxyJump name.#@jump.asc.ohio-state.edu
   ```

   The connection goes through ASC's jump host to the workstation, so you'll be asked
   to log in twice (possibly with Duo each time).

   *Mac/Linux only, optional:* to log in once and have later connections (including
   VS Code reconnects) reuse it for 8 hours, add these three lines to the block:

   ```text
       ControlMaster auto
       ControlPath ~/.ssh/cm-%r@%h:%p
       ControlPersist 8h
   ```

## 2. Logging in

- **Terminal:** `ssh milliqan-ws`
- **VS Code:** Command Palette -> "Remote-SSH: Connect to Host..." -> `milliqan-ws`.
  Then "Open Folder" on the workstation. Everything you open, edit, and run in that
  window is on the workstation.

## 3. Where things live

| Location | What it's for | Size | Backed up? |
| --- | --- | --- | --- |
| `~` (home) | Code, scripts, plots, notes | 100 GB | Yes, 30 days -- you can restore files yourself |
| `$MQ_SCRATCH` (`/var/scratch/<you>`) | Big intermediate files, output of long jobs | shared ~200 GB disk | **No** |
| `/t3data/...` | milliQan data from the OSU T3 cluster, read-only | -- | (lives on the T3) |

- Data paths are the same as on the T3 with `/t3data` in front:
  `/abyss/users/mjoyce/MilliQan_skims/...` on the T3 is
  `/t3data/abyss/users/mjoyce/MilliQan_skims/...` here. You can read it, not change it.
- Keep your code under `~/MilliqanWorkstation/` (the tutorial and Claude set this up).

## 4. Running Python

The analysis software (Python 3.11, uproot, awkward, hist, pandas, matplotlib, ROOT)
is installed once for everyone. Two ways to use it:

```bash
mqpython my_script.py      # run a script with the analysis Python
mqenv                      # or: switch this terminal to it, then use python3 as usual
```

Plain `python3` without `mqenv` is the system Python and won't have uproot etc. You
can't change the shared install; if you need a package that's missing, ask Matt.

In VS Code, pick the interpreter `/opt/milliqan/miniforge3/envs/milliqan/bin/python3`
(Command Palette -> "Python: Select Interpreter") so notebooks and the Run button use it.

**Viewing plots:** save them as PNG/PDF and click them in VS Code's file explorer --
they open in the editor without leaving the workstation.

## 5. Long-running work

- **Use tmux** for anything longer than a few minutes, so it keeps running if your
  connection drops: `tmux new -s myjob`, start the job, detach with `Ctrl-b d`.
  Later: `tmux attach -t myjob` (`tmux ls` lists your sessions).
- **Write long jobs' output to `$MQ_SCRATCH`, not your home.** Your home directory
  needs a valid Kerberos login ticket. Tickets last about 8 hours; a job still writing
  to `~` after that can fail. `klist` shows your ticket's expiry and `kinit -R`
  renews it (up to ~12 days). Scratch doesn't need a ticket.
- **Limits:** each person can use at most ~6 GB of memory and 4 CPU cores in total. A
  job that goes over the memory limit is stopped. The machine is shared (15 GB RAM in
  all), so anything bigger than the tutorial will later go to the T3 batch system.

## 6. Claude on the workstation

Claude runs on the workstation too, so it works with the data and code where they
are. Set it up once:

```bash
curl -fsSL https://claude.ai/install.sh | bash     # installs into your home
git clone https://github.com/OSU-CMS/OSU-Analysis-Workstation.git ~/OSU-Analysis-Workstation
cd ~/OSU-Analysis-Workstation/milliqan
claude                                             # first run asks you to log in
```

Start Claude from `~/OSU-Analysis-Workstation/milliqan` so it picks up the milliQan
instructions and skills. Then just ask, for example: "set up my milliqanOffline working
area", then "walk me through the milliqan analysis tutorial".

## 7. Getting help

- Something on the machine is broken (can't log in, home directory missing, disk
  full): Matt, who will contact ASC IT if needed.
- Analysis questions: Matt, or ask Claude.
