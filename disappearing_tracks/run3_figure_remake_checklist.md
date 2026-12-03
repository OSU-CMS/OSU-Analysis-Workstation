# Run 2 -> Run 3 figure remake checklist (AN-24-155)

Which figures from the Run 2 analysis note (AN-18-311, 79 figures) still need a Run 3
version in AN-24-155, and which existing Run 3 figures don't cover every period yet.

- Compiled 2026-12-02 against AN-24-155 Overleaf `4a35d26` (in sync with Overleaf at the time).
- Run 2 figure numbers come from the AN-18-311 PDF.
- Run 3 period list: 2022 CD, 2022 EFG, 2023 C, 2023 D, 2024, 2025, 2026.
- Code references are to `DisappTrks_Nano` MattDev as of `cfc31f0` (local `ref/`); the
  LPC checkout may have newer, unpushed commits.
- Not checked: whether existing Run 3 plots predate the jet ID fix (`cfc31f0`) or the
  PUPPI change. That needs a separate pass.

## Decisions (2026-12-02)

1. **Fake-track d0-sideband figures** (transfer-factor fits, estimate vs. sideband,
   closure fit): move to an appendix (alongside `fullFakeTrackProbabilities.tex`) to
   document why we deviated from the Run 2 method. They are not cited in the main
   fake-track text any more.
2. **Run 2+3 combined limit figures**: remove from `results.tex`.
3. **Missing inner/middle-hit systematic**: muon control region only, as in the
   published Run 2 result (reconfirmed 2026-12-02; first decided 2026-10-22). The Run 2
   AN's Z+τh region (Figs. 50–51, "larger of the two") is not used, and the AN text at
   `systematicUncertainties.tex:144` already says so. No Run 3 Z+τh plots are needed;
   the six unused `tauHitsSyst_*_2022` files stay out of the note.
4. **Timing of extra checks**: make the 2023 BPix η–φ map now. Hold the isolation vs.
   pileup and muon-vs-electron trigger-reference plots until a reviewer asks.

## Plan

### Phase 1: plots from existing outputs (no new jobs)

Inputs: `_dedx_puppi_jetid_v1` lepton chains (all 7 periods). Confirm they survived the
early-December nobackup reboot first.

- [x] MET-no-mu vs. Δφ for P_offline, lepton trigger efficiency, and P_trigger
  projections, all periods (Run 2 Figs. 27–33). Done 2026-12-02, AN commit `f08586a`:
  2024 in the main text (`fig:leptonMETMinusOne2024`, `fig:offlineTriggerEfficiency2024`,
  `fig:illustratePtriggerProjection`), all periods in Appendix F
  (`leptonBackgroundFiguresAllPeriods.tex`). Made with
  `limits/lifetime_reweighted_run3/scripts/plot_lepton_ptrigger_an.py` on the
  `_dedx_puppi_jetid_v1` outputs (LPC `claude_scratch/lepton_ptrigger_an/`).
  Restore the lepton-visible 2D once every period has it (reruns keep it; see
  `preapproval_job_handoff_plan.md` section 1). For now lepton-removed 2D only (decided 2026-12-02): the lepton-visible histogram exists only
  in outputs made after DisappTrks_Nano `057dc86` (electron 2023C/2024–26, muon
  2023C/2024, tau 2024). Tau trigger efficiency stays off (fixed 0.90).
- [x] **2023 BPix η–φ map** (made 2026-12-02; in the AN as `fig:bpixProbeTrackDensity`,
  2×2, AN commit `3893920`, committed locally, not pushed): probe-track density
  before the lepton veto, each period normalized and divided by 2023 C. Run 3 analogue
  of Run 2 Figs. 62–63; relates to the "no special treatment" statement at
  `eventSelection.tex:392`.
  - Plots/scripts: LPC `/uscms_data/d3/mjoyce/claude_scratch/bpix_map/`
    (`out_periods/probeTrackDensityRatio_<period>.pdf` from electron
    `<period>_electron_fiducialmap_dask_v2`; `out/` has 2023 C/D muon and electron maps
    from `fiducial_maps_{Muon,EGamma}_puppi_v1`; `run_in_container.sh` runs a script
    non-interactively in the `./shell` image).
  - Inside the documented box (−1.5<η<−0.2, −1.1<φ<−0.9), normalized density relative
    to 2023 C: 2023 D 0.07, 2024 0.07, 2025 0.08, 2026 0.04 (electron); rest of the
    barrel 1.01–1.02. The partial deficit extends about one 0.1 φ bin beyond the box on
    each side and to η ≈ +0.1.
  - 2026 has additional deficits: lower density over much of η<0, a band near φ ≈ −3,
    and isolated spots. 2024 has a weak band near φ ≈ 2.3 at η<0.
  - Open question: does the 2023 D (BPix) MC used for 2024–26 signal model the larger
    2026 losses?
