
# GMB_retention_gom4_QC.R
#
# QC of the GoM4 retention rerun against the GoM3 Jul run, before the file goes to WP10.
#
# Input
#   PT_retention_GMB_gom4_superD_Forward_Jul.csv  -- PT_GMB_retention_v3.m output, GoM4
#     1 m above bottom, daily releases Jul 1 - Sep 30, 2016-2022 (expect 644 = 7 yr x 92),
#     2,509 particles seeded in GMB_200, tracked 60 days. Same settings as the GoM3 run
#     except the FVCOM forcing.
#   PT_retention_GMB_superD_Forward_Jul.csv       -- the GoM3 run (1987-2016), the template
#   PT_retention_all.csv                          -- 2025 file, only for the old-method check
#   All three are read from SPM_calanus_biomass/Context/NARW and never written.
#
# Checks (one section each)
#   2. format: same columns, same order, same names as the GoM3 file; Experiment; row count;
#      every release date present once
#   3. runs: n_snapshots = 61 and n_bad_particles = 0 in every release; failures listed
#   4. old_method_mean_150 vs the GoM4 Diapause1 rows of PT_retention_all.csv (2016-2022,
#      Aug 1 - Sep 30): should match to ~5e-9 (Excel truncation). A match means the same
#      tracks as the 2025 GoM4 run; only the calculation changed.
#   5. 2016, simulated by both FVCOM eras: GoM3 vs GoM4 for exposure_200 (the WP10 predictor)
#      and mean_ret_150, day by day (ratio of means, daily correlation) and as window means.
#      Defined like the connectivity comparison in WP10 06_build_annual.R section 6a:
#      ratio = GoM4 mean / GoM3 mean; r_daily = Pearson r across release days.
#   6. distribution of exposure_200, GoM4 vs GoM3 (GoM3 annual Aug-Sep mean 5.2 d, SD 2.4)
#
# First-year check: until the full file is in Context/NARW, the script reads the 2016-only CSV
# in QC/. Every check runs on whatever years the file holds; years not in it are reported as
# absent, not as failures.
#
# Output (out_dir)
#   qc_failed_releases.csv        releases with missing/truncated output or bad particles (header only if none)
#   qc_oldmethod_check.csv        one row per release matched to the 2025 file
#   qc_2016_daily.csv             2016, GoM3 and GoM4 values by release day
#   qc_2016_summary.csv           2016 ratio / correlation by metric and window
#   qc_exposure200_annual.csv     annual exposure_200 (Aug-Sep and Jul 4-31), both eras
#   qc_exposure200_dist.csv       release-level and annual distribution by era
#   qc_2016_daily.png, qc_exposure200_annual.png, qc_exposure200_boxplot.png

rm(list = ls())

library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)


# ---- Settings ------------------------------------------------------------------------------

narw_dir  <- "C:/Users/camer/Desktop/SPM_calanus_biomass/Context/NARW"    # read only

# GoM4 file: the full run once it is in Context/NARW; until then the 2016-only file from the
# first-year check (RUNBOOK step 7)
gom4_full <- file.path(narw_dir, "PT_retention_GMB_gom4_superD_Forward_Jul.csv")
gom4_2016 <- "C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/experiments/GMB_gom4_superD_Forward_Jul/QC/PT_retention_GMB_gom4_superD_Forward_Jul_2016only.csv"
gom4_file <- if (file.exists(gom4_full)) gom4_full else gom4_2016
gom3_file <- file.path(narw_dir, "PT_retention_GMB_superD_Forward_Jul.csv")
old_file  <- file.path(narw_dir, "PT_retention_all.csv")

out_dir   <- "C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/experiments/GMB_gom4_superD_Forward_Jul/QC"
dir.create(out_dir, showWarnings = FALSE)

exp_gom4   <- "GMB_gom4_superD_Forward_Jul"
years_gom4 <- 2016:2022


# ---- 1. Read -------------------------------------------------------------------------------
# read_csv keeps the four column names with spaces as they are, and reads NaN as NaN
# (is.na() is TRUE for it).

