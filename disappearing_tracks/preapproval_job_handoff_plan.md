# Remaining pre-approval jobs and how a second LPC account can run them

Draft 2026-12-02. Goal: finish the compute behind the open pre-approval items (EXO-01 AN numbers, EXO-06/07 object
questionnaires, EXO-08 example cards) faster by running part of it from a colleague's LPC account. The gain is
condor fair-share: each user has their own priority, so a second account gets slots that Matt's (heavily used) account
does not. Today Matt's account has 31 of 260 requested workers running.

## 1. What is left, and who should run it

| # | Job | Feeds | Size | Ready to run? | Who |
|---|---|---|---|---|---|
| A | Lepton P_veto with W3 counts, 2026 (electron, muon) | W3 lepton-veto SF, lepton bkg | 2 full-NanoAOD jobs | running now | Matt (keep) |
| B | Tau backgrounds at dE/dx (2.0, 2.5): tau_mu_pveto + tau_ele_pveto 2024-26, tau_pmiss_poffline 2023C, 2023D, 2024-26 | lepton bkg (AN, cards) | 9 full-NanoAOD jobs (each several hours) | **HOLD** (see note below) | **colleague** |
| C | Electron/muon pmiss_poffline at dE/dx (2.0, 2.5): electron 2025, 2026; muon 2023D, 2024, 2025, 2026 | lepton bkg | 6 full-NanoAOD jobs | muon: yes (`7a2deb1` + bundle); electron: **HOLD** (see note below) | **colleague** |
| D | E_calo cutflow, 2023D / 2023C / 2022CD, data + DY | E_calo systematic (legacy muon-leak test) | 6 jobs on the Z skims (~30 min each with workers) | yes (`7a2deb1` + bundle) | **Matt** (decided 2026-12-02; not the colleague) |
| E | ~~Missing inner/middle hits + missing-outer control region rerun at dE/dx (2.0, 2.5)~~ | hit systematics | -- | **not needed** (see note below) | -- |
| F | highPurity data/MC check on the Z skims | new selection systematic | small | no (code not written) | Matt/Claude writes, colleague may run |
| G | Higgsino signal production (syst_v2-style) | higgsino limits | 4 local chains, ~1 h each | no (LHE xsec weight, ISR with N2, OSUv4 inputs) | later |
| H | W3 + E_calo + xsec extraction, card rebuild (new xsec recipe), limits chain, example cards for EXO-08 | AN, cards, EXO-08/09 | local, Matt's limits area | after A-E | Matt |

**Hold on B and C (Matt, 2026-12-02).** Don't start B or C's electron jobs until the AN-figure flags for P_veto KS
histograms and scaled-down E_T^miss are committed (`run3_figure_jobs_handoff.md` §2, items N1/N2); otherwise those
periods have to be rerun a second time. C's muon jobs don't depend on either flag and may start now. All
`pmiss_poffline` reruns also keep the lepton-visible MET 2D (same file, §2).

Note on E (checked 2026-12-02): the current hit inputs are `missing_hits_control/{data_v2,bkgmc_v2*}` (5-6 Nov; jet-ID
fix + PUPPI MET-no-mu, recipe `pocket_coffea/run_missing_hits_v2.sh`, post-processing `claude_scratch/jetid_v1/hits_v2.sh`
-> `hits_systematics_v2.json`, `fit_results_v2.json`, `cumulative_fractions_v2.json`), made with the old dE/dx WP
(2.5, 2.5). The control region (real muons, all layer bins) is affected by the WP only through NLayers4/5 tracks, which
are < 0.1% of it (tracks with < 3 strip layers: 0.05% 2022EFG, 0.06% 2023D, 0.09% 2025 of 0.16-1.1 M), far below the
statistical precision of the hit systematics (0.03-0.5%). So v2 stands as final; state this in the AN. **Matt to confirm.**

Not compute jobs (lookups/decisions, Matt): tracking-efficiency and luminosity values per year, fake-track systematics
method (MC closure, 2022G closure), era correlation (SYST-14), PAS vs paper.

To avoid double running: before the colleague starts B and C, Matt stops the waiting `lepton-tau` chain and lets the
`lepton-electron`/`lepton-muon` chains end after their 2026 P_veto (they would otherwise go on to C). **Matt to decide.**

## 2. Preparation on Matt's side -- DONE 2026-12-02

1. Code pushed to `OSU-CMS/DisappTrks_Nano` `MattDev`: **`8bbddfc`** (opt-in `DISAPPTRKS_W3_VETO_SF_DATA`,
   `DISAPPTRKS_SEARCH_VETO_SF_TRACK_COLUMNS`, `DISAPPTRKS_ECALO_CUTFLOW`; only our hunks -- another session's edits in
   config.py / cuts.py / make_lpc_job_dataset.py / dataset JSONs stay uncommitted in Matt's checkout) and **`7a2deb1`**
   (`pocket_coffea/jobs/`, below). **Use `7a2deb1`.**
2. Inputs bundle (106 files git does not track: 59 dataset definitions, 18 merged Z-skim definitions, fiducial maps, ISR,
   MET-trigger and hit-drop inputs; checksums in the manifest):
   `/store/group/lpcdisapptrks/disapptrks_output/inputs/inputs_20261202.tar.gz` (+ `_MANIFEST.txt`, `_filelist.txt`).
   Skims and NanoAOD are already on EOS, readable by the group.
3. Portable job scripts in the repo, `pocket_coffea/jobs/`: `launch.sh`, `run_lepton_bkg.sh` (B, C), `run_ecalo_cutflow.sh`
   (D), `check_complete.py`, `push_output.sh`, and **`README.md` -- the step-by-step instructions for the colleague and
   his Claude session** (setup, bundle, smoke tests, running, delivery, when to stop and ask).
   Tested on Matt's account: both run scripts end to end in smoke mode via `launch.sh` from commit 8bbddfc, the
   completeness checker on finished outputs (data and skim based). `push_output.sh` not yet exercised (it writes to EOS).
4. Not committed yet, needed only for G (signal): `pocket_coffea/met_trigger_weights.py` -- imported by the other
   session's uncommitted config.py. Commit with that work before handing over any signal job.

## 3. Colleague (uses Claude Code)

Has an LPC account and write access to the `lpcdisapptrks` EOS area. Point his Claude session at
`pocket_coffea/jobs/README.md` in the checkout (commit `7a2deb1`) and at this plan for the job assignment. He makes his own
grid proxy and Kerberos ticket. Outputs arrive under `/store/group/lpcdisapptrks/disapptrks_output/<era>/<name>/` with a
`DELIVERED.txt` (who, node, commit, completeness); Matt pulls them into `analysis_output/` with `xrdcp`, where all
extraction scripts work unchanged and Matt's chains skip them.

## 4. Open decisions (Matt)

1. B + C: **decided 2026-12-02** -- hold B and C's electron jobs for the N1/N2 flags; C's muon jobs may start now.
   Still to do before the colleague starts anything: stop the waiting `lepton-tau` chain and end
   `lepton-electron`/`lepton-muon` after their 2026 P_veto, so nothing runs twice.
2. D (E_calo cutflow): **decided 2026-12-02** -- Matt runs it himself, with the E_calo figure; not the colleague.
3. E (hits control region): proposed not to rerun -- v2 is final within < 0.1% (note under the table). Confirm.
