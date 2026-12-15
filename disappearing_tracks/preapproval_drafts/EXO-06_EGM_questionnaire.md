<!--
NOTES FOR MATT -- not part of the answers.

Drafted 2026-11-30 for EXO-06 (EGM object review), from the print-to-PDF of
https://cms-analysis-corrections.docs.cern.ch/object_review/egm/ (form version March 25, 2026).
Sources: live DisappTrks_Nano on the LPC (MattDev, with uncommitted changes, read 2026-11-30),
AN-24-155 (local clone), OSUNano README.
Submitting sends the answers straight to the EXO-25-006 PubTalk and notifies the EGM
contacts. Afterwards, post a note on cms-talk (EXO-06).

Fill in the header fields yourself: name, email, PAG = EXO, CADI = EXO-25-006.
Then switch the editor to "Markdown" and paste everything between the PASTE START and
PASTE END lines.

Open issues that would change the answers. Settle them, or accept the answers as they
stand, before submitting:
 1. Electron-veto scale factor (signal systematic, AN "Lepton veto efficiency"): the
    method uses the official EGM cut-based Veto SF, but the Run 3 values are not
    computed yet (AN table says "still in progress"). This affects the questions on
    official SFs and pT coverage.
 2. Z->ee fake-track control region: the tag electrons are NOT matched to the trigger
    object (known, unfixed; the Z->mumu region is matched). The answers say so. If you
    fix it first, change the "trigger matching" answer.
 3. Scale and smearing: not applied anywhere in the code. The justification given is
    Claude's reasoning, not a study. Check that you agree with it.
 4. AN version: the changelog's latest entry is v5. Make sure that is the version on CADI.
 5. Three more TO CONFIRM items in the text: the exact CADI title, the ID version behind
    Electron_cutBased in 2024+ NanoAOD, and the pT where the official Veto SFs start.
    Remove the brackets once settled.
-->

PASTE START

# EGamma Questionnaire

## 1. General Information

**Analysis PAG**
EXO

**Analysis Description**
Search for long-lived charged particles (e.g. AMSB wino-like or higgsino-like charginos nearly mass-degenerate with the neutralino) that decay inside the tracker, using "disappearing tracks": isolated, high-pT tracks with missing outer hits and little calorimeter energy. Run 3 data, 2022-2026. Electrons are not part of the signal final state. They are used (a) as a veto: disappearing-track candidates must be separated from any reconstructed electron, and (b) as tag electrons in single-electron control samples for the data-driven backgrounds (electron tag-and-probe for the probability that an electron is not reconstructed, and the Z->ee control region for the fake-track background).

**Analysis Title**
Search for disappearing tracks in proton-proton collisions at 13.6 TeV [TO CONFIRM: copy the exact title from CADI]

**CADI Line**
EXO-25-006

**Version of the AN**
AN-24-155 v5

## 2. RECO

**Which dataset is used for the analysis? (i.e. 2022, Run 2 etc.)**
Run 3: 2022, 2023, 2024, 2025, 2026. Electrons come from the EGamma primary dataset (control samples) and from the JetMET primary dataset (veto in the search selection). MC: Run3Summer22/22EE/23/23BPix. For 2024-2026 the signal is the 2023 (postBPix) MC reweighted to that year's pileup.

**What is the format of the dataset?**
- [ ] AOD
- [ ] MINIAOD
- [x] NANOAOD
- [x] Other: custom NanoAOD ("OSUNano"), produced from central MiniAOD with the standard NANO step plus extra branches (mainly for isolated tracks). The Electron table is the standard NanoAOD one.

**List all the collection of the EGM objects you use from CMSSW. (i.e. "slimmedPhotons", "PAT")**
slimmedElectrons (through the standard NanoAOD Electron table) and the trigger objects (NanoAOD TrigObj, electron filter bits). No photons.

**Do you use BParking dataset?**
- [ ] Yes
- [x] No

**Final state in the analysis contains**
- [ ] Only photon(s)
- [x] Only electron(s)
- [ ] Both Photon(s) and electron(s)

(The signal final state has no electrons. Electrons are used only in the veto and in control samples.)

**Do you use a dedicated collection of low pT electrons in the analysis?**
- [ ] Yes
- [x] No

**What is the pT range of the electrons/photon objects used in the analysis? (i.e. Electrons: [35, 200])**
Electrons:
- Veto: all electrons in the NanoAOD Electron collection, no ID or pT requirement beyond the NanoAOD threshold: [5, inf).
- Tag electrons, electron tag-and-probe: [35, inf).
- Tag electrons, Z->ee control region: [25, inf), with at least one above 32.

No photons.

**Do you use high pT photons? (pT > 200 GeV)**
- [ ] Yes
- [x] No

