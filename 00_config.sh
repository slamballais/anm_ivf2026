#!/bin/bash
# 00_config.sh: configuration for the rest of the pipeline

##### MODIFY THIS PART

# Working directory containing all the needed scripts
wd="/project/anm"
d_scripts="${wd}/scripts"
d_out="${wd}/out"
d_log="${wd}/logs"

# Data
d_imp="${wd}/Imputed_data"

# Plink
d_plink="${wd}/plink_files"
plink_base="${d_plink}/chr"
merge_list="${d_plink}/merge_list.txt"
plink_merged="${d_plink}/all"

# General ref
gen_ref="${wd}/9545380.ref"

# PRScs reference
d_prscs_ref="${wd}/prscs_ref"
d_prscs_eur="${d_prscs_ref}/ldblk_1kg_eur"

# Modules
module load R/4.4.2
module load PLINK/2.00a3.7
module load BCFtools/1.21

##### DO NOT MODIFY FROM HERE

# Main paths
d_ss="${wd}/summary_stats"
d_data="${wd}/data"
d_figures="${wd}/figures"
d_ref="${wd}/ref"
d_logs="${wd}/logs"
d_prscs="${wd}/prscs"

# Set a bunch of names (raw names, clean names)
anm_gwas="anm_clean"
p_anm_raw="${d_ss}/anm_raw.txt.gz"
p_anm_temp="${d_ss}/anm_temp.txt.gz"
p_anm_munge="${d_ss}/anm_munge.txt.gz"

p_anm_clean_unzip="${d_ss}/${anm_gwas}.txt"
p_anm_clean="${p_anm_clean_unzip}.gz"

p_anm_for_bim_fix="${d_ss}/${anm_gwas}_for_bim_fix.txt"

# Functions
sbatch_cli() {
    local name="$1"
    local modules="$2"
    shift 2 
    sbatch \
      --time=24:00:00 \
      --cpus-per-task=64 \
      --job-name=$name \
      --output="${d_log}/%x.out" \
      --wrap="$modules; $*"
}