g4  <- read_csv(gom4_file, show_col_types = FALSE)
g3  <- read_csv(gom3_file, show_col_types = FALSE)
old <- read_csv(old_file,  show_col_types = FALSE)

cat("GoM4 file:", gom4_file, "\n")


# ---- 2. Format -----------------------------------------------------------------------------
# The WP10 loader binds the two files by row, so names and order must match the GoM3 file.

cat("\n==== 2. Format\n")
same_columns <- identical(names(g4), names(g3))
cat("columns identical to the GoM3 file (names + order):", same_columns, "\n")
if (!same_columns) {
  # side by side, padded with NA where one file has more columns
  n_col <- max(length(names(g3)), length(names(g4)))
  print(data.frame(gom3 = names(g3)[1:n_col], gom4 = names(g4)[1:n_col]))
}
cat("column names containing a space:", paste(names(g4)[grepl(" ", names(g4))], collapse = " | "), "(expect 4)\n")

cat("Experiment values:\n"); print(table(g4$Experiment))
experiment_ok <- all(g4$Experiment == exp_gom4)
cat("all rows Experiment ==", exp_gom4, ":", experiment_ok, "\n")

cat("rows:", nrow(g4), "(expect 644 for the full run; 92 per year)\n")
cat("releases per year:\n"); print(table(g4$Year))

# every Jul 1 - Sep 30 date of 2016-2022, to find missing or extra releases
g4 <- g4 %>% mutate(date = as.Date(sprintf("%d-%02d-%02d", Year, Month, Day)))

expected <- data.frame(date = do.call(c, lapply(years_gom4, function(y)
  seq(as.Date(paste0(y, "-07-01")), as.Date(paste0(y, "-09-30")), by = "day"))))
expected$Year <- as.integer(format(expected$date, "%Y"))

years_absent  <- setdiff(years_gom4, unique(g4$Year))
missing_dates <- expected %>% filter(Year %in% unique(g4$Year)) %>% anti_join(g4, by = "date")
extra_dates   <- g4 %>% anti_join(expected, by = "date")
n_dup_dates   <- sum(duplicated(g4$date))

cat("years not in the file:", if (length(years_absent) == 0) "none" else paste(years_absent, collapse = ", "), "\n")
cat("release dates missing within the years present:", nrow(missing_dates), "\n")
if (nrow(missing_dates) > 0) print(missing_dates$date)
cat("rows outside Jul 1 - Sep 30, 2016-2022:", nrow(extra_dates), "\n")
cat("duplicated release dates:", n_dup_dates, "\n")


# ---- 3. Runs: complete and clean? ----------------------------------------------------------
# n_snapshots: 61 = day 0-60; 0 = fiscm_group_001.nc missing; fewer = run stopped early.
# Missing or truncated releases have every retention column NaN (n_bad_particles too).
# The rules are checked in order, so each release gets its first problem.

cat("\n==== 3. Runs\n")
g4 <- g4 %>%
  mutate(status = case_when(n_snapshots == 0    ~ "missing output",
                            n_snapshots < 61    ~ "truncated",
                            n_bad_particles > 0 ~ "bad particles",
                            Particles != 2509   ~ "particle count not 2509",
                            horizon_days != 60  ~ "horizon not 60",
                            TRUE                ~ "ok"))

cat("n_snapshots = 61 in every release:     ", all(g4$n_snapshots == 61), "\n")
cat("n_bad_particles = 0 in every release:  ", all(g4$n_bad_particles %in% 0), "\n")
cat("release status:\n"); print(table(g4$status))

failed <- g4 %>%
  filter(status != "ok") %>%
  select(Year, Month, Day, n_snapshots, n_bad_particles, Particles, horizon_days, status)
if (nrow(failed) > 0) {
  cat("releases to rerun or check:\n"); print(as.data.frame(failed))
}
write_csv(failed, file.path(out_dir, "qc_failed_releases.csv"))

