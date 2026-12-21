# Particle tracking with FISCM on the WHOI HPC: how-to guide

How to set up, run and analyse the CINAR *Calanus finmarchicus* particle-tracking experiments: FVCOM-driven FISCM runs on the WHOI HPC (poseidon), followed by connectivity and retention analysis. Written October 2026 from the scripts used for the 2025 experiments and the 2026 GMB retention rerun.

This is the `sea-scope/gom-particle-tracking` repo (formerly the local folder `PT_workflow`). Paths below are relative to the repo root unless they start with `/vortexfs1` (poseidon) or `/drives/c` (MobaXterm local terminal). Each section says which lines to edit.

**Paths (2026-11-13).**
- **MATLAB:** every local path is built from `pt_root()`, the repo root wherever it lives, e.g. `[pt_root() '/data/GMB_150_latlon.csv']`.
  - Generated FISCM inputs go to `pt_work()` (`work/`, gitignored).
  - Put the repo root on the MATLAB path once (`addpath('<repo root>')`, then `savepath`), or run scripts with the repo root as the current folder.
- **R:** open `gom-particle-tracking.Rproj`, so scripts run from the repo root. `settings.R` holds the paths outside the repo (the connectivity records in `CINAR_results`; the right whale repo next to this one).
- **Outputs used by the analyses** are in `outputs/` (section 1).
- **Large files** (`data/gom3_gridinfo.nc`, `data/gom4_gridinfo.nc`, `data/test_releases/`, `data/GOM3_grid.mat`) are not in git. Copy them into `data/` from `sea-scope-data/particle_tracking/`.
- **Third-party MATLAB code:** see `THIRD_PARTY.md`.

---

## Contents

