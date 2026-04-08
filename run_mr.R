#!/usr/bin/env Rscript
# find_risk_alleles.R: code to run the two-sample MR

# Arguments
  library(optparse)
  option_list <- list(
    make_option("--ruth_table", type = "character", help = "path to .xlsx with ruth suppl tables"),
    make_option("--risk_allele_regressions", type = "character", help = "path to .xlsx with regressions for risk alleles -> outcome"),
    make_option("--out_table", type = "character", help = "path to .xlsx to store output"),
    make_option("--out_figure", type = "character", help = "path to .png to store plot"),
  )
  opt <- parse_args(OptionParser(option_list = option_list))
  attach(opt)

# Packages
  library(TwoSampleMR)
  library(data.table)
  library(magrittr)
  library(openxlsx)
  setDTthreads(2)

# Main

  # Prepare data
  supp <- read.xlsx(ruth_table, sheet = "ST2", startRow=6) %>%
    as.data.table()
  persnp <- read.xlsx(risk_allele_regressions, sheet = "beta en SE")
  persnpincluded <- read.xlsx(risk_allele_regressions, sheet = "included", colNames = FALSE)[[1]]
  persnpmaf <- read.xlsx(risk_allele_regressions, sheet = "2prs_snp")
  persnpmaf <- subset(persnpmaf, IID %in% persnpincluded)[, -(1:6)]
  
  temp <- data.frame(
    snp =  gsub(".", ":", fixed = TRUE, sub("X", "", names(persnp)))[-1], 
    beta = unlist(unname(persnp[1, -1, drop=T])), 
    se =   unlist(unname(persnp[2, -1, drop=T])),
    p =    unlist(unname(persnp[3, -1, drop=T])),
    eaf =  colSums(persnpmaf) / (nrow(persnpmaf) * 2)
  )
  temp$marker <- sub("(.*)_(.*)", "\\1", temp$snp)
  
  supp[, marker1 := paste(Chr, `Pos.(b37)`, Effect.Allele, Other.Allele, sep = ":")]
  supp[, marker2 := paste(Chr, `Pos.(b37)`, Other.Allele, Effect.Allele, sep = ":")]
  
  m1 <- match(temp$marker, supp$SNP)
  m2 <- match(temp$marker, supp$marker1)
  m3 <- match(temp$marker, supp$marker2)
  
  mm <- rep(NA, nrow(temp))
  mm[!is.na(m1)] <- m1[!is.na(m1)]
  mm[!is.na(m2)] <- m2[!is.na(m2)]
  mm[!is.na(m3)] <- m3[!is.na(m3)]
  
  data_in <- supp[mm, 1:9]
  names(data_in) <- c("snp", "chr", "pos", "ea", "oa", "eaf", "beta_exp", "se_exp", "p_exp")
  
  data_in$beta_out <- temp$beta
  data_in$se_out <- temp$se
  data_in$p_out <- temp$p
  data_in$eaf_out <- temp$eaf
  data_in$p_exp <- as.numeric(data_in$p_exp)
  
  class(data_in) <- "data.frame"
  data_in2 <- subset(data_in, eaf_out > 0.01)
  
  ##
  data_exp <- format_data(
      dat = data_in2,
      type = "exposure",
      snp_col = "snp",
      beta_col = "beta_exp",
      se_col = "se_exp",
      pval_col = "p_exp",
      effect_allele_col = "ea",
      other_allele_col = "oa"
  )
  
  data_out <- format_data(
      dat = data_in2,
      type = "outcome",
      snp_col = "snp",
      beta_col = "beta_out",
      se_col = "se_out",
      pval_col = "p_out",
      effect_allele_col = "ea",
      other_allele_col = "oa"
  )
  
  dat <- harmonise_data(
      exposure_dat = data_exp,
      outcome_dat = data_out, 
      action = 2
  )
  
  mr_results <- mr(dat, method_list = c("mr_ivw", "mr_egger_regression", "mr_weighted_median"))
  pleio_results <- mr_pleiotropy_test(dat)
  
  png(out_figure, res = 300, width = 2000, height = 2000, type = "cairo-png" )
  mr_scatter_plot(mr_results, dat)[[1]]
  dev.off()
  
  suppltab <- data_in2[, c("snp", "chr", "pos", "ea", "oa", 
                           "eaf", "beta_exp", "se_exp", "p_exp", 
                           "eaf_out", "beta_out", "se_out", "p_out")]
  suppltab[c(6:8, 10:12)] <- round(suppltab[c(6:8, 10:12)], 3)
  
  names(suppltab) <- c("SNP", "Chromosome", "Position", "Effect allele", "Other allele",
                       "Effect allele frequency (ANM GWAS)", "Beta (ANM GWAS)", "Standard error (ANM GWAS)", "P-value (ANM GWAS)",
                       "Effect allele frequency (Study, oocytes)", "Beta (Study, oocytes)", "Standard error (Study, oocytes)", "P-value (Study, oocytes)")
  write.xlsx(suppltab, out_table)