# missing values: only the medians may be NaN (more than half the particles never left)
ret_cols <- c("mean_ret_200", "median_ret_200", "frac_ret_200", "n_out_day0_200", "exposure_200",
              "mean_ret_150", "median_ret_150", "frac_ret_150", "exposure_150", "old_method_mean_150")
cat("NaN per column (GoM4; only median_* expected):\n")
print(sapply(g4[ret_cols], function(x) sum(is.na(x))))

# seeds are identical in both eras; the day-0 snapshot is a few minutes after release
cat("n_out_day0_200 range: GoM4", paste(range(g4$n_out_day0_200, na.rm = TRUE), collapse = "-"),
    "| GoM3", paste(range(g3$n_out_day0_200, na.rm = TRUE), collapse = "-"), "\n")


# ---- 4. Old method vs PT_retention_all.csv -------------------------------------------------
# The 2025 file's Diapause1 rows from 2016 on are the 2025 GoM4 run (GMB_gom4_superD_Forward,
# Aug 1 - Sep 30). old_method_mean_150 repeats that calculation on the new tracks. Excel cut
# the 2025 values to 11 characters, so differences up to ~5e-9 are rounding.

cat("\n==== 4. old_method_mean_150 vs PT_retention_all.csv (GoM4 Diapause1, Aug-Sep)\n")
old_g4 <- old %>%
  filter(Diapause_Depth == "Diapause1", Year >= 2016) %>%
  select(Year, Month, Day, old_file_mean = mean_retention_time)

xchk <- g4 %>%
  select(Year, Month, Day, old_method_mean_150, mean_ret_150) %>%
  inner_join(old_g4, by = c("Year", "Month", "Day")) %>%
  mutate(abs_diff = abs(old_method_mean_150 - old_file_mean))

n_old_expected <- sum(old_g4$Year %in% unique(g4$Year))
cat("releases matched:", nrow(xchk), "of", n_old_expected, "in the 2025 file for these years (427 for 2016-2022)\n")
cat("max |old_method_mean_150 - 2025 file|:", signif(max(xchk$abs_diff, na.rm = TRUE), 3), "days\n")
cat("releases differing by more than 1e-8:", sum(xchk$abs_diff > 1e-8, na.rm = TRUE), "\n")
if (any(xchk$abs_diff > 1e-6, na.rm = TRUE)) {
  cat("releases differing by more than 1e-6 (not rounding):\n")
  print(as.data.frame(xchk %>% filter(abs_diff > 1e-6)))
}
cat("corrected mean_ret_150 minus 2025 value, median:",
    round(median(xchk$mean_ret_150 - xchk$old_file_mean, na.rm = TRUE), 1), "days\n")
write_csv(xchk, file.path(out_dir, "qc_oldmethod_check.csv"))


# ---- 5. 2016: the same year in both FVCOM eras ---------------------------------------------
# Same seeds, same settings, same release days; only the FVCOM version differs.
# Windows:
#   Jul 1 - Sep 30  all 92 releases: the day-by-day comparison
#   Aug 1 - Sep 30  the window of the GoM3 reference numbers (and of the 2025 runs)
#   Jul 4 - Jul 31  RET_WINDOW = "lag4wk": the 28 release days before an Aug 1 SPUE window,
#                   the window WP10 averages exposure_200 over

cat("\n==== 5. 2016, GoM3 vs GoM4\n")
pair16 <- g3 %>%
  filter(Year == 2016) %>%
  select(Month, Day, exposure_200, mean_ret_150) %>%
  inner_join(g4 %>% filter(Year == 2016) %>% select(Month, Day, exposure_200, mean_ret_150),
             by = c("Month", "Day"), suffix = c("_GoM3", "_GoM4")) %>%
  mutate(date = as.Date(sprintf("2016-%02d-%02d", Month, Day)))

cat("2016 releases paired:", nrow(pair16), "(expect 92)\n")

# long: one row per release x metric, GoM3 and GoM4 side by side
pair16_m <- pair16 %>%
  pivot_longer(c(exposure_200_GoM3, exposure_200_GoM4, mean_ret_150_GoM3, mean_ret_150_GoM4),
               names_to = c("metric", "era"), names_pattern = "(.*)_(GoM[34])",
               values_to = "value") %>%
  pivot_wider(names_from = era, values_from = value)

