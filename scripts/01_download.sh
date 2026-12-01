#!/bin/bash
# Usage: bash scripts/01_download.sh SRR_ID [OUTDIR]
set -euo pipefail
srr="${1:?SRR accession required}"; out="${2:-data/raw}"
mkdir -p "$out"; cd "$out"
fastq-dump --gzip --split-3 "$srr"
