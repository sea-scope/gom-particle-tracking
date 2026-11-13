# GMB_retention_figs_NARWC.R
#
# Two more retention figures for the NARWC talk (Tue 17 Nov 2026), made from the daily curves.
# Unlike GMB_retention_slide_NARWC.R, these do not have to match the WP10 data: July releases
# only, all years of both FVCOM eras (GoM3 1987-2016, GoM4 2016-2022).
#
# Each figure is made for all four curves, one PNG each, so CT can choose:
#   S200    share of particles that have never left GMB_200 (the release area, deep basin >200 m)
#   S150    share that have never left GMB_150 (inside the 150 m isobath = the whale/SPUE polygon)
#   occ200  share inside GMB_200 on that day (particles that left and came back count again)
#   occ150  share inside GMB_150 on that day
# In the axis labels "deep basin" = GMB_200 and "basin" = GMB_150, as in the slide caption.
#
# Figure A  Boxplots by year. One value per release = area under that release's curve over
#           days 0-59 (in days).
#           S200 / S150: this is the Kaplan-Meier restricted mean retention time. Each
#           particle's event is the first daily snapshot where it is outside the polygon;
#           particles still inside at day 60 are censored there. Every particle is followed
#           for the full 60 days, so the Kaplan-Meier survival curve is exactly S (the share
#           that has not left yet), and the area under it to day 60 is the mean number of days
#           until a particle first leaves, capped at 60. Same number as mean_ret_200 /
#           mean_ret_150 in the per-release CSVs (checked in section 2).
#           occ200 / occ150: particles come back, so this is not a survival curve; the area
#           is the mean number of days (of 60) a particle spends inside the polygon,
#           = exposure_200 / exposure_150 in the per-release CSVs.
#           One box per year (31 July releases); GoM3 blue, GoM4 orange; 2016 appears twice
#           (one box per era); no legend, no x label.
# Figure B  Share of particles vs days since release, one line per era: mean over all July
#           releases in that era (GoM3 930, GoM4 217), shaded band = mean +- 1 SD across those
#           releases, cut at 0 and 100%.
#
# Note: the first-exit measures (S200, S150) count a particle as gone the first time it is
# outside on a daily snapshot. Particles cluster and the clusters cross the polygon edge with
# the tide, so first exit is much shorter in GoM4 than GoM3 (S150 July means ~18 vs ~43 d),
# while days in the basin (occ150) is ~49-50 d in both eras.
#
# Style copied from R/06_narw_foraging_habitat/09_figures.R (theme_slide, colours).
#
# Input (read only)
#   Context/NARW/PT_retention_curves_GMB_superD_Forward_Jul.csv                 GoM3 daily curves
#   PT_workflow/experiments/GMB_gom4_superD_Forward_Jul/PT_retention_curves_... GoM4 daily curves
#   Context/NARW/PT_retention_GMB_superD_Forward_Jul.csv                        GoM3 per release (check)
#   Context/NARW/PT_retention_GMB_gom4_superD_Forward_Jul.csv                   GoM4 per release (check)
# Output (Context/NARW/retention_trailing28/, next to the slide figures)
#   NARWC_retention_box_<S200|S150|occ200|occ150>.png     figure A, 13.33 x 6 in
#   NARWC_retention_curve_<S200|S150|occ200|occ150>.png   figure B, 6.5 x 6 in

rm(list = ls())

library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)


# ---- Settings ------------------------------------------------------------------------------

narw_dir <- "C:/Users/camer/Desktop/SPM_calanus_biomass/Context/NARW"
pt_dir   <- "C:/Users/camer/Desktop/Particle_Tracking/PT_workflow"

gom3_curves  <- file.path(narw_dir, "PT_retention_curves_GMB_superD_Forward_Jul.csv")
gom4_curves  <- file.path(pt_dir, "experiments/GMB_gom4_superD_Forward_Jul/PT_retention_curves_GMB_gom4_superD_Forward_Jul.csv")
gom3_summary <- file.path(narw_dir, "PT_retention_GMB_superD_Forward_Jul.csv")
gom4_summary <- file.path(narw_dir, "PT_retention_GMB_gom4_superD_Forward_Jul.csv")

out_dir <- file.path(narw_dir, "retention_trailing28")

