#!/bin/bash
# Submit 05_count_alleles.sh for every sample (one directory per sample in SAMPLE_DIR).
# Replaces the historical PBS/qsub submitter (call_mutation.sh), which did not match
# the #SBATCH directives of the worker script.
# Usage: source config/config.sh; bash scripts/submit_all_slurm.sh [SAMPLE_DIR]
set -euo pipefail
: "${PROJECT_ROOT:?}"; : "${REFfile:?}"
SAMPLE_DIR="${1:-${PROJECT_ROOT}/dataTrim}"
for sample in $(ls "$SAMPLE_DIR"); do
  echo "$sample"
  sbatch --export=ALL,sample="$sample" -J "${sample}.alleles" \
         -o "logs/${sample}.alleles.o" -e "logs/${sample}.alleles.e" \
         "$(dirname "$0")/05_count_alleles.sh"
done
