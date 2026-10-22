#!/bin/bash
#SBATCH --job-name=SBNMS_track
#SBATCH --partition=compute
#SBATCH --nodes=1
#SBATCH -n 36
#SBATCH --mem-per-cpu=150
#SBATCH --output=SBNMS_track_%j.out

echo "Starting Run"
echo $(date)

echo
echo "Execution host: $(hostname)."
echo "Directory: $(pwd)."

module load intel/2018 netcdf/intel openmpi/intel/3.0.1

INPUT_DIR="/vortexfs1/scratch/cameron.thompson/test"  # Path to the "test" directory

find "$INPUT_DIR" -type d | while read -r dir_path; do
    # Navigate to the current directory
    cd "$dir_path"
    
    # Run the fiscm program
    /vortexfs1/home/zzang/Project_Scallop/particle_tracking/fiscm_gom/trunk/fiscm standard_sta_fit.nml > ./standardsta_bit.log
done

echo "Finish run"
echo $(date)
