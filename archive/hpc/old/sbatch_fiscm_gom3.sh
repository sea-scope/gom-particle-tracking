#!/bin/bash
#SBATCH --job-name=SBNMS_track
#SBATCH --partition=compute
##SBATCH --mail-user=cameron.thompson@whoi.edu
##SBATCH --mail-type=ALL
#SBATCH --nodes=1
#SBATCH -n 36
##SBATCH --mem=5400
#SBATCH --mem-per-cpu=150
#SBATCH --output=SBNMS_track_%j.out
echo "Starting Run"
echo `date`

/bin/echo
/bin/echo Execution host: `hostname`.
/bin/echo Directory: `pwd`

module load intel/2018 netcdf/intel openmpi/intel/3.0.1

/vortexfs1/home/zzang/Project_Scallop/particle_tracking/fiscm_gom/trunk/fiscm standard_sta_fit.nml > ./standardsta_bit.log

echo "Finish run"
echo `date`
