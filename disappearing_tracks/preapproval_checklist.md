# Disappearing tracks -- EXO pre-approval tracker

Living status of the EXO PAG pre-approval checklist for the Run 3 disappearing-track
search (AN-24-155). Item IDs and requirements: `.claude/skills/exo-preapproval/
references/exo-checklist.md` (TWiki r28). Maintained with the `exo-preapproval` skill.
A status changes only on evidence. Record it in the Evidence column.

**Last reviewed:** 2026-11-30 (Matt: nothing submitted yet; blinding policy not agreed; PAS vs paper not decided)

Status values: `unknown` (not yet asked), `not started`, `in progress`,
`drafted`, `submitted` (sent, awaiting reply), `signed off` / `done`, `N/A` (state
why, and say it in the talk).

**CADI line:** EXO-25-006. **PubTalk:** TO FILL. **Subgroup conveners:** TO FILL.
**Publication plan (PAS vs paper):** not decided (2026-11-30). **Target journal / CCLE:** not decided (2026-11-30).

## Gates (conveners won't call pre-approval without these)

| ID | Item | Status | Evidence | Next action |
|---|---|---|---|---|
| EXO-07 | Trigger + main-object WP sign-off | not started | No questionnaire submitted (Matt, 2026-11-30) | Depends on EXO-06 questionnaires below |
| EXO-09 | Combine-expert sign-off on example cards | not started | No cards sent (Matt, 2026-11-30) | Depends on EXO-08 |
| EXO-11 | StatComm questionnaire filled **and published** | not started | Not submitted (Matt, 2026-11-30) | |

## All items

| ID | Item | Status | Evidence | Next action / notes |
|---|---|---|---|---|
| EXO-01 | AN complete and current on CADI | in progress | AN-24-155 in `analysis_note/` (Overleaf clone) | Systematics are still dissertation placeholders and results/limits not final (see `disapptrks-systematics`, `disapptrks-datacards-limits`). Update via `disapptrks-analysis-note`. |
| EXO-02 | PAS or paper draft on CADI | not started | PAS vs paper not decided (Matt, 2026-11-30) | Decide PAS vs paper first |
| EXO-03 | Target journal + CCLE request to PubTalk (cc pubcomm, stated in body) | not started | Journal not decided (Matt, 2026-11-30) | Decide target journal, then draft PubTalk request |
| EXO-04 | Letter justification (only if PRL/PLB) | unknown | | Only if a Letter is chosen |
| EXO-05 | PPD-recommended datasets | unknown | | Custom NanoAOD (OSUNano) is made from central parent datasets. Check that the parents and golden JSONs match the PdmV Analysis Summary Table for each era. Data is OSUv2, MC OSUv3 by design. 2024 signal MC is not used (2023D scaled), so be ready to explain both. |
| EXO-06 | Object review questionnaires (one per object, cms-talk post each) | in progress | Matt started the questionnaires 2026-11-04. None submitted (2026-11-30). The 11-04 drafts were in a session scratchpad and are lost | See per-object table below |
| EXO-07 | Trigger + WP sign-off | unknown | | Gate |
| EXO-08 | Example combine cards (cms-analysis area per CAT_instruction.pdf) sent to EXO combine expert | not started | Not sent (Matt, 2026-11-30) | Cards exist under `limits/` but carry placeholder systematics. Decide which version to send. |
| EXO-09 | Combine-expert sign-off | unknown | | Gate |
| EXO-10 | ML review | likely N/A | DeepSets dropped (not pursued) | Confirm no ML anywhere in the selection/estimates, then state N/A to conveners |
| EXO-11 | StatComm questionnaire filled + published | unknown | | Gate. Remember the "Publish" button in Settings. |
| EXO-12 | NanoAOD survey | done | Submitted by Matt 2026-11-30 (Google Form "Current nanoAOD usage"). Answers drafted in `preapproval_drafts/EXO-12_nanoaod_survey.md` | Relevant: the analysis uses a custom NanoAOD tier |
| EXO-13 | Run 2 data issues addressed, stated in talk | to state | | See "Data issues" below |
| EXO-14 | Blinding policy agreed with conveners | not started | Matt (2026-11-30): no known agreement, treat as not agreed. AN executive summary: "The analysis is still blinded" | Proposal drafted 2026-11-30, at `preapproval_drafts/EXO-14_blinding_proposal.md` (not sent; fully blinded, no partial unblinding, per Matt 2026-11-30). Ready to send. Send it to the conveners and record the meeting/date when agreed. Until then, no signal-region data. The legacy Run 2 analysis did a ~2% 2017D partial unblinding (AN appendix `initialUnblinding.tex`, commented out). Is a Run 3 partial unblinding planned? |
| EXO-15 | Unblinding after pre-approval talk, green light from conveners | not started | | No result changes between unblinding and discussion |

