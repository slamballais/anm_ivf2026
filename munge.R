#!/usr/bin/env Rscript
# munge.R: prepare summary stats for prscs

# Packages
  library(data.table)
  setDTthreads(4)

# Arguments
  args <- commandArgs(trailingOnly=TRUE)
  p_raw <- args[[1]]
  p_temp <- args[[2]]
  p_munged <- args[[3]]
  p_clean <- args[[4]]
  p_ss_bim_fix <- args[[5]]

# Main
  dd <- fread(p_raw)
  
  dd[, Pval := as.numeric(Pval)]
  dd[, A1 := toupper(Effect_Allele)]
  dd[, A2 := toupper(Other_Allele)]
  
  dd[, Effect_Allele := NULL]
  dd[, Other_Allele := NULL]
  
  fwrite(dd, p_temp, quote = FALSE, sep = "\t", row.names = FALSE)
  
  test <- MungeSumstats::format_sumstats(p_temp, 
                                         ref_genome="GRCh37", 
                                         save_path = p_munged,
                                         nThread = 8,
                                         force_new = TRUE
                                         )
  
  ss <- fread(p_munged)
  ss[, BP := trimws(format(BP, scientific = FALSE))] # there are a couple of e+00 in there
  class(ss) <- "data.frame"
  
  ss2 <- ss[, c("SNP", "A1", "A2", "BETA", "SE")]
  fwrite(ss2, p_clean, quote = FALSE, row.names = FALSE, sep = "\t")
  
  ss3 <- ss[, c("CHR", "BP", "SNP", "A1", "A2", "BETA", "P")]
  fwrite(ss3, p_ss_bim_fix, quote = FALSE, row.names = FALSE, sep = "\t")
  
  # Save $p_anm_clean_unzip
  p_clean_unzip <- sub("\\.gz$", "", p_clean)
  fwrite(ss2, p_clean_unzip, quote = FALSE, row.names = FALSE, sep = "\t")