# milliqan analysis workstation

Scripts that set up `ascphy-nc267985` (AlmaLinux 9, managed by ASC IT) as the shared
milliqan analysis workstation. Students log in with their own OSU account and do all
their work there; data stays on the workstation and the OSU T3, never on laptops.

```text
student laptop --ssh--> jump.asc.ohio-state.edu --ssh--> ascphy-nc267985 --read-only sshfs--> OSU T3 data
```

## What ASC handles (not these scripts)

- **Accounts and login**: OSU AD accounts (`name.#`), password/Kerberos login through
  the ASC jump host. Students need ASC jump-host access and membership in the AD
  group `phy-hill-group`; both are requests to ASC. Don't change sshd or login
  settings -- key-only login would break the Kerberos NFS home directories.
- **Home directories**: Kerberos NFS, mounted at login, 100 GB quota, 30 days of
  backups users can restore themselves.
- **Admin access**: a separate admin account (`name.#a`) with sudo. Use it only for
  setup, and your normal account for analysis work.
- The machine is Puppet-managed; check with ASC before relying on any local change to
  files Puppet might own.

Everything these scripts configure is in [config.sh](config.sh). Every script is safe
to rerun: it checks what's already done and only changes what's missing.

## Run order (as the admin account)

Copy this directory to the admin account's home (local disk) first, e.g. from a laptop
with the repo: `scp -r milliqan/workstation <admin-alias>:~/`

| Step | Command | Does |
| --- | --- | --- |
| Survey | `provision/00_check.sh` | read-only, no sudo -- rerun after each step to see progress |
| Base | `sudo provision/10_base.sh` | packages (sshfs, tmux, git), `/var/scratch`, `/etc/profile.d/milliqan.sh` |
| Env | `sudo provision/30_env.sh` | shared Python/ROOT env in `/opt/milliqan` (~10 GB, several minutes) |
| T3 key | `sudo provision/40_t3_key.sh` | key for the T3 connection; prints a line for the T3 side |
| T3 side | install that line in the T3 account's `~/.ssh/authorized_keys` | -- |
| Mounts | `sudo provision/50_t3_mounts.sh` | read-only `/t3data` mounts (needs `T3_USER` in `config.sh`) |
| Limits | `sudo provision/60_limits.sh` | per-user memory/CPU/process limits |

## What students get

The student-facing version of this section is [STUDENT_GUIDE.md](STUDENT_GUIDE.md).


- `~` (NFS, backed up, 100 GB): code, scripts, plots, Claude Code and VS Code settings.
- `$MQ_SCRATCH` = `/var/scratch/<user>`: private scratch on local disk, created at first
  login. Not backed up. Use it for output of long-running jobs: the NFS home needs a
  valid Kerberos ticket (8 h, renewable with `kinit -R` for up to ~12 days), so a job
  left running in tmux past ticket expiry can lose write access to `~`.
- The shared env, read-only: `mqpython script.py`, or `mqenv` to activate it in the
  shell. Version changes go through `environment.yml` + `sudo provision/30_env.sh --update`.
  Each run records the exact installed versions in `/opt/milliqan/environment.lock.txt`
  (previous one kept, dated, if it changed) and copies it next to the scripts -- copy
  that back into the repo and commit it with `environment.yml`.
- T3 data under `/t3data` (readable by `phy-hill-group` only), read-only, at the same paths as on `cms-t3`:
  `/abyss/users/mjoyce/MilliQan_skims/...` is `/t3data/abyss/users/mjoyce/MilliQan_skims/...`.
- Per-user limits on memory/CPU/processes. The machine has ~16 GB RAM shared by
  everyone; anything heavier than the tutorial belongs on T3 Condor.

Claude Code and VS Code's remote server install per user, in the home directory:
`curl -fsSL https://claude.ai/install.sh | bash` (then `claude` once to log in);
VS Code installs its server automatically on first Remote-SSH connect.

## How the T3 access is secured

The workstation reads T3 data through one root-owned key (`/etc/milliqan/t3_ed25519`,
on local disk). Students use the mounts but can't read the key. On the T3 side the key
is restricted to connections from the workstation's IP only, no shell or forwarding,
and a forced read-only sftp server -- so even a leaked copy could only read files, only
from this machine. Mounts are also `ro` locally; `50_t3_mounts.sh` checks a write is
refused.

## Open items

- **T3 account**: the shared `milliqan` account for now (`T3_USER` in `config.sh`); a
  dedicated service account may replace it later. Migrating means: create the
  account, give it read access to the `T3_MOUNTS` paths, move the `authorized_keys`
  line to it, change `T3_USER`, and rerun `provision/50_t3_mounts.sh`.
- **A fixed IP for the workstation**: it currently gets `128.146.33.105` by DHCP, and
  the T3-side key restriction depends on it. Ask ASC for a reservation.
- **Puppet**: whether it manages `/etc/profile.d`, `/etc/systemd/system`, or `/opt`.
- **Condor submission** from the workstation -- not handled yet; read access only.
- Whether the mount list in `T3_MOUNTS` is right -- currently the offline trees and the
  tutorial skims.
