#!/bin/bash
# 02_plink.sh: convert data to plink and fix bim

# Load all variables, functions, and modules
  source "$(dirname "$0")/00_config.sh"
  
# filter R2 < 0.3 and make bed (all chr)
  for i in "$(seq 1 22)" ; do
    bcftools filter -e 'R2<=0.3' "${d_imp}/RiSPONS_Chr${i}.dose.vcf.gz" > "${wd}/temp.vcf${i}"
    plink2 \
      --vcf "${wd}/temp.vcf${i}" \
      --make-bed \
      --threads 4 \
      --out "${plink_base}${i}"
  done

# combine chr
  echo "${plink_base}2" > "$merge_list"
  for chr in "$(seq 3 22)" ; do
    echo "${plink_base}${chr}" >> "$merge_list"
  done

  module switch PLINK PLINK/1.9b_6.21-x86_64

  plink \
    --bfile "${plink_base}1" \
    --merge-list "$merge_list" \
    --make-bed \
    --threads 4 \
    --out "$plink_merged"

  for i in {1..22}; do
    rm -f "${plink_base}${i}.bed" "${plink_base}${i}.bim" "${plink_base}${i}.fam"
  done

# fix bim
  Rscript "${d_scripts}/fix_bim.R" "${plink_merged}.bim" "$p_anm_for_bim_fix"

