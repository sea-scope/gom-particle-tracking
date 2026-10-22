



rm(list = ls())

# Load libraries
library(ggplot2)
library(RColorBrewer)
library(readr)
library(dplyr)
library(tidyr)
library(car)
library(colorspace)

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

df_sum_tbl <- df %>%
  group_by(Diapause_Depth, Period) %>%
  summarise(
    Correlation = cor(mean_retention_time, median_retention_time, use = "complete.obs"),
    Variance_Mean = var(mean_retention_time, na.rm = TRUE),
    Variance_Median = var(median_retention_time, na.rm = TRUE),
    SD_Mean = sd(mean_retention_time, na.rm = TRUE),
    SD_Median = sd(median_retention_time, na.rm = TRUE),
    Mean_Mean = mean(mean_retention_time, na.rm = TRUE),
    Mean_Median = mean(median_retention_time, na.rm = TRUE),
    Min_Mean = min(mean_retention_time, na.rm = TRUE),
    Max_Mean = max(mean_retention_time, na.rm = TRUE),
    Min_Median = min(median_retention_time, na.rm = TRUE),
    Max_Median = max(median_retention_time, na.rm = TRUE),
    CV_Mean = SD_Mean / Mean_Mean,
    CV_Median = SD_Median / Mean_Median,
    .groups = 'drop'
  ) %>%
  select(Diapause_Depth, Period,
         Mean_Mean, Mean_Median, Min_Mean, Max_Mean, Min_Median, Max_Median,
         Correlation, Variance_Mean, Variance_Median,
         SD_Mean, SD_Median, CV_Mean, CV_Median) %>%
  print()

write.table(df_sum_tbl, file = "clipboard", sep = "\t", row.names = FALSE)

library(car)

# Levene's test: variance between models at each depth
leveneTest(mean_retention_time ~ Period, data = df %>% filter(Diapause_Depth == "Diapause20"))
leveneTest(mean_retention_time ~ Period, data = df %>% filter(Diapause_Depth == "Diapause1"))

# Levene's test: variance between depths in each model
leveneTest(mean_retention_time ~ Diapause_Depth, data = df %>% filter(Period == "GoM3"))
leveneTest(mean_retention_time ~ Diapause_Depth, data = df %>% filter(Period == "GoM4"))

# ANOVA
anova_result <- aov(mean_retention_time ~ Period * Diapause_Depth, data = df)
summary(anova_result)



# Correlation of mean_retention_time between depths, grouped by Period
df_wide <- df %>%
  select(Year, Period, DayOfYear, Diapause_Depth, mean_retention_time) %>%
  pivot_wider(names_from = Diapause_Depth, values_from = mean_retention_time)

cor_results <- df_wide %>%
  group_by(Period) %>%
  summarise(Correlation_1m_20m = cor(Diapause1, Diapause20, use = "complete.obs"))

print(cor_results)
















# scatter plot median vs mean by model and depth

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

# Generate 35 distinct qualitative colors
my_colors <- qualitative_hcl(36, palette = "Dark 3")  # Other options: "Set 3", "Dark 3"

# Line plot: Mean Retention Time by Day, colored by Year, faceted by Diapause Depth
ggplot(df, aes(x = DayOfYear, y = mean_retention_time, group = Year, color = Year)) +
  geom_line(alpha = 0.2) +
  geom_point(alpha = 0.6) +
  facet_wrap(~ Diapause_Depth) +
  scale_color_manual(values = my_colors) +
  labs(title = "Mean Retention Time by Day of Year and Diapause Depth",
       x = "Day of Year",
       y = "Mean Retention Time (days)") +
  theme_minimal()

# Smoothed Mean Retention Time by Day and Diapause Depth
ggplot(df, aes(x = DayOfYear, y = mean_retention_time, color = Year)) +
  geom_smooth(se = FALSE, method = "loess", span = 0.2) +
  facet_wrap(~ Diapause_Depth) +
  scale_color_manual(values = my_colors) +
  labs(title = "Smoothed Mean Retention Time by Day and Diapause Depth",
       x = "Day Of Year",
       y = "Mean Retention Time (days)",
       color = "Year") +
  theme_minimal()


