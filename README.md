## Background

This repository corresponds to part of the code for the paper "The polygenic score for age at menopause is associated with the response of controlled ovarian hyperstimulation in women undergoing IVF" (eBioMedicine, 2026). The repository covers the calculation of the polygenic scores and conducting the Mendelian Randomization (MR). Please see the paper for further information.

## Before viewing the code

* The code has been modified after analysis, to improve readability and remove sensitive data. This may have led to typos.
* The code is not ready to run and may need further modifications in order to run successfully.

## Prerequisites

To run this pipeline, you will need access to a SLURM cluster.

**Software Dependencies:**
* Bash
* Python 3.9+ (with `scipy`, `h5py`)
* R 4.4.2+
* PLINK 1.9 & PLINK 2.0
* BCFtools 1.21