### Object review (EXO-06/07)

Fill a questionnaire only when the object's usage is final. The open issues listed
here would change answers, so settle or state them first.

| Object | Usage | Questionnaire | cms-talk post | Sign-off | Open issues before filling |
|---|---|---|---|---|---|
| Tracks (isolated / disappearing candidate) | Main signature; highPurity + dE/dx | unknown | | | Missing-hits correction (Run 2 random-drop, general tracks, refit). Track-reco efficiency systematic not yet computed |
| MET / MET-no-mu (PUPPI, rebuilt offline) | Trigger + offline selection | JME form redrafted 2026-11-30 at `preapproval_drafts/EXO-06_JME_questionnaire.md` (not submitted) | | | Stored OSUNano MetNoMu is PF and adds non-PF muons. Analysis rebuilds PUPPI offline: document this. 2023 data MET under-corrected (no JEC in OSUv2 2023C/D) |
| Jets (PUPPI) | Jet requirement, jet-track separation | JME form redrafted 2026-11-30 at `preapproval_drafts/EXO-06_JME_questionnaire.md` (not submitted) | | | Run 3 jet-ID bug fixed in `MattDev` cfc31f0, all outputs pre-fix until rerun. 2023 data JEC. JME run-based residuals, 2.5<\|eta\|<3 |
| Electrons, muons, taus (vetoes + tag-and-probe) | Lepton vetoes, background control regions | EGM redrafted 2026-11-30 at `preapproval_drafts/EXO-06_EGM_questionnaire.md` (not submitted). MUO redrafted 2026-11-30 at `preapproval_drafts/EXO-06_MUO_questionnaire.md` (not submitted). TAU redrafted 2026-11-30 at `preapproval_drafts/EXO-06_TAU_questionnaire.md` (not submitted). Matt (2026-11-30): hold EGM/MUO until the open issues are settled | | | Lepton-veto SFs not yet derived. MUO post needs tag `ObjectReview:MUO` |
| Data tiers (XPOG) | Custom NanoAOD from MiniAOD | XPOG redrafted 2026-11-30 at `preapproval_drafts/EXO-06_XPOG_questionnaire.md` (not submitted; no open issues) | | | |
| Triggers (MET OR; single-lepton and mu+tau control) | Signal selection, background estimates | unknown | | | Signal trigger SFs (TRIG-03/SIG-05) in progress. HPS27 (2022-23) / PNet26 (2024+) cross trigger |
| Pileup, luminosity | Weights, normalization | unknown | | | 2024-26 projections use 2023D signal reweighted to target-year pileup |

### Data issues (EXO-13) -- what to say in the talk

The analysis is Run 3 only (2022-2026), so the three Run 2 issues don't apply to its
data. Say so explicitly, one line each. The Run 2 + Run 3 combination has been
dropped, so no Run 2 data enter the result at all. Run 3 analogues already in the AN, worth stating:
- 2022C L1 jet-calibration issue lowering MET-path efficiency (AN `triggers.tex`).
- 2023D BPix issue and HLT-tracking recovery (AN `triggers.tex`).
- 2023C/D data JEC (OSUv2 GT lacks JEC). JME 2.5<|eta|<3 recommendation.

