
# GMB_retention_v3.R
#
# Figures and summary tables for the corrected GMB retention run.
# Replaces GMB_retention.R / GMB_retention_v2.R / Retention_threshold_plot.R
# (OneDrive R/CINAR, now Dropbox _to_sort/onedrive/R/CINAR), which used PT_retention_all.csv.
#
# Input
#   PT_retention_GMB_superD_Forward_Jul.csv  -- PT_GMB_retention_v3.m output
#     GoM3, 1 m above bottom, daily releases Jul 1 - Sep 30, 1987-2016 (2,760 releases),
#     each release = 2,509 particles seeded in GMB_200, tracked 60 days.
#     mean_ret_150 = mean days to first exit from GMB_150, capped at 60 (area under the
#     survival curve from day 0). frac_ret_150 = fraction still inside at day 60.
#   PT_retention_all.csv  -- 2025 file, only for the old-vs-corrected comparison.
#
# Polygon: GMB_150 throughout. GMB_200 first-exit retention is ~2-3 days in every
# release (tidal excursion across a ~14 km wide polygon), so it is only carried in
# the tables for reference.
#
# Periods: 1987-2010 vs 2011-2016, split where annual retention drops.
#
# Output (out_dir)
#   fig1_annual_retention_boxplot.png    release-level retention by year
#   fig2_days_majority_retained.png      release days per year with >50% still in GMB at day 60
#                                        (replaces Retention_threshold_days.png / >13-day counts)
#   fig3_seasonal_by_period.png          retention by release day, mean +/- SD across years
#   fig4_old_vs_corrected_annual.png     2025 calculation vs corrected, Aug-Sep 1987-2015
#   retention_summary_table.csv          overall / by month / by period
#   retention_annual_table.csv           one row per year

rm(list = ls())

library(readr)
library(dplyr)
library(ggplot2)


# ---- Paths --------------------------------------------------------------------------------

base_dir <- "outputs/retention"
new_file <- file.path(base_dir, "PT_retention_GMB_superD_Forward_Jul.csv")
old_file <- file.path(base_dir, "PT_retention_all.csv")
out_dir  <- file.path(base_dir, "retention_v3")

dir.create(out_dir, showWarnings = FALSE)


# ---- Load corrected retention --------------------------------------------------------------

ret <- read_csv(new_file, show_col_types = FALSE)

# release date, days since Jul 1 (same axis every year, no leap-year shift), period label
ret <- ret %>%
  mutate(release_date  = as.Date(sprintf("%d-%02d-%02d", Year, Month, Day)),
         day_since_jul1 = as.numeric(release_date - as.Date(paste0(Year, "-07-01"))),
         month_label   = factor(month.abb[Month], levels = c("Jul", "Aug", "Sep")),
         period        = ifelse(Year <= 2010, "1987-2010", "2011-2016"))

# QC: these should all be 0 (checked on poseidon, repeated here so the script stands alone)
cat("Releases:", nrow(ret), "\n")
cat("Missing / truncated (n_snapshots != 61):", sum(ret$n_snapshots != 61), "\n")
cat("Releases with bad particles:", sum(ret$n_bad_particles > 0), "\n")
cat("Releases with >50% still inside at day 60 (median undefined):",
    sum(is.na(ret$median_ret_150)), "of", nrow(ret), "\n")

period_colors <- c("1987-2010" = "#005f73", "2011-2016" = "#ee9b00")


# ---- Figure 1: release-level retention by year ---------------------------------------------
# Each box = the 92 daily releases (Jul 1 - Sep 30) of one year. White dot = annual mean.
# Dashed line = 60-day tracking limit: values pile up there in high-retention years.

year_breaks <- as.character(seq(1987, 2016, by = 2))

