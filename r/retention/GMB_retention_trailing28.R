# GMB_retention_trailing28.R
#
# Trailing 28-day retention leading into each SPUE day: candidate WP10 retention predictors
# (CT 2026-11-08; replaces lag4wk in both the 2-week and the annual analysis). Builds the
# per-SPUE-day file, checks it, and compares the candidates on their own properties -- no
# SPUE -- so one can be chosen before anything is fitted.
#
# Window
#   For a SPUE day t, follow the release made on t - 28 (2,509 particles seeded in GMB_200,
#   1 m above bottom) through its days 1-28; day 28 is t itself. One release per SPUE day, so
#   a 2-week bin averages 14 releases (about one spring-neap cycle).
#     bin 3 (Jul 29 - Aug 11)          releases Jul 1 - Jul 14
#     annual window (Aug 1 - Sep 30)   releases Jul 4 - Sep 2
#   28 days is the longest look-back the Jul 1 - Sep 30 releases allow for bin 3.
#
# Candidates: each a fraction of the release's particles (0-1), from the daily curves
#   occ200_mean28  mean fraction inside GMB_200 (the >200 m deep core, 226 km2) over days 1-28,
#                  particles that leave and come back counted (= 28-day exposure_200 / 28).
#                  The Oct 2026 metric cut to 28 days. The core empties within about a week,
#                  so it mostly measures how fast it empties. Compared as log.
#   frac150_28     fraction that has NEVER left GMB_150 (150 m isobath, 2,312 km2 -- the SPUE
#                  polygon) by day 28 = S150 at day 28 (the 28-day version of frac_ret_150).
#   occ150_28      fraction inside GMB_150 on day 28 (the SPUE day), returns counted
#                  = occ150 at day 28.
#   The two GMB_150 fractions are compared as logit (bounded 0-1).
#   Not a candidate: a day-28 count in GMB_200 (S200 is 0 in every release by day 28; occ200 is
#   0 in 77% of GoM3 releases).
#   A bin or window value = the candidate's mean over its SPUE days, then transformed.
#
# DECISION (CT, 2026-11-08, from this comparison, before any fit against SPUE)
#   main          occ150_28, raw scale (no transform)
#   sensitivity   frac150_28
#   occ200_mean28 is not used; it stays in the output file as the record of the GMB_200 option.
#   Reasons:
#   - presence in the whale (SPUE) polygon on the SPUE day is what matters ecologically;
#     short crossings of the 150 m isobath do not (low frac150_28 years are years when the
#     cloud crossed the line at least once: 2011 frac150_28 0.08, occ150_28 0.69)
#   - well-behaved untransformed (skew bin -0.08, annual 0.35; the logit makes it worse)
#   - real bin-level variance in both eras (bin SD 0.083 GoM3, 0.11 GoM4; 45% of GoM3 bin
#     variance within years)
#   - GoM3 and GoM4 on the same scale (2016 ratio 1.05; no GoM4 year outside the GoM3 range)
#   The day-28 snapshot depends on tidal phase; snapshots are at the same clock time, so the
#   M2 phase shifts ~50 min a day and the 14 releases of a bin sample about one full tidal
#   cycle -- the bin mean averages it out. Annual range is narrow (0.69-0.96).
#
# For comparison only: lag4wk = mean exposure_200 (days of 60) over the 28 releases before the
# window start -- the main choice 2026-10-01 to 11-08 -- as log.
#
# Input (read only)
#   PT_retention_curves_GMB_superD_Forward_Jul.csv        GoM3 1987-2016, Context/NARW
#   PT_retention_curves_GMB_gom4_superD_Forward_Jul.csv   GoM4 2016-2022, PT_workflow/experiments/
#     one row per release x day 0-60: S200, S150, occ200, occ150 (PT_GMB_retention_v3.m)
#   PT_retention_GMB_superD_Forward_Jul.csv / PT_retention_GMB_gom4_superD_Forward_Jul.csv
#     release-level files, Context/NARW: exposure_200 for the cross-check and for lag4wk
#   SPM_calanus_biomass/data/narw/prepared/spue_bins.csv  (WP10) only to check the bin dates
#
# Output
#   Context/NARW/PT_retention_trailing28_GMB_superD_Jul.csv   THE WP10 INPUT
#     one row per era x year x SPUE day (= one per release): era, experiment, year, spue_date,
#     spue_doy, release_date, occ200_mean28, frac150_28, occ150_28. SPUE days Jul 29 - Oct 28
#     (releases Jul 1 - Sep 30). WP10 averages the chosen candidate over the SPUE days of each
#     bin / window, then transforms it.
#   Context/NARW/retention_trailing28/   comparison (all bins of all years, surveyed or not)
#     trailing28_bins.csv, trailing28_annual.csv   bin and annual values, every candidate + lag4wk
#     trailing28_distribution.csv                  by level, era and candidate; skew raw/log/logit
#     trailing28_variance.csv                      between-year, seasonal and period shares (GoM3)
#     trailing28_agreement.csv                     Spearman between candidates (GoM3)
#     trailing28_2016_eras.csv                     2016, GoM3 vs GoM4
#     trailing28_gom4_vs_gom3.csv                  GoM4 annual values on the GoM3 scale
#     fig1_annual_candidates.png, fig2_seasonal_candidates.png, fig3_bins_candidates.png

