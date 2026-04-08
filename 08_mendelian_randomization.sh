#!/bin/bash
# 08_mendelian_randomization.sh: run the MR

# Load all variables, functions, and modules
  source "$(dirname "$0")/00_config.sh"
  
# Run
  Rscript "${d_scripts}/run_mr.R" \
    --ruth_table "${wd}/ruth2021suppltables.xlsx" \
    --risk_allele_regressions "${wd}/risk_allele_regressions.xlsx" \ 
    --out_table "${wd}/mr_table.xlsx" \
    --out_figure "${wd}/mr_figure.png"
