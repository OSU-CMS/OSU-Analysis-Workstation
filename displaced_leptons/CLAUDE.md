# Displaced Leptons Analysis

CMS analysis of displaced leptons in the ee, emu and mumu channels, built on
PocketCoffea and run on the FNAL LPC. The Run 2 DisplacedSUSY analysis is the physics
reference. Central NanoAOD is extended with "supplement" ROOT files that are matched to
NanoAOD files by (run, lumi) and joined at run time. Supplement production and signal MC
generation both live in DisplacedLeptonsSupplement.

## Repos (`ref/`)

| Directory | What it is |
|---|---|
| `ref/displaced_leptons/` | Run 3 analysis code: PocketCoffea configs, workflow and library code |
| `ref/DisplacedLeptonsSupplement/` | CMSSW package: `SupplementCreation/` (supplement files) and `SignalMC/` (signal MC generation) |
| `ref/DisplacedSUSY/` | Run 2 CMSSW-based analysis. Reference for physics logic when checking that Run 3 matches, not for code style |
| `ref/OSUT3Analysis/` | Run 2 OSU framework that DisplacedSUSY is built on. Reference only |

## Work location

Work is done on the LPC, not locally. Assume the user means the LPC copy unless told
otherwise, and make edits there (see Mount points).

The clones in `ref/` are read-only references. Never edit them unless the user explicitly
says to. Before treating one as the current state of the code, check it against the LPC
copy, since it can be stale or hold uncommitted changes that were never deployed. Read
reference code from these local clones, not from the LPC, unless asked.

## CMSSW port (temporary, winter break 2026)

The user is trying out a port of the analysis from PocketCoffea/NanoAOD to CMSSW running
on MiniAOD. It lives in `~/nobackup/test/CMSSW_15_0_10/src/DisplacedLeptons/` on the LPC.
When the user says "the port" or "the CMSSW version", they mean this area. Don't confuse it
with `<cmssw15-src>`, which is the supplement area and is the same release.

- A local git repo on the LPC with no remote. No `ref/` clone, not mounted. Read and edit
  it over `ssh cmslpc-claude`.
- On the LPC, write only to `~/nobackup/claude/`, apart from code edits in the package and
  `Analysis/test/crab_projects/`. No backup copies of code, use git.
  - `crab/<cfg name>_v<N>/`: state file, submit and resubmit logs, locally run jobs
  - `results/<cfg name>_v<N>/`: merged files, corrections, plots
  - `scratch/<topic>/`: tests, checks, one-off scripts and their logs
- Packages: `Analysis` (channel preselections, `test/*_cfg.py` job configs, `scripts/`
  for CRAB submission, postprocessing, d0 correction, plotting), `AnalysisTools`,
  `Configuration` (datasets, global tags, golden JSONs, lumis, xsecs), `EventSelection`,
  `ObjectSelection`, `Weights`.
- The port replaces NanoAOD completely. Take no inputs from NanoAOD. MC normalization
  uses the `GenWeightSumAnalyzer` output and is applied after merging, not in the jobs.
  Comparing against the PocketCoffea results is fine as validation.

## Per-user paths

Skills and this file refer to per-user locations by placeholder. Their values for this
user are in the gitignored `CLAUDE.local.md` in this directory -- read it first and
substitute them.

| Placeholder | Meaning |
|---|---|
| `<lpc-username>` | LPC login |
| `<analysis-dir>` | PocketCoffea checkout on the LPC |
| `<cmssw15-src>` | `src/` of the `CMSSW_15_0_10` area on the LPC |
| `<cmssw14-src>` | `src/` of the `CMSSW_14_0_25` area on the LPC |
| `<eos-base>` | EOS base for outputs this analysis writes: skims, signal MC, CRAB `outLFNDirBase` |
| `<supplements-dir>` | EOS directory holding the supplement files |

## Mount points

LPC work areas can optionally be mounted locally over SSHFS under `mnt/` (in this
analysis directory), so the normal Read and Edit tools work directly against LPC files.
This is per-user setup, not required. The actual mount table in use, if any, is
per-machine and lives in the gitignored `CLAUDE.local.md` in this directory -- read that
first. If it doesn't exist, assume mounting is not to be used.

The mount table format is `.mount-config` (also gitignored -- per-user paths), one entry
per line: `name:ssh_alias:remote_path[:local_path]`, where `ssh_alias` is a Host entry
from `~/.ssh/config`. `scripts/mount.sh {mount|unmount|status} [name]` reads it -- with
no name the command applies to every entry, with one just that mount.

Never run grep, find, ls, cat or any other Bash command on a path under `mnt/`. Use
`ssh cmslpc-claude` instead. The only use of the mount is the Read and Edit tools on a
specific, already-known file. In a CMSSW area, run `find` over SSH from the `src/`
subdirectory.

## Other directories

- `plots/`: saved plots
- `tmp/`: anything temporary (skim progress state, profiling output)

Both are gitignored and created as needed.

## EOS

Supplement files for this analysis live in `<supplements-dir>`.

## Style guidelines

Always use ASCII characters only when writing code. Do not use em-dashes. Use hyphens instead. Do not use Greek letters, write them out instead (i.e. mu). Do not write excessive comments.
