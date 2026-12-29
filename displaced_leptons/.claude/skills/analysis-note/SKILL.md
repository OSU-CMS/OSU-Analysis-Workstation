---
name: analysis-note
description: Update the displaced leptons Run 3 analysis note (Overleaf clone at displaced_leptons/analysis_note/, adapted from the Run 2 note AN-17-055) -- converting Run 2 sections to Run 3 one at a time, putting new results (tables, figures, method text) in the right section with their provenance, adding citations, keeping the changelog, and committing and pushing to Overleaf. Use whenever a task touches the analysis note, the AN, Overleaf, \runTwoStale, "put this in the note", or a section of the note. Content standards for what a section must contain come from the JFC framework (ref/OSU-Agentic-Analysis). Do not use this to produce the numbers themselves (see d0-correction, run-closure-test, dataset-handling, signal-mc) or for slides.
---

# Updating the Displaced Leptons Analysis Note

`displaced_leptons/analysis_note/` is a git clone of the Overleaf project; its only remote
is Overleaf, and it is gitignored in the workspace repo. Commit inside it, never in the
parent. There is one branch, `main`, and a push goes live for every co-author at once.

The note is the Run 3 version of the Run 2 note AN-17-055 (v12). Each section starts as
Run 2 text marked with `\runTwoStale` and is converted one at a time. The Run 2 physics
reference is `ref/DisplacedSUSY` (see `displaced_leptons/CLAUDE.md`).

**What a section should contain, and how to write it, comes from JFC**
(`ref/OSU-Agentic-Analysis`). Read [references/jfc-note-standards.md](references/jfc-note-standards.md)
before writing or substantially revising any text.

## Rules that always hold

- **Never produce a number.** Every value comes from a real output file or from the user.
  If it does not exist yet, the text says it is in progress. The `XX` placeholders in the
  abstract are deliberate; fill one only from a real source and only when asked.
- **Only the requested edit.** If you notice other stale text, list it as a suggestion at
  the end and do not fix it. Removing a section, changing scope, or changing a method
  description needs the user's go-ahead.
- **Describe what the Run 3 code does.** Run 2 text is the starting point, not the truth.
  Check the code or config (see "Work location" in `displaced_leptons/CLAUDE.md` for which
  copy to read) before keeping a Run 2 sentence about a selection, trigger, or method.
- **Provenance reaches the text.** If an input is statistical-only, predates a known fix,
  or is a placeholder, say so in the caption or text and in the changelog. Finished
  outputs on EOS carry their caveats in `MANIFEST.yaml` (see below); read it.
- **Do not overwrite a co-author's newer content** because a skill or memory says
  something different. Raise the conflict.

## 1. Sync, then push after every change

```bash
cd displaced_leptons/analysis_note
git status --short            # uncommitted local work? ask before discarding
git pull --rebase
```

Overleaf's commits ("Update on Overleaf.") can touch any file, so read the diff of any
file you are about to edit. If a pull prompts for credentials, stop and ask the user;
never handle the token.

Every completed change is committed and pushed straight away, without waiting to be told
(standing instruction, this repo only). Pull again just before pushing, then
`git push origin main` and report the range (`old..new`). Commit messages are descriptive
and end with the attribution line the session requires; use `git commit -F -` with a
heredoc for multi-line messages.

## 2. Where things go

| Item | Location |
| --- | --- |
| Content file: preamble macros, title, abstract, `\input` of every section | `AN-XX-XXX.tex` |
| Sections | `sections/`: `introduction`, `samples`, `event_selection`, `corrections`, `backgrounds`, `background_estimation`, `negligible_backgrounds`, `systematics` (which inputs `tracking_eff`), `results`, `summary` |
| Appendices | `appendices/`: `kzero`, `private_signals`, `large_eta_and_d0`, `additional_plots`, `likelihood_tests`, `r_hadrons` |
| Figures | `figures/` (some in subfolders); follow the naming of the neighbouring files |
| Change log | `sections/todo_changelog.tex`, one `\item` per change under the current version's `\subsection*` |
| Citations | `AN-XX-XXX.bib` (the source) and `auto_generated.bib` (what Overleaf reads) |

**Template files are off limits unless the user asks:** `main.tex`, `cms-tdr.cls`, `*.sty`,
`auto_generated.bst`, `BigDraft.pdf`, `CMS-bw-logo.pdf`, `cms_an.pdf`, `cms_draft_an.pdf`,
`CMScol*.pdf`. They are Overleaf-only conveniences; the submission system supplies its own.
The `\hypersetup` values and the abstract in `AN-XX-XXX.tex` must stay literal text, because
the CMS parser reads them.

