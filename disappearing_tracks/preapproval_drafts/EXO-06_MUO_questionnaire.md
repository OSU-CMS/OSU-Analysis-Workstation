<!--
NOTES FOR MATT -- not part of the answers.

Drafted 2026-11-30 for EXO-06 (MUO object review), from the print-to-PDF of
https://cms-analysis-corrections.docs.cern.ch/object_review/muo/ (form version February 24, 2026).
Sources: live DisappTrks_Nano on the LPC (MattDev, with uncommitted changes, read 2026-11-30),
AN-24-155 (local clone).
Unlike EGM, the MUO instructions say to post this in the EXO-25-006 PubTalk WITH THE TAG
ObjectReview:MUO. Without the tag, the MUO contacts are not notified.
Header fields: name, email, PAG = EXO, CADI = EXO-25-006. Switch the editor to "Markdown"
and paste between PASTE START and PASTE END.

Open issues that would change the answers:
 1. Muon-veto scale factor (signal systematic, AN "Lepton veto efficiency"): the method
    uses the official Loose ID SF, but the Run 3 values are not computed yet (same issue
    as the electron veto on the EGM form). This affects "ID scale factors".
 2. Question 5 (stat vs syst limited) depends on the final systematics, which are still
    partly placeholders. The answer is marked TO CONFIRM.
 3. The MET-trigger efficiency measurement compares single-muon data with W->munu MC, and
    no muon SFs are applied to that MC. It is an efficiency ratio, so this is probably
    fine, but a MUO reviewer may ask. The draft says it.

Other TO CONFIRM items in the text: the 2022 primary dataset names; the official SF
payload names for 2024+ (the code sets the isolation SF name for 2022-2023 only); the
NanoAOD muon pT threshold. The reason given for not applying momentum corrections
("sub-percent, negligible") is Claude's reasoning, not a study. Check that you agree.
-->

PASTE START

# General items

## Question 1: Which datasets are used?

**Run-II**
- [ ] 2016 preVFP:
- [ ] 2016 postVFP:
- [ ] 2017:
- [ ] 2018:

(Run 2 not used.)

**Run-III**
- [x] 2022 preEE: Muon (SingleMuon for the early part of 2022C) [TO CONFIRM], JetMET
- [x] 2022 postEE: Muon, JetMET
- [x] 2023 preBPix: Muon0, Muon1, JetMET0, JetMET1
- [x] 2023 postBPix: Muon0, Muon1, JetMET0, JetMET1
- [x] 2024: Muon0, Muon1, JetMET0, JetMET1
- Also 2025 and 2026 (same primary datasets as 2024).

The search uses the JetMET datasets (MET triggers). The Muon datasets are used only for control samples.

## Question 2: What muons do you use?
- [ ] 3-30 GeV
- [x] 15-200 GeV
- [ ] > 200 GeV

Selected muons (tag muons, Z->mumu, MET-trigger efficiency) have pT > 26 GeV, or pT > 55 GeV for the MET-trigger efficiency. The muon veto acts on all reconstructed muons down to the NanoAOD threshold (3 GeV) [TO CONFIRM].

## Question 3: Do you use muons as veto?
- [x] Yes
- [ ] No

Details: the signal is an isolated track (pT > 55 GeV) with no matching lepton. A disappearing-track candidate is rejected if any reconstructed muon (NanoAOD Muon collection, no ID requirement) is within dR < 0.15. The veto is deliberately looser than any official ID, to reject muons whose track stops being reconstructed. In addition, tracks in regions of known muon-reconstruction inefficiency are removed with a fiducial map built from muon tag-and-probe in data. The probability that a muon escapes the veto is measured in data with Z->mumu tag-and-probe (lepton background estimate).

## Question 4: Do you use displaced muons?
- [ ] Yes
- [x] No

## Question 5: Impact of systematic uncertainties
- [ ] Statistically limited
- [ ] Systematically limited
- [ ] Stat. and syst. of comparable size

[TO CONFIRM: depends on the final systematics.] Muon-related uncertainties are small. The result is dominated by the data-driven background estimates (fake tracks, and the statistics of the control samples) and by signal systematics such as the missing-hits corrections and the MET-trigger efficiency.

## Question 6: Quality check
- [x] AN: AN-24-155
- [x] Section: "Corrections to the simulated signal samples" (ISR scale factors from Z->mumu; missing-hits corrections from the muon control region; trigger efficiency scale factors) and "Trigger efficiencies of inclusive MET paths"
- [x] Figures: Fig. "isrWeights" / "isrWeights2023" (Z->mumu pT, data vs MC); the missing-hits data/MC distributions for muon tracks; the MET-trigger efficiency curves (single-muon data vs W->munu MC)

