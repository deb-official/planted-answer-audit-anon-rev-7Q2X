#!/bin/bash
# Pilots V, W, Y and Z moved from cluster B to cluster A (2026-12-18, the author's request; the cluster B jobs had waited about two days).
# One job per model and pair of pilots: CODE=code-signal LISTS="r16/restart.tsv:restart r16/alldigit.tsv:alldigit" (V, W) or
# CODE=code-penonly LISTS="r17/penonly.tsv:penonly r17/quarter.tsv:quarter" (Y, Z); T is the model's tag. The release's slurm/runs.sbatch
# runs the lines, unchanged, and skips finished runs, so a job that runs out of time is resubmitted as is.
# The run lists are cluster B's (md5s equal), with --init moved to this cluster's copy of P0's adapters (r16/restart.tsv only).
# Model weights are the same files (md5 of the safetensors equal on both clusters); GPU H200, not B200 (a deviation, logged in pilots.md).
#SBATCH --partition=gpu --gres=gpu:h200:1 --nodes=1 --ntasks=1 --cpus-per-task=4 --mem=64G --time=08:00:00
#SBATCH --output=/scratch/study/ctl/logs/%x_%j.log
set -uo pipefail
E=/scratch/study/ctl
: "${CODE:?}" "${LISTS:?}" "${T:?}"
export PYTHON=/projects/lab/envs/opd/bin/python PKG_MODELS=$E/models ONLY="${T}_*"
cd $E/$CODE
for pair in $LISTS; do
  echo "[$(date +%T)] ${pair%%:*}"
  RUNS=${pair%%:*} OUT=$E/runs/${pair#*:} bash slurm/runs.sbatch || echo "FAILED $pair"
done
echo "[$(date +%T)] ALL_DONE"
