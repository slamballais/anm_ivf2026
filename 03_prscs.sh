#!/bin/bash
# 03_prscs.sh: calculate prscs scores (first step)

# Load all variables, functions, and modules
  source "$(dirname "$0")/00_config.sh"
  
# Run
  sbatch \
    --job-name="prscs" \
    --output="${d_log}/%x.out" \
    --array=1-22 \
    "${d_scripts}/run_prscs.sh" \
      "${d_prscs}/PRScs.py" \
      "$d_prscs_eur" \
      "$plink_merged" \
      "$p_anm_clean_unzip" \
      201323 \
      "${d_out}/" \
      2023