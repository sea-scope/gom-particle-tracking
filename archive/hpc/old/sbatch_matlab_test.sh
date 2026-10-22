#!/bin/bash
#SBATCH --job-name=M_test
#SBATCH --partition=compute
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --mem-per-cpu=500
#SBATCH --time=01:00:00  # adjust this to your needs
#SBATCH --output=m_test_%j.out
#SBATCH --error=m_test_%j.err

# Notification Configuration
##SBATCH --mail-user=your_email@example.com
##SBATCH --mail-type=END,FAIL

echo "Starting Run"
echo $(date)

echo "Execution host: $(hostname)."
echo "Directory: $(pwd)."

# Load the MATLAB module
module load matlab/R2022a

# Define path
INPUT_DIR="/vortexfs1/home/cameron.thompson/test"

# Function that runs the MATLAB script test.m
run_matlab_script() {
    dir_path="$1"
    cd "$dir_path"
    # Using the absolute path to the MATLAB script
    matlab -nodisplay -nodesktop -r "try, run('/vortexfs1/scratch/cameron.thompson/test.m'), catch ME, disp(getReport(ME,'extended','hyperlinks','off')), exit(1), end, exit(0);"
}

# Find directories and assign them to array jobs
# Note: Ensure that the list is consistently ordered to avoid re-processing dirs
DIRS=($(find "$INPUT_DIR" -type d | sort))
DIR_INDEX=$((SLURM_ARRAY_TASK_ID-1))  # SLURM_ARRAY_TASK_ID starts from 1
TARGET_DIR="${DIRS[$DIR_INDEX]}"

# Run the MATLAB script if directory is non-empty
if [ -n "$TARGET_DIR" ]; then
    run_matlab_script "$TARGET_DIR"
else
    echo "Directory for array index $DIR_INDEX is