rm(list = ls())

library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)


# ---- Settings ------------------------------------------------------------------------------

narw_dir <- "C:/Users/camer/Desktop/SPM_calanus_biomass/Context/NARW"
pt_dir   <- "C:/Users/camer/Desktop/Particle_Tracking/PT_workflow"

gom3_curves <- file.path(narw_dir, "PT_retention_curves_GMB_superD_Forward_Jul.csv")
gom4_curves <- file.path(pt_dir, "experiments/GMB_gom4_superD_Forward_Jul/PT_retention_curves_GMB_gom4_superD_Forward_Jul.csv")
gom3_rel    <- file.path(narw_dir, "PT_retention_GMB_superD_Forward_Jul.csv")
gom4_rel    <- file.path(narw_dir, "PT_retention_GMB_gom4_superD_Forward_Jul.csv")
wp10_bins   <- "C:/Users/camer/Desktop/SPM_calanus_biomass/data/narw/prepared/spue_bins.csv"

out_file <- file.path(narw_dir, "PT_retention_trailing28_GMB_superD_Jul.csv")
out_dir  <- file.path(narw_dir, "retention_trailing28")
dir.create(out_dir, showWarnings = FALSE)

n_back <- 28   # look-back (days): release on t - 28, followed through days 1-28

# SPUE 2-week bins 3-7 are the same calendar dates every year, leap years included
# (SPUE_2wk.csv; checked against WP10's spue_bins.csv in section 5):
# bin 3 starts Jul 29, each bin is 14 days, bin 7 ends Oct 6.
# Annual SPUE window (SPUE_Aug2Sep_GMB150.csv): Aug 1 - Sep 30.

cand_levels    <- c("lag4wk", "occ200_mean28", "frac150_28", "occ150_28")
cand_transform <- c(lag4wk = "log", occ200_mean28 = "log", frac150_28 = "logit", occ150_28 = "logit")
cand_labels    <- c(lag4wk        = "lag4wk (previous): exposure_200, days of 60",
                    occ200_mean28 = "occ200_mean28: mean fraction in GMB_200, days 1-28",
                    frac150_28    = "frac150_28: fraction never left GMB_150 by day 28",
                    occ150_28     = "occ150_28: fraction in GMB_150 on day 28")
cand_short     <- c(lag4wk = "lag4wk", occ200_mean28 = "occ200 mean d1-28",
                    frac150_28 = "never left 150, d28", occ150_28 = "in 150 on d28")

era_colors <- c("GoM3" = "#005f73", "GoM4" = "#ee9b00")

# Transformed value: log, or logit. Values are kept inside [0.001, 0.999] first, because a
# release with every particle gone (0) or none gone (1) would give -Inf / Inf.
tf <- function(x, transform) {
  ifelse(transform == "log", log(pmax(x, 0.001)), qlogis(pmin(pmax(x, 0.001), 0.999)))
}
skew <- function(x) mean((x - mean(x))^3) / mean((x - mean(x))^2)^1.5   # moment skewness


# ---- 1. Read -------------------------------------------------------------------------------
# Curves: ~168k GoM3 rows + ~39k GoM4 rows, a few seconds.

curves <- bind_rows(
  read_csv(gom3_curves, show_col_types = FALSE) %>% mutate(era = "GoM3", experiment = "GMB_superD_Forward_Jul"),
  read_csv(gom4_curves, show_col_types = FALSE) %>% mutate(era = "GoM4", experiment = "GMB_gom4_superD_Forward_Jul")
) %>%
  mutate(release_date = as.Date(sprintf("%d-%02d-%02d", Year, Month, Day)))

