#!/bin/bash
#SBATCH --job-name=sq-all --nodes=1 --ntasks=1 --cpus-per-task=8 --mem=96G --time=01:30:00
#SBATCH --output=/scratch/study/runs/explore/sq/%x_%j.log
# Pilot S (exploratory; predictions in pilots.md "Pilot S") on cluster A: the five models one after another, the same
# sq_pilot.py as on cluster B. The study's own copy of Llama-3.1-8B (/scratch/study-llama), not other's.
set -uo pipefail
S=/scratch/study
cd $S/code-sq
export PYTHONPATH=src HF_HUB_OFFLINE=1 TOKENIZERS_PARALLELISM=false PYTHONDONTWRITEBYTECODE=1 VLLM_LOGGING_LEVEL=WARNING
export VLLM_USE_FLASHINFER_SAMPLER=0 VLLM_ATTENTION_BACKEND=FLASH_ATTN PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True PKG_MAX_BATCHED=8192
export TORCHINDUCTOR_CACHE_DIR=${TMPDIR:-/tmp}/$USER/inductor.$SLURM_JOB_ID VLLM_CACHE_ROOT=${TMPDIR:-/tmp}/$USER/vllm.$SLURM_JOB_ID
mkdir -p $TORCHINDUCTOR_CACHE_DIR $VLLM_CACHE_ROOT
O=$S/runs/explore/sq; M=/projects/lab/models
nvidia-smi -L
for x in q8:$M/Qwen3-8B q4:$M/Qwen3-4B fal:$M/Falcon3-7B-Instruct ll:/scratch/study-llama/Llama-3.1-8B-Instruct q14:$M/Qwen3-14B; do
  echo "[$(date +%T)] $x"
  /projects/lab/envs/opd/bin/python sq_pilot.py --model ${x#*:} --name ${x%%:*} --n 600 --seed 1 --out $O/${x%%:*}.jsonl || echo "FAILED $x"
done
echo "[$(date +%T)] ALL_DONE"