- [x] Tracking POG efficiency 2024/2025 (Run 2 Fig. 54): checked 2026-12-02, no public
  2024/2025 tag-and-probe result found. The AN cites CMS-DP-2024-054 (2022–2023 only),
  and the v5 changelog already sets 2024–2026 to the 2023 post-BPix value (2.0%).
  Nothing to add for now. Recheck later, or ask the TRK POG about an internal 2024 result.

### Phase 2: existing modes and outputs (no code changes)

- [x] Fiducial maps, all periods (Run 2 Figs. 9–12; extends `fig:fiducialMaps2022F`). Muon part DONE
  2026-12-02 (AN `e9ddf6e`): czheng's uploaded originals verified (all six periods identical to the EOS v2 maps);
  main-text 2023 C muon example switched to the v2 map.
  Electron part DONE 2026-12-02: Appendix G (`fiducialMapsAllPeriods.tex`, AN `a1b9e84`,
  pushed); production v2 maps rebuilt exactly (hot spots identical) and plotted with
  LPC `claude_scratch/fiducial_all/plot_fiducial_an.py`. Muon 2023 C production v2
  JSON is a copy of 2023 D (records `2023D_muon_fiducialmap_dask_v2` as input). The
  loose Z-control skims can't be used for muon maps (they require two reconstructed
  muons, removing the inefficiency being measured).
  Checked 2026-12-02: no map plots exist on the LPC (only the AN's 2023 C example), and
  `data/fiducial_maps/*.json` hold only the hot-spot summary, not the η–φ grid.
  - No jobs: electron, all 7 periods (`<period>_electron_fiducialmap_dask_v2` outputs);
    muon 2023 C and 2023 D (`<period>/fiducial_maps_Muon_puppi_v1`). Run
    `disapptrks make-fiducial-map` -> `plot-fiducial-map`.
  - Muon (decided 2026-12-02: show the production `v2` maps): 2023 C rebuilt from Matt's
    `2023C_muon_fiducialmap_dask_v2` (identical to EOS v2). The other six periods' inputs were
    made in czheng's area; his Claude finds, verifies and uploads them per
    `preapproval_job_handoff_plan.md` (job 2 and appendix). No rerun unless they are gone.
- [ ] Angular variables 2024–26 (`dijet_max_deltaPhi`, `leadingJet_metNoMu_deltaPhi` with
  `DISAPPTRKS_FULL_VARIABLES`); first check which selection the Run 2 plot used.
  Extends `fig:angularVariables` (Run 2 Fig. 14).
  **2026-12-02: code done** (MattDev `b3f72d0`, `jobs/run_an_figures.sh`); running from Matt's account
  (cmslpc345, tmux `job7-trig` / `job7-ang`, worktree `claude_scratch/dtn_cutflow_wt`). Plots and AN still to do.
- [ ] Fake-track E_calo data/MC (Run 2 Fig. 53; extends `fig:fakeTrackECalo`). **Matt takes this over
  (2026-12-02)**, together with pre-approval item D (E_calo cutflow, the muon-contamination check).
  State when handed over:
  - Inputs: `<period>/fake_tracks/zmumu_ecalo_data_v1` (all 7 periods) and `zmumu_ecalo_dy_v1`
    (2022 CD–2023 D); `2023D/fake_tracks/zmumu_ecalo_dy_pu2024_v1` (2023 D DY skims with 2024 pileup,
    dE/dx 2.0/2.5). The pu2025/pu2026 runs were stopped: they reuse the same 2023 D events, so they add no
    statistics. Dataset JSON `datasets/skim_2023D_DY50_zmumu_z_control_v1_mc_merged.json` (untracked).
  - Per period, NL4 statistics are too small (current selection: 8–91 data tracks, 4–30 effective DY entries).
    Pooled, dissertation selection (no highPurity/dE/dx), E_calo < 10 GeV efficiency data vs DY:
    2022 CD+EFG 0.66±0.06 vs 0.73±0.05 (73 / 86 tracks); 2023 C+D 0.81±0.05 vs 0.64±0.08 (69 / 34);
    2024–26 data 0.82±0.01 vs 2023 D DY 0.58±0.15 (717 / 10, dominated by a few large weights).
  - Proposed AN layout (not decided): pooled 2022 and 2023 figures, plus 2024–26 data vs all 2022–23 DY.
    Caption to state that the fake-track sample is not yet checked for real-muon contamination (item D).
  - Scripts: LPC `claude_scratch/ecalo_an/` (`plot_ecalo_an.py` per period, `plot_ecalo_pooled.py <out> <variant>`,
    `ecalo_stats.py` survey); plots in `pooled/`, `pooled_current/`, `out/`.
- [x] Signal cutflow with the current selection (Run 2 Fig. 20; replaces
  `fig:signalCutFlow`). In progress 2026-12-02: the dE/dx stage was already applied but
  folded into the `track_calo10` step (cumulative stages). One-line change in a detached
  worktree (LPC `claude_scratch/dtn_cutflow_wt`, `cuts.py` SIGNAL_ACCEPTANCE_CARTESIAN_FIELDS
  gets `track_dedxMaxOverMedian` after `track_highPurity`; committed and pushed as MattDev
  `6b299f7`);
  full run M700 ctau 10/100/1000, 2022 EFG, dE/dx 2.0/2.5 (NL4 WP = 2.0, decided
  2026-12-02), output `2022EFG/signal_acceptance/M700_cutflow_dedx20_v1` (worktree). In the
  AN (NL6+ main text, NL4/NL5 Appendix H, AN `18e2829`, not yet pushed). Moved from Phase 2 on 2026-12-02: the newest `signal_acceptance`
  output (2022EFG `wino_grid_hp_dedx`, 09-24) has only ctau 100 cm, predates PUPPI and
  the jet ID fix, and its cutflow has no dE/dx step; the current mode's cutflow has none
  either. Add a dE/dx cutflow step, then rerun `signal_acceptance` for M700 at
  ctau 10/100/1000 cm (small signal job) and plot with `plot_cutflow.py`.
- [x] Trigger scale-factor comparison and trigger efficiency vs. number of layers
  (Run 2 Figs. 42, 52; extends `fig:triggerScaleFactorComparison`,
  `fig:compareNLayers_GrandOr_700GeV`). Plots made 2026-12-02 with no new jobs, from the
  existing `<period>/signal_trigger_turnon_ctau<ct>_v1` outputs (2022–2023 D, Nov 6; the
  `signal_trigger_turnon` mode is in the uncommitted working tree) and
  `data/met_trigger/met_trigger_scale_factors_jetid_v1.json`: LPC
  `claude_scratch/signal_trigger_an/plot_signal_trigger_an.py`. In the AN: efficiency vs.
  layers 2×2 with ratio panels; SF comparison 2024 in main text, all periods Appendix H.
  The note below about missing histograms was wrong: the turn-on mode has them. Moved from Phase 2 on 2026-12-02: the jetid_v2
  signal outputs hold only single-bin SR yields (with the trigger-SF variations), with no
  MET-no-mu distribution before cuts and no per-layer counts before the MET trigger.
  Add those histograms, then run on signal (100 and 700 GeV).
- [ ] Scaled-down E_T^miss systematic, all periods (Run 2 Figs. 45–48; extends
  `fig:scaledETMiss2022/2023`). Moved from Phase 1 on 2026-12-02: the current framework
  has no scaled-down quantity, |p_T^miss,no μ + ((p_T^lep − 10 GeV)/p_T^lep) p_T^lep|,
  and it can't be rebuilt from existing histograms because it needs each event's lepton
  vector. Add nominal and scaled-down histograms (and the P_offline·P_trigger ratio) to
  the electron/tau `*_pmiss_poffline` modes, then rerun all periods. The current
  2022–23 AN plots come from the old framework (in the AN since the 2026-09-17 import).
  **2026-12-02: code done** (MattDev `08ca313`, flag via `AN_HISTS=1` in `jobs/run_lepton_bkg.sh`); the runs are
  assigned to the colleague in `preapproval_job_handoff_plan.md` (jobs 3–6). Extraction and AN figures still to do.
- [ ] **P_veto KS tests** (highest priority): probe-pT histograms for N_tp and N_tp,veto
  (OS and SS) and the tag-probe mass before pair requirements, per lepton and per layer.
  Rerun the `*_pveto` modes for all periods, each lepton mode separately.
  Run 2 Figs. 23–26.
  **2026-12-02: code done** (MattDev `08ca313`, flag via `AN_HISTS=1` in `jobs/run_lepton_bkg.sh`); the runs are
  assigned to the colleague in `preapproval_job_handoff_plan.md` (jobs 3–6). Extraction and AN figures still to do.
- [ ] **Lifetime reweighting validation**: store `GenChargino` ctau/Lxy for all events
  (today only for events in the disappearing-track categories), and plot reweighted vs.
  generated samples for 2–3 lifetime pairs with the Run 3 MadGraph signal. Replaces the
  Run 2 images in `fig:lifetimeReweighting` (Run 2 Fig. 2).
- [x] Per-path trigger efficiencies, all periods: per-path and IsoTrk50-leg numerators
  in `met_trigger_efficiency` mode (today it stores only the OR). Extends
  `fig:mainPathEfficiency`, `fig:pathEfficienciesPart1-4` (Run 2 Figs. 67–71).
  **2026-12-02: code done** (MattDev `b3f72d0`, `jobs/run_an_figures.sh`); running from Matt's account
  (cmslpc345, tmux `job7-trig` / `job7-ang`, worktree `claude_scratch/dtn_cutflow_wt`). In the AN 2026-12-03 (Appendix C, AN `76a188f`): 15 paths, data per year +
  W→ℓν 2022–23; the MET105_IsoTrk50 legs stay from the 2022–23 measurement (no filter objects in NanoAOD).

On hold (decision 4):

- Isolation efficiency vs. number of primary vertices (Run 2 Fig. 16).
- MET-trigger efficiency with an electron reference sample (Run 2 Fig. 72).

### Phase 4: results and AN updates

- [ ] Limits: full Run 3 rerun after the remaining jet ID items (2023 D signal, cards,
  combine). Replaces the `*_20223` plots in `results.tex` (Run 2 Figs. 55–61).
- [x] Remove the Run 2+3 combined limit figures from `results.tex` (decision 2): done
  2026-12-02, figures and the paragraph quoting the combined exclusion removed (AN
  `4b53fe8`, not yet pushed).
- [ ] Move the d0-sideband fake-track figures to an appendix (decision 1). Do this as
  part of the fake-track section rewrite: the text still presents the sideband fit as
  nominal and the signal-region-only estimate as under study.
- [ ] Add each new figure through the `disapptrks-analysis-note` skill: lumi-label check,
  physics caveats only in captions (no output tags), changelog entry, local commit; push
  only when asked.

## Not needed for Run 3

- Fig. 15, HEM 15/16: 2018 only.
- Fig. 44, MadGraph vs. Pythia gen Z pT: Run 3 signal is generated with MadGraph.
- Figs. 64–66, three-layer cleaning cuts: no 3-layer category; appendix commented out.
- Figs. 3, 4, 6, 7: event displays and detector schematics, which still apply as they are.
- Figs. 21–22, ISR-track event displays: Run 2 images may stay if the caption says so.
- Figs. 73–79, per-year upper-limit comparison appendix: optional.

ISR (Run 2 Fig. 43) is 2022–23 only by design. Already complete for every period: MET
trigger efficiency, ECAL channel-status maps, jet veto maps, pileup, missing-hits
correction, N−1 plots.