# release-level files: only exposure_200 is needed (cross-check, lag4wk)
rel <- bind_rows(
  read_csv(gom3_rel, show_col_types = FALSE) %>% mutate(era = "GoM3"),
  read_csv(gom4_rel, show_col_types = FALSE) %>% mutate(era = "GoM4")
) %>%
  mutate(release_date = as.Date(sprintf("%d-%02d-%02d", Year, Month, Day)),
         year         = as.integer(Year)) %>%
  select(era, year, release_date, exposure_200)


# ---- 2. Curves: complete? ------------------------------------------------------------------
# Every release should have days 0-60 once each and no missing values where the candidates
# read them.

cat("\n==== 2. Curves\n")
cat("rows: GoM3", sum(curves$era == "GoM3"), "(expect 168,360 = 2,760 x 61) | GoM4",
    sum(curves$era == "GoM4"), "(expect 39,284 = 644 x 61)\n")

per_release <- curves %>%
  group_by(era, Year, release_date) %>%
  summarise(days_ok = n() == 61 && all(sort(t_day) == 0:60),
            n_na    = sum(is.na(occ200[t_day >= 1 & t_day <= n_back])) +
                      sum(is.na(S150[t_day == n_back])) + sum(is.na(occ150[t_day == n_back])),
            .groups = "drop")

cat("releases without days 0-60 once each:", sum(!per_release$days_ok), "(expect 0)\n")
cat("releases with missing values used by the candidates:", sum(per_release$n_na > 0), "(expect 0)\n")
cat("years and releases per year (expect GoM3 1987-2016, GoM4 2016-2022, 92 each):\n")
print(as.data.frame(per_release %>%
  count(era, Year) %>%
  group_by(era) %>%
  summarise(years = paste0(min(Year), "-", max(Year)), n_years = n(),
            releases_per_year = paste(unique(n), collapse = ", "), .groups = "drop")))


# ---- 3. Cross-check: curves vs the release-level file --------------------------------------
# PT_GMB_retention_v3.m defines exposure_200 = sum of occ200 over days 0-59. Summing the
# curves the same way must reproduce it: confirms the two files hold the same releases.

cat("\n==== 3. Curves vs exposure_200\n")
exp60 <- curves %>%
  filter(t_day <= 59) %>%
  group_by(era, release_date) %>%
  summarise(exp200_from_curves = sum(occ200), .groups = "drop") %>%
  inner_join(rel, by = c("era", "release_date"))

cat("releases matched:", nrow(exp60), "of", nrow(rel), "\n")
cat("max |sum of occ200 days 0-59 - exposure_200|:",
    signif(max(abs(exp60$exp200_from_curves - exp60$exposure_200)), 3), "(expect ~1e-12)\n")


# ---- 4. Build the per-SPUE-day table and write it ------------------------------------------
# One row per release, labelled with the SPUE day its day 28 falls on (release date + 28).
# WP10 then picks the SPUE days of each bin or window.

cat("\n==== 4. Per-SPUE-day candidates\n")
trail <- curves %>%
  group_by(era, experiment, release_date) %>%
  summarise(occ200_mean28 = mean(occ200[t_day >= 1 & t_day <= n_back]),
            frac150_28    = S150[t_day == n_back],
            occ150_28     = occ150[t_day == n_back],
            n_days        = sum(t_day >= 1 & t_day <= n_back),
            .groups = "drop") %>%
  mutate(spue_date = release_date + n_back,
         year      = as.integer(format(spue_date, "%Y")),
         spue_doy  = as.integer(format(spue_date, "%j"))) %>%
  select(era, experiment, year, spue_date, spue_doy, release_date,
         occ200_mean28, frac150_28, occ150_28, n_days) %>%
  arrange(era, spue_date)

span <- trail %>%
  group_by(era, year) %>%
  summarise(n = n(), first = min(spue_date), last = max(spue_date),
            gaps = sum(diff(sort(spue_date)) != 1), .groups = "drop")

