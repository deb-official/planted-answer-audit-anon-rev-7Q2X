#!/bin/bash
#SBATCH --account=project --partition=rtx-devel,rtx-batch --nodes=1 --ntasks=1 --cpus-per-task=8 --mem=64G --gres=gpu:rtx_pro_6000:1 --time=00:30:00
#SBATCH --output=/scratch/study/icml/runs/sym/%x_%j.log
# The symbol test's screen (outcome-blind; rule in pilots.md "Symbol screen") on cluster B: protocol v2's admitted models.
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
M=/scratch/study/models
for x in glm:$M/GLM-4-9B-0414 granite:$M/granite-3.3-8b-instruct marin:$M/marin-8b-instruct afm:$M/AFM-4.5B phi4:$M/phi-4; do
  echo "[$(date +%T)] $x"
  $E/bin/python $R/jobs/sym_screen.py --model ${x#*:} --name ${x%%:*} --n 400 --seed 301 --out $R/runs/sym/${x%%:*}.jsonl || echo "FAILED $x"
done
echo "[$(date +%T)] ALL_DONE"
