#!/bin/bash
# Usage: bash scripts/02_qc.sh SAMPLE_R1.fq.gz [SAMPLE_R2.fq.gz ...]
set -euo pipefail
mkdir -p output/fastqc
fastqc "$@" -o output/fastqc