cat("days averaged for occ200_mean28:", paste(unique(trail$n_days), collapse = ", "), "(expect 28)\n")
cat("SPUE days per year:", paste(unique(span$n), collapse = ", "), "(expect 92)",
    "| first:", paste(unique(format(span$first, "%b %d")), collapse = ", "),
    "| last:", paste(unique(format(span$last, "%b %d")), collapse = ", "),
    "| gaps:", sum(span$gaps), "(expect Jul 29, Oct 28, 0)\n")

write_csv(trail %>% select(-n_days), out_file)
cat("wrote", nrow(trail), "rows to", out_file, "\n")


# ---- 5. Bin and annual values: every candidate and lag4wk ----------------------------------
# What WP10 will compute, here for every bin of every year (WP10 keeps surveyed bins only).
#   candidates: mean over the SPUE days in the bin (14) or the annual window (61)
#   lag4wk:     mean exposure_200 over the releases in the 28 days before the bin / window start
#               (as WP10 06_build_annual.R did up to 2026-11-08)
# merge(..., by = c("era", "year")) pairs every bin with every day of the same era-year; the
# filter keeps the days inside the bin (the WP10 idiom). Long format: one row per candidate.

cat("\n==== 5. Bin and annual values\n")
era_years <- trail %>% distinct(era, year)

bins_def <- era_years %>%
  crossing(bin = 3:7) %>%
  mutate(win_start = as.Date(paste0(year, "-07-29")) + 14 * (bin - 3),
         win_end   = win_start + 13)

annual_def <- era_years %>%
  mutate(win_start = as.Date(paste0(year, "-08-01")),
         win_end   = as.Date(paste0(year, "-09-30")))

# bin calendar vs WP10's surveyed bins (doy_start / doy_end from SPUE_2wk.csv)
if (file.exists(wp10_bins)) {
  wb <- read_csv(wp10_bins, show_col_types = FALSE) %>%
    mutate(start_wp10 = as.Date(paste0(year, "-01-01")) + doy_start - 1,
           end_wp10   = as.Date(paste0(year, "-01-01")) + doy_end - 1,
           start_cal  = as.Date(paste0(year, "-07-29")) + 14 * (bin - 3),
           end_cal    = start_cal + 13)
  cat("WP10 surveyed bins:", nrow(wb), "| dates differing from the calendar here:",
      sum(wb$start_wp10 != wb$start_cal | wb$end_wp10 != wb$end_cal), "(expect 0)\n")
} else {
  cat("WP10 spue_bins.csv not found; bin calendar not checked\n")
}

trail_long <- trail %>%
  select(era, year, spue_date, occ200_mean28, frac150_28, occ150_28) %>%
  pivot_longer(c(occ200_mean28, frac150_28, occ150_28), names_to = "candidate", values_to = "value") %>%
  mutate(candidate = factor(candidate, levels = cand_levels))

bins_long <- bind_rows(
  merge(bins_def, trail_long, by = c("era", "year")) %>%
    filter(spue_date >= win_start, spue_date <= win_end) %>%
    group_by(era, year, bin, candidate) %>%
    summarise(value = mean(value), n = n(), .groups = "drop"),
  merge(bins_def, rel, by = c("era", "year")) %>%
    filter(release_date >= win_start - 28, release_date <= win_start - 1) %>%
    group_by(era, year, bin) %>%
    summarise(value = mean(exposure_200), n = n(), .groups = "drop") %>%
    mutate(candidate = factor("lag4wk", levels = cand_levels))
) %>%
  mutate(tv = tf(value, cand_transform[as.character(candidate)]))

annual_long <- bind_rows(
  merge(annual_def, trail_long, by = c("era", "year")) %>%
    filter(spue_date >= win_start, spue_date <= win_end) %>%
    group_by(era, year, candidate) %>%
    summarise(value = mean(value), n = n(), .groups = "drop"),
  merge(annual_def, rel, by = c("era", "year")) %>%
    filter(release_date >= win_start - 28, release_date <= win_start - 1) %>%
    group_by(era, year) %>%
    summarise(value = mean(exposure_200), n = n(), .groups = "drop") %>%
    mutate(candidate = factor("lag4wk", levels = cand_levels))
) %>%
  mutate(tv = tf(value, cand_transform[as.character(candidate)]))

cat("values per bin / per year (expect candidates 14 / 61 SPUE days, lag4wk 28 / 28 releases):\n")
print(as.data.frame(full_join(
  bins_long   %>% group_by(candidate) %>% summarise(per_bin  = paste(unique(n), collapse = ", "), n_bins = n()),
  annual_long %>% group_by(candidate) %>% summarise(per_year = paste(unique(n), collapse = ", "), n_years = n()),
  by = "candidate")))

