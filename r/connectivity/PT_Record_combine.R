
# this is the code to combine all the individual csv file records of the PT runs into a single csv, keeping the experiment name 


rm(list = ls())

# Load required package
library(dplyr)

# Set directory where CSV files are located
#data_dir <- "C:\\Users\\camer\\Desktop\\Particle_Tracking/CINAR_results/PT_output_record"
source("settings.R")   # PT_RECORD_DIR, PT_FIGURE_DIR, PT_COMBINED_FILE
data_dir <- PT_RECORD_DIR

# The combined file is written into this repo (outputs/connectivity/), where the
# analyses take it from. Set before setwd() below changes the working directory.
out_file <- PT_COMBINED_FILE

setwd(data_dir)

# Get list of all CSV files
csv_files <- list.files(path = data_dir, pattern = "*_PT_record_\\d+\\.csv$", full.names = TRUE)

# Function to extract EXPERIMENT and DD from filename
extract_info <- function(filename) {
  base_name <- basename(filename)  # Get filename without path
  matches <- regmatches(base_name, regexec("^(.*?)_PT_record_(\\d+)\\.csv$", base_name))[[1]]
  
  if (length(matches) >= 3) {
    experiment <- matches[2]
    dd <- as.numeric(matches[3])
  } else {
    experiment <- NA
    dd <- NA
  }
  
  return(list(experiment = experiment, dd = dd))
}

# Read and combine all CSV files
all_data <- bind_rows(lapply(csv_files, function(file) {
  info <- extract_info(file)  # Extract EXPERIMENT and DD
  df <- read.csv(file)  # Read CSV
  df$EXPERIMENT <- info$experiment  # Add EXPERIMENT column
  df$DD <- info$dd  # Add DD column
  return(df)
}))

# Save combined data
write.csv(all_data, file = out_file, row.names = FALSE)

# Display the first few rows
head(all_data)
