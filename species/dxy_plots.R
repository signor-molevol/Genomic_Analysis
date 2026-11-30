## ---------------------------------------------------------------------------
## dxy within candidate genes
##   Inputs : dxy_windows.tsv  (CHROM, WIN_START, WIN_END, N_SNPS, DXY, GROUP,
##                              emp_p, outlier)
##            genes_to.bed     (chrom, start, end, gene; no header)
##   Outputs: dxy_genes_summary.png/.pdf  - dxy of every window in each gene vs.
##                                           the genome-wide background
##            gene_plots/<GENE>.pdf       - dxy along each gene +/- flanks
##            dxy_genes_windows.tsv       - windows overlapping each gene
##            dxy_genes_summary.tsv       - per-gene summary table
## ---------------------------------------------------------------------------

# install.packages(c("data.table", "ggplot2"))
library(data.table)
library(ggplot2)

dxy_file   <- "dxy_windows.tsv"
bed_file   <- "genes_to.bed"
flank      <- 20000          # bp shown either side of each gene in the track plot
chrom_order <- c("X", "2L", "2R", "3L", "3R")

## ---- Read data ---------------------------------------------------------------
dxy <- fread(dxy_file)
dxy[, outlier := as.logical(outlier)]

genes <- fread(bed_file, header = FALSE, col.names = c("CHROM", "START", "END", "GENE"))
genes[, START := START + 1L]                 # BED is 0-based; windows are 1-based
genes[, CHROM := as.character(CHROM)]
dxy[,   CHROM := as.character(CHROM)]

## ---- Windows overlapping each gene ---------------------------------------------
setkey(genes, CHROM, START, END)
win <- copy(dxy)[, `:=`(s = WIN_START, e = WIN_END)]
setkey(win, CHROM, s, e)
in_gene <- foverlaps(genes, win, by.x = c("CHROM", "START", "END"),
                     by.y = c("CHROM", "s", "e"), nomatch = NULL)
in_gene[, c("s", "e") := NULL]

missing <- setdiff(genes$GENE, in_gene$GENE)
if (length(missing)) message("No dxy windows overlap: ", paste(missing, collapse = ", "))

## ---- Genome-wide background (separately for X and autosomes) --------------------
bg <- dxy[, .(median = median(DXY, na.rm = TRUE),
              q95    = quantile(DXY, 0.95, na.rm = TRUE)), by = GROUP]

## ---- Per-gene summary ----------------------------------------------------------
summ <- in_gene[, .(n_windows   = .N,
                    mean_dxy    = mean(DXY, na.rm = TRUE),
                    median_dxy  = median(DXY, na.rm = TRUE),
                    max_dxy     = max(DXY, na.rm = TRUE),
                    n_outliers  = sum(outlier, na.rm = TRUE),
                    min_emp_p   = min(emp_p, na.rm = TRUE)),
                by = .(GENE, CHROM, GROUP, START, END)]
summ <- merge(summ, bg[, .(GROUP, bg_median = median)], by = "GROUP")
summ[, rel_to_bg := median_dxy / bg_median]

# Order genes by chromosome, then position
summ[, CHROM := factor(CHROM, levels = chrom_order)]
setorder(summ, CHROM, START)
gene_levels <- summ$GENE
in_gene[, GENE  := factor(GENE, levels = gene_levels)]
in_gene[, CHROM := factor(CHROM, levels = chrom_order)]
summ[,    GENE  := factor(GENE, levels = gene_levels)]

fwrite(in_gene[order(GENE, WIN_START)], "dxy_genes_windows.tsv", sep = "\t")
fwrite(summ, "dxy_genes_summary.tsv", sep = "\t")

## ---- Plot 1: dxy of windows in each gene vs. background -------------------------
bg_plot <- merge(unique(in_gene[, .(CHROM, GROUP)]), bg, by = "GROUP")

