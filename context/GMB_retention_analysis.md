# GMB Particle Retention Analysis (corrected)

Oct 22, 2026 · Cameron

> Local copy of the Claude Doc https://claude.ai/artifact/4uZvGaxp1aUQ75izy9ZLCe (exported 2026-10-22, doc rev 26). The doc is the live version; figure placeholders point at the PNGs listed in each.

## Summary

Particles held 1 m above the bottom stay in Grand Manan Basin (GMB_150) for a mean of 40.3 days, about three times the 13.4 days reported in 2025. Results cover July 1 to September 30 releases in both FVCOM eras: GoM3 for 1987–2016 and GoM4 for 2016–2022.

- Retention was high from 1987 to 2010 (mean 43.5 days). In 78% of those releases, more than half the particles were still in the basin at day 60.
- Retention dropped from 2011 to 2016 (mean 27.2 days, 20% of releases). 2011 and 2014 were the lowest years; 2012 was as high as the early period.
- September releases are retained less than July and August releases (36.0 against 42.8 and 41.9 days).
- In the smaller release polygon (GMB_200), particles cross the edge within 2–3 days in every release because of tidal excursion. GMB_200 is therefore reported as exposure time.
- The 2025 retention values are superseded. They underestimated retention, and they are only weakly related to the corrected values (r = 0.40 across years).
- GoM4 holds particles in the deep basin far less than GoM3. Annual GMB_200 exposure is 2.0 days in GoM4 against 5.2 in GoM3, and every GoM4 year is below every GoM3 year. In 2016, simulated by both, the two eras disagree release by release (r = 0.06).

## Methods

**Particle tracking.** Particles were tracked with the FISCM module (G. Cowles), driven by hourly FVCOM hindcast velocities: GoM3 for 1987–2016 and GoM4 for 2016–2022. One release was made each day from July 1 to September 30, giving 92 releases per year: 2,760 in GoM3 and 644 in GoM4. The two FVCOM eras used identical settings; their run files differ only in the forcing files. Each release placed 2,509 particles on a 300 m grid inside the GMB 200 m isobath polygon (GMB_200, 226 km²).

Particles were held at 1 m above the bottom and advected for 60 days with a 600 s time step. There was no random-walk diffusion, so runs are deterministic. Positions were saved once a day, from day 0 to day 60.

**Retention polygons.** Retention was measured against two polygons. GMB_150 is bounded by the 150 m isobath (2,312 km²); GMB_200 is the release area. All particles start inside both.

**Retention metrics.** A particle's exit day is the first daily position outside the polygon. Particles that never left within 60 days are censored at day 60.

- **Survival curve, S(t):** the fraction of a release's particles that have not exited by day t.
- **Mean retention time:** the area under S(t) from day 0 to day 60. This equals the mean exit day across particles, with each capped at 60 (the restricted mean).
- **Median retention time:** the first day on which S(t) is 0.5 or lower. It is undefined when more than half the particles remain at day 60.
- **Fraction retained:** S(60), the share of particles that never left.
- **Exposure time:** the fraction of particles inside the polygon each day, summed over the 60 days. Unlike the other metrics, it counts particles that leave and come back.

**Correction to the 2025 analysis.** The 2025 calculation integrated the Kaplan–Meier curve from the first observed exit instead of from day 0, and recorded exits one day late. Releases in which no particle left were scored 0. Recomputing the old metric from the new runs reproduces the 2025 values for all 1,769 matching GoM3 releases (August–September, 1987–2015) and all 427 GoM4 releases (August–September, 2016–2022), so the particle tracks are identical. Only the calculation changed.

**Summaries.** Annual statistics use the 92 releases in each year. Periods are 1987–2010 and 2011–2016, split where annual retention drops. The count of days per year with more than half the particles retained at day 60 replaces the earlier count of days with retention above 13 days. Almost every release now exceeds 13 days.

## Interannual retention

Annual mean retention in GMB_150 ranged from 33.9 to 50.3 days in 1987–2010. It fell to between 13.6 and 34.2 days in every year after 2010 except 2012 (50.3 days).

*[Figure 1: retention_v3/fig1_annual_retention_boxplot.png]*

*Figure 1. Mean retention time in GMB_150 for each daily release, by year (92 releases per year, July 1 to September 30). Boxes show the spread across releases; white dots are annual means. The dashed line marks the 60-day tracking limit.*

