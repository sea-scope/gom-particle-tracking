#!/bin/bash
#SBATCH --job-name=GMB_superD_Jul
#SBATCH --partition=compute
#SBATCH --array=1-2760%32  # one task per release: 30 yrs (1987-2016) x 92 days (Jul 1 - Sep 30); max 32 concurrent
#SBATCH --nodes=1  # Adjust if more nodes are needed per task
#SBATCH --ntasks-per-node=18  # Adjust to fit your use case
#SBATCH --mem-per-cpu=500  # Adjust as per your application’s requirement
#SBATCH --output=GMB_superD_Jul_%A_%a.out  # %A and %a refer to the array job ID and array task ID respectively

echo "Starting Run"
echo $(date)

echo "Execution host: $(hostname)."
echo "Directory: $(pwd)."

# module set + library paths from the Apr 2025 GMB_superD_Forward run (fixed missing-dependency errors)
module purge
module load intel/2018 netcdf/intel openmpi/intel/3.0.1
export LD_LIBRARY_PATH=/vortexfs1/apps/netcdf-intel/lib:/vortexfs1/apps/openmpi-3.0.1-intel/lib:$LD_LIBRARY_PATH
export LIBRARY_PATH=$LD_LIBRARY_PATH
export INCLUDE_PATH=/vortexfs1/apps/netcdf-intel/include:/vortexfs1/apps/openmpi-intel/include

# Define path
INPUT_DIR="/vortexfs1/scratch/cameron.thompson/GMB_superD_Forward_Jul/GMB_superD_Forward_Jul"
FISCM_EXEC="/vortexfs1/home/cameron.thompson/fiscm_gom/trunk/fiscm"  # same build as the Apr 2025 GMB runs

# Function that runs fiscm
run_fiscm() {
    dir_path="$1"
    cd "$dir_path"
    $FISCM_EXEC standard_sta_fit.nml > ./standardsta_bit.log
}

# List only release directories (the ones holding a namelist), so array index = release
# Note: sorted so the list is consistently ordered across tasks
DIRS=($(find "$INPUT_DIR" -name standard_sta_fit.nml -printf '%h\n' | sort))
DIR_INDEX=$((SLURM_ARRAY_TASK_ID-1))  # SLURM_ARRAY_TASK_ID starts from 1
TARGET_DIR="${DIRS[$DIR_INDEX]}"

# Run the fiscm program if directory is non-empty
if [ -n "$TARGET_DIR" ]; then
    echo "Target: $TARGET_DIR"
    run_fiscm "$TARGET_DIR"
else
    echo "Directory for array index $DIR_INDEX is empty or undefined"
fi

echo "Finish run"
echo $(date)