## History

- 2026-11-04: tracker created from TWiki r28. All statuses initial, to be confirmed.
- 2026-11-04: CADI line EXO-25-006 recorded. EXO-06 object questionnaires started (in progress).
- 2026-11-04: JME, EGM, MUO, TAU, XPOG answers drafted (session scratchpad `object_review/`), with `TO CONFIRM` items open. None submitted.
- 2026-11-30: EXO-13 text corrected: the Run 2 + Run 3 combination is dropped, so no Run 2 data enter the result.
- 2026-11-30: Matt: nothing submitted yet (EXO-06/07/08/09/11/12 -> not started or in progress, none submitted). Blinding policy not agreed (EXO-14). PAS vs paper and journal not decided (EXO-02/03). The 11-04 object-review drafts are lost.
- 2026-11-30: EXO-14 blinding proposal drafted, at `preapproval_drafts/EXO-14_blinding_proposal.md`. Not sent.
- 2026-11-30: EXO-12 NanoAOD survey page 1 drafted, at `preapproval_drafts/EXO-12_nanoaod_survey.md`. Not submitted.
- 2026-11-30: EXO-12 NanoAOD survey submitted by Matt -> done.
- 2026-11-30: EGM questionnaire redrafted, at `preapproval_drafts/EXO-06_EGM_questionnaire.md`. Not submitted.
- 2026-11-30: MUO questionnaire redrafted, at `preapproval_drafts/EXO-06_MUO_questionnaire.md`. Not submitted. EGM/MUO on hold until the lepton-veto SF and Z->ee trigger-matching issues are settled.
- 2026-11-30: JME questionnaire (jets + MET) redrafted, at `preapproval_drafts/EXO-06_JME_questionnaire.md`. Not submitted. JES/JER/MET signal systematics are still dissertation values.
- 2026-11-30: TAU questionnaire redrafted, at `preapproval_drafts/EXO-06_TAU_questionnaire.md`. Not submitted.
- 2026-11-30: XPOG questionnaire redrafted, at `preapproval_drafts/EXO-06_XPOG_questionnaire.md`. Not submitted. No open issues block it.
- 2026-11-30: BLIND-01 code guard added in the LPC DisappTrks_Nano checkout (uncommitted): src/disapptrks/blinding.py, tests/test_blinding.py (33 pass), hook in pocket_coffea/config.py (backup config.py.bak-blindguard-20261130). EXO-14 draft updated (sections 4c, 5).
- 2026-11-30: EXO-14: Matt decided no partial unblinding. Proposal finalized (no TO CONFIRM left), ready to send.
- 2026-11-30: Blinding guard left uncommitted (Matt). W2 (Z->ee tag trigger matching): trigger-matched Z->ee jobs queued by Matt; revisit EGM answers and the SR-only fake estimate once they finish.
- 2026-11-30: W4 started: opt-in DISAPPTRKS_SIGNAL_JETMET_SYST=1 (config.py, uncommitted, backup config.py.bak-jetmetsyst-20261130) adds AK4PFPuppi_JES_Total, AK4PFPuppi_JER, unclust_En shape variations to signal search_region. 1-file 2023D smoke OK (nominal unchanged in 48/48 bins; CorrT1METJet varied and propagated to MET). Full signal production not launched; e/gamma/tau MET variations and JES total-vs-regrouped pending Matt.
- 2026-11-30: W4: e/gamma/tau energy-scale MET variations added (src/disapptrks/met_object_scale.py, 11 tests; JME 'leptons and photons' recipe, jet-overlap rule against double counting; muons cancel in MET-no-mu); JES_Total kept (consistent with JME page). 12-variation 1-file smoke OK, nominal unchanged. Production waits on dE/dx WP confirmation and W3 signal categories.
