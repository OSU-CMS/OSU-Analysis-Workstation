# Disappearing tracks: jobs for a second LPC account

Updated 2026-12-03. This is the one job plan for the colleague running jobs on Matt's behalf. It merges the
pre-approval compute plan and the AN-figure job plan. The goal is more condor slots: each LPC user has their own
fair-share priority.

**How to run anything:** `pocket_coffea/jobs/README.md` in DisappTrks_Nano. It covers setup, the inputs bundle, smoke
tests, running, delivery, and when to stop and ask.
- Code: `OSU-CMS/DisappTrks_Nano`, branch `MattDev`, commit **`5f0ef98`** or later (`git pull`). Job 0 needs `5f0ef98`. On
  top of the AN-figure flags (`08ca313`) it adds the MC closure skim (`ea7f6b7`), the fake-closure counts (`96cd35d`,
  `6c86503`), the job-7 angular fixes (`1efc214`, `c6b162d`), the lepton closure (`3938c94`), the skim run options (`e8e7af0`) and the skim completeness check (`5f0ef98`). Everything after
  `08ca313` is opt-in, so jobs 1-6 give identical outputs on any of these commits. Only MattDev is used: no other
  branches.
- Inputs bundle:
  `root://cmseos.fnal.gov//store/group/lpcdisapptrks/disapptrks_output/inputs/inputs_20261202.tar.gz`.

**Only run what section 1 assigns to you.** Matt's own chains are stopped (section 4), so nothing runs twice.

## 1. Your jobs, in order

### First: background-MC closure skim, your half (top priority, added 2026-12-03)

0. **MC closure skim for 2022 CD, 2023 C and 2023 D** (21 jobs, one per period and sample group). Matt's account runs
   2022 EFG, the other half. The skim feeds the MC closure tests of the fake-track estimate (most important) and of
   the lepton backgrounds. Needs MattDev commit **`5f0ef98`** or later (`git pull`). `e8e7af0` gives the skim its own run options (50k-event chunks, 6 GB workers); with older commits Z->nunu, ttbar and high-pT-hat QCD jobs fail (workers run out of memory). `5f0ef98` fixes the completeness check: before it, every finished job was marked INCOMPLETE and `push_output.sh` refused to deliver it. No new inputs bundle: the background-MC dataset
   lists are tracked in git.
   ```bash
   # smoke test first: one file per dataset of one group, a few minutes, must end with exit=0 and COMPLETE
   ENVSPEC="JOBS=2023D|MC_Diboson SMOKE=1" LOG=smoke_mcskim bash pocket_coffea/jobs/launch.sh run_mc_closure_skim.sh
   # then, in this order (the fake-track closure needs the first groups most):
   ENVSPEC="JOBS=2023D|MC_Zto2Nu,2023D|MC_TT,2023D|MC_WtoLNu,2023D|MC_QCD,2023D|MC_SingleTop,2023D|MC_Diboson,2023D|MC_DYto2L" \
     LOG=mcskim_2023D bash pocket_coffea/jobs/launch.sh run_mc_closure_skim.sh
   ENVSPEC="JOBS=2022CD|MC_Zto2Nu,2022CD|MC_TT,2022CD|MC_WtoLNu,2022CD|MC_QCD,2022CD|MC_SingleTop,2022CD|MC_Diboson,2022CD|MC_DYto2L" \
     LOG=mcskim_2022CD bash pocket_coffea/jobs/launch.sh run_mc_closure_skim.sh
   ENVSPEC="JOBS=2023C|MC_Zto2Nu,2023C|MC_TT,2023C|MC_WtoLNu,2023C|MC_QCD,2023C|MC_SingleTop,2023C|MC_Diboson,2023C|MC_DYto2L" \
     LOG=mcskim_2023C bash pocket_coffea/jobs/launch.sh run_mc_closure_skim.sh
   ```
   Run the three chains in parallel (separate tmux sessions, launched at least 120 s apart). The smoke output is
   tagged `smoke_<your username>`; delete its `analysis_output/<era>/mc_closure_skim/*_smoke_*` directory and its EOS
   directory `skims/<era>/mc_closure_smoke_<username>/` afterwards (both yours). Skimmed ROOT files go straight to
   `skims/<era>/mc_closure_v1/<group>/` on group EOS. After each job, deliver its bookkeeping (the skim definition is
   the important file) with `push_output.sh analysis_output/<era>/mc_closure_skim/<group>_v1`. A job that
   reports `REFUSE` (its EOS directory exists from an earlier attempt) needs Matt; don't delete it yourself.
   The group EOS area is ~94% full; the whole skim (both halves) is ~3.5 TB of the ~6 TB free.

### Then

If job 1 is already running when you read this, let it finish, then start job 0.

