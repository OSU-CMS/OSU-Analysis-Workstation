<!--
NOTES FOR MATT -- not part of the answers.

Drafted 2026-11-30 for EXO-06 (TAU object review), from the print-to-PDF of
https://cms-analysis-corrections.docs.cern.ch/object_review/tau/ (form version June 5, 2026).
Sources: live DisappTrks_Nano on the LPC (MattDev, with uncommitted changes, read 2026-11-30):
selections.py hadronic_tau_veto_object_mask / hadronic_tau_control_object_mask,
src/disapptrks/triggers.py, workflow.py tau control; AN-24-155.
Tau POG asks for the review to happen publicly on the PubTalk.
Header fields: name, email, PAG = EXO, CADI = EXO-25-006. Paste between PASTE START and
PASTE END in Markdown mode.

Points a Tau POG reviewer is likely to raise. Decide how to handle them before submitting:
 1. The veto uses every NanoAOD Tau (threshold ~18 GeV), so it includes taus below the
    20 GeV the POG recommends. For a veto that is the conservative direction, and the
    draft says so. It may still get questioned.
 2. The veto excludes decay modes 5 and 6 (the legacy convention). The control-sample tau
    does NOT exclude them. Make sure that difference is intended.
 3. Tau trigger efficiency in the tau background estimate: the dissertation's flat 90% is
    still used, and its +-0.006 uncertainty was carried over unverified. The draft says
    the trigger efficiency is handled in data. Fill in the actual method.
 4. Checked 2026-11-30: there is NO tau-leg trigger matching in the code (no TrigObj
    id==15 anywhere). The draft now says so plainly. Decide whether to add it before submitting.
 5. Jet -> tau_h contamination of the tau control sample (N_ctrl): how it is handled is
    marked TO CONFIRM.
-->

PASTE START

## Analysis information

**Please provide some references:**
Answer:
- CADI: EXO-25-006
- AN: AN-24-155 [TO CONFIRM: version on CADI]
- Code: [TO CONFIRM: link to the DisappTrks_Nano repository]. Tau veto and control-tau selections are in `src/disapptrks/selections.py` (`hadronic_tau_veto_object_mask`, `hadronic_tau_control_object_mask`). The mu+tau trigger per year is in `src/disapptrks/triggers.py`.

## Do you consider tau leptons in your analysis?
- [x] Yes, (hadronic) tau objects and/or an algorithm to identify taus.
- [x] Yes, an identification algorithm to veto tau decays.
- [ ] Yes, other than above.
- [ ] No, none of the above.

Notes: search for disappearing tracks. One background is a single tau lepton whose reconstruction fails, leaving an isolated track. Taus are used in three ways:
- (a) as a veto: a track candidate is rejected if it is near a hadronic tau;
- (b) in a hadronic-tau control sample, which normalizes the data-driven tau background;
- (c) through Z->tautau tag-and-probe with leptonic tau decays, to measure the probability that a tau escapes the vetoes.

## What data-taking periods are used in your analysis?
- [ ] Run 2, Ultra-legacy
- [x] Run 3, 2022-2023
- [x] Run 3, 2024
- [x] Run 3, 2025
- [x] Run 3, 2026

Notes: Run 3 only.

## What dataset type does your analysis workflow start from?
- [ ] RAW or RECO
- [ ] AOD
- [x] miniAOD
- [x] nanoAOD

Notes: we produce a custom NanoAOD from the central miniAOD. It is the standard NanoAOD plus extra track information. The Tau table is the standard NanoAOD one.

## Are embedded tau samples used in your analysis?
[ ] Yes.
[x] No.

## What trigger paths with taus do you use?
- [ ] None
- [ ] Double tau
- [ ] Single tau
- [x] Muon + tau
- [ ] Electron+tau
- [ ] Tau+jet
- [ ] Tau+VBF
- [ ] Other

If you replied "Other", please specify the details on what trigger path you use:
Answer: N/A. The mu+tau paths are:
- HLT_IsoMu20_eta2p1_LooseDeepTauPFTauHPS27_eta2p1_CrossL1 (2022-2023);
- HLT_IsoMu24_eta2p1_PNetTauhPFJet26_L2NN_eta2p3_CrossL1 (2024-2026).

They are used only to select the hadronic-tau control sample, not the search sample (which uses MET triggers).

In case you use a combination of tau triggers, how do you handle the overlap between them, and how do you compute scale factors?
Answer: one path per year, no combination. No tau trigger SFs are used: the control sample is data-only, and its trigger efficiency is measured in data relative to IsoMu24 (tau background estimate, AN section on the tau background). [TO CONFIRM: final method for the tau trigger efficiency.]

## Tau trigger usage (only if you use trigger paths).
- [ ] Yes, matching between online and offline tau objects and requiring that offline tau pt > online tau pt + 5 GeV
- [ ] Yes, data-mc corrections provided by the TauPOG are applied
- [ ] Yes, uncertainties on the tau trigger SFs are considered during the signal extraction and uncertainty sources are de-correlated between data taking years and tau decay modes
- [x] No additional tau-trigger-related corrections (e.g. custom scale factors) are applied

Provide details when tau trigger usage is not aligned with Tau POG recommendation.
Answer: the tau triggers select a data control sample only, so no data/MC trigger corrections are needed. The offline control tau has pT > 50 GeV, well above the online thresholds (27 and 26 GeV). The offline tau is not matched to the HLT tau object; the muon is matched to the IsoMu24 trigger object.

Additional questions on the treatment of tau triggers.
- [ ] Yes, we use either/or the double-tau trigger or the single-tau trigger
- [ ] Yes, we use tau trigger SFs binned in decay mode

