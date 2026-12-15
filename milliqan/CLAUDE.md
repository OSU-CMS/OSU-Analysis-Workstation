# milliQan Analysis

(SCAFFOLD -- outline only, filled in by whoever leads this analysis)

## Getting started

milliQan analysis work happens on the **shared milliqan workstation**
(`ascphy-nc267985`, reached through the ASC jump host), which reads data from the
**OSU T3 cluster** (`T3_US_OSU`) -- not the FNAL LPC, so don't assume
`lpc-remote-session`/EOS/CRAB-on-LPC conventions apply here. Data and results stay on
the workstation and the T3, never on personal laptops.

New students: follow `workstation/STUDENT_GUIDE.md` to get access, log in (terminal or
VS Code Remote-SSH), and start Claude *on the workstation* from
`~/OSU-Analysis-Workstation/milliqan`. From there, ask in plain language:

1. "set up my milliqanOffline working area" -- `milliqan-t3-working-area-setup` creates
   (or verifies, without touching) `~/MilliqanWorkstation/milliqanOffline`.
2. "walk me through the milliqan analysis tutorial" -- `milliqan-uproot-tutorial`, a
   staged, hands-on walkthrough of the uproot-based framework on real v36 beam skims
   (opening files, per-pulse vs. per-event cuts, hist/matplotlib and PyROOT histograms,
   the milliqanCuts/Scheduler/Processor/Plotter framework, beam muons vs. cosmics).
   Each stage's script is saved to `~/MilliqanWorkstation/tutorial/`.

`milliqan-workstation-session` covers working there day to day: paths (home, scratch,
read-only `/t3data`), the shared Python env (`mqpython`/`mqenv`), tmux and Kerberos
tickets for long jobs, and per-user limits. Machine setup and admin notes are in
`workstation/README.md`.

Working directly on `cms-t3` (e.g. HTCondor submission, which isn't wired up from the
workstation yet) is covered by `osu-t3-remote-session`; that needs your own OSU T3
account, created by the cluster admins.

## Active repos

| Repo | Kind | Work area |
| --- | --- | --- |
| [milliqanOffline](https://github.com/milliQan-sw/milliqanOffline) | Analysis framework: Python (PyROOT-based core classes) + some standalone ROOT/C++ macros for skims, not CMSSW-based | Standardized layout: `~/MilliqanWorkstation/milliqanOffline` on the workstation (`~/scratch0/MilliqanWorkstation/milliqanOffline` on `cms-t3`) -- see the `milliqan-t3-working-area-setup` skill to create/verify it. |

**Python analysis environment**: `Run3Detector/analysis/` (the uproot-based tutorial
and most of `backgroundEstimation/`, `goodRunTools/`, etc.) needs a modern Python
stack (`uproot`/`awkward`/`hist`). **On the workstation** it's a shared, admin-installed
env at `/opt/milliqan` (`mqpython`/`mqenv`; spec and exact versions in
`workstation/environment.yml` and `environment.lock.txt`) -- nothing to install per
user. **On `cms-t3`**, whose system Python (3.6.8) can't provide it, it's set up
via the `milliqan-t3-working-area-setup` skill, which installs a user-space
Miniforge conda environment at `~/scratch0/MilliqanWorkstation/miniforge3` (env name
`milliqan`) -- no admin involvement needed. (Singularity 3.5.3 is actually installed
on this cluster, correcting an earlier wrong claim otherwise -- see the skill's
Gotchas -- so a container-based approach using the repo's own `Dockerfile` remains a
live alternative, just not the one currently set up.) Confirmed working
end-to-end on 2026-09-29 with `uproot==5.5.1`, `awkward==2.7.1`, `numpy==1.26.4`,
`pandas==2.2.3` (these exact numpy/pandas pins matter -- newer conda-forge builds of
both crash on the login node's old CPU; pandas 3.0.6 was the confirmed failure, see
the skill's Gotchas), `hist`, `matplotlib`, `awkward_pandas`.

**Open questions, not yet resolved:**
- Build steps (ROOT version, any external dependencies) for the C++/ROOT pieces
  (skim macros, `calculateTriggerEfficiencies.cpp`) -- not yet documented here.
- Which branch to track for active analysis work.

### `Run3Detector/analysis/` layout

The bar-detector analysis code (2025 milliQan bar detector paper) lives under
`Run3Detector/analysis/` in the repo. Key subdirectories:

| Dir | Purpose |
| --- | --- |
| `backgroundEstimation/` | Main background-estimate/signal-selection scripts (`backgroundCutFlow.py` and its Condor variant), ABCD/N-1/cutflow plotting, unblinding |
| `goodRunTools/` | Builds the good-run-list JSON that determines which offline files enter the analysis (`checkMatching.py`, Condor-submitted via `run_createGoodRunList.py`) |
| `limits/` | Higgs Combine datacard creation (`makeCards.py`) and weight extraction from `backgroundCutFlow.py` sim output -- a separate, repo-specific Combine setup, not the group's `pocketcoffea-datacards-limits` skill (that's PocketCoffea-specific) |
| `pmt-calibration/` | PMT nPE/energy calibration notebooks |
| `simConversion/` | Converts sim files to offline-processed files (pulse injection), Condor-submitted |
| `skim/` | ROOT/C++ skim macros (beam-muon, cosmic, signal, zero-bias) run via `do_skim.py` |
| `timingCalibration/` | Panel timing-correction notebooks |
| `triggerEfficiency/` | Per-channel trigger efficiency vs. pulse height/nPE |
| `tutorial/` | milliQan analysis tutorial notebooks -- good starting point for a new user |
| `utilities/` | Core framework classes: `milliqanCuts` (selections), `milliqanPlotter`/`milliqanProcessor` (histogramming/processing), `milliqanScheduler` (selection/plot ordering), plus `condorProcessor.py` (the shared Condor-submission helper most other scripts build on) |

**Input data convention**: offline files live on the OSU T3 under
`/store/user/milliqan/trees/v36/bar/<primary dir>/<secondary dir>/` -- note this is
the shared `milliqan` group account's `/store` area, not each user's own
`/store/user/$USER/` (see `osu-t3-remote-session` for the general storage
conventions). `goodRunTools/checkMatching.py -d <primary dir> -s <secondary dir> -c
<config path>` is how those primary/secondary dirs get resolved into a good-run list.

**Batch processing**: heavy use of HTCondor throughout (background cutflow on sim,
good-run-list building, pulse-injection/sim conversion) via the shared
`condorProcessor.py` helper -- consistent with the general "use Condor, not the login
node, for anything heavy" guidance in `osu-t3-remote-session`.

Would still contain, once decided:

- One-paragraph analysis blurb
- Reference clones (`ref/`) table
- Storage: personal subdirectory conventions for this analysis (`/data/users/$USER`,
  `/store/user/$USER` on the OSU T3 -- see `osu-t3-remote-session` for what these are)
- Scratch dirs
