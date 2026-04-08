#!/usr/bin/env Rscript
# find_risk_alleles.R: code to get the risk alleles from Ruth et al 2021 from our data

# Arguments
  library(optparse)
  option_list <- list(
    make_option("--ruth_table", type = "character", help = "path to .xlsx with ruth suppl tables"),
    make_option("--p_bim", type = "character", help = "path to .bim"),
    make_option("--out_snps", type = "character", help = "path to .txt with snps to extract"),
    make_option("--out_risk", type = "character", help = "path to .txt with risk alleles")
  )
  opt <- parse_args(OptionParser(option_list = option_list))
  attach(opt)

# Packages
  library(data.table)
  library(magrittr)
  library(openxlsx)
  setDTthreads(2)

# Main

  # Get suppl table
  supp <- read.xlsx(ruth_table, sheet = "ST2", startRow=6)[, c("SNP", "Chr", "Pos.(b37)", "Effect.Allele", "Other.Allele")] %>%
    as.data.table()
  names(supp) <- c("SNP", "CHR", "POS", "EA", "OA")
  supp[, marker1 := paste(CHR, POS, EA, OA, sep = ":")]
  supp[, marker2 := paste(CHR, POS, OA, EA, sep = ":")]

  # Get bim
  bim <- fread(p_bim)

  # Find overlap
  matches_m1 <- supp[supp$marker1 %in% bim$V2, ]
  matches_m1$ID_in_bim <- matches_m1$marker1
  
  matches_m2 <- supp[supp$marker2 %in% bim$V2, ]
  matches_m2$ID_in_bim <- matches_m2$marker2
  
  matches_m3 <- supp[supp$SNP %in% bim$V2, ]
  matches_m3$ID_in_bim <- matches_m3$SNP
  
  target_snps <- rbind(matches_m1, matches_m2, matches_m3)
  
  # Save
  write.table(target_snps$ID_in_bim, 
              out_snps, 
              quote = FALSE, row.names = FALSE, col.names = FALSE)
  
  write.table(target_snps[, c("ID_in_bim", "EA")], 
              out_risk, 
              quote = FALSE, row.names = FALSE, col.names = FALSE, sep = "\t")