horizon    <- 60          # tracking days; areas use days 0-59, as in PT_GMB_retention_v3.m
gom3_years <- 1987:2016
gom4_years <- 2016:2022   # all GoM4 years (no need to match WP10 here)

# colours and theme from 09_figures.R
col_blue <- "#2a78d6"; col_orange <- "#eb6834"; col_grey <- "#898781"
col_ink  <- "#0b0b0b"; col_ink2   <- "#52514e"; col_grid <- "#e1e0d9"

theme_slide <- theme_minimal(base_size = 15) +
  theme(text = element_text(colour = col_ink),
        axis.text = element_text(colour = col_ink2),
        panel.grid.minor = element_blank(),
        panel.grid.major = element_line(colour = col_grid, linewidth = 0.3),
        strip.text = element_text(face = "bold", hjust = 0, colour = col_ink),
        plot.title = element_text(face = "bold", size = 18),
        plot.title.position = "plot", plot.caption.position = "plot",
        plot.subtitle = element_text(colour = col_ink2, size = 13),
        plot.caption  = element_text(colour = col_ink2, size = 11, hjust = 0),
        legend.position = "bottom",
        plot.background = element_rect(fill = "white", colour = NA))

era_cols   <- c(GoM3 = col_blue, GoM4 = col_orange)
era_labels <- c(GoM3 = "1987-2016 (FVCOM GoM3)", GoM4 = "2016-2022 (FVCOM GoM4)")

# one row per measure: axis labels, and where the curve legend goes (the 150 m curves stay
# high, so bottom left is empty; the 200 m curves drop to ~0 within days, so top right is)
measures <- tibble(
  measure    = c("S150", "occ150", "S200", "occ200"),
  box_ylab   = c("Mean retention time (days)",
                 "Days in the basin (of 60)",
                 "Mean retention time in the deep basin (days)",
                 "Days in the deep basin (of 60)"),
  curve_ylab = c("share of particles that have not left the basin",
                 "share of particles in the basin",
                 "share of particles that have not left the deep basin",
                 "share of particles in the deep basin"),
  legend_x   = c(0.02, 0.02, 0.98, 0.98),
  legend_y   = c(0.02, 0.02, 0.98, 0.98)
)


# ---- 1. Daily curves, July releases ------------------------------------------------------------

curves <- bind_rows(
  read_csv(gom3_curves, show_col_types = FALSE) %>% mutate(era = "GoM3"),
  read_csv(gom4_curves, show_col_types = FALSE) %>% mutate(era = "GoM4")
) %>%
  filter(Month == 7) %>%
  mutate(year         = as.integer(Year),
         release_date = as.Date(sprintf("%d-%02d-%02d", Year, Month, Day))) %>%
  filter((era == "GoM3" & year %in% gom3_years) | (era == "GoM4" & year %in% gom4_years))

cat("July releases per era-year (expect 31):",
    paste(unique(curves %>% filter(t_day == 0) %>% count(era, year) %>% pull(n)), collapse = ", "), "\n")
cat("releases: GoM3", n_distinct(curves$release_date[curves$era == "GoM3"]),
    "| GoM4", n_distinct(curves$release_date[curves$era == "GoM4"]),
    "| days", min(curves$t_day), "-", max(curves$t_day), "\n")

# long format: one row per release x day x measure
curves_long <- curves %>%
  select(era, year, release_date, t_day, S200, S150, occ200, occ150) %>%
  pivot_longer(c(S200, S150, occ200, occ150), names_to = "measure", values_to = "share")


# ---- 2. Per-release area under each curve (figure A) --------------------------------------------
# Sum of the daily values over days 0-59: each daily snapshot stands for one day. For S this is
# the Kaplan-Meier restricted mean retention time; for occ it is days spent inside (of 60).

per_release <- curves_long %>%
  filter(t_day < horizon) %>%
  group_by(era, year, release_date, measure) %>%
  summarise(days = sum(share), .groups = "drop")

# check against the per-release CSVs written by PT_GMB_retention_v3.m
summ <- bind_rows(
  read_csv(gom3_summary, show_col_types = FALSE) %>% mutate(era = "GoM3"),
  read_csv(gom4_summary, show_col_types = FALSE) %>% mutate(era = "GoM4")
) %>%
  mutate(release_date = as.Date(sprintf("%d-%02d-%02d", Year, Month, Day))) %>%
  select(era, release_date,
         S200 = mean_ret_200, S150 = mean_ret_150, occ200 = exposure_200, occ150 = exposure_150) %>%
  pivot_longer(c(S200, S150, occ200, occ150), names_to = "measure", values_to = "days_csv")

