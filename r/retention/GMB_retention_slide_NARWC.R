# GMB_retention_slide_NARWC.R
#
# One slide-ready retention figure for the NARWC talk (Tue 17 Nov 2026, 16:9). It replaces
# the June NYSERDA retention slide ("~13 days at 1 m, flushed"), which came from the biased
# 2025 calculation. The old number is said aloud, not shown.
#
# Messages, in order:
#   1. GMB holds near-bottom particles: most of a release is still in the basin weeks later.
#   2. The WP10 measure (occ150_28) = share of a release inside GMB_150 (the whale/SPUE
#      polygon) 28 days after release, on the SPUE day.
#   3. It varies from year to year.
#
# Left panel   share of particles in the basin (GMB_150) vs days since release, 0-60.
#              One thin line per year = mean over that year's 61 releases (the WP10 annual
#              cohort: releases Jul 4 - Sep 2, whose day 28 falls in Aug 1 - Sep 30).
#              Grey = GoM3 years 1987-2016, orange = GoM4 years 2017-2020, thick blue =
#              average of the GoM3 years. Year means, not single releases: a single release's
#              line drops to 0 for a day whenever a particle cluster crosses the 150 m line
#              with the tide (see context/GMB_retention_analysis.md), which would distract on
#              a slide; averaging 61 releases smooths that out.
# Right panel  the annual occ150_28 WP10 used (ret_GMB in annual_gom3.csv / annual_gom4.csv),
#              GoM3 1987-2016 blue, GoM4 2017-2020 orange, y-axis 0.5-1. Each point is where
#              the matching left-hand line crosses day 28 (checked in section 3).
#
# Years as in WP10's 09_figures.R: 2016 is a GoM3 year in the series; GoM4 years are
# 2017-2020 (SPUE ends 2020). GoM4 2016 and 2021-2022 are not shown.
#
# Style copied from R/06_narw_foraging_habitat/09_figures.R (theme_slide, colours, 13.33 x 7.5 in).
#
# Input (read only)
#   Context/NARW/PT_retention_curves_GMB_superD_Forward_Jul.csv                 GoM3 daily curves
#   PT_workflow/experiments/GMB_gom4_superD_Forward_Jul/PT_retention_curves_... GoM4 daily curves
#   SPM_calanus_biomass/data/narw/prepared/annual_gom3.csv, annual_gom4.csv       WP10 ret_GMB
# Output
#   Context/NARW/retention_trailing28/slide_retention_NARWC.png          both panels, 16:9
#   Context/NARW/retention_trailing28/slide_retention_NARWC_curves.png   left plot alone (section 5)
#   Context/NARW/retention_trailing28/slide_retention_NARWC_annual.png   right plot alone (section 5)

rm(list = ls())

library(readr)
library(dplyr)
library(ggplot2)
library(patchwork)


# ---- Settings ------------------------------------------------------------------------------

narw_dir <- "C:/Users/camer/Desktop/SPM_calanus_biomass/Context/NARW"
pt_dir   <- "C:/Users/camer/Desktop/Particle_Tracking/PT_workflow"
wp10_dir <- "C:/Users/camer/Desktop/SPM_calanus_biomass/data/narw/prepared"

gom3_curves <- file.path(narw_dir, "PT_retention_curves_GMB_superD_Forward_Jul.csv")
gom4_curves <- file.path(pt_dir, "experiments/GMB_gom4_superD_Forward_Jul/PT_retention_curves_GMB_gom4_superD_Forward_Jul.csv")

out_file <- file.path(narw_dir, "retention_trailing28", "slide_retention_NARWC.png")

n_back     <- 28          # the SPUE day is release day + 28
gom3_years <- 1987:2016
gom4_years <- 2017:2020   # as 09_figures.R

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


# ---- 1. Left panel: mean curve per year --------------------------------------------------------
# Keep the annual cohort: releases whose day 28 (the SPUE day) is in Aug 1 - Sep 30, i.e.
# releases Jul 4 - Sep 2. Then average occ150 over that year's 61 releases, day by day.

curves <- bind_rows(
  read_csv(gom3_curves, show_col_types = FALSE) %>% mutate(era = "GoM3"),
  read_csv(gom4_curves, show_col_types = FALSE) %>% mutate(era = "GoM4")
) %>%
  mutate(year         = as.integer(Year),
         release_date = as.Date(sprintf("%d-%02d-%02d", Year, Month, Day)),
         spue_date    = release_date + n_back) %>%
  filter(spue_date >= as.Date(paste0(year, "-08-01")),
         spue_date <= as.Date(paste0(year, "-09-30"))) %>%
  filter((era == "GoM3" & year %in% gom3_years) | (era == "GoM4" & year %in% gom4_years))

cat("releases per year (expect 61):",
    paste(unique(curves %>% filter(t_day == 0) %>% count(era, year) %>% pull(n)), collapse = ", "), "\n")
cat("years: GoM3", paste(range(curves$year[curves$era == "GoM3"]), collapse = "-"),
    "| GoM4", paste(range(curves$year[curves$era == "GoM4"]), collapse = "-"), "\n")