1. **Muon `pmiss_poffline`, 2023 D, 2024, 2025, 2026** (pre-approval C, muon part). 4 full-NanoAOD jobs, several
   hours each.
   ```bash
   ENVSPEC="CHAIN=muon MODES=muon_pmiss_poffline ERAS=2023D,2024,2025,2026" LOG=muon_pmiss \
     bash pocket_coffea/jobs/launch.sh run_lepton_bkg.sh
   ```
   Smoke-test first (README). Deliver each output with `push_output.sh`.

2. **Muon fiducial maps: find, verify, upload. No jobs** (only czheng's account has these). Details in the appendix.
   Six output directories from August are needed from czheng's area, for 2022 CD, 2022 EFG, 2023 D, 2024, 2025 and
   2026. Rebuild each map, check it reproduces the production map on EOS exactly, and copy it to EOS. Rerun only if
   they are gone, and only with Matt's OK.

### Next: the reruns with the AN-figure histograms (flags N1/N2 exist since `08ca313`)

`AN_HISTS=1` turns on the P_veto KS histograms (N1) for `*_pveto` modes and the scaled-down E_T^miss histograms (N2)
for electron/tau `pmiss_poffline`; every other histogram is unchanged. `TAG_SUFFIX=_anhists` is only for periods whose
output already exists (the script skips existing outputs). Smoke-test once with `SMOKE=1` added.

3. **Tau backgrounds** (pre-approval B), new outputs, production tag. 11 jobs.
   ```bash
   ENVSPEC="CHAIN=tau MODES=tau_mu_pveto,tau_ele_pveto ERAS=2024,2025,2026 AN_HISTS=1" LOG=tau_pveto \
     bash pocket_coffea/jobs/launch.sh run_lepton_bkg.sh
   ENVSPEC="CHAIN=tau MODES=tau_pmiss_poffline ERAS=2023C,2023D,2024,2025,2026 AN_HISTS=1" LOG=tau_pmiss \
     bash pocket_coffea/jobs/launch.sh run_lepton_bkg.sh
   ```
4. **Electron `pmiss_poffline` 2025, 2026** (pre-approval C, electron part), new outputs, production tag. 2 jobs.
   ```bash
   ENVSPEC="CHAIN=electron MODES=electron_pmiss_poffline ERAS=2025,2026 AN_HISTS=1" LOG=ele_pmiss \
     bash pocket_coffea/jobs/launch.sh run_lepton_bkg.sh
   ```
5. **Scaled-down E_T^miss for periods that already exist** (N2), tag suffix `_anhists`. 7 jobs.
   ```bash
   ENVSPEC="CHAIN=electron MODES=electron_pmiss_poffline ERAS=2022CD,2022EFG,2023C,2023D,2024 AN_HISTS=1 TAG_SUFFIX=_anhists" \
     LOG=ele_pmiss_anhists bash pocket_coffea/jobs/launch.sh run_lepton_bkg.sh
   ENVSPEC="CHAIN=tau MODES=tau_pmiss_poffline ERAS=2022CD,2022EFG AN_HISTS=1 TAG_SUFFIX=_anhists" \
     LOG=tau_pmiss_anhists bash pocket_coffea/jobs/launch.sh run_lepton_bkg.sh
   ```
6. **P_veto KS for electrons and muons** (N1), representative periods (proposed 2022 EFG and 2024; section 5), tag
   suffix `_anhists`. 4 jobs. Tau KS comes from job 3.
   ```bash
   ENVSPEC="CHAIN=electron MODES=electron_pveto ERAS=2022EFG,2024 AN_HISTS=1 TAG_SUFFIX=_anhists" LOG=ele_ks \
     bash pocket_coffea/jobs/launch.sh run_lepton_bkg.sh
   ENVSPEC="CHAIN=muon MODES=muon_pveto ERAS=2022EFG,2024 AN_HISTS=1 TAG_SUFFIX=_anhists" LOG=mu_ks \
     bash pocket_coffea/jobs/launch.sh run_lepton_bkg.sh
   ```
7. **Not yours:** N3 (per-path trigger efficiencies) and N4 (angular variables) run from Matt's account (a separate
   Claude session, `jobs/run_an_figures.sh`). Skip them. Their status is in section 2.

Every `pmiss_poffline` rerun also keeps the lepton-visible MET-no-mu vs Δφ 2D (on by default). After jobs 1, 3 and 4,
every period has it.

## 2. Not yours (Matt or later)

