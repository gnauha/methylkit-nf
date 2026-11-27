args <- commandArgs(trailingOnly = TRUE)
unite_file    <- args[1]
keep_idx_file <- args[2]
out_file      <- args[3]
mode          <- args[4]
valid_chr_str <- if (length(args) >= 5) args[5] else NULL

library(methylKit)
library(Rsamtools)

cat("select_helper: loading RDS\n")
meth     <- readRDS(unite_file)
keep_idx <- if (keep_idx_file == "NULL") NULL else readRDS(keep_idx_file)
cat("select_helper: class:", class(meth), "\n")
cat("select_helper: keep_idx:", if (is.null(keep_idx)) "ALL" else length(keep_idx), "\n")

# read tabix chromosome by chromosome - avoids fread.gzipped corruption
tbx      <- TabixFile(meth@dbpath)
seqs     <- seqnamesTabix(tbx)
valid_chr <- if (!is.null(valid_chr_str)) strsplit(valid_chr_str, ",")[[1]] else c(as.character(1:19), "X", "Y")
seqs     <- seqs[seqs %in% valid_chr]
cat("select_helper: reading", length(seqs), "chromosomes\n")

# compute offsets using ALL chromosomes (including MT) to match keep_idx
all_seqs  <- seqnamesTabix(tbx)
chr_sizes_all <- sapply(all_seqs, function(s) {
  rows <- scanTabix(tbx, param=GRanges(s, IRanges(1, 536870912)))
  length(rows[[1]])
})
chr_offsets_all <- c(0, cumsum(chr_sizes_all))
names(chr_offsets_all) <- c(all_seqs, "end")

chunk_list <- list()
for (i in seq_along(all_seqs)) {
  s         <- all_seqs[i]
  start_idx <- chr_offsets_all[i] + 1
  end_idx   <- chr_offsets_all[i+1]
  
  if (!s %in% valid_chr) next
  
  if (is.null(keep_idx)) {
    local_keep <- seq_len(end_idx - start_idx + 1)  # keep all rows
  } else {
    local_keep <- keep_idx[keep_idx >= start_idx & keep_idx <= end_idx] - chr_offsets_all[i]
  }
  
  if (length(local_keep) == 0) next
  
  raw_rows <- scanTabix(tbx, param=GRanges(s, IRanges(1, 536870912)))[[1]]
  df_chr <- data.table::fread(text = paste(raw_rows, collapse="\n"), header = FALSE, fill = TRUE)
  df_keep <- df_chr[local_keep, ]
  chunk_list[[s]] <- df_keep
  cat("select_helper: chr", s, "kept", nrow(df_keep), "rows\n")
}


# combine all chromosomes
df_all <- as.data.frame(do.call(rbind, chunk_list))
cat("select_helper: total rows:", nrow(df_all), "\n")
cat("select_helper: ncol:", ncol(df_all), "\n")

# get correct column names from a small select
sub_names <- getData(methylKit::select(meth, 1L))
colnames(df_all) <- colnames(sub_names)
cat("select_helper: colnames set\n")

# construct methylBase object
meth_filtered <- new("methylBase",
  df_all,
  sample.ids     = meth@sample.ids,
  assembly       = meth@assembly,
  context        = meth@context,
  treatment      = meth@treatment,
  coverage.index = meth@coverage.index,
  numCs.index    = meth@numCs.index,
  numTs.index    = meth@numTs.index,
  destranded     = meth@destranded,
  resolution     = meth@resolution
)

saveRDS(meth_filtered, out_file)
cat("select_helper: saved to", out_file, "\n")
