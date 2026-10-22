
rm(list = ls())

# Load required libraries
library(ggplot2)
library(tidyr)
library(dplyr)
library(stringr)
library(ggpubr)

# Set working directory (adjust if needed)

setwd("C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/CINAR_results/PT_output_record")

# Read data
data <- read.csv("combined_PT_data.csv")
data$EXPERIMENT <- str_replace_all(data$EXPERIMENT, regex("forward", ignore_case = TRUE), "Forward")
data$EXPERIMENT <- str_replace_all(data$EXPERIMENT, regex("15M", ignore_case = TRUE), "15m")


unique(data$EXPERIMENT)


# Identify the columns that need to be divided (columns 10 to 17)
cols_to_divide <- 10:17

# Convert to percentage by dividing by Particles and multiplying by 100
data[cols_to_divide] <- sqrt(data[cols_to_divide] / data$Particles * 100)

all_experiments <- unique(data$EXPERIMENT)

# Separate using string patterns
gom4_experiments <- all_experiments[grepl("gom4", all_experiments)]
standard_experiments <- setdiff(all_experiments, gom4_experiments)

# Filter data
gom4_data <- filter(data, EXPERIMENT %in% gom4_experiments)
standard_data <- filter(data, EXPERIMENT %in% standard_experiments)

gom4_data$Year_label<-as.factor(gom4_data$Year)
standard_data$Year_label<-as.factor(standard_data$Year)


# Modify year values in gom4 data
gom4_data <- gom4_data %>%
  mutate(Year_label = paste(Year, "gom4"))  # Append " gom4" to year
# Modify year values in gom4 data

gom4_data <- gom4_data %>%
  mutate(EXPERIMENT = str_replace(EXPERIMENT, "_gom4_", "_"))

# Filter only Year 2016
gom4_data_2016 <- filter(gom4_data, Year == 2016)

# Filter only Year 2016
standard_data_2016 <- filter(standard_data, Year == 2016)

gom4_data_2016$model<- "gom4"
standard_data_2016$model<-"gom3"

# Combine the modified datasets
combined_data <- bind_rows(standard_data_2016, gom4_data_2016)
combined_data$Year_label<-as.factor(combined_data$Year_label)


# 
# gom4 path length - gom3 path length
# boxplot by experiment


library(dplyr)

# Split and rename
gom3_data <- combined_data %>%
  filter(model == "gom3") %>%
  select(EXPERIMENT, Excel_Date, mean.path.length_gom3 = mean.path.length)

gom4_data <- combined_data %>%
  filter(model == "gom4") %>%
  select(EXPERIMENT, Excel_Date, mean.path.length_gom4 = mean.path.length)

# Join and subtract
comparison <- gom3_data %>%
  inner_join(gom4_data, by = c("EXPERIMENT", "Excel_Date")) %>%
  mutate(path_diff = mean.path.length_gom3 - mean.path.length_gom4)

