#!/bin/bash
#SBATCH --job-name=SBNMS_track
#SBATCH --partition=compute
#SBATCH --array=1-123%32  # Restrict to 32 concurrent jobs
#SBATCH --nodes=1  # Adjust if more nodes are needed per task
#SBATCH --ntasks-per-node=18  # Adjust to fit your use case
#SBATCH --mem-per-cpu=500  # Adjust as per your application’s requirement
#SBATCH --output=SBNMS_track_%A_%a.out  # %A and %a refer to the array job ID and array task ID respectively

echo "Starting Run"
echo "Date and Time: $(date)"
echo "Execution host: $(hostname)"
echo "Current Directory: $(pwd)"

module load intel/2018 netcdf/intel openmpi/intel/3.0.1

# Define path
INPUT_DIR="/vortexfs1/scratch/cameron.thompson/inputCMTS"
FISCM_EXEC="/vortexfs1/home/zzang/Project_Scallop/particle_tracking/fiscm_gom/trunk/fiscm"

echo "Input Directory: $INPUT_DIR"
echo "Executable: $FISCM_EXEC"

# Function that runs fiscm
run_fiscm() {
    dir_path="$1"
    echo "Running fiscm in directory: $dir_path"
    cd "$dir_path"
    $FISCM_EXEC standard_sta_fit.nml > ./standardsta_bit.log
    echo "fiscm execution completed in directory: $dir_path"
}

# Find directories and assign them to array jobs
DIRS=($(find "$INPUT_DIR" -type d | sort))
echo "Total directories found: ${#DIRS[@]}"
DIR_INDEX=$((SLURM_ARRAY_TASK_ID-1))  # SLURM_ARRAY_TASK_ID starts from 1
echo "SLURM_ARRAY_TASK_ID: $SLURM_ARRAY_TASK_ID"
echo "Directory Index: $DIR_INDEX"

# Determine the target directory
TARGET_DIR="${DIRS[$DIR_INDEX]}"
echo "Target Directory: $TARGET_DIR"

# Check for .nc files in the target directory
nc_files=$(find "$TARGET_DIR" -maxdepth 1 -name "*.nc" -type f)
echo "Found .nc files in target directory: $nc_files"

if [ -z "$nc_files" ]; then
    # No .nc files, run the fiscm program
    if [ -n "$TARGET_DIR" ]; then
        echo "No .nc files found, proceeding with fiscm execution."
        run_fiscm "$TARGET_DIR"
    else
        echo "Directory for array index $DIR_INDEX is empty or undefined"
    fi
else
    echo "Skipping directory $TARGET_DIR as .nc files already exist"
fi

echo "Finish run"
echo "Date and Time: $(date)"
echo "Running on node(s): $SLURM_NODELIST starting in: `pwd`"