| Item | What | Status |
|---|---|---|
| A | Electron/muon P_veto with W3 counts, 2026 | done 2026-12-02 (both outputs complete) |
| D + E_calo figure | E_calo cutflow (muon-contamination check) and the E_calo data/simulation comparison | Matt |
| E | Hit-systematics control region at the new dE/dx WP | not needed: v2 is final (decided 2026-12-02) |
| F | highPurity data/MC check on the Z skims | code not written |
| G | Higgsino signal production | later (LHE xsec weight, ISR with N2, OSUv4 inputs) |
| H | Extraction, cards, limits, EXO-08 example cards | Matt, after the above |
| — | MC closure skim, 2022 EFG half (7 jobs) | Matt's account (2026-12-03) |
| — | Fake-track MC closure runs on the skims (SR-only method, AN truth definition; `jobs/run_fake_closure.sh`, flag in `96cd35d`/`6c86503`) | Matt's account. DY Z->mumu control (from the merged DY Z skims) running since 2026-12-03 11:55 (cmslpc330); the basic selection, Z->ee and the non-DY Z contributors start per period when its skim is delivered |
| — | Lepton MC closure (Run 2 relaxed selection; `jobs/run_lepton_closure.sh`, `DISAPPTRKS_LEPTON_MC_CLOSURE=1`, `3938c94`) | Matt runs it himself, all periods, after the skims are delivered. Code smoke-tested (9/9 modes) |
| 7 | N3 per-path trigger efficiencies | done (data 2022-2026 + W->lnu MC 2022-2023); in the AN (Appendix C, `76a188f`) |
| 7 | N4 angular variables (`jobs/run_an_figures.sh`) | Job-7 session. Data: 2024 done; 2025/2026 relaunched after the cmslpc345 reboot (~11:04 2026-12-03 killed 2025 at 78%). Signal and background MC rerun as `_v2` with the MET-trigger fix (`1efc214`). **Background MC waits for the colleague's 2023 D skim** (job 0), then runs on it (`MC_INPUT=closure_skim`, `c6b162d`) |
| — | Lifetime-reweighting validation (small signal job) | Matt/Claude |

Note on E (checked 2026-12-02, confirmed by Matt): the hit inputs `missing_hits_control/{data_v2,bkgmc_v2*}` used the old
dE/dx WP (2.5, 2.5). The control region (real muons, all layer bins) is affected only through NLayers4/5 tracks, which
are < 0.1% of it. That is below the statistical precision of the hit systematics (0.03–0.5%), so v2 stands; the AN
should say so.

## 3. Flag commits to be written (Matt/Claude)

Each flag is opt-in, smoke-tested on Matt's account, and pushed to MattDev before the colleague uses it. If any
untracked input changes, the inputs bundle is refreshed.

| ID | Flag | Modes | Commit / output tag |
|---|---|---|---|
| N1 | P_veto KS histograms: probe pT for N_tp and N_tp,veto (OS and SS), tag-probe mass before pair cuts | `electron_pveto`, `muon_pveto`, `tau_mu_pveto`, `tau_ele_pveto` | **`08ca313`**, `DISAPPTRKS_PVETO_KS_HISTOGRAMS=1` (via `AN_HISTS=1`) |
| N2 | Scaled-down E_T^miss: nominal and scaled-down MET-no-mu, for P_offline × P_trigger | `electron_pmiss_poffline`, `tau_pmiss_poffline` | **`08ca313`**, `DISAPPTRKS_SCALED_MET_HISTOGRAMS=1` (via `AN_HISTS=1`) |
| N3 | Per-path numerators (the IsoTrk50 legs are not possible: no filter objects in NanoAOD) | `met_trigger_efficiency` | **`b3f72d0`**, `DISAPPTRKS_TRIGGER_PATH_HISTOGRAMS=1` (via `run_an_figures.sh`) |
| N4 | Basic selection without the angular cuts (category) | data + MC + signal | **`b3f72d0`**, `DISAPPTRKS_ANGULAR_HISTOGRAMS=1` (via `run_an_figures.sh`) |

## 4. State of Matt's own runs (2026-12-02)

- `lepton-tau` chain (cmslpc345): closed; it was only waiting. B is now yours (job 3).
- `lepton-electron` / `lepton-muon` chains (cmslpc345): paused. Each ends automatically when its running 2026 P_veto
  job finishes (watchers: `claude_scratch/chain_stop/{electron,muon}.log`), so neither starts C.
- `lepton-dedxwp-*` (cmslpc346, from 2026-11-18): stopped since November, inactive.

## 5. Decisions (Matt) and open items

Decided 2026-12-02:
- Hold B and C's electron jobs for the N1/N2 flags; C's muon jobs start now. (Flags added in `08ca313`; the hold is
  lifted once that commit is on GitHub.)
- D and the E_calo figure stay with Matt.
- E is not rerun.
- Muon fiducial maps in the AN are the production `v2` maps, from czheng's original outputs.
- P_veto KS for representative periods; all seven only if time allows.