write_csv(bins_long %>% select(era, year, bin, candidate, value) %>%
            pivot_wider(names_from = candidate, values_from = value),
          file.path(out_dir, "trailing28_bins.csv"))
write_csv(annual_long %>% select(era, year, candidate, value) %>%
            pivot_wider(names_from = candidate, values_from = value),
          file.path(out_dir, "trailing28_annual.csv"))


# ---- 6. Distribution -----------------------------------------------------------------------
# Raw values by level, era and candidate, with the skew of the raw values, their log and their
# logit (logit only for the fractions). The transform should leave the bin and annual values
# close to symmetric.

cat("\n==== 6. Distribution\n")
dist_tab <- bind_rows(
  trail_long  %>% mutate(level = "1 release (SPUE day)"),
  bins_long   %>% mutate(level = "2 bin, 2-week"),
  annual_long %>% mutate(level = "3 annual, Aug 1-Sep 30")
) %>%
  select(level, era, candidate, value) %>%
  group_by(level, era, candidate) %>%
  summarise(n = n(), mean = mean(value), sd = sd(value), min = min(value),
            median = median(value), max = max(value),
            skew_raw   = skew(value),
            skew_log   = skew(log(pmax(value, 0.001))),
            skew_logit = if (all(candidate == "lag4wk")) NA_real_ else skew(qlogis(pmin(pmax(value, 0.001), 0.999))),
            .groups = "drop")

print(as.data.frame(dist_tab), digits = 3)
write_csv(dist_tab, file.path(out_dir, "trailing28_distribution.csv"))


# ---- 7. Variance structure, GoM3 -----------------------------------------------------------
# On each candidate's transformed scale (log / logit), GoM3 1987-2016, all bins:
#   between_year_share  share of bin-level variance between year means (R^2 of year as a
#                       factor). High = mostly a year value; low = varies within the season.
#   seasonal_share      share between bin means (R^2 of bin as a factor): the usual seasonal
#                       pattern, which the per-bin "bin as factor" sensitivity removes.
#   period_share        share of annual variance between 1987-2010 and 2011-2016 (R^2 of
#                       period). Low = less tied to the post-2010 drop.
#   annual_cv_raw       SD / mean of the annual values, raw scale: spread between years.

cat("\n==== 7. Variance structure (GoM3, transformed scale)\n")
var_bins <- bins_long %>%
  filter(era == "GoM3") %>%
  group_by(candidate)       %>% mutate(grand     = mean(tv)) %>%
  group_by(candidate, year) %>% mutate(year_mean = mean(tv)) %>%
  group_by(candidate, bin)  %>% mutate(bin_mean  = mean(tv)) %>%
  group_by(candidate) %>%
  summarise(between_year_share = sum((year_mean - grand)^2) / sum((tv - grand)^2),
            seasonal_share     = sum((bin_mean  - grand)^2) / sum((tv - grand)^2),
            .groups = "drop")

var_annual <- annual_long %>%
  filter(era == "GoM3") %>%
  mutate(period = ifelse(year <= 2010, "1987-2010", "2011-2016")) %>%
  group_by(candidate)         %>% mutate(grand       = mean(tv)) %>%
  group_by(candidate, period) %>% mutate(period_mean = mean(tv)) %>%
  group_by(candidate) %>%
  summarise(period_share  = sum((period_mean - grand)^2) / sum((tv - grand)^2),
            annual_sd_tf  = sd(tv),
            annual_cv_raw = sd(value) / mean(value),
            .groups = "drop")

variance_tab <- left_join(var_bins, var_annual, by = "candidate") %>%
  mutate(transform = cand_transform[as.character(candidate)], .after = candidate)
print(as.data.frame(variance_tab), digits = 3)
write_csv(variance_tab, file.path(out_dir, "trailing28_variance.csv"))

cat("\nmean by bin, GoM3 (raw units), and SD across years:\n")
print(as.data.frame(bins_long %>%
  filter(era == "GoM3") %>%
  group_by(candidate, bin) %>%
  summarise(m = sprintf("%.3f (%.3f)", mean(value), sd(value)), .groups = "drop") %>%
  pivot_wider(names_from = bin, names_prefix = "bin", values_from = m)))