p1 <- ggplot(in_gene, aes(x = GENE, y = DXY)) +
  geom_hline(data = bg_plot, aes(yintercept = median),
             linetype = "dashed", colour = "grey40") +
  geom_hline(data = bg_plot, aes(yintercept = q95),
             linetype = "dotted", colour = "firebrick") +
  geom_boxplot(outlier.shape = NA, fill = "grey92", colour = "grey55", width = 0.6) +
  geom_jitter(aes(colour = outlier), width = 0.15, height = 0, size = 1.6, alpha = 0.8) +
  scale_colour_manual(values = c(`FALSE` = "grey25", `TRUE` = "firebrick"),
                      labels = c("Not outlier", "Outlier window"), name = NULL) +
  facet_grid(. ~ CHROM, scales = "free_x", space = "free_x") +
  labs(x = NULL, y = expression(italic(d)[XY]),
       caption = "Dashed: genome-wide median; dotted: 95th percentile (X and autosomes separately)") +
  theme_bw(base_size = 12) +
  theme(axis.text.x = element_text(angle = 60, hjust = 1, face = "italic"),
        strip.background = element_rect(fill = "grey90"),
        panel.grid.major.x = element_blank(),
        legend.position = "top")

ggsave("dxy_genes_summary.png", p1, width = 14, height = 5.5, dpi = 300)
ggsave("dxy_genes_summary.pdf", p1, width = 14, height = 5.5)

## ---- Plot 2: dxy along each gene with flanking sequence ---------------------------
genes_f <- copy(genes)[, `:=`(fs = pmax(1L, START - flank), fe = END + flank)]
setkey(genes_f, CHROM, fs, fe)
tracks <- foverlaps(genes_f, win, by.x = c("CHROM", "fs", "fe"),
                    by.y = c("CHROM", "s", "e"), nomatch = NULL)
tracks[, mid := (WIN_START + WIN_END) / 2 / 1e6]
tracks <- merge(tracks, bg[, .(GROUP, q95)], by = "GROUP")
tracks[, GENE := factor(GENE, levels = gene_levels)]
gene_box <- genes[GENE %in% gene_levels][, GENE := factor(GENE, levels = gene_levels)]

out_dir <- "gene_plots"                    # one PDF per gene goes here
dir.create(out_dir, showWarnings = FALSE)

for (g in gene_levels) {
  d  <- tracks[GENE == g]
  gb <- gene_box[GENE == g]
  p2 <- ggplot(d, aes(mid, DXY)) +
    geom_rect(data = gb, inherit.aes = FALSE,
              aes(xmin = START / 1e6, xmax = END / 1e6, ymin = -Inf, ymax = Inf),
              fill = "steelblue", alpha = 0.15) +
    geom_hline(aes(yintercept = q95), linetype = "dotted", colour = "firebrick") +
    geom_line(colour = "grey50", linewidth = 0.4) +
    geom_point(aes(colour = outlier), size = 1.8) +
    scale_colour_manual(values = c(`FALSE` = "grey25", `TRUE` = "firebrick"),
                        labels = c(`FALSE` = "Not outlier", `TRUE` = "Outlier window"),
                        name = NULL, drop = FALSE) +
    labs(title = g,
         subtitle = sprintf("%s:%s-%s", gb$CHROM, format(gb$START, big.mark = ","),
                            format(gb$END, big.mark = ",")),
         x = sprintf("Position on %s (Mb)", gb$CHROM), y = expression(italic(d)[XY]),
         caption = sprintf("Shaded: gene body; +/- %d kb flanks; dotted: 95th percentile",
                           flank / 1000)) +
    theme_bw(base_size = 12) +
    theme(plot.title = element_text(face = "italic"),
          legend.position = "top")

  # Gene names are used as-is; characters not allowed in file names become "_"
  fname <- file.path(out_dir, paste0(gsub("[^A-Za-z0-9._-]", "_", g), ".pdf"))
  ggsave(fname, p2, width = 7, height = 4)
}
message("Saved ", length(gene_levels), " gene plots to ", out_dir, "/")
