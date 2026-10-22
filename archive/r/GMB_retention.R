# Load libraries
library(ggplot2)
library(RColorBrewer)
library(readr)
library(dplyr)

# Load data
df <- read_csv("C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/CINAR_results/retention/PT_retention_all.csv")

# Basic correlation stats
cor_result <- cor.test(df$mean_retention_time, df$median_retention_time, use = "complete.obs")
print(cor_result)


var_mean   <- var(df$mean_retention_time, na.rm = TRUE)
var_median <- var(df$median_retention_time, na.rm = TRUE)

sd_mean   <- sd(df$mean_retention_time, na.rm = TRUE)
sd_median <- sd(df$median_retention_time, na.rm = TRUE)

cat("Variance (Mean):", var_mean, "\nVariance (Median):", var_median, "\n")
cat("SD (Mean):", sd_mean, "\nSD (Median):", sd_median, "\n")




# Scatter plot: Mean vs Median Retention Time
ggplot(df, aes(x = mean_retention_time, y = median_retention_time)) +
  geom_point() +
  geom_smooth(method = "lm", se = TRUE, color = "red") +
  labs(title = "Mean vs Median Retention Time",
       x = "Mean Retention Time (days)",
       y = "Median Retention Time (days)") +
  theme_minimal()

# Plot: Mean Retention Time vs Day, colored by Year
df$Day <- as.factor(df$Day)
df$Year <- as.factor(df$Year)

ggplot(df, aes(x = Day, y = mean_retention_time, group = Year, color = Year)) +
  geom_line() +
  geom_point() +
  scale_color_brewer(palette = "Dark2") +
  labs(title = "Mean Retention Time by Day",
       x = "Day of Month",
       y = "Mean Retention Time (days)") +
  theme_minimal()

df$Day <- as.numeric(df$Day)  # ensure Day is numeric

ggplot(df, aes(x = Day, y = mean_retention_time, color = factor(Year))) +
  geom_smooth(se = FALSE, method = "loess", span = 0.4) +
  scale_color_brewer(palette = "Set1") +
  labs(title = "Smoothed Mean Retention Time by Day",
       x = "Day",
       y = "Mean Retention Time (days)",
       color = "Year") +
  theme_minimal()

ggplot(df, aes(x = Day, y = median_retention_time, color = factor(Year))) +
  geom_smooth(se = FALSE, method = "loess", span = 0.4) +
  scale_color_brewer(palette = "Set1") +
  labs(title = "Smoothed Median Retention Time by Day",
       x = "Day",
       y = "Median Retention Time (days)",
       color = "Year") +
  theme_minimal()



median(df$median_retention_time)
mean(df$median_retention_time)

median(df$mean_retention_time)
mean(df$mean_retention_time)



library(dplyr)
library(tidyr)
library(ggplot2)
library(RColorBrewer)


df_summary <- df %>%
  group_by(Year) %>%
  summarise(
    MedianOver15 = sum(median_retention_time > 7, na.rm = TRUE),
    MeanOver10   = sum(mean_retention_time > 5, na.rm = TRUE)
  ) %>%
  pivot_longer(cols = c(MedianOver15, MeanOver10),
               names_to = "Metric",
               values_to = "Count")




ggplot(df_summary, aes(x = factor(Year), y = Count, fill = Metric)) +
  geom_bar(stat = "identity", position = "dodge") +
  scale_fill_brewer(palette = "Set2", labels = c("Median > 15", "Mean > 10")) +
  labs(title = "Days Above Retention Thresholds by Year",
       x = "Year", y = "Number of Days", fill = "Threshold") +
  theme_minimal()



















rm(list = ls())

# Load libraries
library(ggplot2)
library(RColorBrewer)
library(readr)
library(dplyr)
library(tidyr)

# Load data
df <- read_csv("C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/CINAR_results/retention/PT_retention_all.csv")

# Ensure types
df$Day <- as.numeric(df$Day)
df$Year <- as.factor(df$Year)
df$Diapause_Depth <- as.factor(df$Diapause_Depth)