# stack the three windows, then summarise once
s16 <- bind_rows(
  pair16_m %>% mutate(window = "1 Jul 1-Sep 30 (all)"),
  pair16_m %>% filter(Month %in% 8:9) %>% mutate(window = "2 Aug 1-Sep 30"),
  pair16_m %>% filter(Month == 7, Day >= 4) %>% mutate(window = "3 Jul 4-31 (lag4wk)")
) %>%
  group_by(metric, window) %>%
  summarise(n_days            = sum(!is.na(GoM3) & !is.na(GoM4)),
            mean_GoM3         = mean(GoM3, na.rm = TRUE),
            mean_GoM4         = mean(GoM4, na.rm = TRUE),
            ratio             = mean_GoM4 / mean_GoM3,
            r_daily           = cor(GoM3, GoM4, use = "complete.obs"),
            rho_daily         = cor(GoM3, GoM4, use = "complete.obs", method = "spearman"),
            mean_abs_diff     = mean(abs(GoM4 - GoM3), na.rm = TRUE),
            max_abs_diff      = max(abs(GoM4 - GoM3), na.rm = TRUE),
            pct_days_GoM4_higher = 100 * mean(GoM4 > GoM3, na.rm = TRUE),
            .groups = "drop")

print(as.data.frame(s16), digits = 3)

# On the scale WP10 uses: log of the Jul 4-31 mean of exposure_200. How big is the 2016
# version difference next to the between-year spread of the predictor in GoM3 (1987-2016)?
g3_lag4wk <- g3 %>%
  filter(Month == 7, Day >= 4) %>%
  group_by(Year) %>%
  summarise(exp200 = mean(exposure_200, na.rm = TRUE), .groups = "drop")
sd_log_g3 <- sd(log(g3_lag4wk$exp200))

lag16      <- s16 %>% filter(metric == "exposure_200", window == "3 Jul 4-31 (lag4wk)")
d_log_2016 <- log(lag16$mean_GoM4) - log(lag16$mean_GoM3)
cat(sprintf("\nWP10 predictor log(exposure_200), Jul 4-31, 2016: GoM3 %.2f, GoM4 %.2f; difference %.2f = %.1f GoM3 between-year SDs (SD %.2f)\n",
            log(lag16$mean_GoM3), log(lag16$mean_GoM4), d_log_2016, d_log_2016 / sd_log_g3, sd_log_g3))

write_csv(pair16, file.path(out_dir, "qc_2016_daily.csv"))
write_csv(s16,    file.path(out_dir, "qc_2016_summary.csv"))

# figure: release-day series, one panel per metric; ratio and r of all 92 days in the strip
strip16 <- s16 %>%
  filter(window == "1 Jul 1-Sep 30 (all)") %>%
  mutate(panel = sprintf("%s   (GoM4/GoM3 = %.2f, daily r = %.2f)", metric, ratio, r_daily)) %>%
  select(metric, panel)

p16 <- pair16_m %>%
  pivot_longer(c(GoM3, GoM4), names_to = "era", values_to = "value") %>%
  left_join(strip16, by = "metric") %>%
  ggplot(aes(date, value, colour = era)) +
  annotate("rect", xmin = as.Date("2016-07-04"), xmax = as.Date("2016-07-31"),
           ymin = -Inf, ymax = Inf, fill = "grey90") +
  geom_line(linewidth = 0.7) +
  facet_wrap(~ panel, ncol = 1, scales = "free_y") +
  scale_colour_manual(values = c(GoM3 = "grey35", GoM4 = "#D55E00")) +
  labs(title = "2016: GMB retention simulated by both FVCOM eras",
       subtitle = "Same seeds and settings; grey band = Jul 4-31 (WP10 lag4wk window)",
       x = "release date", y = "days", colour = "FVCOM era") +
  theme_minimal(base_size = 12)

