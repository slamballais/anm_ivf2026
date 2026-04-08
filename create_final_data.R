#!/usr/bin/env Rscript
# create_final_data.R: create dataset needed for the SPSS regressions

# Packages
  library(data.table)
  setDTthreads(4)

# Arguments
  args <- commandArgs(trailingOnly=TRUE)
  p_prscs <- args[[1]]
  p_pcs <- args[[2]]
  p_out <- args[[3]]

# Main
  prscs <- read.table(p_prscs)
  pcs <- read.table(p_pcs, header = TRUE)
  noneur <- fread("/path/to/exclude_samples.txt")[[1]]

  out <- merge(prscs[, c(2, 5)],
               pcs[, -c(1, 3)],
               by.x = "V2", by.y = "IID")
               
  out$eur <- !(out$V2 %in% noneur)
  
  names(out)[1] <- "ID"
  names(out)[2] <- "PRSCS"
  
  write.table(out, p_out, quote = FALSE, sep = "\t", row.names = FALSE)

