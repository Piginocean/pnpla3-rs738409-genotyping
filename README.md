# PNPLA3 rs738409 genotype calling from RNA-seq

Code to infer the **PNPLA3 rs738409 (I148M)** genotype (chr22:43928847, GRCh38, forward strand; **C** = reference, **G** = risk allele) directly from aligned RNA-seq reads, and to reproduce **Supplementary Figure S1** of the associated manuscript.

Datasets (NCBI BioProject): **Dataset 1 = PRJNA512027**, **Dataset 2 = PRJNA558102** (two MASLD cohorts).

> Citation: in preparation

## Supplementary Figure S1

Allelic distribution and sequencing coverage of PNPLA3 rs738409 genotype classification in two MASLD cohorts.

- **(A, B)** Read depth at rs738409 by genotype (CC, CG, GG) in Dataset 1 (A) and Dataset 2 (B). Bars: mean; error bars: SEM.
- **(C, D)** Distribution of G-allele percentage by genotype in Dataset 1 (C) and Dataset 2 (D). Violin width: estimated density; embedded boxplot: median and IQR.

## Workflow

| Step | Script | Tool |
|---|---|---|
| 0. Download | `scripts/01_download.sh` | `fastq-dump --gzip --split-3` (SRA Toolkit) |
| 1. QC | `scripts/02_qc.sh` | FastQC |
| 2. Trimming | `scripts/03_trim.sh` | Trimmomatic 0.38 (`ILLUMINACLIP:adapter.fa:2:30:10 LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36`) |
| 3. Alignment | `scripts/04_align.sh` | STAR (GRCh38, sorted BAM) |
| 4. Allele counts | `scripts/05_count_alleles.sh` (+ `submit_all_slurm.sh`) | bcftools 1.9 `mpileup -a FORMAT/AD` |
| 5. Genotype assignment | `scripts/06_call_genotypes.R` | R |
| 6. Figure | `scripts/07_plot_supp_fig1.R` | R (ggplot2, patchwork) |

### Quick start

```bash
conda env create -f environment.yml && conda activate pnpla3-genotyping
cp config/config.example.sh config/config.sh   # edit paths
source config/config.sh

sample=SRR0000000 bash scripts/01_download.sh $sample
sample=SRR0000000 bash scripts/03_trim.sh
sample=SRR0000000 bash scripts/04_align.sh
sample=SRR0000000 bash scripts/05_count_alleles.sh      # or: bash scripts/submit_all_slurm.sh

Rscript scripts/06_call_genotypes.R $PROJECT_ROOT PRJNA512027 results/ds1.genotypes.tsv
Rscript scripts/06_call_genotypes.R $PROJECT_ROOT PRJNA558102 results/ds2.genotypes.tsv
Rscript scripts/07_plot_supp_fig1.R results/ds1.genotypes.tsv results/ds2.genotypes.tsv results/Supp_Fig_S1
```

(Run steps 0-4 per sample; the two datasets should be processed in separate project roots.)

## Method: genotype calling

Allele-supporting reads at rs738409 are counted from the sorted STAR BAM with `bcftools mpileup -d 50000 -a FORMAT/AD` (reference-only sites retained; no variant filter). `05_count_alleles.sh` outputs `C_reads`, `G_reads`, `T_reads` per sample.

- `WT_reads = C + T`. A T at this position does not change the amino acid, so T reads are counted as wild-type.
- `depth = C + G + T` (reads at the locus, used for panels A-B)
- `G_pct = 100 × G / depth`
- **CC**: ≥ 90 % of reads are wild-type (C or T)
- **GG**: ≥ 90 % of reads are G
- **CG**: neither reaches 90 %, with read support for both wild-type and G alleles (allelic imbalance tolerated)

**Parameters not stated in the manuscript** (`min_depth = 10`, `min_minor_reads = 2`) are defaults in `06_call_genotypes.R` and are configurable on the command line. **Set these to the values you actually used before publishing.**

One sample in Dataset 1 was excluded because data were unavailable; no samples were excluded from Dataset 2.

## Data availability

Raw reads are public from SRA under the BioProjects above. No raw reads, BAMs, or participant-level data are stored here. `results/example/` holds a toy table showing the expected format of the genotype file.

## Notes

- `05_count_alleles.sh` has cluster-specific `#SBATCH` and `module load` lines; adjust for your system.
- `submit_all_slurm.sh` replaces an earlier PBS/`qsub` submitter that did not match the SLURM directives.
- If your reference names contigs without `chr`, set `REGION="22:43928847-43928847"`.

## License

MIT (see `LICENSE`). Replace the copyright holder before publishing.
