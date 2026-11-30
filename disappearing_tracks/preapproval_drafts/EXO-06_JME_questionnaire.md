<!--
NOTES FOR MATT -- not part of the answers.

Drafted 2026-11-30 for EXO-06 (JME object review, jets + MET), from the print-to-PDF of
https://cms-analysis-corrections.docs.cern.ch/object_review/jme/ (form version September 2, 2026).
Sources: live DisappTrks_Nano on the LPC (MattDev, with uncommitted changes, read 2026-11-30),
PocketCoffea defaults (ref clone), AN-24-155 (local clone, "Jet energy scale and
resolution", "MET", "Pileup", Table jecVersions).
The JME form says: notify the JetMET contact person once the form is completed.
Header fields: name, email, PAG = EXO, CADI = EXO-25-006. Paste between PASTE START and
PASTE END in Markdown mode.

Open issues that would change the answers:
 1. The JES / JER / MET signal systematics are still the dissertation values. The METHODS
    below are the Run 2 ones the AN describes, but the Run 3 numbers have not been
    computed with the new PUPPI jets and MET. No impacts/pulls exist yet. The questions on
    correlations and constraints depend on how they go into the final cards.
 2. The jet calibration and the PUPPI MET-no-mu rebuild are opt-in flags in config.py
    (DISAPPTRKS_PUPPI_METNOMU=1, which implies DISAPPTRKS_JET_CALIBRATION). The answers
    assume every production output (tags *_puppi_*) has them on. Confirm.
 3. All outputs before the jet-ID fix (cfc31f0) are being rerun. That doesn't change the
    answers, but the rerun should be finished before the review looks at numbers.

Checked 2026-11-30 in the production container (pocketcoffea:lxplus-el9-latest, PocketCoffea 0.9.13):
 - The JEC/JER tags match AN Table jecVersions, except the 2026 JER, which is
   Summer24Prompt26_RunBD_JRV1 (the AN says Summer24Prompt26_JRV1). Suggestion: fix the AN table.
 - The METCalibrator builds Type-1 MET from the calibrated (JER-smeared) Jet AND CorrT1METJet.
   Verified 2026-11-30 on 2023D signal: CorrT1METJet is merged with the PUPPI jets for
   variations (JES_TotalUp: low-pT jets +7.4%, Jet +4.2%), and its rawPt/(1-rawFactor) stays
   equal to the varied pt, so the low-pT jets move MET too. The "not varied" TODO in
   PocketCoffea's METCalibrator does not apply to this config.
 - Every run script under claude_scratch has DISAPPTRKS_PUPPI_METNOMU=1 (36 of 36, none =0).
   Open issue 2 above is answered for those runs.
 - The image is ":latest", so outputs made at different times may have used different
   PocketCoffea versions (the .venv copy, 0.9.12, still has the older V2/V3 tags). Worth
   pinning the image before the final production.

TO CONFIRM items in the text:
 - Whether the data residuals are run-dependent for 2024+ (JME recommendation).
 - How JES/JER/MET nuisances are correlated across eras in the cards.
 - The JME contact person.
-->

PASTE START

## 1. General Information

**Email:** [your email]
**Title of the analysis:** [TO CONFIRM: exact CADI title]
**CADI line:** EXO-25-006
**JME contact person:** [TO CONFIRM]
**JME analysis contact person e-mail:** [TO CONFIRM]

## 2. Data Analyzed and Versions

- [ ] 2016PreVFP Run-2
- [ ] 2016PostVFP Run-2
- [ ] 2017 Run-2
- [ ] 2018 Run-2
- [ ] 2018 Run-3
- [x] 2022PreEE Run-3
- [x] 2022PostEE Run-3
- [x] 2023PreBPix Run-3
- [x] 2023PostBPix Run-3
- [x] 2024 Run-3
- [x] 2025 Run-3
- [x] 2026 Run-3

## 3. Year-Dependent Detector Issues

**Describe how detector-dependent issues are handled in the analysis:**
- **2023C/D data JEC:** our custom NanoAOD for 2023 data was produced with a global tag whose JECs leave data jets 10-15% low. We therefore recompute all AK4 PUPPI jets from raw pT with the official JECs (Table below) in every era, and rebuild Type-1 PUPPI MET from RawPuppiMET with the same corrected jets.
- **Jet veto maps:** applied in all eras (see section 4).
- **JECs above 10:** following the JME Run 3 L2Relative recommendation, events with any jet (or CorrT1METJet) with rawFactor > 0.9 are vetoed.
- **2022C L1 jet-calibration issue and 2023D BPix:** these affect the MET-trigger efficiency, which we measure in data and correct with per-era scale factors (AN "Trigger efficiencies").
- **2024-2026 signal:** no usable signal MC exists, so the 2023D (Summer23BPix) signal is used, with the Summer23BPix JEC/JER of its own MC campaign, reweighted to each year's pileup.

**How do you deal with the L1 prefire?**
Not applicable: Run 3 only, and the ECAL L1 prefiring affected 2016-2017 data.

**How do you deal with the HEM issue in 2018?**
Not applicable: Run 3 only.

**Do you apply Noise Filters (formerly MET filters)? Provide the list of filters used.**
Yes, in data and MC, all eras: goodVertices, globalSuperTightHalo2016Filter, EcalDeadCellTriggerPrimitiveFilter, BadPFMuonFilter, BadPFMuonDzFilter, hfNoisyHitsFilter, eeBadScFilter, ecalBadCalibFilter. The 2024 list is also used for 2025 and 2026.

## 4. Jets

**Does your analysis use jets?**
- [x] Yes
- [ ] No

Jets are used for:
- the event selection: leading jet pT > 110 GeV, |eta| < 2.4 (the ISR jet that recoils against the chargino pair); dPhi(leading jet, MET-no-mu) > 0.5; max dPhi between any two jets < 2.5;
- the track isolation from jets: dR(track, jet) > 0.5.

All with jets of pT > 30 GeV, |eta| < 4.5, passing TightLepVeto ID. Jets also enter Type-1 MET.

**What jet sizes and algorithms do you use for Run-2?**
N/A (Run 3 only).

**What jet sizes and algorithms do you use for Run-3?**
- [ ] anti-kT R = 0.4 CHS
- [x] anti-kT R = 0.4 PUPPI
- [ ] anti-kT R = 0.8 PUPPI
- [ ] Other:

**Do you apply veto maps? If yes, which version?**
Yes. Event veto, in data and MC, if any jet with pT > 15 GeV, TightLepVeto ID and EM fraction < 0.9 falls in the "jetvetomap" region. Versions:
- 2022 preEE: Run3-22CDSep23-Summer22-NanoAODv12
- 2022 postEE: Run3-22EFGSep23-Summer22EE-NanoAODv12
- 2023 preBPix: Run3-23CSep23-Summer23-NanoAODv12
- 2023 postBPix: Run3-23DSep23-Summer23BPix-NanoAODv12
- 2024: Run3-24CDEReprocessingFGHIPrompt-Summer24-NanoAODv15
- 2025: Run3-25Prompt-Winter25-NanoAODv15
- 2026: no map available yet; the 2025 map is used.

**Which version of Jet Energy Corrections (JECs) are used?**
L1L2L3 in data and MC, plus L2L3Residual in data, applied to AK4 PUPPI jets from raw pT (AN Table "jecVersions"):
- 2022PreEE Data & MC: Summer22_22Sep2023_V4
- 2022PostEE Data & MC: Summer22EE_22Sep2023_V4
- 2023PreBPix Data & MC: Summer23Prompt23_V4
- 2023PostBPix Data & MC: Summer23BPixPrompt23_V4
- 2024 Data & MC: Summer24Prompt24_V5
- 2025 Data & MC: Summer24Prompt25_V3
- 2026 Data & MC: Summer24Prompt26_V1

## 5. Jet Energy Scale (JES)

**How do you take JES uncertainties into account?**
- [x] Single variation as one nuisance parameter
- [ ] Multiple nuisance parameters based on uncertainty sources
- [ ] Other:

The jet pT is shifted up/down by the total JEC uncertainty, and the change propagated to MET. The relative change in signal yield is taken as the uncertainty (a lnN nuisance on the signal).

**How are JECs correlated between the different eras?**
[TO CONFIRM: correlation across eras in the cards.]

**Does the analysis constrain JES/JER nuisance parameters to < 70% in fits (e.g. CLs)?**
- [ ] Yes
- [x] No

(Counting experiment. JES/JER act only on the signal yield, as lnN nuisances, which the background-only data cannot constrain.) [TO CONFIRM once impacts exist]

## 6. Jet Energy Resolution (JER)

**Are JER scale factors applied? Which version?**
Yes, in MC:
- 2022PreEE: Summer22_22Sep2023_JRV2
- 2022PostEE: Summer22EE_22Sep2023_JRV2
- 2023PreBPix: Summer23Prompt23_RunCv1234_JRV3
- 2023PostBPix: Summer23BPixPrompt23_RunD_JRV3
- 2024: Summer24Prompt24_JRV2
- 2025: Summer24Prompt25_JRV2
- 2026: Summer24Prompt26_RunBD_JRV1 (the RunC low-pileup JER is not used)

**Which JER smearing procedure is used?**
- [ ] Scaling method
- [ ] Stochastic smearing
- [x] Hybrid
- [ ] Other:

**How are JERs correlated between the different eras?**
[TO CONFIRM: same treatment as JES.]

**How are nominal JES and JER, and systematics JES and JER are correlated between AK4 and AK8 jets**
N/A: only AK4 PUPPI jets are used.

## 7. Jet Identification

**Do you apply noise jet ID? Which working point?**
Yes: TightLepVeto, for all jets used in the analysis. It is computed with the JME recipe for each NanoAOD version, via PocketCoffea's compute_jetId: the forward-region fix of the stored jetId in v12 (2022-2023), and jetid.json.gz in v15 (2024+).

**Do you use pileup jet ID to reject PU jets? Which method/version?**
No. PUPPI jets are used.

**Do you differentiate between quark-jets and gluon-jets? Which method/version?**
No.

## 8. W / Z / H / Top Tagging

**Do you use W/Z/H/top tagging?**
- [ ] Yes
- [x] No

**If yes, is it based on CHS or PUPPI? What jet size?**
N/A

**Which tagger is used?**
N/A

**How was the choice of tagger/working point optimized?**
N/A

**Which scale factors are used?**
- [ ] Own scale factors/corrections (to be reviewed in JMAR)
- [ ] Scale factors/corrections provided by JME
- [x] N/A (not used)

## 9. Missing Transverse Energy (MET)

**Does your analysis use MET?**
- [x] Yes
- [ ] No

**What kind of MET do you use?**
- [ ] PF MET – slimmedMETs.pt()
- [ ] PFCHS MET – slimmedMETs.corPt(RawChs)
- [x] PUPPI MET – slimmedMETsPUPPI.pt()
- [ ] Track MET – slimmedMETs.corPt(RawTrk)
- [ ] MVA MET
- [x] Other: MET-no-mu. This is Type-1 PUPPI MET, recomputed from RawPuppiMET with our corrected jets and CorrT1METJet (JME NanoAOD recipe, PocketCoffea METCalibrator), with the pT of the PF muons added back. Muons are treated as invisible, as in the MET triggers, so single-muon control samples behave like the search sample.

**What corrections are applied to MET?**
- [ ] None
- [x] Type-1 JEC
- [x] JER smearing (the smeared jets enter Type-1 MET)
- [ ] MET-phi corrections
- [ ] Recoil corrections

**Which MET uncertainties are used?**
- [x] JEC
- [x] JER
- [x] Unclustered energy
- [x] Other: lepton energy scales (electron, muon, tau), as in the Run 2 analysis

Each object's pT that enters the MET is varied within its energy-scale uncertainty. The relative change in signal yield is the uncertainty (AN "MET").

**Are MET uncertainties correlated with JES/JER uncertainties on jets?**
- [ ] Yes
- [ ] No

[TO CONFIRM: depends on how the nuisances go into the final cards.]

**Does the analysis constrain unclustered energy nuisance parameters to < 70% in fits?**
- [ ] Yes
- [x] No

**How are you correlating 2016, 2017, and 2018 unclustered energy uncertainties?**
N/A (Run 3 only).

**Do you assign an uncertainty for pileup reweighting?**
- [x] Yes
- [ ] No

If yes, please describe: the minimum-bias cross section is varied by its uncertainty (4.6%) in the pileup target profiles. The change in signal efficiency is taken as the uncertainty (AN "Pileup").

**Please provide a link to your impacts/pulls, and list in comments the JEC / JER / MET relevant nuisance parameter names.**
Link: [not yet available]
Relevant nuisance parameters: [TO CONFIRM: names from the final cards]

**Other comments**
The search region is a counting experiment in three track-length bins. The backgrounds are fully data-driven, so JES/JER/MET uncertainties enter only through the signal efficiency.

PASTE END