- **1987–2010:** retention stayed above 40 days in most years. The lowest years were 1989 (33.9 days), 2003 (34.7) and 1999 (37.5).
- **2011–2016:** 2011 had the lowest annual mean in the record (13.6 days); 2014 (19.7) and 2016 (20.4) were next lowest. In 2014, no release kept more than half its particles to day 60.
- **Spread:** releases within a year vary by about as much as annual means vary between years (standard deviation 8.0 against 9.4 days). The year-to-year signal is real but sits on top of large day-to-day variation.

*[Figure 2: retention_v3/fig2_days_majority_retained.png]*

*Figure 2. Release days per year (of 92) on which more than half the particles were still in GMB_150 at day 60, stacked by release month. This replaces the 2025 count of days with retention above 13 days.*

In 1987, 1993, 2008 and 2010, every release kept a majority of its particles. From 2011 to 2016 the count was 0–28 days per year, except in 2012 (64 days).

## Seasonal pattern

Retention is similar for July and August releases and lower for September releases, in both periods. After 2010 it is lower in every month.

| Release month | Mean retention, 1987–2010 (days) | Mean retention, 2011–2016 (days) | Fraction retained at day 60, 1987–2010 | Fraction retained at day 60, 2011–2016 |
| --- | --- | --- | --- | --- |
| July | 46.0 | 30.0 | 0.72 | 0.24 |
| August | 45.7 | 26.6 | 0.64 | 0.21 |
| September | 38.7 | 25.1 | 0.44 | 0.09 |

*[Figure 3: retention_v3/fig3_seasonal_by_period.png]*

*Figure 3. Mean retention time in GMB_150 by release date. Lines are the mean across years for each release day; ribbons are ±1 standard deviation. The 2011–2016 line averages 6 years against 24 for 1987–2010, so it is noisier.*

## GMB_200 and exposure time

In GMB_200, exposure time varies more between years than first-exit retention does, so it is the usable GMB_200 metric.

**First-exit retention in GMB_200** averages 2.8 days (range 1.4–7.3) and barely differs between years (standard deviation of annual means 0.31 days). GMB_200 is about 14 km wide, and tidal currents carry particles across its edge within a day or two. First exit therefore measures tidal excursion, not how long the basin holds particles.

**Exposure time in GMB_200** averages 5.3 days (range 1.6–17.9). It varies more between years than within them (standard deviation 2.1 days between annual means, 1.6 days among releases within a year). It is highest in 2001 (11.2 days), 2008 (10.0) and 1990 (9.7), and lower after 2010 (4.0 days, against 5.6 in 1987–2010). It is not capped at 60 days in practice, which makes it a candidate predictor where GMB_150 retention saturates. Its correlation with GMB_150 retention across years is r = 0.43.

**Exposure time in GMB_150** averages 49.4 days and is compressed near the top of its range (annual means 34–57 days), so it separates years less well than GMB_150 retention (standard deviation of annual means 3.5 against 9.4 days).

## WP10 predictor: trailing 28-day exposure (from 2026-11-08)

WP10 compares retention with SPUE in 2-week bins (bin 3 = Jul 29–Aug 11 through bin 7 = Sep 23–Oct 6, the same calendar dates every year) and in an annual Aug 1–Sep 30 window. From 2026-11-08 the retention value looks back 28 days from each SPUE day:

- For a SPUE day t, take the release made on t − 28 and follow it through days 1–28; day 28 is t.
- A bin or window value is the mean over its SPUE days. Each day has its own release, so a 2-week bin averages 14 releases (about one spring–neap cycle). Bin 3 uses releases Jul 1–14; the annual window uses Jul 4–Sep 2.
- 28 days is the longest look-back the Jul 1–Sep 30 releases allow for bin 3.

It replaces the earlier window (lag4wk): 60-day GMB_200 exposure averaged over the 28 releases before the SPUE window, which runs 6–7 weeks past the window.

Three measures were compared on their own properties, without SPUE (2026-11-08):

| Measure, annual window (Aug 1–Sep 30) | GoM3 mean (range) | GoM4 mean (range) | GoM3 bin variance within years | 2016 GoM4 / GoM3 | GoM4 years outside the GoM3 range |
| --- | --- | --- | --- | --- | --- |
| Mean fraction inside GMB_200, days 1–28 | 0.115 (0.055–0.201) | 0.028 (0.024–0.032) | 59% | 0.44 | 7 of 7 |
| Fraction never left GMB_150 by day 28 | 0.68 (0.08–0.85) | 0.28 (0.003–0.60) | 38% | 0.94 | 2 of 7 |
| Fraction inside GMB_150 on day 28 | 0.81 (0.69–0.96) | 0.84 (0.75–0.87) | 45% | 1.05 | 0 of 7 |