df$Diapause_Depth<-as.character(df$Diapause_Depth)


# Label Diapause depth
df <- df %>%
  mutate(Diapause_Label = dplyr::recode(Diapause_Depth,
                                        "Diapause1" = "1 m",
                                        "Diapause20" = "20 m"))



# Step 1: Create threshold-exceeded flags
df_thresh <- df %>%
  mutate(Threshold_Exceeded = case_when(
    Diapause_Depth == "Diapause1"  ~ mean_retention_time > 13,
    Diapause_Depth == "Diapause20" ~ mean_retention_time > 4,
    TRUE ~ NA
  ))

# Step 2: Split into two separate depth datasets
df_1m <- df_thresh %>%
  filter(Diapause_Depth == "Diapause1") %>%
  select(Year, Period, DayOfYear, Exceed_1m = Threshold_Exceeded)

df_20m <- df_thresh %>%
  filter(Diapause_Depth == "Diapause20") %>%
  select(Year, Period, DayOfYear, Exceed_20m = Threshold_Exceeded)

# Step 3: Join day-by-day
df_joined <- inner_join(df_1m, df_20m, by = c("Year", "Period", "DayOfYear"))

# Step 4: Correlation between daily exceedance status
cor_result <- cor(df_joined$Exceed_1m, df_joined$Exceed_20m, use = "complete.obs")
print(paste("Correlation between threshold exceedance (1m vs 20m, daily):", round(cor_result, 3)))

# Step 5: Optional ANOVA
# Does exceedance at 1m predict exceedance at 20m?
anova_exceed <- aov(Exceed_20m ~ Exceed_1m, data = df_joined)
summary(anova_exceed)















df_summary <- df %>%
  filter(Month == 8) %>%
  mutate(Threshold_Exceeded = case_when(
    Diapause_Depth == "Diapause1"  ~ mean_retention_time > 13,
    Diapause_Depth == "Diapause20" ~ mean_retention_time > 4,
    TRUE ~ NA
  )) %>%
  mutate(Diapause_Label = dplyr::recode(Diapause_Depth,
                                        "Diapause1" = "1 m",
                                        "Diapause20" = "20 m")) %>%
  group_by(Year, Diapause_Label) %>%
  summarise(Count = sum(Threshold_Exceeded, na.rm = TRUE), .groups = 'drop')


# --- Bar Plot ---
ggplot(df_summary, aes(x = factor(Year), y = Count, fill = Diapause_Label)) +
  geom_bar(stat = "identity", position = position_dodge(width = 0.9), width = 0.8) +
  scale_fill_manual(values = c("1 m" = "steelblue", "20 m" = "firebrick")) +
  labs(title = "Days in August Exceeding Retention Thresholds by Year (4 days, 20 m; 13 days, 1 m)",
       x = "Year", y = "Number of Days", fill = "Diapause Depth") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5))


df_summary <- df %>%
  filter(Month == 9) %>%
  mutate(Threshold_Exceeded = case_when(
    Diapause_Depth == "Diapause1"  ~ mean_retention_time > 13,
    Diapause_Depth == "Diapause20" ~ mean_retention_time > 4,
    TRUE ~ NA
  )) %>%
  mutate(Diapause_Label = dplyr::recode(Diapause_Depth,
                                        "Diapause1" = "1 m",
                                        "Diapause20" = "20 m")) %>%
  group_by(Year, Diapause_Label) %>%
  summarise(Count = sum(Threshold_Exceeded, na.rm = TRUE), .groups = 'drop')


# --- Bar Plot ---
ggplot(df_summary, aes(x = factor(Year), y = Count, fill = Diapause_Label)) +
  geom_bar(stat = "identity", position = position_dodge(width = 0.9), width = 0.8) +
  scale_fill_manual(values = c("1 m" = "steelblue", "20 m" = "firebrick")) +
  labs(title = "Days in September Exceeding Retention Thresholds by Year (4 days, 20 m; 13 days, 1 m)",
       x = "Year", y = "Number of Days", fill = "Diapause Depth") +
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