# ---- 8. Agreement between candidates, GoM3 -------------------------------------------------
# Spearman (rank) correlations, so the transform does not matter. "bin, within year" compares
# only the fortnight-to-fortnight part (each bin minus its year's mean, transformed scale),
# which is what the per-bin models with the year random effect test.

cat("\n==== 8. Agreement (Spearman, GoM3)\n")
ann_w <- annual_long %>% filter(era == "GoM3") %>%
  select(year, candidate, value) %>% pivot_wider(names_from = candidate, values_from = value)
bin_w <- bins_long %>% filter(era == "GoM3") %>%
  select(year, bin, candidate, value) %>% pivot_wider(names_from = candidate, values_from = value)
within_w <- bins_long %>% filter(era == "GoM3") %>%
  group_by(candidate, year) %>% mutate(anom = tv - mean(tv)) %>% ungroup() %>%
  select(year, bin, candidate, anom) %>% pivot_wider(names_from = candidate, values_from = anom)

sp_annual <- cor(ann_w[, cand_levels],    method = "spearman")
sp_bin    <- cor(bin_w[, cand_levels],    method = "spearman")
sp_within <- cor(within_w[, cand_levels], method = "spearman")

cat("annual (30 years):\n");          print(round(sp_annual, 2))
cat("\nbin (150 bins):\n");           print(round(sp_bin, 2))
cat("\nbin, within year:\n");         print(round(sp_within, 2))

# upper triangle of each matrix, one row per pair
agree_tab <- bind_rows(
  as.data.frame(as.table(sp_annual)) %>% mutate(level = "annual"),
  as.data.frame(as.table(sp_bin))    %>% mutate(level = "bin"),
  as.data.frame(as.table(sp_within)) %>% mutate(level = "bin, within year")
) %>%
  rename(a = Var1, b = Var2, spearman = Freq) %>%
  filter(as.integer(a) < as.integer(b))
write_csv(agree_tab, file.path(out_dir, "trailing28_agreement.csv"))


# ---- 9. FVCOM eras -------------------------------------------------------------------------
# 2016, simulated by both eras: GoM3 vs GoM4 by SPUE day, defined like the connectivity and
# exposure_200 comparisons (WP10 06_build_annual.R 6a; GMB_retention_gom4_QC.R section 5):
# ratio = GoM4 mean / GoM3 mean; r_daily = Pearson r across SPUE days.
# (lag4wk for comparison: ratio 0.55, r 0.35, from GMB_retention_gom4_QC.R.)

cat("\n==== 9. Eras\n")
d16 <- trail_long %>%
  filter(year == 2016) %>%
  pivot_wider(names_from = era, values_from = value)

era16 <- bind_rows(
  d16 %>% mutate(window = "all SPUE days, Jul 29-Oct 28"),
  d16 %>% filter(spue_date >= as.Date("2016-08-01"), spue_date <= as.Date("2016-09-30")) %>%
    mutate(window = "annual, Aug 1-Sep 30")
) %>%
  group_by(candidate, window) %>%
  summarise(n_days = n(), gom3_mean = mean(GoM3), gom4_mean = mean(GoM4),
            ratio = gom4_mean / gom3_mean, r_daily = cor(GoM3, GoM4), .groups = "drop")

cat("2016, GoM3 vs GoM4:\n")
print(as.data.frame(era16), digits = 3)
write_csv(era16, file.path(out_dir, "trailing28_2016_eras.csv"))

# GoM4 annual values on the GoM3 scale: z = (transformed value - GoM3 mean) / GoM3 SD.
# Projection of GoM3 fits onto 2017-2020 is extrapolation wherever GoM4 lies outside GoM3.
g3_ref <- annual_long %>%
  filter(era == "GoM3") %>%
  group_by(candidate) %>%
  summarise(m = mean(tv), s = sd(tv), min_raw = min(value), max_raw = max(value), .groups = "drop")

g4_scale <- annual_long %>%
  filter(era == "GoM4") %>%
  left_join(g3_ref, by = "candidate") %>%
  mutate(z = (tv - m) / s, outside = value < min_raw | value > max_raw)

g4_summary <- g4_scale %>%
  group_by(candidate) %>%
  summarise(gom3_range = paste0(signif(first(min_raw), 3), " - ", signif(first(max_raw), 3)),
            gom4_range = paste0(signif(min(value), 3), " - ", signif(max(value), 3)),
            z_min = min(z), z_max = max(z),
            years_outside_gom3 = paste0(sum(outside), " of ", n()), .groups = "drop")