p1 <- ggplot(ret, aes(x = factor(Year), y = mean_ret_150, fill = period)) +
  geom_hline(yintercept = 60, linetype = "dashed", color = "grey50") +
  geom_boxplot(outlier.size = 0.6, width = 0.7) +
  stat_summary(fun = mean, geom = "point", shape = 21, size = 2, fill = "white") +
  scale_fill_manual(values = period_colors, name = NULL) +
  scale_x_discrete(breaks = year_breaks) +
  scale_y_continuous(limits = c(0, 60), breaks = seq(0, 60, 10)) +
  labs(x = NULL, y = "Mean retention time (days)") +
  theme_minimal(base_size = 16) +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5),
        legend.position = "top")

ggsave(file.path(out_dir, "fig1_annual_retention_boxplot.png"), p1,
       width = 10, height = 5, units = "in", dpi = 600, bg = "white")


# ---- Figure 2: release days per year with most particles still in GMB at day 60 ------------
# Direct replacement for the ">13 days" count (poster, NYSERDA slide 8). With the corrected
# metric nearly every release exceeds 13 days, so the count uses frac_ret_150 > 0.5 instead:
# the releases where more than half the particles never left GMB_150 in 60 days.
# Stacked by release month; maximum 92 per year.

days_majority <- ret %>%
  group_by(Year, month_label) %>%
  summarise(n_days = sum(frac_ret_150 > 0.5), .groups = "drop")

p2 <- ggplot(days_majority, aes(x = factor(Year), y = n_days, fill = month_label)) +
  geom_col(width = 0.8) +
  scale_fill_manual(values = c("Jul" = "#94d2bd", "Aug" = "#0a9396", "Sep" = "#005f73"),
                    name = "Release month") +
  scale_x_discrete(breaks = year_breaks) +
  labs(x = NULL, y = "Release days with >50%\nretained at day 60") +
  theme_minimal(base_size = 16) +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5),
        legend.position = "top")

ggsave(file.path(out_dir, "fig2_days_majority_retained.png"), p2,
       width = 10, height = 5, units = "in", dpi = 600, bg = "white")


# ---- Figure 3: seasonal pattern by release day ---------------------------------------------
# For each release day, mean (line) and SD (ribbon) of mean_ret_150 across the years in each
# period. 1987-2010 = 24 years per point, 2011-2016 = 6, so the later line is noisier.

seasonal <- ret %>%
  group_by(period, day_since_jul1) %>%
  summarise(mean_ret = mean(mean_ret_150),
            sd_ret   = sd(mean_ret_150),
            .groups  = "drop")

p3 <- ggplot(seasonal, aes(x = day_since_jul1, y = mean_ret, color = period, fill = period)) +
  geom_ribbon(aes(ymin = pmax(mean_ret - sd_ret, 0), ymax = pmin(mean_ret + sd_ret, 60)),
              alpha = 0.2, color = NA) +
  geom_line(linewidth = 1) +
  scale_color_manual(values = period_colors, name = NULL) +
  scale_fill_manual(values = period_colors, name = NULL) +
  scale_x_continuous(breaks = c(0, 31, 62), labels = c("Jul 1", "Aug 1", "Sep 1")) +
  scale_y_continuous(limits = c(0, 60), breaks = seq(0, 60, 10)) +
  labs(x = "Release date", y = "Mean retention time (days)") +
  theme_minimal(base_size = 16) +
  theme(legend.position = "top")

ggsave(file.path(out_dir, "fig3_seasonal_by_period.png"), p3,
       width = 8, height = 5, units = "in", dpi = 600, bg = "white")


# ---- Old vs corrected (Aug-Sep, 1987-2015) -------------------------------------------------
# The 2025 file's 1 m GoM3 rows are the same FISCM runs as Aug-Sep 1987-2015 here, so they
# pair one-to-one by release date. 2016 is excluded: the 2025 file's 2016 came from GoM4.

old <- read_csv(old_file, show_col_types = FALSE) %>%
  filter(Diapause_Depth == "Diapause1", Year <= 2015) %>%
  select(Excel_Date, old_mean = mean_retention_time)