chk <- per_release %>%
  inner_join(summ, by = c("era", "release_date", "measure")) %>%
  mutate(diff = abs(days - days_csv))

cat("\ncheck: rows matched", nrow(chk), "of", nrow(per_release),
    "| max |area from curves - CSV value| =", signif(max(chk$diff), 3), "days (expect ~0)\n")
stopifnot(nrow(chk) == nrow(per_release), max(chk$diff) < 1e-6)

cat("\nmean days per release (July releases):\n")
print(per_release %>%
        group_by(measure, era) %>%
        summarise(mean = round(mean(days), 1), median = round(median(days), 1),
                  min = round(min(days), 1), max = round(max(days), 1), .groups = "drop"))

# x axis: one slot per era-year, in time order, labelled with the year only (2016 twice)
x_levels <- c(paste(gom3_years, "GoM3"), paste(gom4_years, "GoM4"))
x_labels <- setNames(as.character(c(gom3_years, gom4_years)), x_levels)

per_release <- per_release %>%
  mutate(x_key = factor(paste(year, era), levels = x_levels))


# ---- 3. Mean +- 1 SD across releases, by era and day (figure B) ----------------------------------

band <- curves_long %>%
  group_by(era, measure, t_day) %>%
  summarise(mean = mean(share), sd = sd(share), n = n(), .groups = "drop") %>%
  mutate(lo = pmax(mean - sd, 0),
         hi = pmin(mean + sd, 1))

cat("\nshare on day 28, mean (SD):\n")
print(band %>% filter(t_day == 28) %>%
        mutate(mean = round(mean, 2), sd = round(sd, 2)) %>%
        select(measure, era, n, mean, sd))


# ---- 4. Figures, one PNG per measure ----------------------------------------------------------

for (i in seq_len(nrow(measures))) {

  m <- measures$measure[i]

  # A: boxplots by year
  p_box <- ggplot(filter(per_release, measure == m), aes(x_key, days, fill = era)) +
    geom_boxplot(colour = col_ink2, linewidth = 0.35, width = 0.7,
                 outlier.size = 0.8, outlier.colour = col_ink2) +
    scale_fill_manual(values = era_cols) +
    scale_x_discrete(labels = x_labels) +
    expand_limits(y = 0) +
    labs(x = NULL, y = measures$box_ylab[i]) +
    theme_slide +
    theme(legend.position = "none",
          panel.grid.major.x = element_blank(),
          axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))

  ggsave(file.path(out_dir, paste0("NARWC_retention_box_", m, ".png")), p_box,
         width = 13.33, height = 6, dpi = 200, bg = "white")

  # B: mean curve +- 1 SD per era
  legend_xy <- c(measures$legend_x[i], measures$legend_y[i])

  p_curve <- ggplot(filter(band, measure == m), aes(t_day)) +
    geom_ribbon(aes(ymin = lo, ymax = hi, fill = era), alpha = 0.25) +
    geom_line(aes(y = mean, colour = era), linewidth = 1.3) +
    scale_colour_manual(values = era_cols, labels = era_labels, name = NULL) +
    scale_fill_manual(values = era_cols, labels = era_labels, name = NULL) +
    scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25), labels = scales::percent) +
    scale_x_continuous(breaks = c(0, 7, 14, 28, 42, 60), expand = expansion(mult = c(0.01, 0.02))) +
    guides(colour = guide_legend(ncol = 1), fill = guide_legend(ncol = 1)) +
    labs(x = "days since release", y = measures$curve_ylab[i]) +
    theme_slide +
    theme(legend.position = "inside",
          legend.position.inside = legend_xy,
          legend.justification = legend_xy,
          legend.background = element_rect(fill = "white", colour = NA))

  ggsave(file.path(out_dir, paste0("NARWC_retention_curve_", m, ".png")), p_curve,
         width = 6.5, height = 6, dpi = 200, bg = "white")

  cat("Wrote figures for", m, "\n")
}