**From which regions are the electron/photon objects selected from?**
- [ ] Only Barrel
- [x] Barrel and Endcaps

(Tag electrons: |eta| < 2.1, with barrel/endcap split at |eta_SC| = 1.479. Veto: full electron acceptance.)

**If the analysis uses AOD/MINIAOD format, are the scale and smearing corrections applied?**
The analysis uses NanoAOD. No electron energy scale or smearing corrections are applied. Electrons are only vetoed by dR and used as tag electrons with pT thresholds well above the trigger threshold. No electron energy enters the signal selection or the fitted observable.

## 3. Triggers

**Which E/Gamma HLT paths do you use?**
HLT_Ele32_WPTight_Gsf_v* OR HLT_Ele32_WPTight_Gsf_L1DoubleEG_v*, for the electron control samples only (EGamma dataset). The search uses MET triggers.

**Do you use different paths depending on the data-taking period? Why?**
No. The same paths are used in all years, 2022-2026.

**Do you match the RECO objects with the trigger objects?**
- [ ] Yes
- [ ] No
- [x] Other: Yes for the electron tag-and-probe tag (dR < 0.3 to an HLT electron object passing the WPTight track-isolation filter bit). Currently not matched in the Z->ee control region for the fake-track background.

**Which method do you use to derive the trigger SFs?**
- [ ] Tag and Probe
- [ ] Orthogonal dataset
- [x] Other: No electron trigger SFs are needed. The single-electron triggers only select data control samples for the data-driven background estimates, and the quantities measured there are ratios within data.

**Which samples are used for the SF derivation? Specify both data and MC.**
N/A (see above).

**How are the systematic uncertainties derived for the SFs?**
N/A (see above).

**If the analysis uses nanoAOD, are the variables in the ntuples sufficient for the trigger studies?**
- [x] Yes
- [ ] No

## 4. EGM Object Identification

**Do you use the identification criteria officially recommended by the E/Gamma POG?**
- [x] Yes
- [ ] No

**If you use official IDs, please list them below. (i.e. cutBasedElectronID-Fall17-94X-V2-loose) Else answer "N/A".**
- Tag electrons: cut-based Tight (NanoAOD Electron_cutBased >= 4, cutBasedElectronID-RunIIIWinter22-V1-tight [TO CONFIRM: the ID version behind Electron_cutBased in the 2024+ NanoAOD]), plus |dxy| < 0.05 (0.10) cm and |dz| < 0.10 (0.20) cm in barrel (endcap).
- Veto: no ID, any reconstructed electron within dR < 0.15 of the track vetoes it. This is deliberately looser than any official working point, to reject electrons. For the veto-efficiency systematic, the cut-based Veto ID (Electron_cutBased >= 1) is used as the reference working point.

**Do you use any custom electron or photon IDs in your analysis?**
- [ ] Yes
- [x] No

**If you use a custom ID, please justify the reason.**
N/A

**If you use a custom ID, is it MVA based ID?**
- [ ] Yes
- [ ] No

N/A

**If the custom ID is MVA-based, please specify the samples used for training the ID along with the stats.**
N/A

**If use a custom Id, do you validate all the variable using an appropriate control region?**
- [ ] Yes
- [ ] No

N/A

**Are you using official SFs (for official IDs)?**
- [x] Yes
- [ ] No

Tag electrons only select data control samples, so no SF is needed for them. For the electron-veto efficiency systematic on the signal, we use the official cut-based Veto ID SF, multiplied by the data/MC ratio of (any-electron veto efficiency / Veto-ID veto efficiency). The ratio is measured in the muon tag-and-probe sample (AN section "Lepton veto efficiency").

**If you are calculating your own SFs, are you using the official TnP tool provided by E/Gamma POG to derive the scale factors?**
- [ ] Yes
- [x] No

We derive no electron ID SFs of our own. Only the veto-efficiency ratio above is measured, with our own selection.

**If you are calculating your own SFs, which sample do you use to derive the SFs?**
Veto-efficiency ratio: the muon tag-and-probe sample (Muon dataset, Z->mumu), data and MC, so the probe tracks are well separated from real electrons.

**If you are calculating your own SFs, how do you derive the systematics?**
The veto-efficiency SF, averaged over signal points, is applied to veto electrons in the signal MC. The resulting change in signal acceptance is taken as the systematic.

**Do SFs cover the entire pT range of the electron/photon object(s) in your analysis?**
- [ ] Yes
- [x] No

The official Veto ID SFs start at pT = 10 GeV [TO CONFIRM against the EGM SF payloads]. The veto acts on electrons down to the NanoAOD threshold (5 GeV). Veto electrons are rare in the signal, so the effect is small.

PASTE END
