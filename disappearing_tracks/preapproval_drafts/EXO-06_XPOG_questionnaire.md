<!--
NOTES FOR MATT -- not part of the answers.

Drafted 2026-11-30 for EXO-06 (XPOG object review), from the print-to-PDF of
https://cms-analysis-corrections.docs.cern.ch/object_review/xpog/ (form version March 25, 2026).
It asks the same things as the NanoAOD survey you submitted on 2026-11-30, so the comment
reuses that text. The one difference: this form lists MiniAOD as a separate tier, so it
is ticked, because our custom NanoAOD is made from the central MiniAOD(SIM).
Sources: OSUNano README and README_signalSim.md (signal from central MiniAODSIM),
make_configs.py.
Header fields: name, email, PAG = EXO, CADI = EXO-25-006. Paste between PASTE START and
PASTE END in Markdown mode.

Nothing blocks this one. No open analysis issues affect the answers.
-->

PASTE START

### Question 1: Data tiers used in the analysis
- [x] NanoAOD
- [x] MiniAOD
- [ ] AODSIM
- [ ] RAW
- [ ] Other:

Notes: the analysis reads a custom NanoAOD ("OSUNano"). We produce it ourselves with CRAB from the central MiniAOD (data) and MiniAODSIM (background and signal MC). MiniAOD is used only as input to that production.

### Question 2: Final analysis data format
- [x] NanoAOD
- [ ] Private ntuple format
- [ ] Other:

Notes: the custom NanoAOD is NANOAOD/NANOAODSIM tier. It is made with the standard NANO step plus a customisation that adds branches, and the analysis (PocketCoffea/coffea) reads it directly.

### Question 3: Additional comments on the previous items
Additional comments: the custom NanoAOD contains the full standard NanoAOD content plus extra branches, produced with CMSSW_13_0_13 (2022-2023), CMSSW_15_0_10 (2024-2025) and CMSSW_16_0_6_patch1 (2026).

Central NanoAOD is not sufficient for a disappearing-track search. The additions are mainly:
- the extended hit pattern of isolated tracks (missing inner, middle and outer hits by layer);
- dE/dx per track and per hit;
- the calorimeter energy around the track;
- ECAL/HCAL channel status along the track;
- track quality and algorithm information;
- the isolated-track lepton veto removed;
- generator-level chargino decay information in MC.

For data, a trigger skim per primary dataset is applied at production. The same information was given in the NanoAOD usage survey for this CADI line.

PASTE END