**Decision:** WP10 uses the fraction inside GMB_150 on the SPUE day, untransformed, with the never-left fraction as a sensitivity.
- Presence in the whale polygon on the survey day is what matters for foraging; brief crossings of the 150 m isobath do not.
- It needs no transform, varies from fortnight to fortnight in both eras, and GoM3 and GoM4 give similar values.
- The day-28 snapshot depends on tidal phase. Snapshots are saved at the same clock time each day, so the tidal phase shifts about 50 minutes per day and the 14 releases in a bin sample a full tidal cycle; the bin mean averages it out.
- Its annual range is narrow (0.69–0.96), so the 2-week analysis has more contrast than the annual one.

The never-left fraction collapses in a few years (2003, 2011, 2014–2016). These are years when the particle cloud crossed the 150 m isobath at least once; most particles were back inside by day 28 (2011: 8% never left, 69% inside on day 28).

A day-28 count in GMB_200 is not usable: by day 28 every particle has left the deep core at least once, and none is inside on day 28 in 77% of GoM3 releases. The core empties within about a week while most particles stay inside the 150 m isobath.

*[Figure 6: Context/NARW/retention_trailing28/decay_fig1_examples.png]*

*Figure 6. How a release's particles leave the basin: never left / inside that day, for GMB_200 and GMB_150, days 0–60 after release. Four example years (GoM3 high 2012, median 1993, low 2011; GoM4 median 2016). Thin lines are the 61 releases whose day 28 falls in Aug 1–Sep 30; thick lines their mean; dashed line day 28, the SPUE day.*

*[Figure 7: Context/NARW/retention_trailing28/fig1_annual_candidates.png]*

*Figure 7. Annual values of the earlier window (lag4wk) and the three 28-day measures, Aug 1–Sep 30 SPUE window. Blue: GoM3; orange: GoM4; 2016 in both.*

Scripts: GMB_retention_trailing28.R (the measures and their comparison) and GMB_retention_decay_explore.R (decay curves by bin and year); output in Context/NARW/retention_trailing28/.

## Comparison with the 2025 analysis

The corrected and 2025 values are weakly related: r = 0.34 across releases and 0.40 across annual means, with rank correlations of 0.25 and 0.26.

*[Figure 4: retention_v3/fig4_old_vs_corrected_annual.png]*

*Figure 4. Annual mean retention for August–September releases, 1987–2015, from the 2025 calculation and the corrected calculation. Both use the same particle tracks.*

The 2025 error was largest when retention was highest. When most particles never leave, the old calculation integrated only a short stretch late in the run. For example, the 1987-08-24 release scored 4.9 days in 2025 against 58.1 days corrected. As a result, the 2025 values misorder high-retention years rather than just running low.

The 2025 file flagged 2012 as an outlier (39.5 days against a typical 15–20). Corrected, 2012 (49.4 days for August–September) is similar to other high years such as 1987 (49.6) and 2007 (49.0).

2016 is covered by both FVCOM eras. The 2025 file used GoM4 for 2016; the comparison of the two eras is in the GoM4 section below.

## GoM4 (2016–2022)

GoM4 holds particles in the deep basin far less than GoM3. Annual GMB_200 exposure in GoM4 is below the lowest GoM3 year, and it barely varies between years.

| GMB_200 exposure, annual mean of August–September releases | Years | Mean ± SD (days) | Range (days) |
| --- | --- | --- | --- |
| GoM3, 1987–2016 | 30 | 5.23 ± 2.36 | 2.73–11.7 |
| GoM3, 2011–2016 | 6 | 3.86 ± 1.50 | 2.73–6.84 |
| GoM4, 2016–2022 | 7 | 1.99 ± 0.34 | 1.66–2.69 |

*[Figure 5: PT_workflow/experiments/GMB_gom4_superD_Forward_Jul/QC/qc_exposure200_annual.png]*

*Figure 5. GMB_200 exposure time, annual mean of August–September releases, 1987–2022. Grey: GoM3; orange: GoM4; 2016 appears in both. The shaded band is the GoM3 mean ± 1 SD.*

GMB_150 behaves differently. GMB_150 exposure is about the same in both eras (48.8 days in GoM4, 49.4 in GoM3), and GoM4 retention is close to the GoM3 2011–2016 level (Summary statistics). Particles leave the deep core sooner in GoM4 but mostly stay inside the 150 m isobath. GoM4 annual GMB_150 retention ranges from 9.4 days (2022) to 36.1 (2018).

**2016 in both eras.** Same seeds, settings and release days; only the FVCOM version differs.