Decided 2026-12-03:
- The MC closure tests come first: the fake-track closure is the most important item, then the lepton closure.
- One background-MC skim serves both. Split by period: Matt 2022 EFG, colleague 2022 CD + 2023 C + 2023 D (equal file
  counts). The colleague runs it before jobs 3-6.
- Closure "observed" fakes use the AN truth definition (no generator particle with pT > 10 GeV within dR < 0.1). Low
  pT-hat QCD is reported separately.
- MET trigger in MC: the basic selection has no trigger cut. Data get the MET trigger OR from the JetMET preselection,
  MC get nothing, so any MC basic-selection result needs `met_hlt` explicitly. Fixed in the N4 angular category
  (`1efc214`; the old background-MC/signal angular outputs are wrong and are rerun as `_v2`) and in the fake-closure
  categories (`6c86503`).
- Lepton closure follows Run 2: track pT > 35 GeV for electrons and muons (tau stays at 55); no event jet cuts (track-jet
  dR > 0.5 and the jet veto map stay); no missing-outer-hits requirement in the T&P P_veto or the observed tracks; P_offline
  without the jet-MET dphi cut (`--phi-cut -1`); no single-lepton trigger-efficiency division; MC hit-drop correction on;
  N_ctrl read weighted. Matt runs it, not the colleague.
- The job-7 background-MC `_v2` rerun uses the 2023 D closure skim, so it starts when the colleague delivers 2023 D.

Open:
- Which representative periods for KS. Proposed: 2022 EFG and 2024, the largest pre- and post-BPix data sets
  (Run 2 showed two years).
- All four flags are written (N1/N2 `08ca313`, N3/N4 `b3f72d0`). Job 7 runs from Matt's account.

## Appendix: muon fiducial maps (job 2), for czheng's Claude

The AN shows the production `v2` muon maps. EOS `fiducialmaps/` holds only their JSON hot-spot lists. The plot also
needs the full η–φ grid from the original `fiducial_maps` output. 2023 C is done on Matt's side: it was rebuilt from
`2023C_muon_fiducialmap_dask_v2`, and all 113 hot spots match EOS. Each other map records its input in
`metadata.input_files`:

| Period | Output directory to find (contains `output_all.coffea`) | Hot spots | Mean inefficiency | Extra option |
|---|---|---|---|---|
| 2022CD | `2022CD_fiducialmap_muon_triggerbitfix_20260804_dask` | 113 | 0.000859135 | |
| 2022EFG | `2022EFG_fiducialmap_muon_triggerbitfix_20260804_dask` | 124 | 0.00123302 | |
| 2023D | `2023D_muon_fiducialmap_dask_v2` | 95 | 0.000302481 | |
| 2024 | `2024_muon_fiducialmap_dask_v2` | 129 | 0.000543848 | |
| 2025 | `2025_fiducialmap_muon_dask_V2` | 138 | 0.000934398 | |
| 2026 | `2026_fiducialmap_muon_bitfix_full_20260806_dask` | 111 | 0.000753612 | `--sample DATA_Muon` |

All were made with `--threshold 2.0 --stddev-exclude-top 0` (no clipping).

1. **Find** each directory in czheng's own area, most likely under his DisappTrks_Nano checkout's
   `pocket_coffea/analysis_output/`. Use the exact names above; don't substitute similarly named outputs.
2. **Verify**, inside `./shell` from `pocket_coffea/`:
   ```bash
   xrdcp -f root://cmseos.fnal.gov//store/group/lpcdisapptrks/fiducialmaps/muon_fiducial_map_<P>_v2.json /tmp/prod_<P>.json
   disapptrks make-fiducial-map <dir>/output_all.coffea --flavor muon --run-period <P> \
     --threshold 2.0 --stddev-exclude-top 0 [--sample DATA_Muon] -o /tmp/check_<P>.json
   python -c "import json; k=lambda f:{(round(h['eta'],3),round(h['phi'],3)) for h in json.load(open(f))['hot_spots']}; \
     print(k('/tmp/prod_<P>.json')==k('/tmp/check_<P>.json'))"
   ```
   It must print `True`, and the mean inefficiency must match the table.
3. **Upload** the whole directory under its original name to
   `root://cmseos.fnal.gov//store/group/lpcdisapptrks/disapptrks_output/<P>/<original directory name>/` with
   `xrdcp -r`. Include `/tmp/check_<P>.npz` as `muon_fiducial_map_<P>_v2.npz`. Never overwrite an existing
   destination, and never use `/eos/uscms` paths.
4. **Report** to Matt for each period: found, verified and EOS path, or what was missing or didn't match.

The 2023 C map that jobs load from EOS (re-uploaded 2026-11-04) is the fixed one. Only the copy in Matt's local
`data/fiducial_maps/` duplicates 2023 D.
