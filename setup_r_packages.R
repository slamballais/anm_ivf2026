#!/usr/bin/env Rscript
# setup_r_packages.R: downloads all relevant packages

r_packages <- c("BiocManager", "data.table", "dplyr", "magrittr", "openxlsx", "optparse", "remotes")
bioc_packages <- c("MungeSumstats", "SNPlocs.Hsapiens.dbSNP155.GRCh37", "BSgenome.Hsapiens.1000genomes.hs37d5")

for (n in r_packages) 
  if (!require(n, quietly = TRUE, character.only = TRUE))
    install.packages(n, repos = "https://cran.us.r-project.org")

for (n in bioc_packages)
  if (!require(n, quietly = TRUE, character.only = TRUE))
    BiocManager::install(n)

remotes::install_github("MRCIEU/TwoSampleMR", ask = FALSE)