cat("\nGoM4 annual values (2016-2022) on the GoM3 scale:\n")
print(as.data.frame(g4_summary), digits = 3)
write_csv(g4_scale %>% select(candidate, year, value, z, outside),
          file.path(out_dir, "trailing28_gom4_vs_gom3.csv"))


# ---- 10. Figures ---------------------------------------------------------------------------

# Figure 1: annual series, one panel per candidate (raw units; free y).
p1 <- ggplot(annual_long, aes(year, value, colour = era)) +
  geom_line() +
  geom_point(size = 1.6) +
  facet_wrap(~ candidate, ncol = 1, scales = "free_y", labeller = as_labeller(cand_labels)) +
  scale_colour_manual(values = era_colors, name = NULL) +
  labs(x = NULL, y = NULL,
       subtitle = "Annual SPUE window Aug 1 - Sep 30; GoM3 1987-2016, GoM4 2016-2022") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "top")

ggsave(file.path(out_dir, "fig1_annual_candidates.png"), p1,
       width = 10, height = 10, units = "in", dpi = 300, bg = "white")

# Figure 2: seasonal pattern by SPUE day, mean (line) and SD (ribbon) across years per era.
# x = days since Jul 1 of the SPUE day. Dotted lines = bin boundaries (bins 3-7).
seasonal <- trail_long %>%
  mutate(day_of_season = as.integer(spue_date - as.Date(paste0(year, "-07-01")))) %>%
  group_by(era, candidate, day_of_season) %>%
  summarise(mean = mean(value), sd = sd(value), .groups = "drop")

p2 <- ggplot(seasonal, aes(day_of_season, mean, colour = era, fill = era)) +
  geom_vline(xintercept = c(28, 42, 56, 70, 84, 98), linetype = "dotted", colour = "grey60") +
  geom_ribbon(aes(ymin = pmax(mean - sd, 0), ymax = pmin(mean + sd, 1)), alpha = 0.2, colour = NA) +
  geom_line(linewidth = 1) +
  facet_wrap(~ candidate, ncol = 1, scales = "free_y", labeller = as_labeller(cand_labels)) +
  scale_colour_manual(values = era_colors, name = NULL) +
  scale_fill_manual(values = era_colors, name = NULL) +
  scale_x_continuous(breaks = c(35, 49, 63, 77, 91), labels = paste("bin", 3:7)) +
  labs(x = "SPUE day (dotted lines = bin boundaries, Jul 29 - Oct 6)", y = "fraction of the release",
       subtitle = "Release on SPUE day - 28; mean +/- SD across years") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "top")

ggsave(file.path(out_dir, "fig2_seasonal_candidates.png"), p2,
       width = 9, height = 9, units = "in", dpi = 300, bg = "white")

# Figure 3: bin values, year x bin, as z on each candidate's transformed scale (GoM3 bin mean
# and SD), so the candidates share one colour scale. Shows between-year vs within-season
# structure. z beyond +/-3 is drawn at +/-3 (GoM4 occ200_mean28 is far below).
bin_ref <- bins_long %>%
  filter(era == "GoM3") %>%
  group_by(candidate) %>%
  summarise(m = mean(tv), s = sd(tv), .groups = "drop")

fig3_dat <- bins_long %>%
  left_join(bin_ref, by = "candidate") %>%
  mutate(z = (tv - m) / s)

p3 <- ggplot(fig3_dat, aes(year, factor(bin), fill = z)) +
  geom_tile() +
  facet_grid(candidate ~ era, scales = "free_x", space = "free_x",
             labeller = labeller(candidate = as_labeller(cand_short))) +
  scale_fill_distiller(palette = "RdBu", direction = 1, limits = c(-3, 3),
                       oob = scales::squish, name = "z\n(GoM3)") +
  labs(x = NULL, y = "SPUE bin", subtitle = "Bin values, z on the transformed scale (all bins, surveyed or not)") +
  theme_minimal(base_size = 13) +
  theme(strip.text.y = element_text(angle = 0))

ggsave(file.path(out_dir, "fig3_bins_candidates.png"), p3,
       width = 12, height = 8, units = "in", dpi = 300, bg = "white")

cat("\nWrote comparison tables and figures to", out_dir, "\n")
