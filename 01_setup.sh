#!/bin/bash
# 01_setup.sh: set up all the tools needed (and some of the data)

# Load all variables, functions, and modules
  source "$(dirname "$0")/00_config.sh"

# Create directories
for m in "$d_ss" "$d_data" "$d_figures" "$d_ref" "$d_logs" "$d_prscs_ref" "$d_plink" "$d_out" ; do
  if [ ! -d "$m" ] ; then
    mkdir -p "$m"
  fi
done

# Install/download R packages if needed
Rscript "$d_scripts/setup_r_packages.R"

# Download general refence
wget "https://precimed.s3-eu-west-1.amazonaws.com/pleiofdr/9545380.ref" -O "$gen_ref"

# Set up PRScs
git clone "https://github.com/getian107/PRScs.git" "$d_prscs"
pip3 install --user scipy h5py

# Reference
wget "https://www.dropbox.com/s/mt6var0z96vb6fv/ldblk_1kg_eur.tar.gz" -P "$d_prscs_ref"
tar -xf "$d_prscs_ref/ldblk_1kg_eur.tar.gz" -C "$d_prscs_ref"

# Get GWAS data
wget "https://www.reprogen.org/reprogen_ANM_201K_170621.txt.gz" \
  -O "$p_anm_raw"
  
sbatch_cli \
  "munge" \
  "module purge; module load R/4.4.2" \
  Rscript "${d_scripts}/munge.R" \
    "$p_anm_raw" \
    "$p_anm_temp" \
    "$p_anm_munge" \
    "$p_anm_clean" \
    "$p_anm_for_bim_fix"

# Download supplementary tables from Ruth 2021
# https://pubmed.ncbi.nlm.nih.gov/34349265
wget "https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-021-03779-7/MediaObjects/41586_2021_3779_MOESM3_ESM.xlsx" \
 -O "${wd}/ruth2021suppltables.xlsx"