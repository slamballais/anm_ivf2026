#!/bin/bash
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --time=24:00:00
#SBATCH --cpus-per-task=16

# run_prscs.sh

prscs=$1
d_prscs_eur=$2
plink_merged=$3
p_anm_clean_unzip=$4
sample_size=$5
d_out=$6
seed=$7

module purge
module load Python/3.9.5

python3 "$prscs" \
  --ref_dir="$d_prscs_eur" \
  --bim_prefix="$plink_merged" \
  --sst_file="$p_anm_clean_unzip" \
  --n_gwas="$sample_size" \
  --out_dir="$d_out" \
  --seed="$seed" \
  --chrom="$SLURM_ARRAY_TASK_ID"