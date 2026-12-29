---
name: nn-training
description: Producing the inputs for and training the displaced_leptons NN -- the per-chunk parquet export jobs (configs/specific/config_*_nn_export.py), merging the chunks into one parquet per dataset with weight_norm (scripts/commands/merge_parquet.py), training, and running analysis jobs with the trained NN. Use whenever a task touches the NN, NN training inputs, nn_export configs, nn_columns on EOS, parquet exports, merge_parquet.py, or weight_norm.
---

# NN training

The full chain, per channel (ee, emu, mumu):

1. Export jobs write per-chunk parquet files to an EOS staging area.
2. `merge_parquet.py` merges them into one parquet per dataset and adds the
   normalized weight.
3. Train the NN on the merged files. **Not written yet.**
4. Run the analysis jobs with the trained NN. **Not written yet.**

Everything runs on the LPC in `<analysis-dir>`. Do one step at a time and check that
the previous one finished cleanly before starting the next.

## 1. Export jobs

Configs: `configs/specific/config_{ee,emu,mumu}_nn_export.py`. MC only
(`MC_SAMPLES`, all Run 3 years), baseline category, no histograms. The columns are
written per chunk with `workflow_options = {"dump_columns_as_arrays_per_chunk": <dir>}`
instead of being accumulated in the .coffea output.

| Channel | Leptons | Staging dir (`dump_columns_as_arrays_per_chunk`) |
|---|---|---|
| emu | leading `ElectronGood` and `MuonGood`, flat columns (`pos_end=1`) | `<eos-base>/nn_columns/staging/emu/` |
| ee | first two `ElectronGood`, length-2 list columns (`flatten=False, pos_end=2`) | `<eos-base>/nn_columns/staging/ee/` |
| mumu | first two `MuonGood`, length-2 list columns (`flatten=False, pos_end=2`) | `<eos-base>/nn_columns/staging/mumu/` |

All channels also write `PuppiMET` pt/phi, `events` run/luminosityBlock/event and
`weight`. Lepton per-object columns are `pt eta phi charge absd0_um sabsd0 dz sip3d
customIso`.

- **The dump path must start with `root://cmseos.fnal.gov/`.** Otherwise PocketCoffea
  writes on the condor worker's local disk and the files are lost.
- **The staging dir must be unique to the run.** The same dir is currently used for
  test and full runs, so leftover chunks from an earlier run with different chunk
  boundaries end up in the merge. Point the config at a fresh dir, or empty the old
  one, before launching.
- **`weight` in the parquet is not normalized.** It is the full event weight
  without the division by sum_genweights, which is only known once
  the whole dataset has run. Step 2 adds the normalized weight.
- Layout: `<staging>/<dataset>/baseline/nominal/<file uuid>_%2FEvents%3B1_<start>-<stop>.parquet`.
  Chunks with no events passing the selection write nothing.
- Lepton `[0]`/`[1]` in ee/mumu are NanoAOD order, the same pair the analysis ABCD
  uses. pt[0] >= pt[1] does not always hold after calibration.

Launch the export as a normal multi-sample run with `run-analysis-queue` (and
`run-analysis-jobs` for each submission), with `-ps` so there is one
`output_<dataset>.coffea` per dataset. Clear all failed ranges before merging.

**EOS file quota.** The LPC EOS quota is 500k files, and a full export can be
hundreds of thousands of chunk files. Check the file quota (see `lpc-eos`) before launching, and merge
and delete staging chunks as channels finish.

## 2. Merge

`scripts/commands/merge_parquet.py`, run from `<analysis-dir>` once a sample's
export has no failed ranges left:

```bash
python3 scripts/commands/merge_parquet.py \
    -i root://cmseos.fnal.gov/<eos-base>/nn_columns/staging/<channel> \
    -c "output/<run>/<channel>_<sample>/output_*.coffea" \
    -o root://cmseos.fnal.gov/<eos-base>/nn_columns/<final dir>/<channel>
```

- Only datasets in the given coffea files are merged; other datasets in the staging
  dir are ignored. Data datasets are skipped.
- For each dataset it reads all chunks, adds `weight_norm = weight / sum_genweights`
  and a constant `sum_genweights` column, and writes `<out>/<dataset>.parquet`,
  always overwriting.
- Cross-check: rows must equal `cutflow["baseline"][dataset][sample]["nominal"]` and
  the sum of `weight_norm` must equal the coffea `sumw` (which PocketCoffea already
  divides by sum_genweights). A dataset that fails is not written; the script
  continues with the rest, lists the failures and exits non-zero.
- Options: `--category`/`--variation` (default `baseline`/`nominal`), `-j` parallel
  reads (default 16).
- Speed: emu Diboson (18 datasets, about 5.6k chunks) took about 25 s. Fine on a
  login node in tmux.

After a channel merges cleanly, the user deletes the staging chunks manually. Never
delete them from the script or without being asked.

## Reading the parquet files

pyarrow cannot open `root://` URLs directly. Go through fsspec (fsspec_xrootd is
installed):

```python
import fsspec
import pyarrow.parquet as pq

with fsspec.open("root://cmseos.fnal.gov/<eos-base>/nn_columns/<final dir>/<channel>/<dataset>.parquet", "rb") as f:
    table = pq.read_table(f)
```

`ak.from_parquet(f)` on the same file object works too.

## 3. Training

Not written yet.

## 4. Running with the trained NN

Not written yet.