# Identification criteria

Muons are not in the signal final state. Identification is used for:
- tag muons in control samples: Tight ID;
- the muon-veto efficiency systematic: Loose ID, as the reference working point.

The veto itself uses no ID.

## Question 1: What muon ID do you use?

**Cut based IDs**
- [x] Loose ID
- [ ] Medium ID
- [x] Tight ID
- [ ] Soft ID
- [ ] High pT ID
- [ ] High pT tracker muon ID
- [ ] Displaced Standalone Muon
- [x] Other (specify): veto against any reconstructed muon, no ID (see Question 3)

**MVA IDs**
- [ ] Muon MVA
- [ ] Prompt MVA (former ttHMVA)
- [ ] Low pT MVA
- [ ] Soft MVA
- [ ] Other (specify)

## Question 2: MVA ID working points
If you use an MVA ID, which working point are you using?
N/A, no MVA ID.

Please provide details about the working point choice, how was it derived, where it is documented.
N/A.

## Question 3: Scale factors and efficiencies
- **Z->mumu ISR measurement (MC):** official MUO SFs from the central muon_Z.json, via correctionlib: Tight ID, Tight PF isolation (NUM_TightPFIso_DEN_TightID), and the IsoMu24 trigger SF on the leading muon. [TO CONFIRM: the payload names for 2024+.] AN section "ISR scale factors".
- **Muon-veto efficiency systematic (signal):** official Loose ID SF, multiplied by the data/MC ratio of (any-muon veto efficiency / Loose-ID veto efficiency). That ratio is measured with our own selection in the electron tag-and-probe sample, where the probe tracks are well separated from real muons. AN section "Lepton veto efficiency". The Run 3 values are still being computed. This is not an ad hoc ID SF; it is a correction for the veto being looser than Loose ID.
- **Tag muons in data-only control samples:** no SFs are needed, because the quantities measured are ratios within data.
- **MET-trigger efficiency (single-muon data vs W->munu MC):** no muon SFs are applied to the MC, since the measured quantity is the MET-trigger efficiency for events that already contain a selected muon.

# Isolation criteria

Tag muons use the official PF isolation, pfRelIso04_all < 0.15 (Tight PF isolation working point). The muon veto uses no isolation.

## Question 1: What muon isolation do you use?
- [x] PF Isolation
- [ ] Tracker Isolation
- [ ] Mini Isolation
- [ ] Multi Isolation
- [ ] Other (specify)

## Question 2: Which working point are you using?
Tight PF isolation (relative PF isolation, dR = 0.4, delta-beta corrected, < 0.15), the official working point. Used for the tag muons in all control samples (tag-and-probe, Z->mumu fake-track and ISR controls, MET-trigger efficiency). No ad hoc working point.

## Question 3: Scale factors and efficiencies
The official Tight PF isolation SF (NUM_TightPFIso_DEN_TightID) is used in the Z->mumu ISR measurement only. The control samples are data-only, so no other isolation SF is needed.

# Trigger selection

## Question 1: Do you use trigger containing muons?
- [x] IsoMu24(27)
- [ ] Mu50 (ORed with other high pT triggers)
- [ ] Mu17_Mu8
- [x] Other (specify): mu+tau_h cross triggers, only for the tau control sample: HLT_IsoMu20_eta2p1_LooseDeepTauPFTauHPS27_eta2p1_CrossL1 (2022-2023) and HLT_IsoMu24_eta2p1_PNetTauhPFJet26_L2NN_eta2p3_CrossL1 (2024-2026).

The tag muons are matched to the IsoMu24 trigger object (dR < 0.3). The search itself uses MET triggers.

## Question 2: Scale factors and efficiencies
The official IsoMu24 SF is applied to the leading muon in the Z->mumu ISR measurement (MC). Everywhere else, the muon triggers only select data control samples, and no SF is needed. The cross-trigger efficiency relative to IsoMu24 is measured directly in data (tau background estimate). No ad hoc SFs.

# Momentum Scale and Resolution

## Question 1: Do you apply any corrections to muon momentum and resolution?
- [ ] Yes
- [x] No

Muon momenta enter only through the tag selection (pT thresholds well above the trigger plateau) and through MET-no-mu, where the PF muons are added back to the MET. Corrections at the sub-percent level have a negligible effect on either.

PASTE END
