#!/bin/bash
#SBATCH --job-name=BOF_particle_tracking
#SBATCH --partition=compute
#SBATCH --array=1-2450%32  # Restrict to 32 concurrent jobs
#SBATCH --nodes=1  # Adjust if more nodes are needed per task
#SBATCH --ntasks-per-node=18  # Adjust to fit your use case
#SBATCH --mem-per-cpu=500  # Adjust as per your application’s requirement
#SBATCH --output=BOF_track_%A_%a.out  # %A and %a refer to the array job ID and array task ID respectively

echo "Starting Run"
echo $(date)

echo "Execution host: $(hostname)."
echo "Directory: $(pwd)."

#module load intel/2018 netcdf/intel openmpi/intel/3.0.1
# was having errors possibly due to missing modules/ dependencies here is an attempt to fix that

module purge
module load intel/2018 netcdf/intel openmpi/intel/3.0.1
export LD_LIBRARY_PATH=/vortexfs1/apps/netcdf-intel/lib:/vortexfs1/apps/openmpi-3.0.1-intel/lib:$LD_LIBRARY_PATH
export LIBRARY_PATH=$LD_LIBRARY_PATH
export INCLUDE_PATH=/vortexfs1/apps/netcdf-intel/include:/vortexfs1/apps/openmpi-intel/include


# Define path
INPUT_DIR="/vortexfs1/scratch/cameron.thompson/test/test25"
#FISCM_EXEC="/vortexfs1/home/zzang/Project_Scallop/particle_tracking/fiscm_gom/trunk/fiscm"
FISCM_EXEC="/vortexfs1/home/cameron.thompson/fiscm_gom/trunk/fiscm"

# Function that runs fiscm
run_fiscm() {
    dir_path="$1"
    cd "$dir_path"
    $FISCM_EXEC standard_sta_fit.nml > ./standardsta_bit.log
}

# Find directories and assign them to array jobs
# Note: Ensure that the list is consistently ordered to avoid re-processing dirs
DIRS=($(find "$INPUT_DIR" -type d | sort))
DIR_INDEX=$((SLURM_ARRAY_TASK_ID-1))  # SLURM_ARRAY_TASK_ID starts from 1
TARGET_DIR="${DIRS[$DIR_INDEX]}"

# Run the fiscm program if directory is non-empty
if [ -n "$TARGET_DIR" ]; then
    run_fiscm "$TARGET_DIR"
else
    echo "Directory for array index $DIR_INDEX is empty or undefined"
fi

echo "Finish run"
echo $(date)
