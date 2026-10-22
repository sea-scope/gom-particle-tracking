#!/bin/bash
#SBATCH --job-name=NECOFS_download
#SBATCH --partition=compute
#SBATCH --array=1-48%10  # Parallelize over 48 files, limit to 10 concurrent
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --mem=2G
#SBATCH --output=necofs_download_%A_%a.out
#SBATCH --error=necofs_download_%A_%a.err

# Load necessary modules
module purge
module load wget  # Ensure wget is available

# Base URL (use IP to bypass DNS issues)
BASE_URL="http://134.88.228.19:8080/thredds/fileServer/models/fvcom/NECOFS/Archive/NECOFS_GOM"

# Years and months to process
YEARS=("2016" "2020" "2021" "2022")
MONTHS=("01" "02" "03" "04" "05" "06" "07" "08" "09" "10" "11" "12")

# Compute which file this Slurm task should process
TOTAL_FILES=$(( ${#YEARS[@]} * ${#MONTHS[@]} ))
INDEX=$((SLURM_ARRAY_TASK_ID - 1))

YEAR_INDEX=$(( INDEX / 12 ))
MONTH_INDEX=$(( INDEX % 12 ))

YEAR=${YEARS[$YEAR_INDEX]}
MONTH=${MONTHS[$MONTH_INDEX]}

FILE="gom4_${YEAR}${MONTH}.nc"
URL="${BASE_URL}/${YEAR}/${FILE}"
TARGET_DIR="/vortexfs1/scratch/cameron.thompson/NECOFS"

mkdir -p "$TARGET_DIR"

# Log file for this specific task
LOG_FILE="$TARGET_DIR/download_${YEAR}${MONTH}.log"

echo "Downloading: $URL" | tee -a "$LOG_FILE"

# Download with retry mechanism
wget --wait=2 --timestamping -c -t 5 -P "$TARGET_DIR" "$URL" | tee -a "$LOG_FILE"

echo "Download complete for $FILE"
