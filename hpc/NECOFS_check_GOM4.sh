#!/bin/bash

# Use the IP address instead of hostname
BASE_URL="http://134.88.228.19:8080/thredds/fileServer/models/fvcom/NECOFS/Archive/NECOFS_GOM"

# Years and months to check
YEARS=("2016" "2020" "2021" "2022")
MONTHS=$(seq -w 01 12)

# Output log file
CHECK_LOG="$SCRATCH/necofs_check.log"
> "$CHECK_LOG"  # Clear previous log

# Loop through years and months
for YEAR in "${YEARS[@]}"; do
    for MONTH in $MONTHS; do
        FILE="gom4_${YEAR}${MONTH}.nc"
        URL="${BASE_URL}/${YEAR}/${FILE}"

        # Check if file exists
        if wget --spider --quiet "$URL"; then
            echo "Exists: $URL" | tee -a "$CHECK_LOG"
        else
            echo "Missing: $URL" | tee -a "$CHECK_LOG"
        fi
    done
done

echo "Check complete. Results saved in $CHECK_LOG"
