#!/bin/bash
# check_fiscm_outputs.sh -- QC one experiment's FISCM outputs after the Slurm array finishes.
#
# Usage:  bash check_fiscm_outputs.sh /vortexfs1/scratch/$USER/EXPNAME/EXPNAME
#         (the folder that holds the no_bio_depth_keepingYYYY folders)
#
# A clean experiment shows: equal counts, no MISSING lines, ONE output size, no error logs.
# Slurm's COMPLETED state does not prove FISCM worked -- these checks do.

D="${1:?usage: check_fiscm_outputs.sh <folder holding the no_bio_depth_keepingYYYY folders>}"

n_nml=$(find "$D" -name standard_sta_fit.nml | wc -l)
n_nc=$(find "$D" -name fiscm_group_001.nc | wc -l)
echo "release folders: $n_nml    outputs: $n_nc"

echo "--- release folders with no output (should be none):"
find "$D" -name standard_sta_fit.nml -printf '%h\n' | sort | while read -r d; do
    [ -f "$d/fiscm_group_001.nc" ] || echo "MISSING $d"
done

echo "--- output sizes (count, bytes): every complete run of an experiment is the same size,"
echo "    so expect ONE line; a smaller size = a run that stopped early"
find "$D" -name fiscm_group_001.nc -printf '%s\n' | sort | uniq -c

echo "--- 5 smallest outputs:"
find "$D" -name fiscm_group_001.nc -printf '%s %p\n' | sort -n | head -5

echo "--- FISCM logs mentioning errors (should be none):"
find "$D" -name standardsta_bit.log -print0 | xargs -0 grep -il "error\|fatal\|segmentation" 2>/dev/null | head