df <- df %>%
  mutate(DayOfYear = as.numeric(format(as.Date(paste(Year, Month, Day, sep = "-")), "%j")))



df <- df %>%
  mutate(
    Year = as.numeric(as.character(Year)),
    Period = ifelse(Year < 2016, "GoM3", "GoM4")
  )

df %>%
  group_by(Diapause_Depth, Period) %>%
  summarise(
    Correlation = cor(mean_retention_time, median_retention_time, use = "complete.obs"),
    Variance_Mean = var(mean_retention_time, na.rm = TRUE),
    Variance_Median = var(median_retention_time, na.rm = TRUE),
    SD_Mean = sd(mean_retention_time, na.rm = TRUE),
    SD_Median = sd(median_retention_time, na.rm = TRUE),
    Mean_Mean = mean(mean_retention_time, na.rm = TRUE),
    Mean_Median = mean(median_retention_time, na.rm = TRUE),
    CV_Mean = SD_Mean / Mean_Mean,
    CV_Median = SD_Median / Mean_Median,
    .groups = 'drop'
  ) %>%
  select(Diapause_Depth, Period, Correlation, Mean_Mean, Variance_Mean, Variance_Median,
         SD_Mean, SD_Median, CV_Mean, CV_Median) %>%
  print()


ggplot(df, aes(x = mean_retention_time, y = median_retention_time)) +
  geom_point() +
  geom_smooth(method = "lm", se = TRUE, color = "red") +
  facet_grid(Period ~ Diapause_Depth) +
  labs(title = "Mean vs Median Retention Time by Diapause Depth and Period",
       x = "Mean Retention Time (days)",
       y = "Median Retention Time (days)") +
  theme_minimal()

df$Year<- as.factor(df$Year)

# exploration, not great depictions, not enough colors for differentiation, too busy 

# Line plot: Mean Retention Time by Day, colored by Year, faceted by Diapause Depth
ggplot(df, aes(x = DayOfYear, y = mean_retention_time, group = Year, color = Year)) +
  geom_line() +
  geom_point() +
  facet_wrap(~ Diapause_Depth) +
  scale_color_brewer(palette = "Dark2") +
  labs(title = "Mean Retention Time by Day of Year and Diapause Depth",
       x = "Day of Year",
       y = "Mean Retention Time (days)") +
  theme_minimal()


# Smoothed Mean Retention Time by Day and Diapause Depth
ggplot(df, aes(x = DayOfYear, y = mean_retention_time, color = Year)) +
  geom_smooth(se = FALSE, method = "loess", span = 0.4) +
  facet_wrap(~ Diapause_Depth) +
  scale_color_brewer(palette = "Set1") +
  labs(title = "Smoothed Mean Retention Time by Day and Diapause Depth",
       x = "Day Of Year",
       y = "Mean Retention Time (days)",
       color = "Year") +
  theme_minimal()

# Smoothed Median Retention Time by Day and Diapause Depth
ggplot(df, aes(x = DayOfYear, y = median_retention_time, color = Year)) +
  geom_smooth(se = FALSE, method = "loess", span = 0.4) +
  facet_wrap(~ Diapause_Depth) +
  scale_color_brewer(palette = "Set1") +
  labs(title = "Smoothed Median Retention Time by Day and Diapause Depth",
       x = "Day Of Year",
       y = "Median Retention Time (days)",
       color = "Year") +
  theme_minimal()



# Label Diapause depth
df <- df %>%
  mutate(Diapause_Label = recode(Diapause_Depth,
                                 "Diapause1" = "1 m",
                                 "Diapause20" = "20 m"))

# Apply custom thresholds and summarize
df_summary <- df %>%
  mutate(Threshold_Exceeded = case_when(
    Diapause_Depth == "Diapause1"  ~ mean_retention_time > 13,
    Diapause_Depth == "Diapause20" ~ mean_retention_time > 5,
    TRUE ~ NA
  )) %>%
  group_by(Year, Diapause_Label) %>%
  summarise(Count = sum(Threshold_Exceeded, na.rm = TRUE), .groups = 'drop')