# one row per era x year x day: share of the release inside GMB_150, mean over the 61 releases
year_curves <- curves %>%
  group_by(era, year, t_day) %>%
  summarise(share = mean(occ150), .groups = "drop")

# thick line: average of the 30 GoM3 year curves
mean_curve <- year_curves %>%
  filter(era == "GoM3") %>%
  group_by(t_day) %>%
  summarise(share = mean(share), .groups = "drop")

cat("\nGoM3 average share in the basin: day 7", round(mean_curve$share[mean_curve$t_day == 7], 2),
    "| day 28", round(mean_curve$share[mean_curve$t_day == 28], 2),
    "| day 60", round(mean_curve$share[mean_curve$t_day == 60], 2), "\n")
cat("range of the year curves on day 60: GoM3",
    paste(round(range(year_curves$share[year_curves$era == "GoM3" & year_curves$t_day == 60]), 2), collapse = "-"),
    "| GoM4",
    paste(round(range(year_curves$share[year_curves$era == "GoM4" & year_curves$t_day == 60]), 2), collapse = "-"), "\n")


# ---- 2. Right panel: the annual values WP10 used ---------------------------------------------------
# ret_GMB = occ150_28 averaged over the SPUE days Aug 1 - Sep 30 (built by WP10 06_build_annual.R).

annual <- bind_rows(
  read.csv(file.path(wp10_dir, "annual_gom3.csv"), stringsAsFactors = FALSE) %>%
    filter(year %in% gom3_years) %>% select(year, era, ret_GMB, ret_metric),
  read.csv(file.path(wp10_dir, "annual_gom4.csv"), stringsAsFactors = FALSE) %>%
    filter(year %in% gom4_years) %>% select(year, era, ret_GMB, ret_metric)
)

cat("\nret_metric in the WP10 files (expect occ150_28):", paste(unique(annual$ret_metric), collapse = ", "), "\n")
cat("annual share on the SPUE day: GoM3", paste(round(range(annual$ret_GMB[annual$era == "GoM3"]), 2), collapse = "-"),
    "| GoM4", paste(round(range(annual$ret_GMB[annual$era == "GoM4"]), 2), collapse = "-"), "\n")


# ---- 3. Check: the right panel is the left panel read at day 28 -------------------------------------
# The mean over 61 releases of occ150 on day 28 is the same number as WP10's mean over 61 SPUE
# days of occ150_28, so each year's left-hand line must cross day 28 at its right-hand point.

chk <- year_curves %>%
  filter(t_day == n_back) %>%
  inner_join(annual, by = c("era", "year")) %>%
  mutate(diff = abs(share - ret_GMB))

cat("\ncheck: years matched", nrow(chk), "(expect", length(gom3_years) + length(gom4_years), ")",
    "| max |curve on day 28 - ret_GMB| =", signif(max(chk$diff), 3), "(expect ~0)\n")
stopifnot(nrow(chk) == length(gom3_years) + length(gom4_years), max(chk$diff) < 1e-9)


# ---- 4. Figure ---------------------------------------------------------------------------------

lab_g3   <- "Each year, 1987-2016 (FVCOM GoM3)"
lab_g4   <- "Each year, 2017-2020 (FVCOM GoM4)"
lab_mean <- "Average, 1987-2016"

# Left: year curves, average on top, dashed SPUE day
p_left <- ggplot() +
  geom_line(data = filter(year_curves, era == "GoM3"),
            aes(t_day, share, group = year, colour = lab_g3), linewidth = 0.4, alpha = 0.8) +
  geom_line(data = filter(year_curves, era == "GoM4"),
            aes(t_day, share, group = year, colour = lab_g4), linewidth = 0.6) +
  geom_line(data = mean_curve, aes(t_day, share, colour = lab_mean), linewidth = 1.5) +
  geom_vline(xintercept = n_back, linetype = "dashed", colour = col_ink2, linewidth = 0.5) +
  annotate("text", x = n_back + 1, y = 0.12, label = "SPUE day\n(28 days after release)",
           hjust = 0, vjust = 0, size = 4.2, colour = col_ink2, lineheight = 0.9) +
  scale_colour_manual(values = setNames(c(col_grey, col_orange, col_blue), c(lab_g3, lab_g4, lab_mean)),
                      breaks = c(lab_mean, lab_g3, lab_g4), name = NULL) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25), labels = scales::percent) +
  scale_x_continuous(breaks = c(0, 7, 14, 28, 42, 60), expand = expansion(mult = c(0.01, 0.02))) +
  guides(colour = guide_legend(nrow = 3, override.aes = list(linewidth = c(1.5, 0.8, 0.8)))) +
  labs(x = "days since release", y = "share of particles in the basin",
       title = "Most of each release stays in the basin") +
  theme_slide

