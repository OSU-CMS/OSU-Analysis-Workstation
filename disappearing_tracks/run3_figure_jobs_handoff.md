# Run 3 AN figure jobs: what is left and how a second LPC account can run them

Draft 2026-12-02. Companion to `preapproval_job_handoff_plan.md` (the pre-approval compute plan) and
`run3_figure_remake_checklist.md` (which AN figures still need Run 3 versions).

**Reuse, don't duplicate.** One-time setup, the inputs bundle, and how outputs are delivered are in
`preapproval_job_handoff_plan.md`:
- §2: Matt's preparation. Done on 2026-12-02: code pushed as MattDev `7a2deb1` (with the portable job scripts and
  the colleague's step-by-step `pocket_coffea/jobs/README.md`), inputs bundle
  `/store/group/lpcdisapptrks/disapptrks_output/inputs/inputs_20261202.tar.gz`.
- §3: colleague setup.
- §4: running and delivering outputs.

This file only adds the jobs behind the AN figures.

## 1. Job list

| ID | Job | AN figure (Run 2 fig.) | Size | Ready? | Who |
|---|---|---|---|---|---|
| R1 | Muon fiducial maps (production `v2`), 2022 CD, 2022 EFG, 2023 D, 2024, 2025, 2026 | `fig:fiducialMaps*`, Appendix G (Figs. 9–12) | none if czheng's original outputs exist; otherwise 5 jobs on full Muon data (2023 C took ~18 min with Condor workers) | find + verify + upload in czheng's area (§3) | **czheng** |
| R2 | E_calo data/DY, 2024–2026 DY (2023 D DY skims, target-year pileup) | `fig:fakeTrackECalo` (Fig. 53) | 3 small skim jobs | running now (Matt's account) | — |
| N1 | P_veto KS histograms: probe pT for N_tp and N_tp,veto, tag-probe mass before pair cuts | new, `backgroundEstimation.tex` P_veto (Figs. 23–26) | pveto reruns; full-NanoAOD, up to ~19 h each (2024 muon pveto took 1147 min) | no: code first | code: Matt/Claude; runs: **colleague** |
| N2 | Scaled-down E_T^miss histograms (electron, tau) | `fig:scaledETMiss*` (Figs. 45–48) | pmiss_poffline reruns; ~5–6.5 h each (2024 electron 299 min, 2025 tau 386 min) | no: code first | code: Matt/Claude; runs: **colleague** |
| N3 | Per-path trigger efficiencies (per-path and IsoTrk50-leg numerators) | `fig:mainPathEfficiency`, `fig:pathEfficienciesPart1-4` (Figs. 67–71) | `met_trigger_efficiency` reruns, Muon data + W→ℓν MC, 7 periods | no: code first | code: Matt/Claude; runs: **colleague** |
| N4 | Angular variables 2024–26: a "basic selection without the angular cuts" category for data, background MC and signal | `fig:angularVariables` (Fig. 14) | JetMET data + MC, 3 periods | no: code first (no such category today) | code: Matt/Claude; runs: **colleague** |
| R3 | Muon `pmiss_poffline` 2022 CD, 2022 EFG, for the lepton-visible 2D only (see §2) | `fig:leptonMETMinusOne*`, Appendix F (Figs. 27–30) | 2 full-NanoAOD jobs | **yes**, at `7a2deb1` + bundle (same command and tag as pre-approval C) | **colleague** |
| L1 | Lifetime reweighting validation (generator-level chargino ctau for all events) | `fig:lifetimeReweighting` (Fig. 2) | small signal jobs | no: code first | Matt/Claude (not worth handing over) |

Done or not needing jobs: BPix map, lepton P_offline/P_trigger plots, electron fiducial maps, signal cutflow, signal
trigger efficiency per N_layers and scale-factor effect (see the checklist). Limits are item H of the pre-approval plan.

## 2. Ordering with the pre-approval jobs

**Decided 2026-12-02 (Matt): hold the pre-approval jobs that the N1/N2 flags would change until those flags are
committed**, so each period runs once:
- hold B (tau_mu/tau_ele pveto 2024–26, tau pmiss_poffline 2023 C–2026) and C's electron pmiss_poffline 2025/2026;
- C's **muon** pmiss_poffline (2023 D–2026) can start now: scaled-down E_T^miss applies to electrons and taus only
  (muon momentum is always counted as invisible), and the KS histograms are for the pveto modes.


Pre-approval items **B** (tau_mu/tau_ele pveto 2024–26, tau_pmiss_poffline 2023 C–2026) and **C** (electron/muon
pmiss_poffline) rerun the same modes that N1 and N2 need, at dE/dx (2.0, 2.5).
- If the N1/N2 histograms are committed (as opt-in flags) **before** B/C start, the colleague turns the flags on and
  those reruns produce the figures for their periods at no extra cost.
- If B/C start first, every N1/N2 period needs a second full rerun later.
- Periods not covered by B/C (electron pmiss_poffline 2022 CD–2024; tau 2022 CD/EFG; electron/muon pveto) still need
  separate runs. N1 scope (all periods vs. representative ones, as Run 2 showed only 2017 and 2018) is a decision
  for Matt.

### Lepton-visible MET-no-mu vs Δφ 2D (restore in the P_offline figures)

Decided 2026-12-02: any lepton-background rerun must keep the 2D with the lepton counted as visible
(`n{Electron,Muon,Tau}BackgroundDeltaPhiMetJetLeadingVsMetNoMuPt_<layer>`, the AN's `<flavor>METJET` panels). It was
dropped from the AN today only because outputs made before DisappTrks_Nano `057dc86` lack it. It comes from the
`*_pmiss_poffline` modes, is on by default at `7a2deb1`, and needs no flag. After each rerun, check that the output
contains it.

| Flavor | Already have it | Rerun by pre-approval B/C | Rerun by N2 | Needs a run only for this |
|---|---|---|---|---|
| electron | 2023 C, 2024, 2025, 2026 | (2025, 2026) | 2022 CD, 2022 EFG, 2023 D | — |
| muon | 2023 C, 2024 | 2023 D, 2025, 2026 | — (muon has no scaled-down MET) | **2022 CD, 2022 EFG** |
| tau | 2024 | 2023 C, 2023 D, 2025, 2026 | 2022 CD, 2022 EFG | — |

So the only extra jobs are muon `pmiss_poffline` for 2022 CD and 2022 EFG. Once every period has it, the AN P_offline
figures go back to the Run 2 layout (lepton visible and removed side by side).

## 3. R1: muon fiducial maps (production `v2`): find czheng's outputs first

**Decided 2026-12-02: the AN shows the production `v2` maps.** EOS `fiducialmaps/` holds only their JSON hot-spot
lists. The AN plot also needs the full η–φ grid, which comes from the original `fiducial_maps` output. 2023 C is
done on Matt's side (rebuilt from `2023C_muon_fiducialmap_dask_v2`; all 113 hot spots match EOS). The others were
made in czheng's area. **czheng's Claude does steps 1–4 below in czheng's own account**; a rerun is only a
fallback, and needs Matt's OK.

Each production map records its input in `metadata.input_files`:

| Period | Output directory to find (contains `output_all.coffea`) | Hot spots in EOS `v2` | mean inefficiency | extra option |
|---|---|---|---|---|
| 2022CD | `2022CD_fiducialmap_muon_triggerbitfix_20260804_dask` | 113 | 0.000859135 | |
| 2022EFG | `2022EFG_fiducialmap_muon_triggerbitfix_20260804_dask` | 124 | 0.00123302 | |
| 2023D | `2023D_muon_fiducialmap_dask_v2` | 95 | 0.000302481 | |
| 2024 | `2024_muon_fiducialmap_dask_v2` | 129 | 0.000543848 | |
| 2025 | `2025_fiducialmap_muon_dask_V2` | 138 | 0.000934398 | |
| 2026 | `2026_fiducialmap_muon_bitfix_full_20260806_dask` | 111 | 0.000753612 | `--sample DATA_Muon` |

All were made with `--threshold 2.0 --stddev-exclude-top 0` (no clipping).

1. **Find** each directory in czheng's own area (most likely under his DisappTrks_Nano checkout's
   `pocket_coffea/analysis_output/`). Look for the exact names above; don't substitute similarly named outputs.
2. **Verify** each one reproduces the production map, inside `./shell` from `pocket_coffea/`:
   ```bash
   xrdcp -f root://cmseos.fnal.gov//store/group/lpcdisapptrks/fiducialmaps/muon_fiducial_map_<P>_v2.json /tmp/prod_<P>.json
   disapptrks make-fiducial-map <dir>/output_all.coffea --flavor muon --run-period <P> \
     --threshold 2.0 --stddev-exclude-top 0 [--sample DATA_Muon] -o /tmp/check_<P>.json
   python -c "import json; k=lambda f:{(round(h['eta'],3),round(h['phi'],3)) for h in json.load(open(f))['hot_spots']}; \
     print(k('/tmp/prod_<P>.json')==k('/tmp/check_<P>.json'))"
   ```
   It must print `True`, and the mean inefficiency must match the table.
3. **Upload** the whole directory, keeping its original name, to
   `root://cmseos.fnal.gov//store/group/lpcdisapptrks/disapptrks_output/<P>/<original directory name>/`
   (`xrdcp -r`; never `/eos/uscms` paths). Include the `.npz` from step 2 as `muon_fiducial_map_<P>_v2.npz`.
4. **Report** to Matt, per period: found / verified / EOS path, or what was missing or didn't match.

Matt's side afterwards: pull the outputs and plot with `claude_scratch/fiducial_all/plot_fiducial_an.py` (muon color
scale 0–0.006, as the AN's 2023 C example), then add the muon maps to Appendix G.

### Fallback only (if outputs are gone, and Matt agrees): rerun

Prerequisites: colleague setup per `preapproval_job_handoff_plan.md` §3 (checkout at MattDev `7a2deb1`, inputs
bundle unpacked, own grid proxy). Use the `disapptrks-job-submission` and `disapptrks-lpc-execution` skills.

Per missing period, from `pocket_coffea/` inside `./shell`:

```bash
DISAPPTRKS_CATEGORY_MODE=fiducial_maps \
DISAPPTRKS_DATASET_JSON=datasets/eos_<period>_Muon_OSUv2.json \
DISAPPTRKS_DATASET_SAMPLE=DATA_Muon \
DISAPPTRKS_DATASET_YEAR=<year from the JSON's own metadata block> \
python -m pocket_coffea.scripts.runner run --cfg config.py \
  --outputdir analysis_output/<period>/fiducial_maps_Muon_puppi_v1 \
  --executor dask@lpc --executor-custom-setup executors_lpc.py \
  --custom-run-options run_options_lpc_dask.yaml --scaleout 100 --queue workday
```

- Read `DISAPPTRKS_DATASET_YEAR` from the JSON's `metadata.year`; don't infer it from the file name. The 2023 C
  reference run used `year=2023_preBPix` with `eos_2023C_Muon_OSUv2.json`.
- Smoke-test once first: `--executor iterative --limit-files 1 --limit-chunks 1`, no Dask flags.
- The tag `fiducial_maps_Muon_puppi_v1` matches the existing 2023 C/2023 D outputs, so Matt's scripts find all
  periods in one place.
- Check completeness (processed events == the JSON's `nevents`), then copy the whole output directory to
  `root://cmseos.fnal.gov//store/group/lpcdisapptrks/disapptrks_output/<period>/fiducial_maps_Muon_puppi_v1/`
  (`xrdcp -r`; never `/eos/uscms` paths). Add a line to the shared tracking table (pre-approval plan §4).

**Matt's side after delivery** (no colleague action):
1. `xrdcp` into `analysis_output/<period>/`.
2. `disapptrks make-fiducial-map` with the threshold/options recorded in each production
   `muon_fiducial_map_<period>_v2.json`.
3. **Compare the hot spots with the production v2 maps**, which were made with older code. If they differ, decide
   which map the AN shows and whether production should switch.
4. Plot with `claude_scratch/fiducial_all/plot_fiducial_an.py` (AN style, as for Appendix G).

Note: the 2023 C muon map that jobs load from EOS (`fiducialmaps/muon_fiducial_map_2023C_v2.json`, re-uploaded
2026-11-04) is the fixed one; only the copy in Matt's local `data/fiducial_maps/` is a copy of 2023 D.

## 4. Recipes N1–N4 (after the code lands)

For each: Matt/Claude writes the opt-in flag on MattDev, smoke-tests it, pushes it, records the commit here, and
refreshes the inputs bundle if any untracked input changed. The colleague then reruns the listed mode/periods with the
flag on, with the same tags as the pre-approval jobs plus a suffix if needed, and delivers per pre-approval plan §4.

| ID | Flag (to be written) | Mode / samples | Periods | Commit |
|---|---|---|---|---|
| N1 | P_veto KS histograms | `electron_pveto`, `muon_pveto`, `tau_mu_pveto`, `tau_ele_pveto` | TBD (decision §2) | `________` |
| N2 | scaled-down E_T^miss histograms | `electron_pmiss_poffline`, `tau_*_pmiss_poffline` | all 7 | `________` |
| N3 | per-path trigger numerators | `met_trigger_efficiency`, Muon data + W→ℓν MC | all 7 | `________` |
| N4 | basic-minus-angular category | JetMET data + background MC (2023 D MC with target-year pileup) + signal | 2024–2026 | `________` |

## 5. Open questions for Matt

1. N1 scope: all periods, or representative periods as in Run 2?
2. The signal-cutflow change (dE/dx as its own `signal_acceptance` step, one line in `cuts.py`, now only in the
   worktree `claude_scratch/dtn_cutflow_wt`): commit to MattDev?