ggsave(file.path(out_dir, "qc_2016_daily.png"), p16, width = 9, height = 7, dpi = 150, bg = "white")


# ---- 6. Distribution of exposure_200, GoM4 vs GoM3 ------------------------------------------
# Annual means over two windows: Aug 1 - Sep 30 (the GoM3 reference: mean 5.2 d, SD 2.4) and
# Jul 4 - 31 (what WP10 averages, then logs). Each GoM4 year is placed in the GoM3 annual
# distribution (z-score and percentile). GoM3 2011-2016 is shown as well, because GoM4 years
# are all post-2010: comparing them with all GoM3 years mixes era with period.

cat("\n==== 6. exposure_200, GoM4 vs GoM3\n")
both <- bind_rows(
  g3 %>% select(Year, Month, Day, exposure_200, mean_ret_150) %>% mutate(era = "GoM3"),
  g4 %>% select(Year, Month, Day, exposure_200, mean_ret_150) %>% mutate(era = "GoM4")
)

annual <- both %>%
  group_by(era, Year) %>%
  summarise(exp200_AugSep = mean(exposure_200[Month %in% 8:9], na.rm = TRUE),
            exp200_lag4wk = mean(exposure_200[Month == 7 & Day >= 4], na.rm = TRUE),
            ret150_AugSep = mean(mean_ret_150[Month %in% 8:9], na.rm = TRUE),
            .groups = "drop")

# GoM3 reference values
g3_ann     <- annual %>% filter(era == "GoM3")
mu_aug_g3  <- mean(g3_ann$exp200_AugSep)
sd_aug_g3  <- sd(g3_ann$exp200_AugSep)
mu_log_g3  <- mean(log(g3_ann$exp200_lag4wk))
cat(sprintf("GoM3 annual Aug-Sep exposure_200: mean %.2f d, SD %.2f (expect 5.2, 2.4), %d years\n",
            mu_aug_g3, sd_aug_g3, nrow(g3_ann)))

annual <- annual %>%
  mutate(z_AugSep_vs_GoM3   = (exp200_AugSep - mu_aug_g3) / sd_aug_g3,
         pctile_AugSep_GoM3 = 100 * sapply(exp200_AugSep, function(v) mean(g3_ann$exp200_AugSep <= v)),
         z_log_lag4wk_vs_GoM3 = (log(exp200_lag4wk) - mu_log_g3) / sd_log_g3)

cat("\nGoM4 years in the GoM3 distribution:\n")
print(as.data.frame(annual %>% filter(era == "GoM4")), digits = 3)

# distribution summaries: annual (Aug-Sep means) and release-level (all Jul-Sep releases)
dist <- bind_rows(
  annual %>% mutate(group = era) %>%
    group_by(group) %>%
    summarise(level = "annual Aug-Sep mean", n = n(),
              mean = mean(exp200_AugSep), sd = sd(exp200_AugSep),
              min = min(exp200_AugSep), median = median(exp200_AugSep), max = max(exp200_AugSep),
              .groups = "drop"),
  annual %>% filter(era == "GoM3", Year >= 2011) %>% mutate(group = "GoM3 2011-2016") %>%
    group_by(group) %>%
    summarise(level = "annual Aug-Sep mean", n = n(),
              mean = mean(exp200_AugSep), sd = sd(exp200_AugSep),
              min = min(exp200_AugSep), median = median(exp200_AugSep), max = max(exp200_AugSep),
              .groups = "drop"),
  both %>% mutate(group = era) %>%
    group_by(group) %>%
    summarise(level = "release, Jul-Sep", n = sum(!is.na(exposure_200)),
              mean = mean(exposure_200, na.rm = TRUE), sd = sd(exposure_200, na.rm = TRUE),
              min = min(exposure_200, na.rm = TRUE), median = median(exposure_200, na.rm = TRUE),
              max = max(exposure_200, na.rm = TRUE),
              .groups = "drop")
)
cat("\nexposure_200 distribution (days):\n")
print(as.data.frame(dist), digits = 3)

