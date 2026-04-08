#!/bin/bash
# 06_get_risk_alleles.sh: get the risk alleles needed for the MR

# Load all variables, functions, and modules
  source "$(dirname "$0")/00_config.sh"
  
# Define risk alleles
  Rscript "${d_scripts}/find_risk_alleles.R" \
    --ruth_table "${wd}/ruth2021suppltables.xlsx" \
    --p_bim "${plink_merged}.bim" \
    --out_snps "${wd}/snps_to_extract.txt" \
    --out_risk "${wd}/risk_alleles.txt"

# Get risk alleles
  module switch PLINK PLINK/1.9b_6.21-x86_64
  
  plink --bfile "$plink_merged" \
        --extract "${wd}/snps_to_extract.txt" \
        --a1-allele "${wd}/risk_alleles.txt" \
        --freq \
        --recode A \
        --out "${wd}/prs_counts"
