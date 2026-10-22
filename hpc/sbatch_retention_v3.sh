#!/bin/bash
#SBATCH --job-name=GMB_ret_v3
#SBATCH --partition=compute
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=06:00:00
#SBATCH --output=logs/GMB_ret_v3_%j.out   # BOF_PT/logs/ must exist (it does since 2026-10-22)

# Runs PT_GMB_retention_v3.m on poseidon. Submit from the folder holding the .m file
# and the two polygon CSVs (/vortexfs1/share/jilab/cthompson/BOF_PT).
#
# Experiment: GoM3 Jul run by default. Others via the command line, e.g.
#   sbatch --export=ALL,PT_EXP_NAME=GMB_gom4_superD_Forward_Jul sbatch_retention_v3.sh
# PT_EXP_DIR (optional) overrides the folder, default PT_output/<PT_EXP_NAME> on share.

echo "Starting: $(date) on $(hostname)"
echo "PT_EXP_NAME = ${PT_EXP_NAME:-<unset: GMB_superD_Forward_Jul>}   PT_EXP_DIR = ${PT_EXP_DIR:-<unset: PT_output/<exp_name>>}"

module purge
module load matlab/r2022a

# tells the .m file which paths to use
export PT_RUN_LOCATION=poseidon

# -batch: no display, exits on its own, returns an error code if the script fails
matlab -batch "PT_GMB_retention_v3"

echo "Finished: $(date)"
