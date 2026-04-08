#!/usr/bin/env Rscript
# fix_bim.R: fix incorrect column

# Packages
  library(data.table)
  setDTthreads(2)

# Arguments
  args <- commandArgs(trailingOnly=TRUE)
  p_bim <- args[[1]]
  p_ss <- args[[2]]

# Main
  bim <- fread(p_bim)
  ss <- fread(p_ss)
  
  ss[, ref1 := paste0(CHR, ":", BP, ":", A1, ":", A2)]
  ss[, ref2 := paste0(CHR, ":", BP, ":", A2, ":", A1)]
  
  new_snp <- bim$V2
  
  ref1 <- match(bim$V2, ss$ref1)
  if (length(ref1) > 0) new_snp[!is.na(ref1)] <- ss$SNP[na.omit(ref1)]
  
  ref2 <- match(bim$V2, ss$ref2)
  if (length(ref2) > 0) new_snp[!is.na(ref2)] <- ss$SNP[na.omit(ref2)]
  
  bim$V2 <- new_snp
  
  fwrite(bim, p_bim, quote = FALSE, row.names = FALSE, sep = "\t", col.names = FALSE)