# --- Bar Plot ---
ggplot(df_summary, aes(x = factor(Year), y = Count, fill = Diapause_Label)) +
  geom_bar(stat = "identity", position = position_dodge(width = 0.9), width = 0.8) +
  scale_fill_manual(values = c("1 m" = "steelblue", "20 m" = "firebrick")) +
  labs(title = "Days Exceeding Retention Thresholds by Year (Bar Plot)",
       x = "Year", y = "Number of Days", fill = "Diapause Depth") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5))

# --- Jitter Plot (Raw Data Points) ---
df_jitter <- df %>%
  mutate(Threshold_Exceeded = case_when(
    Diapause_Depth == "Diapause1"  ~ mean_retention_time > 13,
    Diapause_Depth == "Diapause20" ~ mean_retention_time > 5,
    TRUE ~ NA
  )) %>%
  filter(!is.na(Threshold_Exceeded))

ggplot(df_summary, aes(x = factor(Year), y = as.numeric(Threshold_Exceeded), color = Diapause_Label)) +
  geom_jitter(width = 0.25, height = 0.1, alpha = 0.6) +
  scale_color_manual(values = c("1 m" = "steelblue", "20 m" = "firebrick")) +
  labs(title = "Individual Days Exceeding Retention Thresholds (Jitter Plot)",
       x = "Year", y = "Threshold Exceeded (1 = Yes)", color = "Diapause Depth") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5))










































# Filter and summarize based on custom thresholds by Diapause Depth
df_summary <- df %>%
  mutate(Diapause_Label = recode(Diapause_Depth,
                                 "Diapause1" = "1 m",
                                 "Diapause20" = "20 m"),
         Threshold_Exceeded = case_when(
           Diapause_Depth == "Diapause1"  ~ mean_retention_time > 13,
           Diapause_Depth == "Diapause20" ~ mean_retention_time > 5,
           TRUE ~ FALSE
         )) %>%
  group_by(Year, Diapause_Label) %>%
  summarise(Count = sum(Threshold_Exceeded, na.rm = TRUE), .groups = 'drop')

# Bar plot
ggplot(df_summary, aes(x = factor(Year), y = Count)) +
  geom_bar(stat = "identity", fill = "steelblue") +
  facet_wrap(~ Diapause_Label, ncol = 1, scales = "free_y") +
  labs(title = "Days with Mean Retention Above Threshold",
       x = "Year", y = "Number of Days") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5))

# Point plot
ggplot(df_summary, aes(x = factor(Year), y = Count)) +
  geom_point(size = 2) +
  facet_wrap(~ Diapause_Label, ncol = 1, scales = "free_y") +
  labs(title = "Days with Mean Retention Above Threshold (Points)",
       x = "Year", y = "Number of Days") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5))


# --- Bar Plot ---
ggplot(df_summary, aes(x = factor(Year), y = Count, fill = Diapause_Label)) +
  geom_bar(stat = "identity", position = position_dodge(width = 0.9), width = 0.8) +
  scale_fill_manual(values = c("1 m" = "steelblue", "20 m" = "firebrick")) +
  labs(title = "Days Exceeding Retention Thresholds by Year (Bar Plot)",
       x = "Year", y = "Number of Days", fill = "Diapause Depth") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5))

# --- Jitter Plot (Raw Data Points) ---
df_jitter <- df %>%
  mutate(Threshold_Exceeded = case_when(
    Diapause_Depth == "Diapause1"  ~ mean_retention_time > 13,
    Diapause_Depth == "Diapause20" ~ mean_retention_time > 5,
    TRUE ~ NA
  )) %>%
  filter(!is.na(Threshold_Exceeded))

ggplot(df_jitter, aes(x = factor(Year), y = as.numeric(Threshold_Exceeded), color = Diapause_Label)) +
  geom_jitter(width = 0.25, height = 0.1, alpha = 0.6) +
  scale_color_manual(values = c("1 m" = "steelblue", "20 m" = "firebrick")) +
  labs(title = "Individual Days Exceeding Retention Thresholds (Jitter Plot)",
       x = "Year", y = "Threshold Exceeded (1 = Yes)", color = "Diapause Depth") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5))

