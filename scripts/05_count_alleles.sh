#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH -N 1
#SBATCH -t 80:00:00
#SBATCH --mem=40g
#
# Per-sample allele read counts at a locus (default: PNPLA3 rs738409).
# Retains reference-only sites (no variant-only filter). Reports nucleotide
# read counts only; genotypes are assigned separately (06_call_genotypes.R).
#
# Required env: PROJECT_ROOT, sample, REFfile.  Optional: REGION.
# NOTE: `module load` line is cluster-specific; remove if bcftools is on PATH.
module load gcc/8.2.0 bcftools/1.9-40 2>/dev/null || true
set -euo pipefail

: "${PROJECT_ROOT:?Set PROJECT_ROOT to the project directory}"
: "${sample:?Set sample to the sample ID}"
: "${REFfile:?Set REFfile to the reference FASTA}"

outPath="${PROJECT_ROOT}/output/${sample}"
outPathM="${outPath}/MutCalling"
BAMfile="${outPath}/${sample}.STAR.Aligned.sortedByCoord.out.bam"
mkdir -p "$outPathM"

# FORMAT/AD gives separate depths for REF and each listed ALT (unlike pooled I16).
opts=(-f "$REFfile" -d 50000 -a FORMAT/AD)
if [[ -n "${REGION:-}" ]]; then opts+=(-r "$REGION"); fi
bcftools mpileup "${opts[@]}" "$BAMfile" > "$outPathM/mpileup.vcf"

# REF, then each ALT, correspond to the comma-separated FORMAT/AD values.
# The symbolic <*> ALT is ignored. No GT or genotype is output.
bcftools query -f '%CHROM\t%POS\t%REF\t%ALT[\t%AD]\n' "$outPathM/mpileup.vcf" |
awk -F '\t' 'BEGIN {OFS="\t"; print "CHROM","POS","REF","ALT","C_reads","G_reads","T_reads"}
{
    c=0; g=0; t=0
    if ($5 == "." || $5 == "") {print $1,$2,$3,$4,"NA","NA","NA"; next}
    nalt=($4 == "." || $4 == "" ? 0 : split($4,alt,",")); nad=split($5,depth,",")
    if (depth[1] !~ /^[0-9]+$/ || nad < nalt+1) {
        print $1,$2,$3,$4,"NA","NA","NA"; next
    }
    if ($3 == "C") c+=depth[1]
    if ($3 == "G") g+=depth[1]
    if ($3 == "T") t+=depth[1]
    for (i=1; i<=nalt; i++) {
        if (depth[i+1] !~ /^[0-9]+$/) continue
        if (alt[i] == "C") c+=depth[i+1]
        if (alt[i] == "G") g+=depth[i+1]
        if (alt[i] == "T") t+=depth[i+1]
    }
    print $1,$2,$3,$4,c,g,t
}' > "$outPathM/call_var_all.txt"
