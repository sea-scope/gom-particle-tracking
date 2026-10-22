#!/bin/bash
#SBATCH --job-name=PT_EXPNAME            # EDIT: short experiment name, shows in squeue
#SBATCH --partition=compute
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=18             # what all CINAR runs used; FISCM itself runs one process per release
#SBATCH --mem-per-cpu=500
#SBATCH --output=PT_%A_%a.out            # one log per task: %A = job id, %a = task id

# Runs FISCM once per release folder of ONE experiment, as a Slurm job array.
#
# No --array line on purpose: give it on the command line, so the size is never stale.
#   N=$(find "$INPUT_DIR" -name standard_sta_fit.nml | wc -l)     # number of releases
#   sbatch --array=1 sbatch_fiscm_array_template.sh                # test ONE release first
#   sbatch --array=2-$N%32 sbatch_fiscm_array_template.sh          # then the rest, 32 at a time
#
# Rerunning only failed releases: resubmit the full range with SKIP_DONE=1; tasks whose
# folder already holds fiscm_group_001.nc exit straight away.
#   sbatch --array=1-$N%32 --export=ALL,SKIP_DONE=1 sbatch_fiscm_array_template.sh
#   (delete a bad .nc first, or it counts as done)
#
# Submit from the experiment's OUTER folder so the .out logs land there, not among the inputs.

echo "Starting: $(date) on $(hostname)"

if [ -z "$SLURM_ARRAY_TASK_ID" ]; then
    echo "Not an array job: submit with --array=..."      # without this, index -1 = the LAST release
    exit 1
fi

# module set + library paths that fixed missing-dependency errors (Apr 2025)
module purge
module load intel/2018 netcdf/intel openmpi/intel/3.0.1
export LD_LIBRARY_PATH=/vortexfs1/apps/netcdf-intel/lib:/vortexfs1/apps/openmpi-3.0.1-intel/lib:$LD_LIBRARY_PATH
export LIBRARY_PATH=$LD_LIBRARY_PATH
export INCLUDE_PATH=/vortexfs1/apps/netcdf-intel/include:/vortexfs1/apps/openmpi-intel/include

# EDIT: the folder that holds the no_bio_depth_keepingYYYY folders
INPUT_DIR="/vortexfs1/scratch/$USER/EXPNAME/EXPNAME"

# Modified FISCM build used for the 2025-2026 GMB runs (see README, "FISCM and its modifications")
FISCM_EXEC="/vortexfs1/home/cameron.thompson/fiscm_gom/trunk/fiscm"

# One entry per release folder (the folders holding a namelist), sorted so every task
# sees the same list and task N = release N
DIRS=($(find "$INPUT_DIR" -name standard_sta_fit.nml -printf '%h\n' | sort))
DIR_INDEX=$((SLURM_ARRAY_TASK_ID - 1))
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

echo "Finished: $(date)"
