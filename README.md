# Anonymous complete study artifact

This repository contains the released study and the later pilots, training studies and protocols v2–v12: exact code
snapshots, protocols and locks, raw model replies and audit inputs, analysis readers, and their stored outputs.
It is independently usable without any link to the authors' public repository or archive.

## Reproduce from this snapshot

The compressed raw-data archive is hosted separately because of GitHub's file-size limit. Its download URL and SHA-256
are in `DATA.md`. Download it as `study-data.tar.zst`, extract it at the repository root, then run:

```bash
zstd -dc study-data.tar.zst | tar -x
python3 -I reproduce.py --manifest
```

The driver uses only the Python standard library and local files. It checks every extracted file against
`manifest.sha256`, reruns every CPU reader, and compares the result with the stored output. No GPU, model download or
third-party Python package is needed. To run selected readers:

```bash
python3 -I reproduce.py v2_report v2_heldout_audit robustness_package v10_P v11_M_fix1 v12_screen
```

The v2 report is the longest job; `commands.json` fixes eight workers for it. The v12 screen writes a fresh admission
manifest and compares it with the stored one. A small release checkout is initialised locally because some early readers
inspect the `v0.1.0` tag; this does not download anything.

For new already-scored data, `analysis/calibrated_audit.py` constructs late plants and applies calibration, abstention
and cross-fitted decisions to model-agnostic JSONL without a model or raw study data; see `CALIBRATED_AUDIT.md`.
`READERS.md` maps locked, corrected and reported readers and lists the synthetic-test checks.

For a code-only integrity and synthetic-test check:

```bash
python3 -I verify_code.py --tests
```

## Layout

| Path | Contents |
|---|---|
| `study-data.tar.zst` | compressed raw replies, audit inputs and source data |
| `data` after extraction | the same files in the layout expected by the readers |
| `code` | exact code snapshots for the released and later studies |
| `analysis` | CPU readers and stored outputs |
| `jobs` | generation scripts, run lists and cluster wrappers |
| `lock` | locked inputs, model records, file hashes and admission manifests |
| `protocol-*.md`, `e1-protocol-v1.1.md`, `e1v12` | final protocols and the penalty addendum |
| `commands.json` | exact command for every reproduced output |
| `manifest.sha256` | file-level integrity record |

The three Marin scorer replacements are preserved: their `rerun1` bytes are the canonical inputs used by the judged v2
analysis. All 95 judged v2 files were compared with the original run store by SHA-256 after accounting for those names.
Recent v9, v10 and v12 archives were also checked byte-for-byte against the later run store.

## Scope

- Training checkpoints are not needed by `reproduce.py` and are not included.
- ClashEval passages and rows made from them are omitted under the existing distribution restriction. Analyses needing
  those passages are not part of the reproduction driver.
- Derived tokenizer caches, duplicate code bundles and editor metadata are omitted.
- The anonymised copy uses pseudonymous commit identifiers and recomputed file hashes where scrubbing changed bytes.
  Original locked bytes remain in the non-anonymous research record; this snapshot has its own manifest.

See `DATA_LICENSES.md` for third-party data terms and sources.
