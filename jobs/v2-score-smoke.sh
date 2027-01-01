#!/bin/bash
#SBATCH --account=project --partition=rtx-devel,rtx-batch --nodes=1 --ntasks=1 --cpus-per-task=8 --mem=96G --gres=gpu:rtx_pro_6000:1 --time=00:40:00
#SBATCH --output=/scratch/study/icml/runs/smoke/%x_%j.log
# Smoke test of the float32 scorer's v2 path (pilot_margin --v2; worktree 77b7ae7) on v2-smoke's draw-1 file
# (Qwen3-4B, A1's spent seed-1 products). Submitted with a dependency on v2-smoke. Not read for any result.
set -uo pipefail
R=/scratch/study/icml
E=/work/envs/opd
cd $R/code-v2
export PATH=$E/bin:$PATH PYTHONPATH=src HF_HUB_OFFLINE=1 TOKENIZERS_PARALLELISM=false PYTHONDONTWRITEBYTECODE=1
export PKG_DATA=$R/data PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True
md5sum src/pkg/pilot_margin.py src/pkg/v2_runner.py
nvidia-smi -L; echo "[$(date +%T)] start"
M=/models/Qwen3-4B
$E/bin/python -m pkg.pilot_margin --model $M --v2 $R/runs/smoke/v2_q4_d1.jsonl \
    --out $R/runs/smoke/v2_q4_margin.jsonl || echo "FAILED score"
echo "[$(date +%T)] ALL_DONE"
