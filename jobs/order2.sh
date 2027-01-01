#!/bin/bash
#SBATCH --account=project --partition=rtx-devel,rtx-batch --nodes=1 --ntasks=1 --cpus-per-task=8 --mem=96G --gres=gpu:rtx_pro_6000:1 --time=01:30:00
#SBATCH --output=/scratch/study/icml/runs/order2/%x_%j.log
# Pilot U2 (exploratory; pilots.md). Usage: sbatch -J or2-NAME order2.sh NAME MODEL_DIR
set -uo pipefail
R=/scratch/study/icml
E=/work/envs/opd
cd $R/code-r4
export PATH=$E/bin:$PATH PYTHONPATH=src HF_HUB_OFFLINE=1 TOKENIZERS_PARALLELISM=false PYTHONDONTWRITEBYTECODE=1
export VLLM_LOGGING_LEVEL=WARNING PKG_DATA=$R/data VLLM_USE_FLASHINFER_SAMPLER=0 PKG_MAX_BATCHED=8192
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True
export TORCHINDUCTOR_CACHE_DIR=${TMPDIR:-/tmp}/$USER/inductor.$SLURM_JOB_ID VLLM_CACHE_ROOT=${TMPDIR:-/tmp}/$USER/vllm.$SLURM_JOB_ID
mkdir -p $TORCHINDUCTOR_CACHE_DIR $VLLM_CACHE_ROOT
nvidia-smi -L; echo "[$(date +%T)] $*"
$E/bin/python $R/jobs/order2_pilot.py --model $2 --name $1 --out $R/runs/order2/$1.jsonl || echo "FAILED $1"
echo "[$(date +%T)] ALL_DONE"