cmp <- ret %>%
  inner_join(old, by = "Excel_Date")

# validation: old_method_mean_150 repeats the 2025 calculation, so this should be ~0
# (differences of ~1e-8 are Excel rounding in the 2025 file)
cat("\nOld vs corrected: paired releases =", nrow(cmp), "\n")
cat("Max |2025 file - old_method_mean_150| =", max(abs(cmp$old_mean - cmp$old_method_mean_150)), "\n")
cat("Release level: r =", round(cor(cmp$old_mean, cmp$mean_ret_150), 2),
    " Spearman =", round(cor(cmp$old_mean, cmp$mean_ret_150, method = "spearman"), 2), "\n")

cmp_annual <- cmp %>%
  group_by(Year) %>%
  summarise(old_mean = mean(old_mean),
            new_mean = mean(mean_ret_150),
            .groups  = "drop")

cat("Annual level:  r =", round(cor(cmp_annual$old_mean, cmp_annual$new_mean), 2),
    " Spearman =", round(cor(cmp_annual$old_mean, cmp_annual$new_mean, method = "spearman"), 2), "\n")


# ---- Figure 4: old vs corrected annual means -----------------------------------------------
# Methods / record figure, not for the main results.

cmp_long <- bind_rows(
  data.frame(Year = cmp_annual$Year, value = cmp_annual$old_mean, method = "2025 calculation"),
  data.frame(Year = cmp_annual$Year, value = cmp_annual$new_mean, method = "Corrected")
)

p4 <- ggplot(cmp_long, aes(x = Year, y = value, color = method)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  scale_color_manual(values = c("2025 calculation" = "grey50", "Corrected" = "#005f73"), name = NULL) +
  scale_y_continuous(limits = c(0, 60), breaks = seq(0, 60, 10)) +
  labs(x = NULL, y = "Mean retention time (days)\nAug-Sep releases, 1 m above bottom") +
  theme_minimal(base_size = 16) +
  theme(legend.position = "top")

ggsave(file.path(out_dir, "fig4_old_vs_corrected_annual.png"), p4,
       width = 10, height = 5, units = "in", dpi = 600, bg = "white")


# ---- Summary table: overall / by month / by period -----------------------------------------
# Stack three copies of the data with a group label, then summarise once.

summary_table <- bind_rows(
  ret %>% mutate(group = "All, Jul-Sep 1987-2016"),
  ret %>% mutate(group = paste("Release month", month_label)),
  ret %>% mutate(group = paste("Period", period))
) %>%
  group_by(group) %>%
  # output names differ from the input columns on purpose: inside summarise(), a new column
  # named mean_ret_150 would replace the release values for every line after it
  summarise(n_releases            = n(),
            ret150_mean           = mean(mean_ret_150),
            ret150_sd             = sd(mean_ret_150),
            ret150_cv             = sd(mean_ret_150) / mean(mean_ret_150),
            ret150_median         = median(mean_ret_150),
            ret150_min            = min(mean_ret_150),
            ret150_max            = max(mean_ret_150),
            frac150_mean          = mean(frac_ret_150),
            pct_majority_retained = 100 * mean(frac_ret_150 > 0.5),
            ret200_mean           = mean(mean_ret_200),
            .groups = "drop")

write_csv(summary_table, file.path(out_dir, "retention_summary_table.csv"))
print(summary_table, width = Inf)


# ---- Annual table --------------------------------------------------------------------------

annual_table <- ret %>%
  group_by(Year, period) %>%
  summarise(n_releases               = n(),
            ret150_mean              = mean(mean_ret_150),
            ret150_sd                = sd(mean_ret_150),
            frac150_mean             = mean(frac_ret_150),
            n_days_majority_retained = sum(frac_ret_150 > 0.5),
            ret200_mean              = mean(mean_ret_200),
            .groups = "drop")

write_csv(annual_table, file.path(out_dir, "retention_annual_table.csv"))

cat("\nWrote figures and tables to", out_dir, "\n")
