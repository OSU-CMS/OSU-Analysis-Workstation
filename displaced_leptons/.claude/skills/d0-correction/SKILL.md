---
name: d0-correction
description: Computing the d0 correction for MC -- from finished analysis job coffea output, through merging, fitting, and the final correction file and plots. Use whenever a task touches the d0 correction, output/*_d0_correction_v*, or merging d0 correction coffea outputs.
---

# d0 correction calculation

Goes from finished analysis job output (one coffea output set per channel: `emu`,
`mumu`, `ee`) to the final correction file and fit plots. All three channels are needed for
the full calculation, but a partial calculation with only some channels present is
fine too.

This all happens in the `displaced_leptons` project on the FNAL LPC, at
`<analysis-dir>`. All file paths below are relative to that.

## 1. Locate outputs and merge

Each channel's job output lives in `output/{channel}_d0_correction_v<N>/`, containing
many `output_{sample}.coffea` files (one per sample) that need to be merged into one.

1. For each of `emu`, `mumu`, `ee`, find the highest version directory
   `output/{channel}_d0_correction_v<N>/` that exists.
2. Report the highest N found for each channel and ask the user to confirm it's the
   right one before proceeding -- don't just assume the highest version is correct.
3. Note any channel with no `output/{channel}_d0_correction_v*` directory at all. If not
   all three channels are present, tell the user and confirm whether to proceed with a
   partial calculation using just the available channels.
4. Before merging, check each confirmed channel directory for any indication of job
   failures (e.g. an `error/` directory, `failed_jobs.json`, etc.). If you see any such
   indication, stop and tell the user what you found and ask what to do -- don't start
   investigating it yourself. These could be stale files left over from a previous run.
5. For each confirmed channel directory, merge its `output_*.coffea` files into
   `output_all.coffea` using the [[merge-coffea]] skill.

Merged files must be pickled with the container's numpy (1.x). A merge done outside the
container (e.g. in WSL with numpy 2) fails to load on the LPC with `No module named
'numpy._core.numeric'`. The v5 files hit this and were re-saved in the container on
2026-12-11 (originals kept as `*_output_all_backup.coffea`).

## 2. Run the fit

`scripts/commands/calc_d0_correction.py` reads the sideband histograms booked by the
`config_*_d0_correction.py` configs (D0-002 onward, output/d0_correction_v5) and does the
fits and every validation plot in one run (~8 minutes for all three channels).

How the fit input is built, per flavor and year:
- Each sideband uses only the lepton that was not cut on (ee/mumu: index 1 in
  `sideband_leading`, index 0 in `sideband_subleading`; emu: index 0 of the filled flavor),
  with the prompt lepton below `--prompt-cut` (25, 50, 75 or 100 um; default 75). Data
  fills the sideband categories directly; MC fills `no_d0_cut` and the prompt cut is a
  projection of the prompt-lepton axis.
- Within a channel, each sideband is normalized to unit area and the sidebands averaged.
  Channels are then combined weighted by their data sideband yield, with the same weights
  in data and MC.
- MC is the full background stack. The dominant samples (DY for ee/mumu, TTbar for emu)
  are only used for comparison.

Every fit range in `--fit-bounds` (default 40 60 80 100 150 200) is fit with both a double
and a single Gaussian. `--reference-model`/`--reference-fit-bounds` (default double, 80)
pick the variant used for the pT-binned fits and the dominant-sample comparison.
`--skip-validation` skips the validation plots.

Output layout in `--output-dir`:
- `corrections/`: `d0_correction_{double,single}_fit<B>.json.gz` (correctionlib, with
  `electron_d0_correction_<year>` and `muon_d0_correction_<year>`) and `fit_summary.csv`
  (chi2 and fit parameters for every variant).
- `fits/<model>_fit<B>/`: `combined_distributions_*`, `single_data_*`, `single_mc_*`.
  `fits/pt_bins/`: fit parameters vs pT and correction curves per pT bin (plots 13, 14).
- `curves/<model>_fit<B>/`: `correction_{ele,mu}.png` (0-1000 um) and
  `correction_ratio_{ele,mu}.png` (1 um to 10 cm). `curves/fit_range_overlay/` (plot 18),
  `curves/mc_choice/` (plot 21).
- `validation/NN_*/`: plots 1-6, 8-11, 16, 19 and 20, numbered as in the Obsidian page
  `Research/d0 Correction/Generated/2026-12-11 d0 correction validation plot list.md`.
  Plots 7, 15 and 17 are not made (no signal in the job, and no corrected-d0 job yet).
  For data, plot 9 only shows the ratio of sideband counts; the script never reads the
  data presel cutflow (blinding).

Pass one flag per available channel, pointing at that channel's `output_all.coffea` from
step 1. `--emu` is always required, along with at least one of `--ee` or `--mumu`; the
electron corrections use `--ee` and the muon corrections use `--mumu`:

First, on the LPC, create a fresh temporary directory to hold this run's plots:

```bash
mktemp -d
```

Then run the fit, passing that temp directory as `--output-dir`:

```bash
python3 scripts/commands/calc_d0_correction.py --ee output/d0_correction_v<N>/ee_output_all.coffea --mumu output/d0_correction_v<N>/mumu_output_all.coffea --emu output/d0_correction_v<N>/emu_output_all.coffea --output-dir <tmpdir>
```

- From v5 on, all three channels' merged files sit in `output/d0_correction_v<N>/` as
  `<channel>_output_all.coffea`. Older versions used `output/<channel>_d0_correction_v<N>/output_all.coffea`
  and the old histograms, which this script no longer reads.
- Ask the user before changing `--fit-bounds`, `--prompt-cut` or the reference variant
  from their defaults.
- It runs for ~8 minutes and prints nothing on success. Run it inside the container
  (`./shell`, or `apptainer exec` with `PYTHONPATH=/srv`), in the background with a log.

## 3. Transfer plots and correction file locally

Copy everything from the temp directory on the LPC back to this local project, via
scp, into `plots/d0_correction/v<N>` (relative to the local `displaced_leptons/` directory of
this workspace, not the LPC). Transfer everything in the temp directory.

- Use the same N as the channel output version(s) used in step 2. If the channels used
  in step 2 didn't all share the same version number, ask the user what N to use for
  the plots directory instead of guessing.
- If `plots/d0_correction/v<N>` already exists locally, don't write into it -- ask the
  user where to place the new plots instead.
- Otherwise, create `plots/d0_correction/v<N>` and scp all files from
  `cmslpc-claude:<tmpdir>/` (the directory created in step 2) into it.
- Once the scp succeeds, remove the temp directory on the LPC (`rm -rf <tmpdir>`).

## 4. Summarize

`scripts/commands/calc_d0_correction.py` prints nothing on success. At the end, present
to the user:

- The prompt cut, fit ranges and reference variant used.
- The chi2 per fit range from `corrections/fit_summary.csv`.
- The local path where the plots and correction files were stored
  (`plots/d0_correction/v<N>` from step 3).

None of the new correction files is deployed to `params/` by this procedure. Choosing
which one replaces `params/d0_correction_fit80.json.gz` is the user's decision.
