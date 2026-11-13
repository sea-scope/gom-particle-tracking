# GMB_retention_decay_explore.R
#
# Data exploration: how a release's particles leave Grand Manan Basin over the 60 days after
# release -- examples, and summaries by SPUE bin and by year. No model, no SPUE.
#
# Four daily curves per release (PT_retention_curves_*.csv, days 0-60), each a fraction of the
# release's 2,509 particles (seeded in GMB_200, 1 m above bottom):
#   S200    never left GMB_200 (the >200 m deep core, 226 km2) since release
#   occ200  inside GMB_200 that day, particles that left and came back counted
#   S150    never left GMB_150 (150 m isobath, 2,312 km2 -- the SPUE polygon)
#   occ150  inside GMB_150 that day, returns counted
# S can only fall; occ can rise again when particles come back.
#
# Cohorts, as in GMB_retention_trailing28.R (release on SPUE day - 28):
#   bin cohort     the 14 releases whose day 28 falls in SPUE bin b
#                  (bin 3: releases Jul 1-14, bin 4: Jul 15-28, ... bin 7: Aug 26-Sep 8)
#   annual cohort  the 61 releases whose day 28 falls in Aug 1 - Sep 30 (releases Jul 4 - Sep 2)
# Day 28 is dashed on every figure: for that release it is the SPUE day.
#
# Input (read only): the two curves files, GoM3 1987-2016 and GoM4 2016-2022
# Output: Context/NARW/retention_trailing28/
#   decay_by_bin.csv          mean curve at days 1, 3, 7, 14, 28, 60, and day_half = first day
#                             the mean curve is at or below 0.5 (NA = not within 60 days),
#                             per era x bin cohort x curve (years pooled)
#   decay_by_year.csv         the same per era x year, annual cohort
#   decay_fig1_examples.png   every release of the annual cohort (thin) and their mean (thick),
#                             four example years: GoM3 high / median / low and GoM4 median,
#                             ranked by the annual-cohort mean S150 at day 28
#   decay_fig2_by_bin.png     mean curve per bin cohort (years pooled), by era
#   decay_fig3_by_year.png    mean curve per year (annual cohort), by era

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

out_dir <- file.path(narw_dir, "retention_trailing28")
dir.create(out_dir, showWarnings = FALSE)

n_back <- 28   # the SPUE day is release day + 28

curve_levels <- c("S200", "occ200", "S150", "occ150")
curve_labels <- c(S200   = "S200: never left GMB_200",
                  occ200 = "occ200: in GMB_200 that day",
                  S150   = "S150: never left GMB_150",
                  occ150 = "occ150: in GMB_150 that day")


# ---- 1. Read and label the cohorts ---------------------------------------------------------
# bin: 3 + (whole 14-day blocks between Jul 29 and the release's day 28); releases whose day 28
# is after Oct 6 (bin 7's end) get NA. annual: day 28 inside Aug 1 - Sep 30.

curves <- bind_rows(
  read_csv(gom3_curves, show_col_types = FALSE) %>% mutate(era = "GoM3"),
  read_csv(gom4_curves, show_col_types = FALSE) %>% mutate(era = "GoM4")
) %>%
  mutate(year         = as.integer(Year),
         release_date = as.Date(sprintf("%d-%02d-%02d", Year, Month, Day)),
         spue_date    = release_date + n_back,
         bin          = 3 + as.integer(spue_date - as.Date(paste0(year, "-07-29"))) %/% 14,
         bin          = ifelse(bin <= 7, bin, NA),
         annual       = spue_date >= as.Date(paste0(year, "-08-01")) &
                        spue_date <= as.Date(paste0(year, "-09-30")))

cat("releases per bin cohort, per era-year (expect 14):",
    paste(unique(curves %>% filter(!is.na(bin), t_day == 0) %>% count(era, year, bin) %>% pull(n)), collapse = ", "), "\n")
cat("releases in the annual cohort, per era-year (expect 61):",
    paste(unique(curves %>% filter(annual, t_day == 0) %>% count(era, year) %>% pull(n)), collapse = ", "), "\n")

# long format: one row per release x day x curve (~830k rows)
long <- curves %>%
  select(era, year, release_date, bin, annual, t_day, all_of(curve_levels)) %>%
  pivot_longer(all_of(curve_levels), names_to = "curve", values_to = "frac") %>%
  mutate(curve = factor(curve, levels = curve_levels))


# ---- 2. Mean curves and summary tables -----------------------------------------------------
# Mean over the releases of a cohort (bin: also over years, so 14 x 30 GoM3 releases per bin).

mean_bin <- long %>%
  filter(!is.na(bin)) %>%
  group_by(era, bin, curve, t_day) %>%
  summarise(frac = mean(frac), .groups = "drop")

mean_year <- long %>%
  filter(annual) %>%
  group_by(era, year, curve, t_day) %>%
  summarise(frac = mean(frac), .groups = "drop")

decay_bin <- mean_bin %>%
  group_by(era, bin, curve) %>%
  summarise(d1  = frac[t_day == 1],  d3  = frac[t_day == 3],  d7  = frac[t_day == 7],
            d14 = frac[t_day == 14], d28 = frac[t_day == 28], d60 = frac[t_day == 60],
            day_half = if (any(frac <= 0.5)) min(t_day[frac <= 0.5]) else NA_real_,
            .groups = "drop")

decay_year <- mean_year %>%
  group_by(era, year, curve) %>%
  summarise(d1  = frac[t_day == 1],  d3  = frac[t_day == 3],  d7  = frac[t_day == 7],
            d14 = frac[t_day == 14], d28 = frac[t_day == 28], d60 = frac[t_day == 60],
            day_half = if (any(frac <= 0.5)) min(t_day[frac <= 0.5]) else NA_real_,
            .groups = "drop")