write_csv(annual, file.path(out_dir, "qc_exposure200_annual.csv"))
write_csv(dist,   file.path(out_dir, "qc_exposure200_dist.csv"))

# figure: annual Aug-Sep means, both eras, GoM3 mean +/- 1 SD shaded
p_ann <- ggplot(annual, aes(Year, exp200_AugSep, colour = era)) +
  annotate("rect", xmin = -Inf, xmax = Inf, ymin = mu_aug_g3 - sd_aug_g3, ymax = mu_aug_g3 + sd_aug_g3,
           fill = "grey92") +
  geom_hline(yintercept = mu_aug_g3, linetype = "dashed", colour = "grey50") +
  geom_line(linewidth = 0.7) +
  geom_point(size = 2) +
  scale_colour_manual(values = c(GoM3 = "grey35", GoM4 = "#D55E00")) +
  labs(title = "exposure_200, annual mean of Aug 1 - Sep 30 releases",
       subtitle = "Band and dashed line: GoM3 1987-2016 mean +/- 1 SD; 2016 shown in both eras",
       x = NULL, y = "days inside GMB_200 (of 60)", colour = "FVCOM era") +
  theme_minimal(base_size = 12)

ggsave(file.path(out_dir, "qc_exposure200_annual.png"), p_ann, width = 9, height = 5, dpi = 150, bg = "white")

# figure: release-level values by year (all Jul-Sep releases), 2016 side by side
p_box <- ggplot(both, aes(factor(Year), exposure_200, fill = era)) +
  geom_boxplot(outlier.size = 0.5, width = 0.7, position = position_dodge2(preserve = "single")) +
  scale_fill_manual(values = c(GoM3 = "grey70", GoM4 = "#D55E00")) +
  scale_x_discrete(breaks = as.character(seq(1987, 2022, by = 2))) +
  labs(title = "exposure_200 by release, Jul 1 - Sep 30", x = NULL,
       y = "days inside GMB_200 (of 60)", fill = "FVCOM era") +
  theme_minimal(base_size = 12) +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5))

ggsave(file.path(out_dir, "qc_exposure200_boxplot.png"), p_box, width = 11, height = 5, dpi = 150, bg = "white")


# ---- 7. Summary ----------------------------------------------------------------------------

cat("\n================ SUMMARY ================\n")
cat("columns match GoM3 file:          ", same_columns, "\n")
cat("Experiment correct in every row:  ", experiment_ok, "\n")
cat("rows:", nrow(g4), "| years:", paste(sort(unique(g4$Year)), collapse = " "),
    "| absent:", if (length(years_absent) == 0) "none" else paste(years_absent, collapse = " "), "\n")
cat("missing dates / extra / duplicated:", nrow(missing_dates), "/", nrow(extra_dates), "/", n_dup_dates, "\n")
cat("releases not ok (missing, truncated, bad particles):", nrow(failed), "\n")
cat("old method vs 2025 file: matched", nrow(xchk), "of", n_old_expected, "| max |diff|",
    signif(max(xchk$abs_diff, na.rm = TRUE), 3), "\n")
for (i in which(s16$window == "1 Jul 1-Sep 30 (all)" | s16$window == "3 Jul 4-31 (lag4wk)")) {
  cat(sprintf("2016 %-13s %-20s GoM3 %5.2f  GoM4 %5.2f  ratio %.2f  daily r %.2f\n",
              s16$metric[i], s16$window[i], s16$mean_GoM3[i], s16$mean_GoM4[i], s16$ratio[i], s16$r_daily[i]))
}
g4_ann <- annual %>% filter(era == "GoM4")
cat(sprintf("exposure_200 annual Aug-Sep: GoM3 %.2f +/- %.2f | GoM4 %.2f +/- %.2f (range %.2f-%.2f)\n",
            mu_aug_g3, sd_aug_g3, mean(g4_ann$exp200_AugSep), sd(g4_ann$exp200_AugSep),
            min(g4_ann$exp200_AugSep), max(g4_ann$exp200_AugSep)))
cat("\nWrote QC tables and figures to", out_dir, "\n")
