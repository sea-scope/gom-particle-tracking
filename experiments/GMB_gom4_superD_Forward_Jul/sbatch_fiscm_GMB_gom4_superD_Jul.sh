#!/bin/bash
#SBATCH --job-name=GMB_gom4_superD_Jul
#SBATCH --partition=compute
#SBATCH --nodes=1  # same resources as the GoM3 Jul run (sbatch_fiscm_GMB_superD_Jul.sh)
#SBATCH --ntasks-per-node=18
#SBATCH --mem-per-cpu=500
#SBATCH --output=GMB_gom4_superD_Jul_%A_%a.out  # %A and %a refer to the array job ID and array task ID respectively

# GoM4 twin of the GoM3 Jul run: 7 yrs (2016-2022) x 92 days (Jul 1 - Sep 30) = 644 releases.
# Same FISCM build, modules and resources as sbatch_fiscm_GMB_superD_Jul.sh; only INPUT_DIR differs.
#
# No --array line on purpose: the first year is run and checked before the rest.
# Folders sort by year, so tasks 1-92 = 2016, 93-184 = 2017, ... 553-644 = 2022.
#   sbatch --array=1-92%32 sbatch_fiscm_GMB_gom4_superD_Jul.sh      # 2016 only, then check
#   sbatch --array=93-644%32 sbatch_fiscm_GMB_gom4_superD_Jul.sh    # 2017-2022
# Rerunning failures: delete the bad .nc, then resubmit the range with SKIP_DONE=1
#   sbatch --array=1-644%32 --export=ALL,SKIP_DONE=1 sbatch_fiscm_GMB_gom4_superD_Jul.sh

echo "Starting Run"
echo $(date)

echo "Execution host: $(hostname)."
echo "Directory: $(pwd)."

if [ -z "$SLURM_ARRAY_TASK_ID" ]; then
    echo "Not an array job: submit with --array=..."      # without this, index -1 = the LAST release
    exit 1
fi

# module set + library paths from the Apr 2025 GMB_superD_Forward run (fixed missing-dependency errors)
module purge
module load intel/2018 netcdf/intel openmpi/intel/3.0.1
export LD_LIBRARY_PATH=/vortexfs1/apps/netcdf-intel/lib:/vortexfs1/apps/openmpi-3.0.1-intel/lib:$LD_LIBRARY_PATH
export LIBRARY_PATH=$LD_LIBRARY_PATH
export INCLUDE_PATH=/vortexfs1/apps/netcdf-intel/include:/vortexfs1/apps/openmpi-intel/include

# Define path
INPUT_DIR="/vortexfs1/scratch/cameron.thompson/GMB_gom4_superD_Forward_Jul/GMB_gom4_superD_Forward_Jul"
FISCM_EXEC="/vortexfs1/home/cameron.thompson/fiscm_gom/trunk/fiscm"  # same build as the Apr 2025 GMB runs and the GoM3 Jul run

# List only release directories (the ones holding a namelist), so array index = release
# Note: sorted so the list is consistently ordered across tasks
DIRS=($(find "$INPUT_DIR" -name standard_sta_fit.nml -printf '%h\n' | sort))
DIR_INDEX=$((SLURM_ARRAY_TASK_ID-1))  # SLURM_ARRAY_TASK_ID starts from 1
TARGET_DIR="${DIRS[$DIR_INDEX]}"

if [ -z "$TARGET_DIR" ]; then
    echo "No release folder for array index $DIR_INDEX (array larger than ${#DIRS[@]} releases)"
    exit 0
fi
echo "Target: $TARGET_DIR"

if [ "$SKIP_DONE" = "1" ] && [ -f "$TARGET_DIR/fiscm_group_001.nc" ]; then
    echo "Output already present, skipping"
    exit 0
fi

cd "$TARGET_DIR"
$FISCM_EXEC standard_sta_fit.nml > ./standardsta_bit.log
echo "FISCM exit code: $?"          # Slurm reports COMPLETED regardless; check outputs with check_fiscm_outputs.sh

echo "Finish run"
echo $(date)