# Right: annual value on the SPUE day (WP10 ret_GMB); GoM3 joined by a line, GoM4 points only
# (a different model version, so the two eras are not joined)
p_right <- ggplot(annual, aes(year, ret_GMB)) +
  geom_line(data = filter(annual, era == "GoM3"), colour = col_blue, linewidth = 0.7) +
  geom_point(aes(colour = era), size = 2.8) +
  scale_colour_manual(values = c(GoM3 = col_blue, GoM4 = col_orange),
                      labels = c(GoM3 = "1987-2016 (FVCOM GoM3)", GoM4 = "2017-2020 (FVCOM GoM4)"),
                      name = NULL) +
  scale_y_continuous(limits = c(0.5, 1), breaks = seq(0.5, 1, 0.1), labels = scales::percent) +
  scale_x_continuous(breaks = seq(1990, 2020, 5)) +
  guides(colour = guide_legend(nrow = 2)) +
  labs(x = "year", y = "share in the basin on the SPUE day",
       title = "...and the share on the SPUE day varies by year",
       subtitle = "Aug 1 - Sep 30 average; axis starts at 50%") +
  theme_slide

p_slide <- (p_left | p_right) +
  plot_layout(widths = c(1.15, 1)) +
  plot_annotation(
    caption = paste0("Particles: 2,509 released each day in the deep basin (>200 m), held 1 m above the bottom ",
                     "(diapausing Calanus), tracked 60 days in FVCOM.\n",
                     "Basin = inside the 150 m isobath, the polygon used for right whale SPUE. ",
                     "Left: mean of each year's 61 releases (Jul 4 - Sep 2). ",
                     "Right: each year's line at the dashed day-28 mark."),
    theme = theme_slide)

ggsave(out_file, p_slide, width = 13.33, height = 7.5, dpi = 200, bg = "white")
cat("\nWrote", out_file, "\n")


# ---- 5. Second version: one plot per figure ----------------------------------------------------
# Same data and colours as section 4, saved as two separate PNGs to place on the slide.
# Each is 6.5 x 6 in, so two side by side fill a 13.33 in wide slide below a slide title
# and the fonts stay at the slide size. No titles or caption (the slide text carries them).
# Legends sit inside the plot, bottom left (empty in both: the year lines are near 100%
# early on, and every annual value is above 65%).

out_left  <- file.path(narw_dir, "retention_trailing28", "slide_retention_NARWC_curves.png")
out_right <- file.path(narw_dir, "retention_trailing28", "slide_retention_NARWC_annual.png")

legend_inside <- theme(legend.position = "inside",
                       legend.position.inside = c(0.02, 0.02),
                       legend.justification = c(0, 0),
                       legend.background = element_rect(fill = "white", colour = NA))

# Left: year curves, average on top, dashed line at day 28 (no label)
p_left2 <- ggplot() +
  geom_line(data = filter(year_curves, era == "GoM3"),
            aes(t_day, share, group = year, colour = lab_g3), linewidth = 0.4, alpha = 0.8) +
  geom_line(data = filter(year_curves, era == "GoM4"),
            aes(t_day, share, group = year, colour = lab_g4), linewidth = 0.6) +
  geom_line(data = mean_curve, aes(t_day, share, colour = lab_mean), linewidth = 1.5) +
  geom_vline(xintercept = n_back, linetype = "dashed", colour = col_ink2, linewidth = 0.5) +
  scale_colour_manual(values = setNames(c(col_grey, col_orange, col_blue), c(lab_g3, lab_g4, lab_mean)),
                      breaks = c(lab_mean, lab_g3, lab_g4), name = NULL) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25), labels = scales::percent) +
  scale_x_continuous(breaks = c(0, 7, 14, 28, 42, 60), expand = expansion(mult = c(0.01, 0.02))) +
  guides(colour = guide_legend(ncol = 1, override.aes = list(linewidth = c(1.5, 0.8, 0.8)))) +
  labs(x = "days since release", y = "share of particles in the basin") +
  theme_slide +
  legend_inside

# Right: annual value on the SPUE day (WP10 ret_GMB); GoM3 joined by a line, GoM4 points only
p_right2 <- ggplot(annual, aes(year, ret_GMB)) +
  geom_line(data = filter(annual, era == "GoM3"), colour = col_blue, linewidth = 0.7) +
  geom_point(aes(colour = era), size = 2.8) +
  scale_colour_manual(values = c(GoM3 = col_blue, GoM4 = col_orange),
                      labels = c(GoM3 = "1987-2016 (FVCOM GoM3)", GoM4 = "2017-2020 (FVCOM GoM4)"),
                      name = NULL) +
  scale_y_continuous(limits = c(0.5, 1), breaks = seq(0.5, 1, 0.1), labels = scales::percent) +
  scale_x_continuous(breaks = seq(1990, 2020, 5)) +
  guides(colour = guide_legend(ncol = 1)) +
  labs(x = NULL, y = "Proportion in basin 28 days after release") +
  theme_slide +
  legend_inside

ggsave(out_left,  p_left2,  width = 6.5, height = 6, dpi = 200, bg = "white")
ggsave(out_right, p_right2, width = 6.5, height = 6, dpi = 200, bg = "white")
cat("Wrote", out_left, "\nWrote", out_right, "\n")
