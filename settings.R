## settings.R -- paths outside this repo, for the R scripts in r/
##
## Run the R scripts from the repo root (open gom-particle-tracking.Rproj).
## The connectivity scripts read the FISCM connectivity records, which are not
## in the repo (they live in CINAR_results on CT's WHOI OneDrive). On Windows
## the default below points there; anywhere else set PT_CINAR_RESULTS in
## ~/.Renviron (e.g. to sea-scope-data/particle_tracking/CINAR_results).

if (.Platform$OS.type == "windows") {
  CINAR_RESULTS_DIR <- Sys.getenv("PT_CINAR_RESULTS",
                                  unset = "C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/CINAR_results")
} else {
  CINAR_RESULTS_DIR <- Sys.getenv("PT_CINAR_RESULTS")
  if (CINAR_RESULTS_DIR == "") stop("Set PT_CINAR_RESULTS in ~/.Renviron to the CINAR_results folder (see settings.R).")
}
PT_RECORD_DIR <- file.path(CINAR_RESULTS_DIR, "PT_output_record")    # connectivity records (input)
PT_FIGURE_DIR <- file.path(CINAR_RESULTS_DIR, "PT_ouput_figures")    # connectivity figures (folder name as on OneDrive)

## The right whale analysis repo, next to this one (~/sea-scope/<repo>). Two
## retention scripts read its prepared tables: GMB_retention_trailing28.R checks
## its bin dates against spue_bins.csv, and GMB_retention_slide_NARWC.R reads
## the annual table. Those tables carry right whale SPUE (NARWC data terms) and
## are never committed here.
NARW_PREPARED_DIR <- "../gmb-narw-foraging/data/narw/prepared"

## The combined connectivity table: written by r/connectivity/PT_Record_combine.R
## into this repo, read by the other connectivity scripts and by the analyses.
## Absolute path, because those scripts setwd() into the OneDrive folders.
PT_COMBINED_FILE <- file.path(normalizePath(".", winslash = "/"), "outputs", "connectivity", "combined_PT_data.csv")
