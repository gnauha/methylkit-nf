# config_libraries.R
# purpose: centralize package loading for all workflows

## ---- CRAN packages ----
cran_pkgs <- c(
  "tidyverse",     # data manipulation + ggplot2
  "matrixStats",   # fast row/column statistics
  "RColorBrewer",  # palettes
  "yaml",          # workflow parameters
  "ggrepel"        # ggplot extension
)

## ---- Bioconductor packages ----
bioc_pkgs <- c(
  "methylKit",        # core methylation analysis
  "GenomicRanges",    # genomic intervals
  "GenomicFeatures",  # TxDb / feature models
  "rtracklayer",      # BED / GTF import-export
  "genomation",       #annotation
  "GenomeInfoDb"      # chr clean
)

## ---- helper: load packages quietly ----
load_packages <- function(pkgs) {
  for (pkg in pkgs) {
    suppressPackageStartupMessages(
      library(pkg, character.only = TRUE)
    )
  }
}

## ---- load all packages ----
load_packages(cran_pkgs)
load_packages(bioc_pkgs)