| 2016 releases | GoM3 (days) | GoM4 (days) | GoM4 / GoM3 | r across release days |
| --- | --- | --- | --- | --- |
| GMB_200 exposure, Jul 1–Sep 30 | 3.12 | 1.84 | 0.59 | 0.06 |
| GMB_200 exposure, Jul 4–31 (the 28 days before August) | 3.04 | 1.69 | 0.55 | 0.35 |
| GMB_150 retention, Jul 1–Sep 30 | 20.4 | 24.0 | 1.17 | 0.20 |
| GMB_150 retention, Aug 1–Sep 30 | 12.7 | 22.5 | 1.77 | 0.69 |

GoM4 exposure is lower than GoM3 on all 92 release days. Connectivity from the two eras disagrees as much for 2016 (western Scotian Shelf ratio 1.72, daily r 0.03).

Combining the eras therefore needs an era term. Applying a relationship fitted on GoM3 to GoM4 exposure values is extrapolation, because GoM4 lies below the GoM3 range.

## Summary statistics

Mean retention in GMB_150 by period and release month, 1 m above bottom; GoM3 except the last row. Each release is one value; statistics are across releases.

| Group | Releases | Mean (days) | SD (days) | CV | Median (days) | Range (days) | Mean fraction retained at day 60 | Releases with >50% retained (%) | GMB_200 exposure (days) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| All, 1987–2016 | 2,760 | 40.3 | 12.6 | 0.31 | 44.2 | 4.8–60.0 | 0.52 | 66.6 | 5.3 |
| 1987–2010 | 2,208 | 43.5 | 9.3 | 0.21 | 45.3 | 7.2–60.0 | 0.60 | 78.2 | 5.6 |
| 2011–2016 | 552 | 27.2 | 15.4 | 0.57 | 22.7 | 4.8–58.9 | 0.18 | 20.3 | 4.0 |
| July | 930 | 42.8 | 11.0 | 0.26 | 45.3 | 5.3–59.3 | 0.63 | 81.9 | 5.4 |
| August | 930 | 41.9 | 12.7 | 0.30 | 45.2 | 4.8–60.0 | 0.56 | 71.8 | 5.5 |
| September | 900 | 36.0 | 13.0 | 0.36 | 39.2 | 5.5–59.9 | 0.37 | 45.4 | 5.0 |
| GoM4, 2016–2022 | 644 | 20.4 | 14.3 | 0.70 | 15.8 | 2.6–53.4 | 0.12 | 13.4 | 1.9 |

The 2025 summary table (by FVCOM model and diapause depth) is superseded. GoM4 is now recomputed (last row); the 20 m scenario is not.

## Limitations and next steps

- **60-day cap:** In 67% of releases, more than half the particles were still in GMB_150 at day 60. The median is undefined for those releases. The mean is less affected (under 1% of releases score 59 days or more), but it compresses differences among the highest-retention releases.
- **Tidal sampling:** Positions are saved at the same clock time each day, so they sample the tide at a slowly shifting phase. This adds day-to-day noise to exposure time.
- **Coverage:** 1 m above bottom only, in both FVCOM eras; the 20 m above bottom scenario is not repeated. GoM3 and GoM4 differ strongly for the same year (GoM4 section), so values from one era do not carry over to the other.
- **Survival curves:** daily survival and occupancy curves for every release are in PT_retention_curves_GMB_superD_Forward_Jul.csv (GoM3) and PT_retention_curves_GMB_gom4_superD_Forward_Jul.csv (GoM4). Example and period-average survival curves, and an e-folding retention time that is not capped at 60 days, can be made from those files.
- **WP10:** the habitat model's retention test (H3) used the 2025 values. It was refit on GoM3 with log GMB_200 exposure; from 2026-11-08 it uses the fraction inside GMB_150 on the SPUE day (section above). GoM4 values add a 2017–2020 projection and an era check, but they lie below the GoM3 range.

**Files.** Per-release results: PT_retention_GMB_superD_Forward_Jul.csv (GoM3) and PT_retention_GMB_gom4_superD_Forward_Jul.csv (GoM4), in SPM_calanus_biomass/Context/NARW. Figures and tables: PT_workflow/r/retention/GMB_retention_v3.R (GoM3) and GMB_retention_gom4_QC.R (GoM4 checks, Figure 5). WP10 trailing 28-day file: GMB_retention_trailing28.R → Context/NARW/PT_retention_trailing28_GMB_superD_Jul.csv. MATLAB post-processing: PT_workflow/matlab/postprocess/CINAR/PT_GMB_retention_v3.m.
