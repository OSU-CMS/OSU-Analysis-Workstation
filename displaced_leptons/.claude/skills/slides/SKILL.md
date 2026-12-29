---
name: slides
description: Build a displaced leptons talk or status update -- mainly group-meeting updates on whatever is currently being worked on (right now the NN / ABCDisCo work), plus the outline for a central/approval-style talk. Covers which output feeds which slide, where each number comes from, what must be labelled on the slide, the deck layout under displaced_leptons/slides/, and building the Beamer PDF locally or on the LPC. Use whenever asked for slides, a presentation, a group-meeting update, or a status talk for the displaced leptons analysis. Layered on the root hep-slides skill, which supplies the generic structure, figure conventions and pre-delivery check -- read that first. Do not use this to produce the numbers themselves (see d0-correction, run-closure-test, nn-training).
---

# Displaced Leptons Slides

The analysis-specific layer on top of the root `hep-slides` skill. Read that first for
talk structure, figure rules and the pre-delivery check. This skill only adds what is
particular to this analysis: which output feeds which slide, what must be labelled on the
slide, and how decks are laid out and built.

**This skill never produces a number.** Every yield, ratio, efficiency and uncertainty on
a slide comes from a real output file (or from the user), produced by the relevant
analysis skill. If the number does not exist yet, the slide says so.

## Before drafting

Ask (per `hep-slides` step 0), plus:

- **The presentation's name.** It sets the deck's directory, `slides/<name>/` in this
  analysis directory (gitignored), and the PDF name. Never overwrite or modify an
  existing deck unless the user is specifically editing that deck. The user hand-edits
  decks. Each deck gets its own `figures/` folder.
- **Which topic(s) the talk covers.** A group update covers only what the user is
  currently working on. Do not pad it with other topics.
- **Which channels (ee/emu/mumu) and years** the results cover.
- **Approval status.** Nothing is approved for a "Preliminary" label; default to none.

## Slide-to-source map

| Slide topic | Source | Skill | Status |
|---|---|---|---|
| d0 correction | EOS `<eos-base>/displaced_leptons/results/d0_correction/v<N>_<date>/` (caveats in its `MANIFEST.yaml`). Plots: `combined_distributions_*.png`, `correction_{ele,mu}.png`, `correction_ratio_{ele,mu}.png` | `d0-correction` | Current setup; will move to a wiki |
| Closure test (ABCD) | `plots/closure_test/<channel>/<sample>/`: `sweep_table`/`points_table` (`.tex` and `.png`), extrapolation plots, `lxy_vs_lxy_independence_check.png`. The headline number is the pol1-extrapolated ratio at 200 um as `run_closure_test.py` computes it | `run-closure-test` | Out of date |
| NN / ABCDisCo | Training outputs not produced yet. Add their location here once they exist | `nn-training` | In active development |

Prefer a published results area (`<eos-base>/displaced_leptons/results/<topic>/`) where
one exists. Work in active development has no published area; use its current output,
but see the flags below. Prefer the analysis's own generated `.tex` tables via `\input`
over retyping numbers.

## Provenance flags

Check each before the slide goes out. Each one that applies is stated on the slide (a
footnote or a "Status" line), and the hand-off message lists how it was handled. Add new
flags here as specific caveats come up.

1. **Run 2 numbers are labelled as Run 2.** Anything from DisplacedSUSY or AN-17-055
   shown next to a Run 3 result says it is Run 2 with a different selection.
2. **Work in progress is labelled.** A result in active development (or out of date,
   like the closure test) says so on the slide. The hand-off message gives its source
   path and the date it was made.
3. **Only full runs are results.** A test or partial run (`-t`, a single file, a subset
   of samples) is not shown as a result unless the slide says that is what it is.

## Structure

### Group update (default)

1. Title
2. Recap: one slide on what the topic is for and where it stood at the last update
3. What changed since then: method or setup changes, one slide each if needed
4. Results: one message per slide, sourced from the map above, flagged as needed
5. Open questions / issues for the group
6. Next steps: concrete and short
7. Backup: extra plots, per-seed or per-sample tables, details

### Central / approval-style talk

Follow the analysis note's section order: introduction, samples, event selection,
corrections, backgrounds, background estimation, systematics, results, summary. Backup
follows the note's appendices.

## Conventions

- **Short slide titles**: the main idea, or the plot/table name. The takeaway goes in the
  body. This overrides the long-title rule in `hep-slides`.
- **Section bar in the footer.** Group update: Recap / Changes / Results / Next steps.
  Central talk: the analysis note sections.
- **Title slide** carries the author list and institution logos (approved files only;
  ask for them, never recreate). Review links (AN, CADI, twiki) only once they exist.
- **No source tags on slides.** Trace every number to its source and list the sources in
  the hand-off message.
- **Annotated formulas**: draw an estimate once with arrows labelling each factor, e.g.
  the ABCD estimate N_D = N_B * N_C / N_A with each region described.
- **Central talk only:** per background, method -> systematics -> closure; on the signal
  side, corrections (d0 correction etc.) and systematics before the expected-events
  table; the expected-events table is per channel and year; a "Since last review" box is
  optional.
- **Conclusion** states what is requested or the concrete next steps.
- **Selection slides** are checked against the current code (configs, `lib/`), not an
  old talk. A comparison with the DisplacedSUSY selection is labelled as Run 2.

## Template

Start a new deck from [references/talk-template.tex](references/talk-template.tex)
(16:9, 12pt Beamer, group-update sections, compiles as-is with placeholders). Copy it to
`slides/<name>/talk.tex`. For a central talk, replace the `\section`s with the analysis
note sections. `\slidefig` and `\slidetable` fall back to a labelled TODO box when a file
is missing, so the deck builds before the real outputs exist. **A TODO box in a
delivered deck is a bug**; check the PDF text for "TODO" before handing it over.

## Building

Build locally if `latexmk` or `pdflatex` exists (`which` them):

```bash
cd slides/<name> && latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir=build talk.tex
```

Otherwise build on the LPC, which has `pdflatex` (TeX Live 2020, no `latexmk`, no
`siunitx`). Copy the deck directory to a scratch area under the user's nobackup disk,
run `pdflatex` twice (the footer section bar needs the second pass), and copy the PDF
back:

```bash
scp -r slides/<name> <ssh-alias>:/uscms_data/d3/<lpc-username>/slides_build/
ssh <ssh-alias> 'cd /uscms_data/d3/<lpc-username>/slides_build/<name> && for i in 1 2; do pdflatex -interaction=nonstopmode -halt-on-error talk.tex > build.log || break; done'
scp <ssh-alias>:/uscms_data/d3/<lpc-username>/slides_build/<name>/talk.pdf slides/<name>/<name>.pdf
```

Do not add packages that the LPC TeX Live lacks without checking with `kpsewhich`.

## Exports

An editable `.pptx` follows `hep-slides` section 4; the `.tex` deck stays the source of
truth, so slide text changes go in both places. For Keynote, open the `.pptx` (editable)
or build a deck of one full-slide image per PDF page (pixel-faithful, not editable).

## Figures

Reuse the analysis's own plots where they exist (published results areas, `plots/`)
rather than redrawing them. Any figure redrawn for slides follows
`hep-slides/references/slide-figures.md`. Read every figure image before it goes on a
slide, and check that its own label (year, luminosity, "Preliminary") matches what the
slide claims.

## Delivering

Build and check per `hep-slides` sections 3 and 5. In the hand-off message, list every
number's source (path and date) and which flags applied and how each was handled.
