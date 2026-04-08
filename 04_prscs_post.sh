#!/bin/bash
# 04_prscs.sh: combine prscs scores and use plink to get final scores

# Load all variables, functions, and modules
  source "$(dirname "$0")/00_config.sh"
  
# Run
  cat "${d_out}/_pst_eff_a1_b0.5_phiauto_chr1.txt" > "${d_out}/all_pst_eff_a1_b0.5_phiauto_new.txt"
  
  for i in "$(seq 2 22)" ; do
    cat "${d_out}/_pst_eff_a1_b0.5_phiauto_chr${i}.txt" >> "${d_out}/all_pst_eff_a1_b0.5_phiauto_new.txt"
  done
  
  plink2 \
    --bfile "$plink_merged" \
    --score "${d_out}/all_pst_eff_a1_b0.5_phiauto_new.txt" 2 4 6 no-mean-imputation \
    --out "${d_out}/prscs_final_2025"
    
  # organize data
  Rscript "${d_scripts}/create_final_data.R" \
    "${d_out}/prscs_final_2025.sscore" \
    "${wd}/PCs/ibs-plot3.mds" \
    "${d_out}/final_dataset_2025.txt"