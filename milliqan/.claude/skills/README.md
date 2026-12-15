(SCAFFOLD -- outline only)

Analysis-specific skills go here.

- `milliqan-workstation-session/` -- working on the shared milliqan workstation
  (`ascphy-nc267985`), where students do their analysis: paths, the shared env,
  read-only T3 data under `/t3data`, tmux/Kerberos for long jobs, limits, and the
  no-data-on-laptops rule. The default starting point.
- `osu-t3-remote-session/` -- connecting to and working on the OSU T3 cluster
  (T3_US_OSU) over SSH: OSU VPN check, login host mechanics, storage areas, HTCondor,
  tmux for long-running jobs.
- `milliqan-t3-working-area-setup/` -- creating/verifying the standardized
  `milliqanOffline` checkout: `~/MilliqanWorkstation/milliqanOffline` on the
  workstation (default), or `~/scratch0/MilliqanWorkstation/milliqanOffline` on
  `cms-t3`.
- `milliqan-uproot-tutorial/` -- interactive, Claude-guided walkthrough of the
  uproot-based analysis framework for a new user (opening files, cuts, histograms,
  the full milliqanCuts/Scheduler/Processor/Plotter framework) against real
  beam-muon data, run on the workstation. Builds on `milliqan-workstation-session`
  and `milliqan-t3-working-area-setup`.
