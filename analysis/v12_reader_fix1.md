# Protocol v12: reader-driver fix 1

cluster A reader 12926785 exited before producing a screen report or admission manifest. Its error was
`v12_read.py: error: unrecognized arguments` for all six raw screen files. The driver had placed
`--admissions-out PATH` between the `screen` positional and the six paths; this reader's `nargs="*"` positional layout
does not accept that ordering.

The fix uses new files, retaining every locked file and the failed report:

- `jobs/v12-run-fix1.sh`: identical to `jobs/v12-run.sh` except its documentation and placing raw paths before reader
  options in the screen, audit and judged-read calls. Its generation commands, locks, thresholds and statements are
  unchanged. SHA-256 `375336511d3f61404fd1206cd2a41d149247d2bf9989d1ed29d462e904a0172c`.
- `jobs/v12-read-fix1.sbatch`: the reader wrapper using the fix-version driver. SHA-256
  `4b7531ee3524e2f0bf7e01897df4f3c53f5bb3a7154af8bcdab7903ea212014e`.
- `analysis/v12_read.py` is byte-identical to the locked reader, SHA-256
  `b160c5c8a282b91a47182415a5fced93b681c4c4fd33471fdb08f8792fe37ae1`.

A local subprocess check confirmed that the locked reader accepts paths before options and reaches input-file loading,
with no argument error. No screen outcome was read before this fix. The original temporary report is retained as
`runs/v12_screen.argparse.txt`; the corrected reader writes `runs/v12_screen.txt` once. Later Lambda execution must use
`v12-run-fix1.sh`; cluster A generation remains unchanged and its reader stages use `v12-read-fix1.sbatch`.
