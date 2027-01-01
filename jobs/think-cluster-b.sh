#!/bin/bash
#SBATCH --account=project --partition=rtx-devel,rtx-batch --nodes=1 --ntasks=1 --cpus-per-task=8 --mem=64G --gres=gpu:rtx_pro_6000:1 --time=01:00:00
#SBATCH --output=/scratch/study/icml/runs/think/%x_%j.log
# Pilot R (exploratory; predictions in pilots.md "Pilot R") on cluster B. Usage: sbatch -J think-NAME think-cluster B.sh NAME MODEL_DIR
set -uo pipefail
R=/scratch/study/icml
E=/work/envs/opd
cd $R/code-r4
export PATH=$E/bin:$PATH PYTHONPATH=src HF_HUB_OFFLINE=1 TOKENIZERS_PARALLELISM=false PYTHONDONTWRITEBYTECODE=1
export VLLM_LOGGING_LEVEL=WARNING PKG_DATA=$R/data VLLM_USE_FLASHINFER_SAMPLER=0 PKG_MAX_BATCHED=16384
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True
export TORCHINDUCTOR_CACHE_DIR=${TMPDIR:-/tmp}/$USER/inductor.$SLURM_JOB_ID VLLM_CACHE_ROOT=${TMPDIR:-/tmp}/$USER/vllm.$SLURM_JOB_ID
mkdir -p $TORCHINDUCTOR_CACHE_DIR $VLLM_CACHE_ROOT
nvidia-smi -L; echo "[$(date +%T)] $*"
$E/bin/python $R/jobs/think_pilot.py --model $2 --name $1 --n 800 --seed 401 --out $R/runs/think/$1.jsonl || echo "FAILED $1"
echo "[$(date +%T)] ALL_DONE"
