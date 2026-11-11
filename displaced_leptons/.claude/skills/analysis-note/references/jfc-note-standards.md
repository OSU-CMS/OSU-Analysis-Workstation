# JFC standards for writing the note

Source of truth, read these directly instead of relying on this summary:

- `ref/OSU-Agentic-Analysis/src/methodology/analysis-note.md` -- the analysis note
  specification: required sections, depth, validation documentation, systematics
  template, number consistency, bibliography rules.
- `ref/OSU-Agentic-Analysis/src/agents/note_writer.md` -- the note writer's quality
  standards and its numbers consistency lint and self-check.

JFC ("Just Furnish Context") is a framework for AI agents that write an analysis note from
scratch. Our note is a LaTeX document already in use, converted from Run 2 a section at a
time, so most of the standards apply to the sections being rewritten, not to every line.

## What to apply

- **Completeness test.** A physicist who has never seen the analysis should be able to
  reproduce every number from the note alone. If a choice can only be understood by
  reading the code, the section has a gap.
- **Prose before figures.** Every section and subsection opens with a few sentences
  saying what is shown and why, before the first figure or table.
- **Interpretive captions.** "<Plot name>. <Context and conclusion.>" The caption states
  the physics conclusion, not just what the axes are.
- **Notation.** One symbol per quantity throughout, defined at first use.
- **Methods show their equations**: the estimate formula, the fit function, the
  propagation. Not "the correction is applied bin by bin".
- **Each systematic**: physical origin; evaluation method (what is varied, by how much,
  how the size is justified, the propagation chain); numerical impact (table row, plus a
  figure where the shift depends on the shape); interpretation. End the section with an
  error-budget paragraph: what dominates, why, what would reduce it.
- **Each validation test** (closure, cross-check): what was tested and why, the expected
  result, the observed result as a number (chi2/ndf, p-value, or maximum deviation), the
  figure, and the interpretation. If it failed, say so and say what was tried.
- **Comparisons are quantitative.** "Consistent with", "compatible with", "in agreement
  with" each need a number in the same paragraph.
- **Known limitations** stated in the body with their impact, not only in an appendix.
- **No revision history in the body.** The text describes the current analysis; what
  changed goes in the change log only.
- **Citations are never written from memory.** Each entry comes from INSPIRE, a DOI, or the
  paper. A citation that cannot be traced to a real source is fabricated.

## Consistency lint after any number changes

From `note_writer.md`. Do this for every number you add or change, and when carrying text
forward from Run 2:

1. List every quantity you changed or that depends on a changed input.
2. `grep` the whole note (sections, appendices, tables, captions, abstract, change log) for
   each, including alternative roundings.
3. Confirm every instance matches the source within rounding. A quantity often appears in a
   per-section table, a summary table, prose, and an appendix.
4. Check that components added in quadrature match the displayed total at the displayed
   precision, and that one event count or yield is used everywhere.
5. If a primary configuration or operating point changed, search for the old label and
   update or annotate every occurrence.

Report it as: "checked N values across M locations, K inconsistencies fixed".

## What does not carry over

- The pandoc markdown syntax, `postprocess_tex.py`, and the pandoc pitfalls section. The
  note is LaTeX.
- The page-count targets (50-100 pages) and the self-check counts of equations, figures and
  tables. Those are sanity checks for an agent writing from scratch, not requirements.
- The Category A/B/C review severities, the phase structure (4a, 4b, 4c, 5), the human
  gates, and the machine-readable `results/` directory. Our workflow is the change log and
  the pre-approval checklist.
- The requirement to rewrite untouched sections. The scope rule in `SKILL.md` wins: only the
  requested edit, and list other gaps as suggestions.
- Where our process and JFC disagree on blinding or sign-off, follow the `exo-preapproval`
  skill.
