#!/bin/bash
# Usage: sample=SRRxxxx bash scripts/04_align.sh
# Output BAM: output/${sample}/${sample}.STAR.Aligned.sortedByCoord.out.bam
set -euo pipefail
: "${sample:?}"; : "${GENOME_DIR:?}"
dataPath="dataTrim/${sample}"; outPath="output/${sample}"; mkdir -p "$outPath"
STAR --runThreadN 1 \
  --genomeDir "$GENOME_DIR" \
  --readFilesCommand zcat \
  --readFilesIn "$dataPath/data_trim_1.fastq.gz" "$dataPath/data_trim_2.fastq.gz" \
  --outFileNamePrefix "$outPath/${sample}.STAR." \
  --outSAMstrandField intronMotif \
  --outFilterIntronMotifs RemoveNoncanonical \
  --outSAMtype BAM SortedByCoordinate \
  --quantMode GeneCounts
samtools index "$outPath/${sample}.STAR.Aligned.sortedByCoord.out.bam"
