<!--
NOTES FOR MATT -- delete this block before sending.

Drafted 2026-11-30 for EXO-14. Send it as a PubTalk post on EXO-25-006, or present it
at the subgroup meeting with this text as the slide. Either way, record in
preapproval_checklist.md where and when the conveners agreed to it.

Nothing left to fill in (2026-11-30): partial unblinding not requested (Matt). The
2025 Muon-dataset code test is not mentioned (Muon is not a search dataset; Matt).
-->

# Blinding policy proposal -- disappearing-track search, Run 3 (EXO-25-006, AN-24-155)

Dear conveners,

Below is our proposed blinding policy, for your agreement before pre-approval.
**Summary:** the search region is fully blinded in all eras and layer bins. All
background estimates come from control regions that are orthogonal to it. We do not
request a partial unblinding. Two small overlaps are described in section 4.

## 1. What is blinded

In data, we do not look at **any event that passes the full search selection**. This
covers every era of the result (2022CD, 2022EFG, 2023C, 2023D, 2024, 2025, 2026) and all three layer bins (NLayers = 4, 5, >= 6).

The search selection (AN section "Event selection"):
- **Event:** the logical OR of the MET triggers in AN Table "triggersUsed" (including
  the dedicated `HLT_MET105_IsoTrk50` and `HLT_PFMET105_IsoTrk50` paths), in the
  JetMET/MET primary datasets. Also MET-no-mu > 120 GeV; leading jet pT > 110 GeV,
  |eta| < 2.4, passing tight-lepton-veto ID; dPhi(leading jet, MET-no-mu) > 0.5;
  max dPhi between jets < 2.5.
- **Track:** pT > 55 GeV and |eta| < 2.1, with the detector-gap and fiducial vetoes;
  >= 4 pixel and >= 4 valid hits; no missing inner or middle hits; charged relative
  isolation < 0.05; |dxy| < 0.02 cm and |dz| < 0.5 cm; dR(track, jet) > 0.5;
  highPurity; dE/dx max/median cut (NLayers 4 and 5 only).
- **Disappearing:** E_calo < 10 GeV; >= 3 missing outer hits; no electron, muon or
  tau_h within dR < 0.15.

Until the green light, none of the following is produced, plotted or tabulated:
- **Observed counts:** the observed yields in these bins. Datacards carry no observation.
- **Limits:** limits are expected only (`combine -M AsymptoticLimits --run blind`).
- **Distributions:** any plot of a variable for events in the search region.

## 2. What we use (not blinded)

Each region below fails at least one search requirement by construction:

| Use | Region | Why it is outside the search region |
|---|---|---|
| Lepton backgrounds: P_veto | Tag-and-probe Z -> ee / mumu / tau tau in the single-lepton datasets | Probe tracks matched to a tag lepton; the event selection is different |
| Lepton backgrounds: N_ctrl, P_offline, P_trigger | Single-lepton data with a lepton-matched track | The track fails the lepton veto |
| Fake-track background: P_fake | Z -> mumu / Z -> ee events (Muon / EGamma datasets) with a disappearing track at |dxy| < 0.02 cm; P_fake = N(events with such a track) / N_Z | Z -> ll event selection in the single-lepton datasets, not the MET-triggered search selection |
| Fake-track background: N_basic | Basic selection in the JetMET dataset, with no track requirement | Counted without any track |
| Fiducial (hot-spot) maps | Tag-and-probe in the single-lepton datasets | Built from probe tracks, not search tracks |
| MET-trigger efficiency and scale factors | Single-muon data | The track is a muon (fails the veto) |
| Missing-hits correction | Muon control region (see section 4b) | Real muons, dominated by W -> mu nu |

Signal and background MC are used without restriction.

We do not use 3-layer tracks in the MET-triggered data, not even as a cross-check.
NLayers = 3 is not a search bin, but these tracks could contain chargino signal.

## 3. Partial unblinding

We **do not request** a partial unblinding. The background methods are validated with
closure tests in simulation and in the control regions listed above. (The Run 2
analysis did unblind about 5% of 2017 data early. That check found detector hot spots,
which are now handled by the fiducial maps built from control regions.)

## 4. Overlaps we are disclosing

**(a) Missing-hits correction region.** This follows the Run 2 method
(`MuonCtrlSelection`): the candidate-track selection in MET-triggered data, with the
muon veto removed and without the E_calo or missing-outer-hits requirements. It
measures the missing-hits distributions of real muon tracks. In principle its tail
(>= 3 missing outer hits) could contain search-region events. However, the region is
dominated by W -> mu nu by orders of magnitude, and no E_calo split or event-level
yield of the search selection is ever made from it. So no search-region count can be
extracted from it.

**(b) Search-selection categories in existing JetMET outputs.** Before the guard in
section 5 was added, the JetMET jobs that count N_basic for the fake-track estimate also
filled search-selection categories in the same output files. Only the stages up to the
basic selection are read. The search-selection entries have never been opened. Since
2026-11-30, the guard keeps them from being produced on data at all.

## 5. How the blinding is enforced

- The search-region mode is run on data only after approval. Until then, it runs on
  MC only.
- Datacards are built without an observation, and Combine is run with `--run blind`.
- Before unblinding, we will freeze the selection code, the maps, the background
  estimates and the statistical model, with version tags.
- A code-level guard (in place since 2026-11-30) protects every data job:
  - the search-region and signal-acceptance modes refuse to run on data;
  - every other mode drops all search-selection categories (including the per-cut
    diagnostic stages from E_calo on) when it runs on data;
  - only an explicit unblinding flag (`DISAPPTRKS_UNBLIND=1`) lifts this. MC is unaffected.

## 6. Unblinding

We follow the EXO sequence: subgroup review, then the pre-approval talk with this
agreement in force. We unblind only after the conveners give the green light, and we
make no changes to the analysis before the unblinded results are presented and
discussed.

Best regards,
[names]
