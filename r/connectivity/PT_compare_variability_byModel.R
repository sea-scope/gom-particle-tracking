




###### doesn't really work, the code works but looking at variability just identifies releases with outliers. 







rm(list = ls())

# Load required libraries
library(ggplot2)
library(tidyr)
library(dplyr)
library(stringr)
library(ggpubr)

# Set working directory (adjust if needed)
#setwd("C:/Users/camer/Desktop/Particle_Tracking/CINAR_results/PT_output_record")
setwd("C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/CINAR_results/PT_output_record")

# Read data
data <- read.csv("combined_PT_data.csv")
data$EXPERIMENT <- str_replace_all(data$EXPERIMENT, regex("forward", ignore_case = TRUE), "Forward")
data$EXPERIMENT <- str_replace_all(data$EXPERIMENT, regex("15M", ignore_case = TRUE), "15m")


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

gom3_data <- standard_data

# Filter out Year 2016
standard_data <- filter(standard_data, Year != 2016)

# Combine the modified datasets
combined_data <- bind_rows(standard_data, gom4_data)
#combined_data$Year_label<-as.factor(combined_data$Year_label)

# Check if it worked
unique(combined_data$EXPERIMENT)  # Should now only show standard experiment names
unique(combined_data$Year)  # Should show both standard years and "YYYY gom4"


compare <- combined_data %>%
  group_by(EXPERIMENT, DD) %>%
  summarise(
    PT_depth = mean(mean.particle.depth, na.rm = TRUE),
    PT_path = mean(mean.path.length, na.rm = TRUE),
    WSS = sd(WSS, na.rm = TRUE) / mean(WSS, na.rm = TRUE),
    EGOM = sd(EGOM, na.rm = TRUE) / mean(EGOM, na.rm = TRUE),
    JB = sd(JB, na.rm = TRUE) / mean(JB, na.rm = TRUE),
    Browns = sd(Browns, na.rm = TRUE) / mean(Browns, na.rm = TRUE),
    Halifax = sd(Halifax, na.rm = TRUE) / mean(Halifax, na.rm = TRUE),
    GB_NEC = sd(GB_NEC, na.rm = TRUE) / mean(GB_NEC, na.rm = TRUE),
    GMB_150 = sd(GMB_150, na.rm = TRUE) / mean(GMB_150, na.rm = TRUE),
    BOF = sd(BOF, na.rm = TRUE) / mean(BOF, na.rm = TRUE)
  )


# Drop unnecessary columns (PT_depth, PT_path)
plot_data <- compare[, -c(3, 4)]


unique(compare$EXPERIMENT)


# Order for Metric
metric_order <- c("GMB_150", "BOF", "JB", "WSS", "EGOM", "GB_NEC", "Browns", "Halifax")

# Concatenate Experiment and DD
plot_data_long <- plot_data %>%
  pivot_longer(cols = c(WSS, EGOM, JB, Browns, Halifax, GB_NEC, GMB_150, BOF),
               names_to = "Metric", values_to = "Value") %>%
  mutate(
    Metric = factor(Metric, levels = metric_order),
    Experiment_DD = paste(EXPERIMENT, DD, sep = "_"),  # Combine EXPERIMENT & DD
    DD = as.numeric(DD)  # Ensure DD is numeric
  )

# Create faceted plot
all <- ggplot(plot_data_long, aes(x = DD, y = Metric, fill = Value)) + 
  geom_tile(color = "white") + 
  scale_fill_distiller(palette = "Greys", direction = 1, limits = c(0, 7), 
                       breaks = c(2,4, 5, 6, 7), labels = c(4, 16, 25, 36, 49)) +
  theme_minimal() + 
  theme(
    axis.text.x = element_text(angle = 90, hjust = 1, vjust = 0.5),
    axis.text.y = element_text(angle = 45, hjust = 1, vjust = -0.5),
    axis.title.x = element_text(size = 12),  # Ensure x-axis label appears
    axis.title.y = element_blank(),
    legend.margin = margin(t = 0, r = 0, b = 0, l = 0),
    strip.background = element_blank(),
    strip.text.x = element_text(size = 10),
    aspect.ratio = 1  # Ensure equal height-width for squares
  ) +
  labs(fill = "pct", x = "Days Post Release", title = "") +
  scale_x_continuous(breaks = seq(0, 60, by = 10)) +
  facet_wrap(~EXPERIMENT, nrow = 3) +  # Facet by Experiment (one per row)
  coord_fixed(ratio = 1/1.5)  # Adjust aspect ratio to make tiles more square


# Print the plot
print(all)

setwd("C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/CINAR_results/PT_ouput_figures")