(Neither applies: mu+tau triggers only, no tau trigger SFs.)

## What tau objects and corresponding IDs are used in your analysis?
- [x] HPS tau
- [ ] AK4 CHS jets
- [ ] AK4 PUPPI jets
- [ ] AK8 jets
- [ ] Other

| | Resolved | Boosted | Displaced | Other |
|---|---|---|---|---|
| DeepTauV2p1VSe | [ ] | [ ] | [ ] | [ ] |
| DeepTauV2p1VSmu | [ ] | [ ] | [ ] | [ ] |
| DeepTauV2p1VSjet | [ ] | [ ] | [ ] | [ ] |
| DeepTauV2p5VSe | [x] | [ ] | [ ] | [ ] |
| DeepTauV2p5VSmu | [x] | [ ] | [ ] | [ ] |
| DeepTauV2p5VSjet | [x] | [ ] | [ ] | [ ] |
| PNet | [ ] | [ ] | [ ] | [ ] |
| UParT | [ ] | [ ] | [ ] | [ ] |
| GloParT | [ ] | [ ] | [ ] | [ ] |
| Other | [ ] | [ ] | [ ] | [ ] |

Working points (DeepTau2018v2p5):
- Veto taus: VVVLoose VSjet, VVVLoose VSe, VLoose VSmu.
- Control-sample taus: Tight VSjet, VVVLoose VSe, VLoose VSmu, pT > 50 GeV, |eta| < 2.1.

In case PNet or UParT is employed, do you consider tau candidates that might not have been reconstructed by the HPS algorithm ("recovery")?
Answer: N/A. (The 2024+ cross trigger uses PNet at HLT, but offline only HPS taus with DeepTau are used.)

If you selected an "Other" row (ID) or column (topology) in the table, please, provide more details
Answer: N/A

## What reconstructed tau decay modes does your consider?
- [x] Single-prong decay modes (DM 0, 1, 2)
- [ ] Recovery two-prong decay modes (DM 5, 6)
- [x] Three-prong decay modes (DM 10, 11)
- [ ] PNet decay modes (on top of HPS taus)
- [ ] UParT decay modes (on top of HPS taus)
- [ ] MVA based DMs (described in DP-2019-041)
- [ ] Other custom DMs

The veto uses decay-mode finding (new DMs) and excludes DM 5 and 6, following the Run 2 analysis. The control-sample taus require decay-mode finding (new DMs).

If you do not use HPS taus or you use custom tau decay mode identification, please provide some explanation and include a reference to the algorithm description
Answer: N/A

## Details on tau ID usage
- [ ] Yes, for HPS resolved taus, all three DeepTau v2p1 IDs (VSe, VSmu, VSjet) are always applied following the Tau POG recommendations.
- [x] Yes, for HPS resolved taus, all three DeepTau v2p5 IDs (VSe, VSmu, VSjet) are always applied following the Tau POG recommendations.
- [ ] Yes, ES and ID corrections are applied for true hadronic taus following the Tau POG recommendations.
- [ ] Yes, ES and ID corrections are applied for electrons faking taus following the Tau POG recommendations.
- [ ] Yes, ID corrections are applied for muons faking taus following the Tau POG recommendations.
- [ ] Yes, a data-driven method is used to estimate contribution from quark and gluon jets faking taus.
- [ ] Yes, uncertainties on the tau ES & SFs are considered during the signal extraction and uncertainty sources are de-correlated between data taking years and tau decay modes (or tau pt ranges).

If you did not check all the check-boxes in the previous answers, please provide more details:
Answer: no tau energy-scale or ID SFs are applied, because taus do not appear in any simulated quantity of the result.
- The tau background is fully data-driven: the control-sample yield times probabilities measured in data.
- Signal acceptance is affected only by the tau veto, which rarely fires on signal events (the chargino track is isolated).
- The veto deliberately uses the loosest DeepTau working points, to reject as many real taus as possible.

Provide also concise information on the estimation of background with quark and gluon jets misidentified as tau leptons.
Answer: jets misidentified as taus are not a background in the search region. The search requires an isolated track with no hadronic activity, and the jet-faking-tau rate does not enter the result. In the hadronic-tau control sample, jet->tau_h contamination is suppressed by the Tight VSjet working point. [TO CONFIRM: how any remaining contamination is treated or covered by a systematic.]

## Tau ID usage (embedded samples)
- [ ] Yes, centrally provided trigger and tau ID corrections are applied to all embedded events.
- [ ] Yes, for the remaining portion of true taus that is estimated from MC, all recommended tau POG corrections are applied (see Tau trigger usage and Tau ID usage).

If you did not check all the boxes in the previous answers, please provide more details.
Answer: N/A (no embedded samples).

## Do you apply a veto on the presence of hadronic taus in the event?
Answer: yes, at the track level. A disappearing-track candidate is rejected if any HPS tau within dR < 0.15 passes:
- decay-mode finding (new DMs), excluding DM 5 and 6;
- DeepTau2018v2p5 VVVLoose VSjet, VVVLoose VSe and VLoose VSmu.

All taus in the NanoAOD Tau collection are considered, including some below 20 GeV (NanoAOD threshold). For a veto this is the conservative direction: it can only remove more tau-induced tracks. The probability that a real tau still passes the full selection is measured in data, with Z->tautau tag-and-probe (tau -> mu and tau -> e decays).

## Other comments
Answer: the tau background in the search region is very small, of order 10^-6 events or less per track-length bin [TO CONFIRM with the current tau estimates].

PASTE END
