#!/usr/bin/env Rscript
# Assign PNPLA3 rs738409 genotypes (CC / CG / GG) from per-sample allele counts.
#
# Usage:
#   Rscript scripts/06_call_genotypes.R <project_root> <dataset_label> <out.tsv> \
#           [min_depth=10] [hom_threshold=0.90] [min_minor_reads=2]
#
# Reads <project_root>/output/<sample>/MutCalling/call_var_all.txt for every sample.
#
# Rules (see README):
#   WT_reads = C + T   (a T at this position does not change the amino acid,
#                       so T reads are counted as wild-type)
#   depth    = C + G + T
#   G_pct    = 100 * G / depth
#   CC : WT fraction (C+T)/depth >= hom_threshold
#   GG : G fraction            >= hom_threshold
#   CG : otherwise, provided both WT and G have >= min_minor_reads reads
#   NA : depth < min_depth, missing counts, or insufficient minor-allele support
# min_depth and min_minor_reads are NOT specified in the manuscript; set them to
# the values you actually used.
suppressPackageStartupMessages(library(tidyverse))
a <- commandArgs(trailingOnly = TRUE)
root <- a[1]; dataset <- a[2]; out <- a[3]
min_depth <- as.numeric(ifelse(length(a) >= 4, a[4], 10))
hom_thr   <- as.numeric(ifelse(length(a) >= 5, a[5], 0.90))
min_minor <- as.numeric(ifelse(length(a) >= 6, a[6], 2))

files <- Sys.glob(file.path(root, "output", "*", "MutCalling", "call_var_all.txt"))
stopifnot(length(files) > 0)

df <- map_dfr(files, function(f) {
  sample <- basename(dirname(dirname(f)))
  read_tsv(f, col_types = cols(.default = "c"), show_col_types = FALSE) |>
    mutate(sample = sample)
}) |>
  mutate(across(c(C_reads, G_reads, T_reads), as.numeric)) |>
  mutate(
    WT_reads = C_reads + T_reads,
    depth    = C_reads + G_reads + T_reads,
    G_pct    = 100 * G_reads / depth,
    genotype = case_when(
      is.na(depth) | depth < min_depth | depth == 0 ~ NA_character_,
      WT_reads / depth >= hom_thr ~ "CC",
      G_reads  / depth >= hom_thr ~ "GG",
      WT_reads >= min_minor & G_reads >= min_minor ~ "CG",
      TRUE ~ NA_character_),
    dataset = dataset) |>
  select(dataset, sample, CHROM, POS, C_reads, G_reads, T_reads,
         WT_reads, depth, G_pct, genotype)

write_tsv(df, out)
message("Samples: ", nrow(df), " | unassigned: ", sum(is.na(df$genotype)))
print(table(df$genotype, useNA = "ifany"))
