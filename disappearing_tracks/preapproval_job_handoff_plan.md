# Disappearing tracks: jobs for a second LPC account

Updated 2026-12-02. This is the one job plan for the colleague running jobs on Matt's behalf. It merges the
pre-approval compute plan and the AN-figure job plan. The goal is more condor slots: each LPC user has their own
fair-share priority.

**How to run anything:** `pocket_coffea/jobs/README.md` in DisappTrks_Nano. It covers setup, the inputs bundle, smoke
tests, running, delivery, and when to stop and ask.
- Code: `OSU-CMS/DisappTrks_Nano`, branch `MattDev`, commit **`6b299f7`**.
- Inputs bundle:
  `root://cmseos.fnal.gov//store/group/lpcdisapptrks/disapptrks_output/inputs/inputs_20261202.tar.gz`.

**Only run what section 1 assigns to you.** Matt's own chains are stopped (section 4), so nothing runs twice.

## 1. Your jobs, in order

### Now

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

### Later: wait until Matt posts the flag commits in section 3

The pre-approval tau and electron reruns are **on hold** until two new opt-in histogram flags exist: P_veto KS
histograms (N1) and scaled-down E_T^miss (N2). With the flags on, each period runs once instead of twice.

3. **Tau backgrounds** (pre-approval B): `tau_mu_pveto` and `tau_ele_pveto` 2024–26, `tau_pmiss_poffline` 2023 C–2026,
   with the N1 and N2 flags on. 9 jobs.
4. **Electron `pmiss_poffline` 2025, 2026** (pre-approval C, electron part), with the N2 flag. 2 jobs.
5. **N2 reruns of periods that already exist:** electron `pmiss_poffline` 2022 CD–2024 and tau `pmiss_poffline`
   2022 CD, 2022 EFG, with the N2 flag. 7 jobs. These need the new output tag from the flag commit, because the
   scripts skip outputs that already exist.
6. **N1 P_veto KS:** `electron_pveto` and `muon_pveto` for the representative periods, with the N1 flag. Tau KS comes
   from job 3.
7. **N3 per-path trigger efficiencies** (`met_trigger_efficiency`, Muon data + W→ℓν MC, all periods) and **N4 angular
   variables** (JetMET data + background MC + signal, 2024–26), once their code exists.

Every `pmiss_poffline` rerun also keeps the lepton-visible MET-no-mu vs Δφ 2D (on by default). After jobs 1, 3 and 4,
every period has it.

## 2. Not yours (Matt or later)

| Item | What | Status |
|---|---|---|
| A | Electron/muon P_veto with W3 counts, 2026 | Matt; finishing on cmslpc345 |
| D + E_calo figure | E_calo cutflow (muon-contamination check) and the E_calo data/simulation comparison | Matt |
| E | Hit-systematics control region at the new dE/dx WP | not needed: v2 is final (decided 2026-12-02) |
| F | highPurity data/MC check on the Z skims | code not written |
| G | Higgsino signal production | later (LHE xsec weight, ISR with N2, OSUv4 inputs) |
| H | Extraction, cards, limits, EXO-08 example cards | Matt, after the above |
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
| N1 | P_veto KS histograms: probe pT for N_tp and N_tp,veto (OS and SS), tag-probe mass before pair cuts | `electron_pveto`, `muon_pveto`, `tau_mu_pveto`, `tau_ele_pveto` | `________` |
| N2 | Scaled-down E_T^miss: nominal and scaled-down MET-no-mu, for P_offline × P_trigger | `electron_pmiss_poffline`, `tau_pmiss_poffline` | `________` |
| N3 | Per-path and IsoTrk50-leg numerators | `met_trigger_efficiency` | `________` |
| N4 | Basic selection without the angular cuts (category) | data + MC + signal | `________` |

## 4. State of Matt's own runs (2026-12-02)

- `lepton-tau` chain (cmslpc345): closed; it was only waiting. B is now yours (job 3).
- `lepton-electron` / `lepton-muon` chains (cmslpc345): paused. Each ends automatically when its running 2026 P_veto
  job finishes (watchers: `claude_scratch/chain_stop/{electron,muon}.log`), so neither starts C.
- `lepton-dedxwp-*` (cmslpc346, from 2026-11-18): stopped since November, inactive.

## 5. Decisions (Matt) and open items

Decided 2026-12-02:
- Hold B and C's electron jobs for the N1/N2 flags; C's muon jobs start now.
- D and the E_calo figure stay with Matt.
- E is not rerun.
- Muon fiducial maps in the AN are the production `v2` maps, from czheng's original outputs.
- P_veto KS for representative periods; all seven only if time allows.

Open:
- Which representative periods for KS. Proposed: 2022 EFG and 2024, the largest pre- and post-BPix data sets
  (Run 2 showed two years).
- Write the N1–N4 flags (section 3).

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
