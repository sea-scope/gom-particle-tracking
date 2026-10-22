
rm(list = ls())

library(ggplot2)
library(readr)
library(dplyr)

df <- read_csv("C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/CINAR_results/retention/PT_retention_all.csv")

df$Day <- as.numeric(df$Day)
df$Year <- as.factor(df$Year)

# August, 1 m diapause depth, 
df_summary <- df %>%
  filter(Month == 8, Diapause_Depth == "Diapause1") %>%
  mutate(Threshold_Exceeded = mean_retention_time > 13) %>%
  group_by(Year) %>%
  summarise(Count = sum(Threshold_Exceeded, na.rm = TRUE), .groups = 'drop')

year_labels <- levels(df_summary$Year)
show_labels <- ifelse(seq_along(year_labels) %% 2 == 1, year_labels, "")

p <- ggplot(df_summary, aes(x = factor(Year), y = Count)) +
  geom_bar(stat = "identity", fill = "#005f73", width = 0.8) +
  scale_x_discrete(labels = show_labels) +
  labs(x = NULL, y = "Number of Days") +
  theme_minimal(base_size = 18) +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5),
        legend.position = "none")

setwd("C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/CINAR_results/PT_ouput_figures")


ggsave(
  filename = "Retention_threshold_days.png",
  plot = p,
  width = 10,
  height = 4,
  units = "in",
  dpi = 600,
  bg = "white"
)