1. [What is in this folder](#1-what-is-in-this-folder)
2. [The pipeline at a glance](#2-the-pipeline-at-a-glance)
3. [Before you start](#3-before-you-start)
4. [FISCM and its modifications](#4-fiscm-and-its-modifications)
5. [Step 1: Design the experiment](#5-step-1-design-the-experiment)
6. [Step 2: Generate the inputs (MATLAB, local)](#6-step-2-generate-the-inputs-matlab-local)
7. [Step 3: Transfer to scratch](#7-step-3-transfer-to-scratch)
8. [Step 4: Run FISCM on Slurm](#8-step-4-run-fiscm-on-slurm)
9. [Step 5: Check the outputs](#9-step-5-check-the-outputs)
10. [Step 6: Move the outputs to share](#10-step-6-move-the-outputs-to-share)
11. [Step 7a: Retention analysis](#11-step-7a-retention-analysis)
12. [Step 7b: Connectivity analysis](#12-step-7b-connectivity-analysis)
13. [Troubleshooting and gotchas](#13-troubleshooting-and-gotchas)
14. [Appendix A: Namelist reference](#appendix-a-namelist-reference)
15. [Appendix B: FISCM output file](#appendix-b-fiscm-output-file)
16. [Appendix C: Useful commands](#appendix-c-useful-commands)
17. [Appendix D: The 2025 retention error](#appendix-d-the-2025-retention-error)
18. [Funding](#funding)

---

## 1. What is in this folder

The repo holds the whole local workflow for every particle-tracking experiment: the code that builds inputs, the code that runs on poseidon, the post-processing and R analysis, the polygons and grids they load, and one folder per experiment with the job script actually used and its QC. The FVCOM hindcast, the FISCM build and the FISCM outputs live on the HPC (section 3). Reorganized 2026-10-22; `context/reorg_manifest_2026-10-22.txt` lists where every file came from, and the pre-reorganization state is backed up in `Cameron_Working_Files/particle_tracking/onedrive_archive/Particle Tracking backup 20261022` (Dropbox; moved from the WHOI OneDrive 2026-11-30).

| Folder | What it holds |
|---|---|
| `README.md` | this guide |
| `pt_root.m`, `pt_work.m` | the repo root and the local staging folder; every MATLAB path is built from them |
| `settings.R`, `gom-particle-tracking.Rproj` | paths outside the repo for the R scripts; open the `.Rproj` so R runs from the repo root |
| `outputs/connectivity/` | `combined_PT_data.csv` (all connectivity records, built by `r/connectivity/PT_Record_combine.R`); `cpo/` the normalised backward and forward connectivity used by the sand lance analysis |
| `outputs/retention/` | the GMB retention tables (`PT_retention_GMB_superD_Forward_Jul.csv` GoM3, `..._gom4_...` GoM4, `PT_retention_curves_...` daily curves, `PT_retention_all.csv` the 2025 values for the record), `PT_retention_trailing28_GMB_superD_Jul.csv` (the right whale retention input), and the figure and table folders `retention_v3/` and `retention_trailing28/` |
| `THIRD_PARTY.md` | the third-party MATLAB code in `matlab/toolbox/` and its licence status |
| `context/` | `RUNBOOK.md` (command sheet for a new experiment, with lessons from the 2026 runs), `GMB_retention_analysis.md` (local copy of the retention write-up; the live version is the Claude Doc linked at its top), `fiscm_build.md` (FISCM build and the source-diff placeholder), the reorganization manifest |
| `matlab/setup/CINAR/` | ensemble (input-generation) scripts for the CINAR experiments, one per experiment (table in section 5) |
| `matlab/setup/CPO/`, `matlab/setup/other/` | the same for the CPO (Stellwagen / western Gulf of Maine strata) and other projects |
| `matlab/postprocess/CINAR/` | `PT_GMB_retention_v3.m` (retention), `PT_BOF_*_summary_image_*.m` (connectivity: `_ulysee3` = server version, `_local` = local test version), efficiency summaries, track extraction |
| `matlab/postprocess/CPO/`, `matlab/postprocess/other/` | CPO strata-efficiency scripts; AP lease and Nantucket Shoals summaries |
| `matlab/polygons/` | scripts that built the region polygons (`*_Depth_Boundary.m`, DFO data-layer polygons, CPO strata) |
| `matlab/figures/` | setup maps and presentation figures |
| `matlab/fvcom_tools/` | FVCOM temperature/salinity extraction and sigma-layer checks |
| `matlab/toolbox/` | copy of `mytoolbox`: `sp_proj.m` (state plane ↔ lon/lat, zone `'1802'`, needs the Mapping Toolbox), geom2d (`isPointInPolygon`), brewermap, etc. The scripts `addpath(genpath(...))` this folder |
| `hpc/` | runs on poseidon: `sbatch_fiscm_array_template.sh` (FISCM job array, start here), `check_fiscm_outputs.sh` (output QC), `sbatch_retention_v3.sh` (retention post-processing job), `check_gom4_inputs.sh` (GoM3/GoM4 namelist diff), `NECOFS_*` (download / check GoM4 forcing) |
| `r/retention/` | `GMB_retention_v3.R` (figures and tables, GoM3), `GMB_retention_gom4_QC.R` (GoM4 checks against GoM3), `GMB_retention_trailing28.R` (WP10 predictor file + exploration), `GMB_retention_decay_explore.R`, `GMB_retention_slide_NARWC.R` (NARWC 2026 slide), `GMB_retention_figs_NARWC.R` (NARWC 2026 boxplots + curves) |
| `r/connectivity/` | `PT_Record_combine.R` (builds `combined_PT_data.csv`), `PT_seasonal.R`, `PT_interannual.R`, GoM3-vs-GoM4 comparisons |
| `data/` | every file the scripts load, flat (scripts use `[pt_root() '/data/<file>']`): polygons (`*_sp.csv` state-plane metres, same coordinates as FISCM x/y; `*_latlon.csv` lon/lat), coastlines (`xy_coastline.mat`, `GOM3_coast.mat`), `gom3_gridinfo.nc` / `gom4_gridinfo.nc` (~180 MB each, not in git) |
| `data/test_releases/` | 6 GoM4 releases with FISCM output and known 2025 answers; the `local` test block of `PT_GMB_retention_v3.m` reads them |
| `experiments/<EXP>/` | per experiment: the sbatch script actually used, and for the 2026 runs the run sheet, QC output and daily-curves CSV. **No inputs**: generated namelists are deleted after upload; the copies on poseidon sit next to the outputs (`PT_output/<EXP>/`) |
| `archive/` | superseded code kept for the record: the 2025 retention scripts, `ulysee2`-era tests, old sbatch scripts, `.asv` autosaves, old figures, and `data/polygon_setup_versions/` (see below) |

**Data notes.**
- `data/` is a copy of `vast_local/mydata` (minus the etopo and mesh files nothing here uses). `vast_local` is left as it is for other projects.
- `archive/data/polygon_setup_versions/` holds the polygon CSVs that were in `Matlab_code/CINAR/setup`. Five of them (GMB_150 and GeorgesNEC_deep, both files; JB_deep lon/lat) **differ** from the `mydata` versions the scripts load. The `mydata` versions are the ones every run used, so they are canonical; `JB_deep_sp.csv` has no `mydata` counterpart. The others look like intermediate outputs of the `*_Depth_Boundary.m` scripts.
- Two files referenced by older scripts were already missing before the reorganization: `HC_350_latlon.csv` (`Ensemble_HC_D_Back.m`) and `StandardStaDomain.dat` (two boundary scripts, one CPO map).

**Results.**
- The tables the analyses use are in `outputs/`. Until 2026-11-13 they lived in `SPM_calanus_biomass/Context/NARW/` and `Context/CPO/`.
- The per-experiment connectivity records and their figures stay in `sea-scope-data/particle_tracking/CINAR_results/` in CT's Dropbox (`PT_RECORD_DIR`, `PT_FIGURE_DIR` in `settings.R`).

**Older scripts keep older paths.**
- Paths were updated in active code (anything outside `archive/`).
- Server scripts (`*_ulysee3.m`) still point at `/srv/jilab-rw/cthompson/...` (section 12).
- A few older scripts still hard-code paths outside the repo, and need editing before use:
  - the old WHOI OneDrive folders, which no longer exist (moved to Dropbox 2026-11-30): `CINAR_Setup_figure.m` (figure output), `export_for_R.m`, `Data_layer_Polygons*.m`;
  - `vast_local`: `SBNMS_map_habitat.m`;
  - the pre-2026 folder name `Particle Tracking` (with a space): `Ensemble_file_generation_standard_station_gom3_nobio*.m`;
  - `PT_extract.m`.

---

## 2. The pipeline at a glance

```
 LOCAL PC (MATLAB)                 POSEIDON (Slurm)                        POSEIDON / R
 ─────────────────                 ────────────────                        ────────────
 1 design experiment
 2 ensemble script  ──► folders of ─► 3 tar + scp to scratch
   (one per release)    .nml + ini     4 sbatch job array: FISCM per release
                                       5 check outputs
                                       6 rsync outputs scratch ──► share
                                       7a retention .m  (sbatch, matlab)  ──►  GMB_retention_v3.R
                                       7b connectivity .m (matlab)        ──►  PT_Record_combine.R
                                                                               PT_seasonal.R / PT_interannual.R
```

Scale of one experiment: one FISCM run per release day per year. A GoM3 experiment with 92 releases a year over 30 years is 2,760 runs, about 13 hours on Slurm at 32 concurrent tasks, and about 37 GB of output.

---

## 3. Before you start

### Accounts and software

- **WHOI HPC account** on poseidon, with read access to `/vortexfs1/share/jilab` (the Ji lab share). Off-site you need the WHOI VPN.
- **SSH client.** On Windows, MobaXterm: it gives both SSH sessions to poseidon and a local terminal that can `scp`/`tar` files from your PC. See the bracketed-paste gotcha in section 13.
- **MATLAB locally**, for the ensemble scripts, with the Mapping Toolbox (`sp_proj`). The scripts add `matlab/toolbox/` and `data/` to the path themselves.
- **MATLAB on poseidon** for post-processing: `module load matlab/r2022a`. The retention script also uses the Statistics and Machine Learning Toolbox (`ecdf`), only for one cross-check column.
- **R** with `readr`, `dplyr`, `ggplot2`, `stringr`, `tidyr` for the analysis scripts.

### Machines

| Machine | Use |
|---|---|
| `poseidon.whoi.edu` (login nodes `poseidon-l1`, `-l2`) | Everything on the HPC: file staging, Slurm jobs, MATLAB jobs. Don't run heavy work on the login nodes; submit it. |
| `ulysse3.whoi.edu` (VM) | Used in the past for MATLAB post-processing. Not needed: poseidon runs the post-processing as Slurm jobs (`module load matlab/r2022a`). |

### Where things live on the HPC

| Path | What | Notes |
|---|---|---|
| `/vortexfs1/scratch/$USER/` | Working space for inputs and fresh outputs | Large but **purged**. Never leave results here. |
| `/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/<EXP>/` | Finished FISCM outputs (with the namelists and ini files that made them), every CINAR experiment at this one level | Move outputs here after QC (section 10). |
| `/vortexfs1/share/jilab/cthompson/BOF_PT/` | `PT_GMB_retention_v3.m`, `sbatch_retention_v3.sh`, `GMB_200_sp.csv`, `GMB_150_sp.csv` | Where the retention job is submitted from. |
| `/vortexfs1/share/jilab/cthompson/BOF_PT/logs/` | Retention job logs (`GMB_ret_v3_<JOBID>.out`), tarred FISCM Slurm logs | |
| `/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output_record/` | Connectivity CSVs (`_days/`, `_years/`) | Source of `combined_PT_data.csv` (section 12). |
| `/vortexfs1/share/jilab/cthompson/CPO_PT/` | CPO experiments (`backward_SBNMS`, `forward_WBTS`, `forward_CMTS`, `old_forward_WBTS`, `F22_15m`, `F29_15m`), 795 GB | Separate project; not reorganized. |
| `/vortexfs1/share/jilab/cthompson/archive_2023/` | Loose 2023-era scripts and test files from the `cthompson` root | |
| `/vortexfs1/share/jilab/cthompson/fiscm_gom/` | An svn checkout of FISCM source | Possibly the source of the modified build; see `context/fiscm_build.md`. |

**Share reorganization, 2026-10-22.** The 2025 runs moved from `PT_output/complete/` to `PT_output/`. Two were deleted as superseded by the 2026 Jul reruns, whose tracks are identical over the shared dates (old-method values matched release for release): `GMB_superD_Forward` (GoM3, 1 m, Aug–Sep) and `GMB_gom4_superD_Forward` (GoM4, 1 m, Aug–Sep). The 20 m runs (`GMB_D_Forward`, `GMB_gom4_D_forward`) and all connectivity runs are kept.
| `/vortexfs1/share/jilab/gom3_hourly/gom3_YYYYMM.nc` | GoM3 hourly FVCOM forcing, one file per month | Used for 1987–2016. |
| `/vortexfs1/share/jilab/gom4_hourly/gom4_YYYYMM.nc` | GoM4 hourly FVCOM forcing, one file per month | Used for 2016–2022. |
| `/vortexfs1/home/cameron.thompson/fiscm_gom/trunk/fiscm` | The modified FISCM executable | New users need read/execute permission, or their own build (section 4). |
| `/srv/jilab-rw/cthompson/` (ulysse3 only) | Past post-processing area: `mydata/`, `mytoolbox/` | Not visible from poseidon; older scripts still point here. |

### FVCOM model versions

| | GoM3 | GoM4 |
|---|---|---|
| Years used | 1987–2016 | 2016–2022 (2023 available) |
| Sigma layers | 45 | 40 |
| Nodes / elements | 48,451 / 90,415 | 53,087 / 99,137 |
| Snapshots per monthly file | hourly (≈720) | hourly (≈720) |

2016 exists in both. In combined analyses the convention has been to use GoM4 for 2016. GoM3 2016 is also useful for comparing the two models (the "era overlap").

**Getting GoM4 months that are missing from the share:** `hpc/NECOFS_check_GOM4.sh` lists which months exist on the NECOFS THREDDS archive. `hpc/NECOFS_download_GOM4.sh` downloads them as a Slurm array: edit `YEARS`, the `--array` size (= years × 12) and `TARGET_DIR`. Then move the files into `gom4_hourly/`.

---

## 4. FISCM and its modifications

FISCM is the FVCOM-driven individual-based / particle-tracking code by G. Cowles. One run reads a namelist (`standard_sta_fit.nml`), an initial-positions file (`test_ini.txt`) and a list of monthly FVCOM forcing files. It writes `fiscm_group_001.nc` with each particle's position at every output interval.

**Builds:**

- `/vortexfs1/home/zzang/Project_Scallop/particle_tracking/fiscm_gom/trunk/fiscm`: the base build, used for the earlier BoF experiments (2023 – early 2025).
- `/vortexfs1/home/cameron.thompson/fiscm_gom/trunk/fiscm`: the **modified** build, used for the GMB experiments from April 2025 on, including the 2026 retention rerun. Use this one.

Build environment (also what the Slurm scripts load): `module load intel/2018 netcdf/intel openmpi/intel/3.0.1`, plus the `LD_LIBRARY_PATH` lines in the sbatch scripts.

**Modifications.** *To be completed from the source diff (see `context/fiscm_build.md` for the two commands that produce it).* What the experiment write-ups and setup scripts already record:

- **Depth keeping between surface and bottom limits (`fix_dep = 1` with `Dtop`, `Dbot`).** Particles are held at a target depth but kept at least `Dtop` m below the surface and at least `Dbot` m above the bottom. Where the water is shallower than `Dtop + Dbot`, particles are placed at mid-depth. The ensemble scripts note "2/27/25 fiscm sink, this part only works when fix dep = 1".
- **"Diapause" behaviour** is implemented by requesting a target depth deeper than the bottom (400 m). The bottom limit then holds particles `Dbot` m above the seabed: `Dbot = 20` for the standard diapause runs (`*_D_*`), `Dbot = 1` for the "super-diapause" runs (`*_superD_*`). Surface runs use a 15 m target with `Dtop = 1`, `Dbot = 5`.

Until the diff is documented, treat `Dtop`/`Dbot`/`fix_dep` as working only with the modified build.

---

## 5. Step 1: Design the experiment

Decide these before touching any script:

| Decision | Options used so far | Set in |
|---|---|---|
| Release polygon (seed area) | GMB_200 (Grand Manan Basin, 200 m isobath), JB_250 (Jordan Basin), Browns Bank Line, Halifax Line 2, Prince 5, Hudson Canyon (HC_350) | ensemble script: the `*_sp.csv` loaded and used as `StandardStaX/Y` |
| Particle spacing | 300 m grid (2,509 particles in GMB_200) | `XY_incr` |
| Vertical behaviour | Surface: target 15 m, `Dtop 1`, `Dbot 5`. Diapause: target 400 m, `Dtop 10`, `Dbot 20` (D) or `Dbot 1` (superD) | `Dtop`, `Dbot`, `dvmh_dn` and the depth in the ini file |
| Direction | Forward (where do particles go) or backward (where did they come from) | sign of `total_days` and `deltaT` |
| Tracking length | 60 days | `total_days` (±) |
| Release window | e.g. Jul 1–Sep 30, Apr 1–May 31 | `for Month = …` and `for Day = …` loops |
| Years / model | GoM3 1987–2016, GoM4 2016–2022 | `for year = …`, grid file, forcing path |
| Forcing months | must cover every day of every run: release window ± tracking length | the seven `forcnameN` lines and `nfiles_in` |

**Experiments run so far** (names are the folder / EXPERIMENT names used downstream):

| Experiment | Dir. | Site | Target depth (m) | Release window | Dtop | Dbot | Purpose |
|---|---|---|---|---|---|---|---|
| GMB_superD_Forward_Jul (2026) | Fwd | GMB | 400 | Jul 1–Sep 30 | 10 | 1 | Retention, 1 m above bottom (current) |
| GMB_gom4_superD_Forward_Jul (2026) | Fwd | GMB | 400 | Jul 1–Sep 30 | 10 | 1 | GoM4 twin of the above, 2016–2022 |
| GMB_superD_Forward | Fwd | GMB | 400 | Aug 1–Sep 30 | 10 | 1 | Retention, 1 m above bottom (2025). Outputs (and the GoM4 twin's) deleted 2026-10-22: superseded by the Jul reruns |
| GMB_D_Forward | Fwd | GMB | 400 | Aug 1–Sep 30 | 10 | 20 | Retention, 20 m above bottom (2025) |
| GMB_15_Back | Back | GMB | 15 | Apr 1–May 31 | 1 | 5 | Spring surface sources |
| GMB_D_Back | Back | GMB | 400 | Jun 1–Jul 31 | 10 | 20 | Diapause sources |
| JB_D_Forward | Fwd | JB | 400 | Jun 1–Jul 31 | 10 | 20 | Diapause connectivity |
| JB_15_Back | Back | JB | 15 | Apr 1–May 31 | 1 | 5 | Spring surface sources |
| JB_D_Back | Back | JB | 400 | May 1–Jun 30 | 10 | 20 | Diapause connectivity |
| BBL_1_3_15m_Forward, BBL_3_6_15m_Forward | Fwd | Browns Bank Line stations | 15 | Apr 1–May 31 | 1 | 5 | Spring surface connectivity (AZMP) |
| H2_15m_Forward | Fwd | Halifax Line 2 | 15 | Apr 1–May 31 | 1 | 5 | Spring surface connectivity (AZMP) |
| P5_15m_Forward, P5_15m_Back | Fwd / Back | Prince 5 | 15 | Apr 1–May 31 | 1 | 5 | "Local" contribution (AZMP) |

Each also exists as a GoM4 version with `_gom4_` in the name (e.g. `GMB_gom4_D_Back`).

**Scripts.** Each experiment's ensemble script is in `matlab/setup/CINAR/`, named `Ensemble_[gom4_]<SITE>_<DEPTH>_<Forward|Back>.m`. Two exceptions: the GoM3 Jul retention run (`GMB_superD_Forward_Jul`) was built by `Ensemble_GMB_D_Forward.m`, edited in place (it is still set to that run), and its GoM4 twin by `Ensemble_gom4_GMB_superD_Forward_Jul.m`. The sbatch script each experiment actually ran is in `experiments/<EXP>/`.

**Naming convention.** Use `<SITE>[_gom4]_<DEPTH>_<Forward|Back>[_suffix]`. The R analysis finds GoM4 experiments by `"gom4"` in the name and pairs each with its GoM3 twin by deleting `_gom4_`, so the two names must otherwise match. Existing names are not fully consistent (`H2_gom4_15M_Forward`, `GMB_gom4_D_forward`); the R scripts patch the case differences.

---

## 6. Step 2: Generate the inputs (MATLAB, local)

Start from the ensemble script closest to your design (`matlab/setup/CINAR/`). Save a copy under the experiment's name rather than editing the original, so each experiment keeps a record of its settings.

### What to edit (line numbers for `Ensemble_GMB_D_Forward.m`)

| Line(s) | Setting | 2026 rerun value |
|---|---|---|
| 20–21 | paths to the toolbox and data | `[pt_root() '/matlab/toolbox']`, `[pt_root() '/data']` (no edit needed) |
| 24 | FVCOM grid file (`gom3_gridinfo.nc` / `gom4_gridinfo.nc`) | GoM3 |
| 35, 40–41 | release polygon (`GMB_200_sp.csv`) | GMB_200 |
| 64 | `XY_incr`, particle spacing in metres | 300 |
| 105 | `for year = …` | `1987 : 2016` |
| 115 | `total_days`: tracking length; **negative for backward** | 60 |
| 116 | `deltaT`: time step in seconds; **negative for backward** | 600 |
| 120 | `nfiles_in`: number of forcing files listed | 7 |
| 124–125 | `Dtop`, `Dbot` | 10, 1 |
| 132–133 | `dvmh_up`, `dvmh_dn` | 20, 400 |
| 153 | `for Month = …` (backward scripts count down: `7 : -1 : 6`) | `7 : 1 : 9` |
| 166 | `for Day = …` (backward: `dend : -1 : 1`) | `1 : 1 : dend` |
| 191 | output folder | `experiments/no_bio_depth_keeping<year>/standardsta_fit_<YYYYMMDD>`; better, `experiments/<EXP>/<EXP>/no_bio_depth_keeping<year>/...` as in `Ensemble_gom4_GMB_superD_Forward_Jul.m` |
| 220–226 | forcing files: path, model and the seven months | `gom3_hourly/gom3_<year>06.nc` … `12.nc` |
| 347 | initial particle depth written to the ini file | 400 (backward scripts use `dvmh_dn`) |

`total_days` is the **tracking length of each release**, not the length of the release window. The window comes only from the Month/Day loops.

**Forcing months must cover every run.** A forward run released on Sep 30 for 60 days ends Nov 29, so the June–December files cover a July–September window. A backward run released Jun 1 for 60 days reaches back to Apr 2, so the scripts list January–July. Runs that cross a year boundary would need the next or previous year's files (none of the CINAR experiments do).

### Run it

Run the script in MATLAB. It:

1. Builds a grid of points at `XY_incr` spacing inside the release polygon and opens a map of them (a visual check only; nothing is saved).
2. For every year and release day, creates `no_bio_depth_keeping<year>/standardsta_fit_<YYYYMMDD>/` containing:
   - `standard_sta_fit.nml`: the FISCM namelist (Appendix A)
   - `test_ini.txt`: the initial positions. The first line is the particle count; then one line per particle: `id  x  y  depth  release_hour` (x, y in state-plane metres; depth positive down in metres; release hour 0).

It takes a few minutes for 30 years.

**The inputs must end up in a folder named after the experiment, doubled:**

```
experiments\GMB_gom4_superD_Forward_Jul\GMB_gom4_superD_Forward_Jul\no_bio_depth_keeping2016\...
```

The doubled name matches the `INPUT_DIR` convention in the sbatch scripts, and the outer folder holds the sbatch script (and, on poseidon, the Slurm logs). Best: set the output folder (line 191) to write there directly, as `Ensemble_gom4_GMB_superD_Forward_Jul.m` does. Otherwise move the output there immediately: the older scripts all write to the same `experiments/no_bio_depth_keeping<year>` folders, so running a second variant first overwrites the first (`mkdir` only warns), and GoM3 and GoM4 both write a 2016 folder.

**For a GoM4 twin of a GoM3 experiment**, diff the inputs before submitting: `hpc/check_gom4_inputs.sh` (it needs the GoM3 inputs too; regenerate them, or run it on poseidon in `PT_output/`, where each experiment's namelists sit next to its outputs).

**Check before transferring** (PowerShell, or eyeball a few files):

- Number of namelists = years × release days (e.g. 30 × 92 = 2,760).
- In a namelist, `end_time_days − beg_time_days` = `total_days`, and `Dbot` etc. are as intended.
- `forcing_file` names the right model and months.

---

## 7. Step 3: Transfer to scratch

Thousands of small files transfer slowly one by one. Bundle them first. In a **MobaXterm local terminal** (prompt `/home/mobaxterm`; your C: drive is `/drives/c/`):

```bash
cd /drives/c/Users/camer/sea-scope/gom-particle-tracking/experiments
tar -czf GMB_superD_Forward_Jul.tar.gz --exclude=QC GMB_superD_Forward_Jul
scp GMB_superD_Forward_Jul.tar.gz cameron.thompson@poseidon.whoi.edu:/vortexfs1/scratch/cameron.thompson/
```

Then on poseidon:

```bash
cd /vortexfs1/scratch/cameron.thompson/
tar -xzf GMB_superD_Forward_Jul.tar.gz
find GMB_superD_Forward_Jul/GMB_superD_Forward_Jul -name standard_sta_fit.nml | wc -l    # expect 2760
```

`scp -r <folder> ...` also works, just more slowly. Alternatively, drag and drop in the MobaXterm SFTP side panel.

Copy your sbatch script into the outer folder as well (it can go inside the tar).

**Once the tar has unpacked on scratch, delete the local inputs and the tarball** (`experiments/<EXP>/<EXP>/` and `experiments/<EXP>.tar.gz`). Keep the sbatch script in `experiments/<EXP>/` as the record. The inputs travel with the outputs to share (section 10) and can be rebuilt from the ensemble script; local copies only cause confusion.

---

## 8. Step 4: Run FISCM on Slurm

### Prepare the job script

Copy `hpc/sbatch_fiscm_array_template.sh` into the experiment's outer folder (`experiments/<EXP>/`), rename it for the experiment, and edit:

- `--job-name`
- `INPUT_DIR`: the inner folder, e.g. `/vortexfs1/scratch/$USER/GMB_superD_Forward_Jul/GMB_superD_Forward_Jul`

The template differs from the older scripts in three ways. It lists only folders that contain a namelist, so task N is release N (the old `find -type d` also ran the root and year folders, wasting tasks). It refuses to run without `--array`. It can skip releases that already have output, for resubmitting failures.

If you edit the script on Windows, make sure it has Unix line endings (section 13).

### Submit

```bash
cd /vortexfs1/scratch/$USER/GMB_superD_Forward_Jul
N=$(find GMB_superD_Forward_Jul -name standard_sta_fit.nml | wc -l); echo $N
ls -l /vortexfs1/home/cameron.thompson/fiscm_gom/trunk/fiscm        # executable exists and is readable

sbatch --array=1-$N%32 sbatch_fiscm_array_template.sh
```

`%32` caps the job at 32 tasks running at once, the lab's convention for shared use.

**A new configuration** (new build, new behaviour, new forcing) is worth one test task first: `--array=1`, check `tail PT_<jobid>_1.out` for "FISCM exit code: 0" and a ~13 MB `fiscm_group_001.nc`, then `--array=2-$N%32`. **A rerun whose inputs are confirmed identical** to a run that worked (e.g. a GoM4 twin checked with `check_gom4_inputs.sh`) doesn't need it: submit everything and QC the output. A broken setup fails within minutes anyway.

### Monitor

```bash
squeue -u $USER                                         # your tasks; pending ones collapse to JOBID_[34-2760%32]
sacct -j <JOBID> -X -n --state=COMPLETED | wc -l        # finished count; run twice an hour apart for the rate
sacct -j <JOBID> -X --state=FAILED,TIMEOUT,OUT_OF_MEMORY  # problem tasks
sinfo -p compute -s                                     # cluster load: A/I/O/T = allocated/idle/other/total nodes
squeue -p compute -h -o "%T" | sort | uniq -c           # running vs pending across all users
```

- **Pending reason `JobArrayTaskLimit`** means only your `%32` cap is holding tasks back, not the cluster. With idle nodes you can raise it on the running job: `scontrol update JobId=<JOBID> ArrayTaskThrottle=64`. Weigh this against fair use.
- **To run a small job ahead of a long array:** `scontrol hold <JOBID>`, submit the other job, then `scontrol release <JOBID>` once it starts.
- **To cancel:** `scancel <JOBID>`.

**Timing (2026 reruns, 2,509 particles, 60 days):** about 7–12 minutes per release, so 3–4 releases finish per minute at 32 concurrent. GoM3: 2,760 releases took about 13 hours. GoM4 runs at a similar speed (more elements, fewer sigma layers): 644 releases finished within a day of submission, queue included.

---

## 9. Step 5: Check the outputs

```bash
bash check_fiscm_outputs.sh /vortexfs1/scratch/$USER/GMB_superD_Forward_Jul/GMB_superD_Forward_Jul
```

(copy it from `hpc/`). A clean experiment shows equal counts, no `MISSING` lines, **one** output size, and no error logs. For the 2026 reruns: 2,760 / 2,760 (GoM3) and 644 / 644 (GoM4), every file 13,470,432 bytes in both eras.

- **A `COMPLETED` state in `sacct` does not mean FISCM succeeded.** The job script's last command is `echo`, so every task reports success. The file checks are the real test.
- **A smaller file means a run that stopped early.** If FISCM writes fixed-size files, a run can also fail with a normal-sized file containing missing (NaN) positions. The retention script flags that (`n_bad_particles`, `n_snapshots`).

**To rerun failures:** delete the bad `.nc` files, then resubmit the whole range with `--export=ALL,SKIP_DONE=1`. Tasks whose output already exists exit immediately.

---

## 10. Step 6: Move the outputs to share

Scratch is purged, so move finished outputs to share. You only need the inner folder; the Slurm `.out` logs and the sbatch script can stay behind. Use `rsync` under `nohup`, not `mv`: between file systems `mv` copies and deletes file by file, and a dropped SSH session mid-way leaves the data split across two places.

```bash
df -h /vortexfs1/share/jilab                         # room for ~37 GB?
nohup rsync -a /vortexfs1/scratch/$USER/GMB_superD_Forward_Jul/GMB_superD_Forward_Jul \
      /vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/ > ~/rsync_GMB.log 2>&1 &

# when it finishes: the shell prints "[1]+ Done  nohup rsync ..." (a shell background job,
# not Slurm; squeue never shows it), `jobs` shows nothing, and ~/rsync_GMB.log is empty:
S=/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/GMB_superD_Forward_Jul
find $S -name fiscm_group_001.nc | wc -l                           # same count as before
find $S -name fiscm_group_001.nc -printf '%s\n' | sort | uniq -c   # same single size
```

Then delete the scratch copy, or leave it for the purge.

---

## 11. Step 7a: Retention analysis

Retention asks how long particles released inside a basin stay there. It is used for forward runs seeded in GMB.

### Run the post-processing (`matlab/postprocess/CINAR/PT_GMB_retention_v3.m`)

The script reads every release's `fiscm_group_001.nc`, tests each particle's daily position against two polygons (GMB_200 and GMB_150), and writes one row per release.

1. **Choose the experiment.** The script chooses its path set from the environment variable `PT_RUN_LOCATION`; the sbatch script sets it to `poseidon`. In the `poseidon` block, `exp_name` comes from `PT_EXP_NAME` (default `GMB_superD_Forward_Jul`) and `exp_dir` from `PT_EXP_DIR` (default `PT_output/<exp_name>` on share), both passed on the sbatch command line, e.g. `sbatch --export=ALL,PT_EXP_NAME=GMB_gom4_superD_Forward_Jul sbatch_retention_v3.sh`. `poly_dir` is where the two polygon CSVs are. Run locally without `PT_RUN_LOCATION`, the script uses the `local` block, which points at a small test folder.
2. **Copy the script, `sbatch_retention_v3.sh` and `GMB_200_sp.csv` / `GMB_150_sp.csv`** to `/vortexfs1/share/jilab/cthompson/BOF_PT/` (only when one of them has changed). From a MobaXterm local terminal, `cd /drives/c/Users/camer/sea-scope/gom-particle-tracking`, then:
   ```bash
   scp matlab/postprocess/CINAR/PT_GMB_retention_v3.m hpc/sbatch_retention_v3.sh data/GMB_200_sp.csv data/GMB_150_sp.csv \
       cameron.thompson@poseidon.whoi.edu:/vortexfs1/share/jilab/cthompson/BOF_PT/
   ```
3. **Submit** on poseidon:
   ```bash
   cd /vortexfs1/share/jilab/cthompson/BOF_PT
   sbatch --export=ALL,PT_EXP_NAME=<EXP> sbatch_retention_v3.sh
   tail -f logs/GMB_ret_v3_<JOBID>.out          # Ctrl+C leaves tail; the job keeps running
   ```
   The log shows `run_location = poseidon`, `PT_EXP_NAME`, the number of release folders, one line per release, then a QC summary. 2,760 releases took 28 minutes; 644 about 7. "releases with seeds outside GMB_200 at day 0" equals the number of releases: expected (section 13).
4. **Download the CSVs with `scp` from a MobaXterm local terminal** (not the poseidon session, and not by pasting into a running `tail -f`). Never open and re-save them in Excel. The retention CSV goes to `SPM_calanus_biomass/Context/NARW/` (where WP10 reads it); the curves CSV to `experiments/<EXP>/`:
   ```bash
   R=cameron.thompson@poseidon.whoi.edu:/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/<EXP>
   scp $R/PT_retention_<EXP>.csv        /drives/c/Users/camer/Desktop/SPM_calanus_biomass/Context/NARW/
   scp $R/PT_retention_curves_<EXP>.csv /drives/c/Users/camer/sea-scope/gom-particle-tracking/experiments/<EXP>/
   ```

`matlab -batch` exits on its own, including on errors. Don't use `nohup matlab -r "run(...); exit"`: if the script errors, `exit` is never reached and MATLAB sits idle in the background.

### Outputs (written into `exp_dir`)

**`PT_retention_<exp_name>.csv`**, one row per release:

| Column | Meaning |
|---|---|
| `Excel_Date`, `Year`, `Month`, `Day` | release date (`Excel_Date` = days since 1899-12-30) |
| `Particles`, `n_bad_particles` | particles in the file; particles with any NaN position (excluded from the statistics; expect 0) |
| `horizon_days`, `n_snapshots` | tracking length from the namelist (60); daily snapshots in the file (expect 61; 0 = output missing; fewer = truncated, and then all retention columns are NaN) |
| `mean particle depth`, `se particle depth`, `mean path length`, `se path length` | at the last snapshot, all particles (names kept from the 2025 files; they contain spaces) |
| `mean_ret_200`, `mean_ret_150` | mean days to first exit, capped at the horizon (area under the survival curve from day 0) |
| `median_ret_200`, `median_ret_150` | first day on which half the particles have left; NaN if more than half never leave |
| `frac_ret_200`, `frac_ret_150` | fraction of particles that never left during tracking |
| `exposure_200`, `exposure_150` | days spent inside, counting particles that leave and come back (fraction inside each day, summed over the horizon) |
| `n_out_day0_200` | QC: particles outside GMB_200 in the first snapshot (see section 13) |
| `old_method_mean_150` | the 2025 calculation, kept only to check against old files (Appendix D) |
| `Experiment` | `exp_name` |

**`PT_retention_curves_<exp_name>.csv`**, one row per release × day (`t_day` 0–60): `S200`, `S150` (survival curve: fraction never left) and `occ200`, `occ150` (fraction inside that day). Use it for survival-curve figures and any curve-based metric, such as an e-folding time.

**Definitions.** A particle's exit day is the first daily snapshot at which it is outside the polygon; particles never outside are censored at the horizon. S(t) is the fraction not yet exited by day t. Mean retention = Σ S(t) over days 0 … horizon−1 = mean over particles of min(exit day, horizon).

**Which metric to use.** GMB_200 is about 14 km wide, about the size of the tidal excursion, so first-exit retention there (~2.8 days everywhere) measures tides, not retention. In GMB_200 use exposure time. GMB_150 first-exit retention varies well between years but compresses at the high end. For the WP10 refit, `log(exposure_200)` was chosen (Oct 2026); see the GMB retention write-up. From 2026-11-08 WP10 uses a trailing 28-day window instead of `lag4wk` (60-day `exposure_200` of the 28 releases before the window): for each SPUE day t, the release on t − 28 followed through days 1–28, averaged over the SPUE days of a bin or window. 28 days is the longest look-back the Jul 1 releases allow for SPUE bin 3 (from Jul 29). Measure (CT, 2026-11-08, chosen on its own properties before any fit): `occ150_28`, the fraction of the release inside GMB_150 (the SPUE polygon) on day 28, the SPUE day, raw scale. Sensitivity: `frac150_28`, the fraction that never left GMB_150 by day 28. The GMB_200 versions are not used.

### Figures and tables (`r/retention/`)

- `GMB_retention_v3.R` (GoM3): reads the CSVs in `SPM_calanus_biomass/Context/NARW` (`base_dir`) and writes four figures (annual boxplots, days with a majority retained, seasonal pattern by period, old against corrected) and two summary tables to `Context/NARW/retention_v3/`.
- `GMB_retention_gom4_QC.R` (GoM4): checks the GoM4 file against the GoM3 one (format, run completeness, the old-method match against `PT_retention_all.csv`, the 2016 two-era comparison, the exposure_200 distribution) and writes tables and figures to `experiments/GMB_gom4_superD_Forward_Jul/QC/`.
- `GMB_retention_trailing28.R` (both eras): builds `Context/NARW/PT_retention_trailing28_GMB_superD_Jul.csv` from the two curves files (one row per era × year × SPUE day, Jul 29–Oct 28: `occ200_mean28`, `frac150_28`, `occ150_28`), checks it (curves complete, Σ `occ200` days 0–59 reproduces `exposure_200`, 92 SPUE days per year, bin dates match WP10's `spue_bins.csv`), and compares the candidates with `lag4wk` on their own properties (distribution and skew, between-year / seasonal / period variance shares, Spearman agreement, 2016 GoM3 vs GoM4, GoM4 on the GoM3 scale). Output: `Context/NARW/retention_trailing28/`.
- `GMB_retention_decay_explore.R` (both eras): how a release's particles leave the basin over days 0–60 (`S200`, `occ200`, `S150`, `occ150`): example years, mean curves by SPUE-bin cohort and by year, and a table of values at days 1–60 with the day each mean curve reaches 0.5. Output: `decay_*` in the same folder.
- `GMB_retention_slide_NARWC.R` (both eras): the NARWC 2026 talk slide (16:9, WP10 style). Left: share of particles in GMB_150 vs days since release, one mean curve per year (annual cohort), GoM3 average highlighted; right: WP10's annual `ret_GMB` (occ150_28), GoM3 1987–2016 and GoM4 2017–2020, checked to equal the left-hand curves on day 28. Output: `slide_retention_NARWC.png` in the same folder, plus the two plots as separate figures without titles (`slide_retention_NARWC_curves.png`, `slide_retention_NARWC_annual.png`).
- `GMB_retention_figs_NARWC.R` (both eras, July releases, all years; not tied to WP10): for each of S200, S150, occ200, occ150, (A) boxplots by year of the per-release area under the curve over days 0–59 — the Kaplan-Meier restricted mean retention time for S, days inside (of 60) for occ; checked to equal `mean_ret_*` / `exposure_*` in the per-release CSVs — and (B) mean ± 1 SD curve per era vs days since release. Output: `NARWC_retention_box_<measure>.png`, `NARWC_retention_curve_<measure>.png` in the same folder.

---

## 12. Step 7b: Connectivity analysis

Connectivity asks where particles are (forward runs) or where they came from (backward runs) at set times after release.

### Post-processing (`matlab/postprocess/CINAR/PT_BOF_*_summary_image_ulysee3.m`)

There is one script per experiment family (`PT_BOF_summary_image_ulysee3.m`, `_JB_`, `_BBL13_`, `_BBL36_`, `_H2_P5_`). Their analysis code is identical; they differ only in the station markers and labels on the maps. `PT_BOF_H2_P5_summary_image_ulysee3.m` is the one used for the steps below. For each release the script:

1. Reads `x`, `y`, `z`, `pathlength` from `fiscm_group_001.nc`.
2. At snapshots 10, 20, 30, 40, 50, 60, assigns each particle to the **first** region that contains it, in this priority order: GMB_150 → JB → GB_NEC (Georges Bank / Northeast Channel) → BOF → WSS (western Scotian Shelf) → EGOM (eastern Gulf of Maine) → Browns → Halifax → none. The regions overlap, so the order matters: a particle in GMB_150 and BOF counts only as GMB_150.
3. Draws and saves a map of particle positions (PNG). This is the slow part.
4. Appends a row (release date, particle count, mean/SE depth and path length, and the particle **count** in each region) to `PT_record_<DD>`.

It must be run **from inside the experiment folder** (the one holding the year folders). It writes `PT_record_<DD>_<year>.csv` per year, and `PT_record_10.csv` … `PT_record_60.csv` for all years, there.

**Running it on poseidon:** these scripts were run on ulysse3, so their paths point at `/srv/jilab-rw/cthompson/mydata` and `mytoolbox`. To run one on poseidon:

- Copy the polygon files and toolbox to share.
- Point the `addpath`/`load` lines at them.
- Make the script `cd` to the experiment folder.
- Submit it with an sbatch script modelled on `sbatch_retention_v3.sh` (`matlab -batch`).

**Things to know when using the connectivity files:**

- **"DD" is a snapshot index, one day ahead of the day.** Snapshot 1 is day 0, so `PT_record_10` holds positions at day 9 after (or before) release, and `PT_record_60` at day 59. All existing connectivity files share this offset. It is documented rather than corrected; keep it in mind when quoting drift durations, and keep any new connectivity runs consistent with it.
- **Region order sets the counts** (above). Change it only deliberately, and record the change.
- **Run time** is dominated by the per-particle `isinterior` loop and the map drawn for each release.

### Combine and analyse (R)

1. **Name the CSVs by experiment and gather them.** Your notes use this one-liner, run from the experiment folder on the HPC:
   ```bash
   prefix=$(basename "$PWD"); target_dir="/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output_record"
   find . -type f -name "*.csv" | while read -r file; do cp "$file" "$target_dir/${prefix}_$(basename "$file")"; done
   ```
   Then sort the per-year files (`*_<year>.csv`) into `PT_output_record_years/` and the all-year files (`*_PT_record_<DD>.csv`) into `PT_output_record_days/`, or keep only the all-year files (see the loop in Appendix C).
2. **Copy the all-year files** (`<EXP>_PT_record_<DD>.csv`) into one local folder (`PT_RECORD_DIR` in `settings.R`: `sea-scope-data/particle_tracking/CINAR_results/PT_output_record/`) and run `r/connectivity/PT_Record_combine.R`. It reads every `*_PT_record_<DD>.csv`, takes `EXPERIMENT` and `DD` from the file name, and writes `combined_PT_data.csv`.
3. **Analyse.** `PT_seasonal.R` and `PT_interannual.R` show the conventions:
   - region counts (columns 10–17) ÷ `Particles` × 100 = **percent of particles** in each region;
   - GoM4 experiments are found by `"gom4"` in the name, relabelled and paired with their GoM3 twin;
   - GoM3 2016 is dropped in favour of GoM4 2016.

WP10 reads the same `combined_PT_data.csv`. Its `02_load_connectivity.R` treats the date as the **release day** and region values as counts out of `Particles`.

---

## 13. Troubleshooting and gotchas

| Symptom / risk | Cause and fix |
|---|---|
| Pasted command fails with `[200~nohup: command not found` (exit 127), or a stray `~` at the end | MobaXterm "bracketed paste". Run `bind 'set enable-bracketed-paste off'` in that session, or type the command. Check that a pasted line starts with the command name before pressing Enter. |
| `/drives/c/...: No such file or directory` | You ran a local-PC command in the poseidon session. `/drives/c/` paths exist only in a MobaXterm **local** terminal. |
| `$'\r': command not found` in a job script | Windows line endings. Fix on poseidon with `sed -i 's/\r$//' script.sh` (or `dos2unix`). |
| Job runs only one release, or the last one | Submitted without `--array`. The template now refuses to run without it. |
| `sacct` says COMPLETED but outputs are missing or small | Expected: the job script itself succeeded. Use `check_fiscm_outputs.sh`. |
| Second experiment overwrote the first | Older ensemble scripts all write `experiments/no_bio_depth_keeping<year>`. Point the output folder at `experiments/<EXP>/<EXP>/` (section 6), or move outputs there right after each run. |
| Release window wrong | It is set by the Month/Day loops; `total_days` is the tracking length. |
| MATLAB job never finishes / sits idle | `-r "run(...); exit"` with an error never reaches `exit`. Use `matlab -batch "script"`, or wrap it in `try … catch e, disp(getReport(e)); end; exit`. |
| Results gone from scratch | Scratch is purged. Move outputs to share right after QC. |
| ~3% of particles already outside GMB_200 at "day 0" (`n_out_day0_200` 64–93) | The seeds are all inside (checked against `test_ini.txt`). The first stored snapshot is a few minutes after release, when the tide has already carried the outermost row across the edge. Negligible for GMB_150; lowers GMB_200 first-exit retention slightly. |
| Day counting | Snapshot k (1-based) is day k−1 after (forward) or before (backward) the release. |
| Polygon coordinates don't match particles | Particle x/y are state-plane metres (zone 1802, `sp_proj`). Use the `*_sp.csv` polygons, or convert lon/lat with `sp_proj('1802','forward',lon,lat,'m')`. |
| Same year, two answers | 2016 exists in GoM3 and GoM4 runs and they differ. Retention 2016 (Jul–Sep releases): GoM4 exposure_200 is 0.59 × GoM3, lower on every release day, daily r 0.06; connectivity disagrees as badly (WSS ratio 1.72, daily r 0.03). Say which one you used. |
| GoM4 retention far below GoM3 | Not an error: the GoM4 file reproduces the 2025 GoM4 run exactly. GoM4 annual Aug–Sep exposure_200 is 1.99 ± 0.34 d (2016–2022) against 5.23 ± 2.36 d in GoM3 (1987–2016); every GoM4 year is below every GoM3 year. Pooling the two eras needs an era term, and projecting a GoM3-fitted model onto GoM4 values is extrapolation. |
| Pasted commands do nothing while `tail -f` is running | `tail -f` holds the terminal; pasted lines just appear as text. Press Ctrl+C first (the job keeps running). |
| `$: command not found` | A pasted line started with the prompt's `$`. Harmless; paste the command without it. |
| `[1]+ Done  nohup rsync ...` but `squeue` is empty | That line is the shell's background job finishing, not Slurm. `rsync` never appears in `squeue`. |
| `-bash: JOBID: No such file or directory` | A placeholder like `<JOBID>` was pasted literally. Replace it with the number from `squeue` / `sbatch`. |
| Retention values truncated or reformatted | The CSV was opened and saved in Excel (it cuts numbers to 11 characters; that is what happened to `PT_retention_all.csv`). Download with `scp` and read it only in R. |
| Local disk full when downloading outputs | One 2,760-release experiment is about 37 GB. Process on poseidon, or strip each file to the needed variables first (`module load nco`; `ncks -v x,y,z,pathlength in.nc out.nc`). |

---

## Appendix A: Namelist reference

What `standard_sta_fit.nml` contains as the ensemble scripts write it, with the values used. Descriptions reflect how the variables are used in these experiments; where a meaning comes from a script comment rather than the FISCM source, it is marked (comment).

**`&NML_FISCM`: run control**

| Variable | Value | Meaning |
|---|---|---|
| `beg_time_days` | day of year of the release | model start time (days since Jan 1, plus 1) |
| `end_time_days` | `beg + total_days` | model end time (smaller than `beg` for backward runs) |
| `mjd_offset` | `datenum(Year,1,1) − datenum(1858,11,17)` | Modified Julian Day of Jan 1 of the run year; ties model days to the forcing's time axis |
| `deltaT` | 600 (−600 backward) | time step, seconds |
| `ireport` | 144 | time steps between progress reports (144 × 600 s = 1 day) |
| `ngroups` | 1 | number of particle groups |
| `year_cycle` | 0 | no cycling of forcing years |
| `nfiles_in` | 7 | number of forcing files listed |
| `forcing_file` | seven monthly files | hourly FVCOM files that together cover the run |
| `spherical` | 0 | Cartesian coordinates (state-plane metres) |
| `sz_cor` | 1 | initial depths given in metres |
| `Dtop`, `Dbot` | 10, 1 / 20 (surface 1, 5) | minimum distance below the surface / above the bottom (modified build; section 4) |
| `fix_dep` | 1 | depth keeping on (0 = passive 3-D) |
| `dvm_bio` | 0 | no diel vertical migration |
| `wind_type`, `bio_fd`, `n_extfile`, `extfile_name` | 0, 0, 0, '' | wind drift, food dependence, external chlorophyll: all off |
| `dvmh_up`, `dvmh_dn` | 20, 400 (backward 1, 400; surface 1, 15) | vertical-behaviour bounds; `dvmh_dn` is the target ("diapause") depth (comment) |
| `bcond_type` | 1 | 0 absorbing, 1 non-absorbing boundary (comment) |

**`&NML_GROUP`: particles**

| Variable | Value | Meaning |
|---|---|---|
| `Tnind` | number of seeds (2,509 for GMB_200 at 300 m) | particles per release |
| `space_dim` | 3 | 3-D tracking |
| `hdiff_type`, `hdiff_const_val` | 0, 10 | no horizontal diffusion, so runs are **deterministic**: identical inputs give identical outputs (confirmed in 2026) |
| `vdiff_type`, `vdiff_const_val`, `vdiff_substeps` | 0, 0, 5 | no vertical diffusion |
| `biology`, `intvl_bio` | F, 6 | biology off |
| `intvl_out`, `start_out` | 144, 0 | output every 144 steps (daily) from the start |
| `nstate_ud`, `ini_file` | 1, `test_ini.txt` | state-variable updates; initial-positions file |

**`&NML_STATEVAR` blocks** (PASD, T, stage, diapause, CHL_2DIM) and **`&NML_COPEPOD`** define copepod state variables and development parameters. They are written in every run but have no effect with `biology = F`; leave them as they are.

---

## Appendix B: FISCM output file

`fiscm_group_001.nc`, one per release. In MATLAB, `ncread` returns arrays of particles × snapshots:

| Variable | Meaning |
|---|---|
| `x`, `y` | position, state-plane metres |
| `z` | depth, m (negative = below the surface) |
| `pathlength` | cumulative distance travelled, m (includes tidal back-and-forth) |
| `h` | water depth at the particle |
| others | time, velocities, cell id, status codes, and the copepod state variables |

61 snapshots for a 60-day run (day 0 … 60). Size about 13.5 MB for 2,509 particles.

Run `ncdump -h fiscm_group_001.nc` on poseidon (after `module load netcdf/intel`) for the full variable list.

---

## Appendix C: Useful commands

Most of these come from the lab notes (`Particle Tracking Process.docx`, in `Cameron_Working_Files/particle_tracking/notes/`).

```bash
# map WHOI network drives on Windows (cmd)
net use h: \\vast.whoi.edu\user\cameron.thompson /user:admin.whoi.edu\cameron.thompson
net use J: \\vast.whoi.edu\proj\jilab /user:admin.whoi.edu\cameron.thompson

# log in
ssh cameron.thompson@poseidon.whoi.edu

# find, count and clean
find . -name "*.nc" -size -1000k -print                  # very small (failed) outputs
find . -type f -name "*.png" -print0 | xargs -0 mv -t <dest>   # gather maps
find . -type f -name "*.csv" -exec rm -f {} +            # delete csvs (careful)

# sort renamed connectivity CSVs into per-year and per-DD folders
for file in *.csv; do
  suffix=$(basename "$file" .csv | awk -F_ '{print $NF}')
  if [[ $suffix =~ ^(19|20)[0-9]{2}$ ]]; then mv "$file" PT_output_record_years/
  elif [[ $suffix =~ ^[1-9][0-9]?$ ]] && [ "$suffix" -ge 10 ] && [ "$suffix" -le 60 ]; then mv "$file" PT_output_record_days/
  fi
done

# who else is on a machine, and how busy it is
w; nproc; free -h; ps -eo user,pid,%cpu,%mem,etime,comm --sort=-%cpu | head -15
```

---

## Appendix D: The 2025 retention error

The 2025 retention script (`PT_BOF_retention_ulysee3.m`, kept in `archive/matlab/`) produced `PT_retention_all.csv`, which was assembled by hand in Excel. It integrated the Kaplan–Meier survival curve from MATLAB's `ecdf` with `trapz`. That curve starts at the first exit time, not day 0, so the area before the first particle left was dropped. It also stored exit times one day late. Releases where no particle left scored 0. The error was largest when retention was highest, so the 2025 values misorder years (annual r = 0.40 with the corrected values).

`PT_GMB_retention_v3.m` fixes this and keeps the old calculation as `old_method_mean_150`. Recomputed from the 2026 runs, it matches the 2025 file to 5 × 10⁻⁹ for all 1,769 overlapping releases, which confirms both that the runs are reproducible and that only the calculation was wrong. **Do not use `mean_retention_time` from `PT_retention_all.csv`.**

---

## Funding

The CPO experiments in this repository were supported by the NOAA Climate Program Office under award NA22OAR4310557 to NERACOOS, with subawards to the University of Maine and the Woods Hole Oceanographic Institution. They are the Stellwagen Bank connectivity experiments of Thompson et al. (2025, https://doi.org/10.3389/fmars.2025.1527073): the setup in `matlab/setup/CPO/` and the normalised connectivity output in `outputs/connectivity/cpo/` used by the sand lance analysis (sea-scope/sbnms-sand-lance).

These data and related items of information have not been formally disseminated by NOAA, and do not represent any agency determination, view, or policy.
