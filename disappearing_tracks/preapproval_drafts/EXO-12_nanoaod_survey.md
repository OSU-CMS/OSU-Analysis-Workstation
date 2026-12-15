<!--
NOTES FOR MATT -- not part of the answers.

Drafted 2026-11-30 for EXO-12 from the print-to-PDF of the form "Current nanoAOD
usage" (page 1). The form has a "Next" button, so more sections may follow: paste them
and they will be drafted here too.

Check before submitting:
 1. The first required field is titled "SMP-25-013", which is not our CADI line. It
    may be a mis-titled "CADI line" field. Or the link on the EXO TWiki may point to a
    copy of the form made for SMP-25-013. Make sure this is the right form for EXO
    before you submit (ask the EXO conveners if unsure). The answer below assumes the
    field asks for the CADI line.
 2. "Final analysis data format": the recommendation is nanoAOD only (see the comment
    text). Tick "private tuple format" as well only if you consider OSUNano itself a
    private format.
 3. TO CONFIRM item in the comment: whether the PocketCoffea skims on group EOS keep
    the NanoAOD format.
-->

# EXO-12 NanoAOD survey -- draft answers (EXO-25-006)

## Page 1

**Field "SMP-25-013" (required):**
EXO-25-006

**Data tiers used in the analysis (required):**
- [x] nanoAOD

**Final analysis data format (required):**
- [x] nanoAOD
- [ ] private tuple format

**Additional comments on the previous items:**

> The analysis runs on a custom NanoAOD ("OSUNano", NANOAOD/NANOAODSIM tier). We
> produce it ourselves with CRAB, starting from the central MiniAOD. We use the
> standard NANO step (cmsDriver `--step NANO`) with a customisation that adds
> branches: CMSSW_13_0_13 for 2022-2023, CMSSW_15_0_10 for 2024-2025, and
> CMSSW_16_0_6_patch1 for 2026. It contains the full standard NanoAOD content plus
> extra branches.
>
> Central NanoAOD is not sufficient for a disappearing-track search. The extras are
> mainly:
> - the extended hit pattern of isolated tracks (missing inner, middle and outer
>   hits by layer);
> - dE/dx per track and per hit;
> - the calorimeter energy around the track;
> - ECAL/HCAL channel status along the track trajectory;
> - track quality and algorithm information;
> - the isolated-track lepton veto removed;
> - generator-level chargino decay information in MC.
>
> For data, a trigger skim per primary dataset is applied at production. The
> analysis (PocketCoffea/coffea) then reads these files directly. There is no
> further private ntuple step. [TO CONFIRM: the intermediate PocketCoffea skims keep
> the NanoAOD format.]
