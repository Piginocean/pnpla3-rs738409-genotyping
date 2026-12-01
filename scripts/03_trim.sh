#!/bin/bash
# Usage: sample=SRRxxxx bash scripts/03_trim.sh   (paired-end)
set -euo pipefail
: "${sample:?}"; : "${TRIMMOMATIC_JAR:?}"; : "${ADAPTER_FA:?}"
data1="data/raw/${sample}_1.fastq.gz"; data2="data/raw/${sample}_2.fastq.gz"
dataPathT="dataTrim/${sample}"; mkdir -p "$dataPathT"
java -jar "$TRIMMOMATIC_JAR" PE -phred33 "$data1" "$data2" \
  "$dataPathT/data_trim_1.fastq.gz" "$dataPathT/data_trim_unpair_1.fastq.gz" \
  "$dataPathT/data_trim_2.fastq.gz" "$dataPathT/data_trim_unpair_2.fastq.gz" \
  ILLUMINACLIP:"$ADAPTER_FA":2:30:10 LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36