cat("\n==== By bin cohort (years pooled): mean fraction at day 1-60, and day_half\n")
print(as.data.frame(decay_bin %>% arrange(curve, era, bin)), digits = 2)

cat("\n==== By year (annual cohort): mean fraction at day 28, each curve\n")
print(as.data.frame(decay_year %>%
  select(era, year, curve, d28) %>%
  pivot_wider(names_from = curve, values_from = d28)), digits = 2)

cat("\n==== By year (annual cohort): day_half, each curve (NA = above 0.5 at day 60)\n")
print(as.data.frame(decay_year %>%
  select(era, year, curve, day_half) %>%
  pivot_wider(names_from = curve, values_from = day_half)))

write_csv(decay_bin,  file.path(out_dir, "decay_by_bin.csv"))
write_csv(decay_year, file.path(out_dir, "decay_by_year.csv"))


# ---- 3. Figures ----------------------------------------------------------------------------

# Figure 1: example years. Ranked by the annual-cohort mean S150 at day 28: GoM3 highest,
# median and lowest year, and GoM4's median year. Thin grey = each of the 61 releases;
# black = their mean.
rank_s150 <- decay_year %>% filter(curve == "S150") %>% select(era, year, d28)
g3_rank   <- rank_s150 %>% filter(era == "GoM3") %>% arrange(desc(d28))
g4_rank   <- rank_s150 %>% filter(era == "GoM4") %>% arrange(desc(d28))

examples <- data.frame(
  era  = c("GoM3", "GoM3", "GoM3", "GoM4"),
  year = c(g3_rank$year[1], g3_rank$year[ceiling(nrow(g3_rank) / 2)], g3_rank$year[nrow(g3_rank)],
           g4_rank$year[ceiling(nrow(g4_rank) / 2)]),
  type = c("GoM3 high", "GoM3 median", "GoM3 low", "GoM4 median")
) %>%
  mutate(label = factor(paste0(type, ": ", year), levels = paste0(type, ": ", year)))
cat("\nexample years:", paste(examples$label, collapse = " | "), "\n")

fig1_rel  <- long      %>% filter(annual) %>% inner_join(examples, by = c("era", "year"))
fig1_mean <- mean_year %>%                    inner_join(examples, by = c("era", "year"))

p1 <- ggplot() +
  geom_line(data = fig1_rel, aes(t_day, frac, group = release_date),
            colour = "grey55", alpha = 0.35, linewidth = 0.3) +
  geom_line(data = fig1_mean, aes(t_day, frac), colour = "black", linewidth = 1) +
  geom_vline(xintercept = n_back, linetype = "dashed", colour = "#ae2012") +
  facet_grid(curve ~ label, labeller = labeller(curve = as_labeller(curve_labels))) +
  scale_y_continuous(limits = c(0, 1)) +
  scale_x_continuous(breaks = c(0, 14, 28, 42, 60)) +
  labs(x = "Days since release", y = "Fraction of the release's particles",
       subtitle = paste("Annual cohort (releases Jul 4 - Sep 2): thin = each release, thick = mean;",
                        "dashed = day 28, the SPUE day")) +
  theme_minimal(base_size = 12) +
  theme(strip.text.y = element_text(angle = 0, hjust = 0))

ggsave(file.path(out_dir, "decay_fig1_examples.png"), p1,
       width = 14, height = 10, units = "in", dpi = 300, bg = "white")

# Figure 2: mean curve per bin cohort (years pooled), by era.
p2 <- ggplot(mean_bin, aes(t_day, frac, colour = factor(bin))) +
  geom_vline(xintercept = n_back, linetype = "dashed", colour = "grey50") +
  geom_line(linewidth = 0.9) +
  facet_grid(curve ~ era, labeller = labeller(curve = as_labeller(curve_labels))) +
  scale_colour_viridis_d(end = 0.9, name = "SPUE bin\n(cohort)") +
  scale_y_continuous(limits = c(0, 1)) +
  scale_x_continuous(breaks = c(0, 14, 28, 42, 60)) +
  labs(x = "Days since release", y = "Fraction of the release's particles",
       subtitle = "Mean over the 14 releases per bin and all years of the era; dashed = day 28 (the SPUE day)") +
  theme_minimal(base_size = 12) +
  theme(strip.text.y = element_text(angle = 0, hjust = 0))

ggsave(file.path(out_dir, "decay_fig2_by_bin.png"), p2,
       width = 11, height = 10, units = "in", dpi = 300, bg = "white")

# Figure 3: mean curve per year (annual cohort), by era. Colour = year.
p3 <- ggplot(mean_year, aes(t_day, frac, group = year, colour = year)) +
  geom_vline(xintercept = n_back, linetype = "dashed", colour = "grey50") +
  geom_line(linewidth = 0.5, alpha = 0.8) +
  facet_grid(curve ~ era, labeller = labeller(curve = as_labeller(curve_labels))) +
  scale_colour_viridis_c(name = NULL) +
  scale_y_continuous(limits = c(0, 1)) +
  scale_x_continuous(breaks = c(0, 14, 28, 42, 60)) +
  labs(x = "Days since release", y = "Fraction of the release's particles",
       subtitle = "Mean over each year's annual cohort (61 releases); dashed = day 28 (the SPUE day)") +
  theme_minimal(base_size = 12) +
  theme(strip.text.y = element_text(angle = 0, hjust = 0))

ggsave(file.path(out_dir, "decay_fig3_by_year.png"), p3,
       width = 11, height = 10, units = "in", dpi = 300, bg = "white")

cat("\nWrote decay tables and figures to", out_dir, "\n")
