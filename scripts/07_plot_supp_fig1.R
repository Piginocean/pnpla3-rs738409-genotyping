#!/usr/bin/env Rscript
# Supplementary Figure S1 (A-D).
# Usage: Rscript scripts/07_plot_supp_fig1.R ds1.genotypes.tsv ds2.genotypes.tsv results/Supp_Fig_S1
suppressPackageStartupMessages({library(tidyverse); library(patchwork)})
a <- commandArgs(trailingOnly = TRUE)
d1 <- read_tsv(a[1], show_col_types = FALSE) |> mutate(ds = "Dataset 1\n(PRJNA512027)")
d2 <- read_tsv(a[2], show_col_types = FALSE) |> mutate(ds = "Dataset 2\n(PRJNA558102)")
prefix <- a[3]

lv  <- c("CC", "CG", "GG")
cols <- c(CC = "#C5C77B", CG = "#85AEE0", GG = "#E9AF8A")
prep <- function(d) d |> filter(!is.na(genotype)) |> mutate(genotype = factor(genotype, lv))

th <- theme_classic(base_size = 11) +
  theme(plot.title = element_text(hjust = 0.5), legend.position = "none")

bar_panel <- function(d) {
  s <- prep(d) |> group_by(ds, genotype) |>
    summarise(m = mean(depth), sem = sd(depth) / sqrt(n()), .groups = "drop")
  ggplot(s, aes(genotype, m, fill = genotype)) +
    geom_col(width = 0.6, colour = "black", linewidth = 0.3) +
    geom_errorbar(aes(ymin = m - sem, ymax = m + sem), width = 0.2) +
    scale_fill_manual(values = cols) + scale_y_continuous(expand = c(0, 0)) +
    labs(title = unique(s$ds), x = "PNPLA3 genotype", y = "Read depth") + th
}
vio_panel <- function(d) {
  p <- prep(d)
  ggplot(p, aes(genotype, G_pct, fill = genotype)) +
    geom_violin(colour = "black", linewidth = 0.3, scale = "width") +
    geom_boxplot(width = 0.12, outlier.shape = NA, linewidth = 0.4) +
    scale_fill_manual(values = cols) +
    labs(title = unique(p$ds), x = "PNPLA3 genotype", y = "G allele (%)") + th
}

fig <- (bar_panel(d1) | bar_panel(d2)) / (vio_panel(d1) | vio_panel(d2)) +
  plot_annotation(tag_levels = "A")
ggsave(paste0(prefix, ".pdf"), fig, width = 8, height = 8)
ggsave(paste0(prefix, ".png"), fig, width = 8, height = 8, dpi = 300)