Conventions:
- Use the macros defined in the preamble of `AN-XX-XXX.tex` and the CMS style macros
  (`\ad`, `\Pe`, `\Pgm`, `\unit`-based units, `\cmsLeft`/`\cmsRight`); look at neighbouring
  text before inventing one.
- Generate tables from the source JSON or coffea output with a short script rather than
  retyping numbers. Give uncertainties where the source has them.
- Leave commented-out blocks (`%`, `\iffalse`) alone unless asked.
- Before removing a figure: `grep -rn <basename> --include='*.tex' .` to confirm nothing
  else uses it. `git rm` it only if it is being replaced or the user asked.
- When renaming a `\label`, grep every `\ref`/`\cref` to the old name in all files,
  including the changelog.
- Wide tables go in `\resizebox{\textwidth}{!}{...}` or `adjustbox`. Put `\clearpage` after
  a figure-heavy subsection so its floats do not drift into the next one.
- **Citations:** add each new entry to both `AN-XX-XXX.bib` and `auto_generated.bib`,
  keeping the two files identical. Get the entry from INSPIRE, a DOI lookup, or the paper;
  never write one from memory.

## 3. Converting a Run 2 section to Run 3

The `\runTwoStale` line under a section heading marks Run 2 text not yet converted.

1. Read the whole section and list every Run 2-specific statement: years and periods,
   luminosities, triggers, detector or reconstruction details, object IDs, samples,
   generator tunes, numbers in text and tables, and figures made from Run 2 inputs.
2. Check each against the Run 3 code, config, or output. Mark anything you cannot
   confirm as a question for the user instead of keeping or guessing.
3. Rewrite only what the Run 3 analysis changes. Keep Run 2 wording that is still true.
4. Replace figures and tables only with real Run 3 outputs (section 4). Where the Run 3
   result does not exist yet, say so in the text; do not leave Run 2 numbers in place as if
   they were Run 3.
5. Run the consistency lint in the JFC reference on every number you touched.
6. **Leave `\runTwoStale` in place.** The user removes it, only when they say so. When a
   section looks fully converted, suggest it and list what you could not confirm.

## 4. Getting numbers, tables and figures

| Content | Source | Skill |
| --- | --- | --- |
| Samples, datasets, luminosity | `datasets/` definitions, `datasets/sources/datasets.yaml` | `dataset-handling` |
| Signal samples | signal MC production | `signal-mc` |
| Supplement files | supplement production | `supplement-creation` |
| Lepton d0 correction | d0 correction output | `d0-correction` |
| ABCD closure tests | closure test output, `plots/closure_test/<channel>/<sample>/` | `run-closure-test` |
| Limits and datacards | combine output | `pocketcoffea-datacards-limits` |

- Finished, showable results live in `<eos-base>/displaced_leptons/results/<topic>/v<N>_<MMDDYYYY>/`
  with a `MANIFEST.yaml` (commit, md5, jobs, caveats). Read the manifest for caveats and
  carry them into the text. Local review copies are in `plots/`. Use only results the
  user has called final; ask which version.
- EOS only through `root://cmseos.fnal.gov/`, never `/eos/uscms/...` (see `lpc-eos`).
  LPC login, proxy and tmux mechanics are in `lpc-remote-session`.
- Copy figures into `figures/` under names that match their neighbours. Prefer PDF over
  PNG.
- Before using a plot, read it as an image. Check its luminosity and CMS labels against the
  note, and flag mismatches or missing labels to the user instead of silently including it.

## 5. Checks

Check what exists before assuming: `which latexmk pdflatex pdftoppm`. If the user has
recorded a build command in `CLAUDE.local.md`, use it, building into the scratchpad and
never into the clone (stray `.aux`, `.log`, `.pdf` would be pushed to Overleaf). If there is
no TeX, do static checks yourself and do not claim the document builds:

- every new `\label` is unique, and every `\ref`/`\cref` resolves;
- every `\cite` key exists in the `.bib` files;
- every `\input` path and `\includegraphics` file exists;
- braces and environments balance in the files you edited;
- no `XX` or stale Run 2 number was introduced into text you wrote.

Then ask the user to recompile on Overleaf and report errors or the pages to look at.

## 6. Change log

Add an `\item` to the current version in `sections/todo_changelog.tex` naming what changed,
with `\ref`s, plus any provenance caveat (for example, "uses the v1 d0 correction, which
predates X"). Keep it a navigation aid for readers, not a process diary.

## 7. Report back

Say which sections, tables and figures changed and where the numbers came from. List what
is still stale or unconfirmed, including text you noticed but left alone. Say which
changes are pushed. If a section looks converted, suggest removing its `\runTwoStale`.
