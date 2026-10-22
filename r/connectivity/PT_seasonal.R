

#############################################
### PT_combined_season_ribbon

# Loading necessary libraries
library(ggplot2)
library(tidyr)
library(dplyr)
library(stringr)
library(zoo)  # For rolling mean calculations
library(lubridate)  # For date manipulations
library(RColorBrewer)
library(ggpubr)

rm(list = ls())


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
data[cols_to_divide] <- (data[cols_to_divide] / data$Particles * 100)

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

# Filter out Year 2016
standard_data <- filter(standard_data, Year != 2016)

# Combine the modified datasets
combined_data <- bind_rows(standard_data, gom4_data)
#combined_data$Year_label<-as.factor(combined_data$Year_label)

# Check if it worked
unique(combined_data$EXPERIMENT)  # Should now only show standard experiment names
unique(combined_data$Year)  # Should show both standard years and "YYYY gom4"

# Convert Excel date to R Date format
combined_data$Date <- as.Date(combined_data$Excel_Date, origin = "1899-12-30")

# Extract day-of-year (DOY)
combined_data$DOY <- yday(combined_data$Date)
combined_data$week <- week(combined_data$Date)


# Filter for DD = 
select_data <- combined_data %>%
  filter(DD == 60)
# Drop unnecessary columns (DD, PT_depth, PT_path)
plot_data <- select_data[, -c(1:9,19:21,23)]




######################### Does not work below here, need to add more experiment names etc





# Compute mean and standard error (SE) for each metric by EXPERIMENT and DOY
average_and_se_by_DOY <- plot_data %>%
  group_by(EXPERIMENT, DOY) %>%
  summarise(

    Avg_WSS = mean(WSS, na.rm = TRUE),
    SE_WSS = sd(WSS, na.rm = TRUE) / sqrt(n()),
    
    Avg_EGOM = mean(EGOM, na.rm = TRUE),
    SE_EGOM = sd(EGOM, na.rm = TRUE) / sqrt(n()),
    
    Avg_JB = mean(JB, na.rm = TRUE),
    SE_JB = sd(JB, na.rm = TRUE) / sqrt(n()),
    
    Avg_Browns = mean(Browns, na.rm = TRUE),
    SE_Browns = sd(Browns, na.rm = TRUE) / sqrt(n()),
    
    Avg_Halifax = mean(Halifax, na.rm = TRUE),
    SE_Halifax = sd(Halifax, na.rm = TRUE) / sqrt(n()),
    
    Avg_GB_NEC = mean(GB_NEC, na.rm = TRUE),
    SE_GB_NEC = sd(GB_NEC, na.rm = TRUE) / sqrt(n()),
    
    Avg_GMB_150 = mean(GMB_150, na.rm = TRUE),
    SE_GMB_150 = sd(GMB_150, na.rm = TRUE) / sqrt(n()),
    
    Avg_BOF = mean(BOF, na.rm = TRUE),
    SE_BOF = sd(BOF, na.rm = TRUE) / sqrt(n())
  )

# Check output
head(average_and_se_by_DOY)


# Reshape data for plotting
data_long <- average_and_se_by_DOY %>%
  pivot_longer(cols = starts_with("Avg_"), names_to = "Metric", values_to = "Mean") %>%
  mutate(
    SE = case_when(
      Metric == "Avg_WSS" ~ SE_WSS,
      Metric == "Avg_EGOM" ~ SE_EGOM,
      Metric == "Avg_JB" ~ SE_JB,
      Metric == "Avg_Browns" ~ SE_Browns,
      Metric == "Avg_Halifax" ~ SE_Halifax,
      Metric == "Avg_GB_NEC" ~ SE_GB_NEC,
      Metric == "Avg_GMB_150" ~ SE_GMB_150,
      Metric == "Avg_BOF" ~ SE_BOF,
      TRUE ~ NA_real_
    ),
    Metric = gsub("Avg_", "", Metric)  # Remove "Avg_" from names for clarity
  )

# Create the faceted plot
seasonal_combined <- ggplot(data_long, aes(x = DOY, y = Mean, group = Metric)) + 
  geom_ribbon(aes(ymin = Mean - SE, ymax = Mean + SE, fill = Metric), alpha = 0.4) +
  geom_line(aes(color = Metric)) +
  geom_point(aes(color = Metric)) +
  scale_fill_brewer(palette = "Dark2", name = "", guide = "none") +  
  scale_color_brewer(palette = "Dark2", name = "") +  
  theme_minimal() +
  labs(x = "Particle Release Day", y = "Percentage of Particles in Zone 30 days before/after") +  
  ggtitle("") +
  facet_wrap(~EXPERIMENT, scales = "free",ncol=3) +  # Allow free x and y scales
  scale_x_continuous(
    breaks = c(1, 32, 60, 91, 121, 152, 182, 213, 244, 274, 305, 335),  # Approximate start of each month
    labels = month.abb  # Use full set of month abbreviations (Jan-Dec)
  ) +
  #guides(color = guide_legend(override.aes = list(size = 3))) + 
  theme(
    legend.position = "right"  
    #legend.margin = margin(t = -30, r = 0, b = -50, l = 0),
    #strip.text.x = element_text(size = 12)
  )

# Print the plot
print(seasonal_combined)


setwd("C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/CINAR_results/PT_ouput_figures")


ggsave(
  filename = "PT_seasonal_60days.png",
  plot = seasonal_combined,
  width = 11,
  height = 8,
  units = "in",
  dpi = 600,
  bg = "white"
)
