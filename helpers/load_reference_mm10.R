# ============================================================
## helper: load reference mm10 ()
# Purpose:
# load ref data from ref dir and prepare for use in multi workflows
# Input:
#   UCSC/mm10_refGene_tx.bed
#   UCSC/rmsk_mm10_autosome_TEclass_gr.rds
#   UCSC/cpg_features_mm10_gr.rds
#   Fantom5/F5.mm10.enhancers.gr.rds

# Output:
#   list of GRanges: gene parts ("exons", "introns", "promoters", "TSSes")  
#   GRanges with/witout classes:
    ## TE: "LTR","LINE","SINE","DNA"
    ## LTR: subset from TE, and keep major family only ("ERVK","ERV1","ERVL","ERVL-MaLR")
    ## CpG: CGI, shores, shelf, opensea
    ## Enhancer
# ============================================================


load_reference_mm10 <- function(ref_dir) {
  
  library(genomation)
  library(GenomicRanges)
  library(GenomeInfoDb)
  
  #---- gene parts ----
  gene_parts <- readTranscriptFeatures(
    file.path(ref_dir, "UCSC/mm10_refGene_tx.bed"),
    up.flank = 2000,
    down.flank = 2000
  )
  # keep autosomes only
  autosomes <- paste0("chr", 1:19)
  gene_parts <- lapply(gene_parts, function(gr) {
    keepSeqlevels(
      gr,
      intersect(seqlevels(gr), autosomes),
      pruning.mode = "coarse"
    )
  })
  gene_parts <- GRangesList(gene_parts)
  
  #---- TE ----
  ## the .rds has been buildt only for major TE classes: "LTR","LINE","SINE","DNA"
  te_ref <- readRDS(file.path(ref_dir, "UCSC/rmsk_mm10_autosome_TEclass_gr.rds"))
  te_gr  <- te_ref$granges
 

  #---- LTR ----
  # subset LTR
  ltr_gr <- te_gr[te_gr$repClass == "LTR"]
  # keep only major LTR families 
  ltr_gr <- ltr_gr[ltr_gr$repFamily %in% c("ERVK","ERV1","ERVL","ERVL-MaLR")]
  
  #---- CpG ----
  cpg_ref <- readRDS(file.path(ref_dir, "UCSC/cpg_features_mm10_gr.rds"))
  cpg_gr  <- cpg_ref$cpg_gr
  
  #---- Enhancers ----
  enhancer_gr <- readRDS(file.path(ref_dir, "Fantom5/F5.mm10.enhancers.gr.rds"))
  
  return(list(
    gene_parts = gene_parts,
    te_gr = te_gr,
    ltr_gr = ltr_gr,
    cpg_gr = cpg_gr,
    enhancer_gr = enhancer_gr
  ))
}

# use
# ref_dir <- params$ref_dir
# source(file.path(params$pipeline_dir, "R/helpers/load_reference_mm10.R"))
# ref <- load_reference_mm10(ref_dir)

# gene_parts  <- ref$gene_parts
# te_gr       <- ref$te_gr
# ltr_gr      <- ref$ltr_gr
# cpg_gr      <- ref$cpg_gr
# enhancer_gr <- ref$enhancer_gr

