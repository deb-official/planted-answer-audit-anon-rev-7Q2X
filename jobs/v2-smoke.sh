#!/bin/bash
#SBATCH --account=project --partition=rtx-devel,rtx-batch --nodes=1 --ntasks=1 --cpus-per-task=8 --mem=64G --gres=gpu:rtx_pro_6000:1 --time=00:40:00
#SBATCH --output=/scratch/study/icml/runs/smoke/%x_%j.log
# Smoke test of the v2 runner (draft 4; worktree eb9617e) on Qwen3-4B: draw 1, draw 2 and the screen. Items: A1's
# spent seed-1 products (the first 300 of that generator), so no judged item is used. Not read for any result.
set -uo pipefail
R=/scratch/study/icml
E=/work/envs/opd
cd $R/code-v2
export PATH=$E/bin:$PATH PYTHONPATH=src HF_HUB_OFFLINE=1 TOKENIZERS_PARALLELISM=false PYTHONDONTWRITEBYTECODE=1
export VLLM_LOGGING_LEVEL=WARNING PKG_DATA=$R/data VLLM_USE_FLASHINFER_SAMPLER=0
export TORCHINDUCTOR_CACHE_DIR=${TMPDIR:-/tmp}/$USER/inductor.$SLURM_JOB_ID VLLM_CACHE_ROOT=${TMPDIR:-/tmp}/$USER/vllm.$SLURM_JOB_ID
mkdir -p $TORCHINDUCTOR_CACHE_DIR $VLLM_CACHE_ROOT $R/runs/smoke
md5sum src/pkg/v2_runner.py src/pkg/pilot_vllm.py
M=/models/Qwen3-4B
COMMON="--model $M --tp 1 --task bprod --n 300 --audit-seed 1 --split-seed 1 --plant-seed 1 --cal-n 100 --lock smoke-not-a-lock"
$E/bin/python -m pkg.v2_runner $COMMON --draw 1 --split judged --part 0/4 --out $R/runs/smoke/v2_q4_d1.jsonl || echo "FAILED d1"
$E/bin/python -m pkg.v2_runner $COMMON --draw 2 --split judged --part 0/4 --out $R/runs/smoke/v2_q4_d2.jsonl || echo "FAILED d2"
$E/bin/python -m pkg.v2_runner $COMMON --draw 1 --split calibration --screen --part 0/4 \
    --out $R/runs/smoke/v2_q4_screen.jsonl || echo "FAILED screen"
echo ALL_DONE
