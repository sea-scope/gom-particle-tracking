# GMB_gom4_superD_Forward_Jul: run sheet

GoM4 twin of `GMB_superD_Forward_Jul`. FVCOM GoM4, 2016–2022, Dbot = 1 m, 2,509 particles seeded in GMB_200, daily releases Jul 1 – Sep 30 (92 per year, 644 total), 60-day tracking, daily snapshots (61). Everything else identical to the GoM3 Jul run.

> **Record of the run (2026-10-16 → 10-22). Paths below are as they were then**, before the 2026-10-22 reorganization. Now: generator `matlab/setup/CINAR/Ensemble_gom4_GMB_superD_Forward_Jul.m`; post-processing `matlab/postprocess/CINAR/PT_GMB_retention_v3.m`; check scripts in `hpc/`; QC script `r/retention/GMB_retention_gom4_QC.R`; this folder holds the sbatch used, `QC/` and the curves CSV. For a new run use `context/RUNBOOK.md`.
>
> **Outcome.** Inputs identical to GoM3 apart from forcing (checked). 644/644 runs, one output size, no errors. Retention: 644 rows, header identical to the GoM3 file, all releases complete. Old method matches the 2025 GoM4 rows 427/427 (max 4.9e-9). 2016 GoM4/GoM3: exposure_200 0.59 (daily r 0.06), mean_ret_150 1.17 (r 0.20). GoM4 annual Aug–Sep exposure_200 1.99 ± 0.34 d vs GoM3 5.23 ± 2.36 d: every GoM4 year is below every GoM3 year. Output: `SPM_calanus_biomass/Context/NARW/PT_retention_GMB_gom4_superD_Forward_Jul.csv`; FISCM output on share `BOF_PT/PT_output/GMB_gom4_superD_Forward_Jul/`.

Files in this folder (at the time):

| File | Use |
|---|---|
| `check_gom4_inputs.sh` | Step 2: namelist / ini diff against the GoM3 Jul inputs |
| `sbatch_fiscm_GMB_gom4_superD_Jul.sh` | Steps 5, 8: FISCM job array (no `--array` inside; given on the command line) |
| `check_fiscm_outputs.sh` | Steps 6, 9: output counts, sizes, error logs |
| `GMB_retention_gom4_QC.R` | Steps 7, 12: format, run, old-method, 2016 and distribution checks; writes to `QC/` |

Generator: `Matlab_code/CINAR/Ensemble/Ensemble_gom4_GMB_superD_Forward_Jul.m`. Post-processing: `Matlab_code/CINAR/PT_summary/PT_GMB_retention_v3.m` (unchanged method; experiment now set from the sbatch command line).

---

## 1. Generate inputs (MATLAB, local)

Run `Ensemble_gom4_GMB_superD_Forward_Jul.m`. It writes straight into `Matlab_code/GMB_gom4_superD_Forward_Jul/GMB_gom4_superD_Forward_Jul/no_bio_depth_keeping<year>/`.

## 2. Check inputs against GoM3 (Git Bash, local; ~2 min)

```bash
cd /c/Users/camer/Desktop/Particle_Tracking/Matlab_code
bash GMB_gom4_superD_Forward_Jul/check_gom4_inputs.sh \
     GMB_superD_Forward_Jul/GMB_superD_Forward_Jul \
     GMB_gom4_superD_Forward_Jul/GMB_gom4_superD_Forward_Jul
```

Pass: 644 / 644; the Jul 1 2016 diff shows only the `forcing_file` line; 92 / 0 identical after gom4→gom3; one namelist body; one ini file; 0 problems.

## 3. Transfer (MobaXterm local terminal)

```bash
cd /drives/c/Users/camer/Desktop/Particle_Tracking/Matlab_code
tar -czf GMB_gom4_superD_Forward_Jul.tar.gz --exclude=QC GMB_gom4_superD_Forward_Jul
scp GMB_gom4_superD_Forward_Jul.tar.gz cameron.thompson@poseidon.whoi.edu:/vortexfs1/scratch/cameron.thompson/

# updated retention script + sbatch (method unchanged; GoM3 stays the default)
cd /drives/c/Users/camer/Desktop/Particle_Tracking
scp Matlab_code/CINAR/PT_summary/PT_GMB_retention_v3.m batch_code/sbatch_retention_v3.sh \
    cameron.thompson@poseidon.whoi.edu:/vortexfs1/share/jilab/cthompson/BOF_PT/
```

## 4. Unpack and pre-flight (poseidon)

```bash
bind 'set enable-bracketed-paste off'
cd /vortexfs1/scratch/cameron.thompson/
tar -xzf GMB_gom4_superD_Forward_Jul.tar.gz
cd GMB_gom4_superD_Forward_Jul
sed -i 's/\r$//' *.sh
find GMB_gom4_superD_Forward_Jul -name standard_sta_fit.nml | wc -l          # 644

# forcing: 7 years x Jun-Dec = 49 files; prints only missing ones
for f in /vortexfs1/share/jilab/gom4_hourly/gom4_20{16..22}{06..12}.nc; do [ -f "$f" ] || echo "MISSING $f"; done

# same FISCM build as the GoM3 Jul run (timestamp should predate 2026-09-30)
ls -l --time-style=long-iso /vortexfs1/home/cameron.thompson/fiscm_gom/trunk/fiscm
```

## 5. Run the first year only (2016 = tasks 1–92)

```bash
cd /vortexfs1/scratch/cameron.thompson/GMB_gom4_superD_Forward_Jul
sbatch --array=1 sbatch_fiscm_GMB_gom4_superD_Jul.sh
# when squeue is empty:
tail GMB_gom4_superD_Jul_<JOBID>_1.out                                      # "FISCM exit code: 0"
ls -l GMB_gom4_superD_Forward_Jul/no_bio_depth_keeping2016/standardsta_fit_20160701/   # fiscm_group_001.nc ~13 MB

sbatch --array=2-92%32 sbatch_fiscm_GMB_gom4_superD_Jul.sh
```

## 6. Check the first year's FISCM output (poseidon)

```bash
cd /vortexfs1/scratch/cameron.thompson/GMB_gom4_superD_Forward_Jul
bash check_fiscm_outputs.sh GMB_gom4_superD_Forward_Jul/no_bio_depth_keeping2016
```

Pass: 92 / 92, no MISSING, one output size (GoM3 was 13,470,432 bytes), no error logs.

## 7. Retention on 2016 alone, then the R check (the gate)

poseidon:

```bash
cd /vortexfs1/share/jilab/cthompson/BOF_PT
sbatch --export=ALL,PT_EXP_NAME=GMB_gom4_superD_Forward_Jul,PT_EXP_DIR=/vortexfs1/scratch/cameron.thompson/GMB_gom4_superD_Forward_Jul/GMB_gom4_superD_Forward_Jul/no_bio_depth_keeping2016 sbatch_retention_v3.sh
tail -f GMB_ret_v3_<JOBID>.out          # "92 release folders", QC summary all 0
```

MobaXterm local (then delete the two CSVs from the scratch 2016 folder so they don't travel to share):

```bash
scp cameron.thompson@poseidon.whoi.edu:/vortexfs1/scratch/cameron.thompson/GMB_gom4_superD_Forward_Jul/GMB_gom4_superD_Forward_Jul/no_bio_depth_keeping2016/PT_retention_GMB_gom4_superD_Forward_Jul.csv \
    /drives/c/Users/camer/Desktop/Particle_Tracking/Matlab_code/GMB_gom4_superD_Forward_Jul/QC/PT_retention_GMB_gom4_superD_Forward_Jul_2016only.csv
```

```bash
# poseidon
rm /vortexfs1/scratch/cameron.thompson/GMB_gom4_superD_Forward_Jul/GMB_gom4_superD_Forward_Jul/no_bio_depth_keeping2016/PT_retention*_GMB_gom4_superD_Forward_Jul.csv
```

RStudio: run `GMB_retention_gom4_QC.R` (it reads the 2016-only file until the full file is in Context/NARW).

**Gate, all must hold before step 8:**
- columns identical to the GoM3 file; Experiment correct; 92 rows, no missing dates;
- every release `ok` (61 snapshots, 0 bad particles);
- old method: 61 of 61 matched, max |diff| ≤ ~5e-9. A larger difference means the run is not the same configuration as the 2025 GoM4 run (forcing files, build or seeds changed) — stop and find out why.

The 2016 GoM3-vs-GoM4 comparison is printed as well; it is the final answer for 2016.

## 8. Run 2017–2022 (tasks 93–644)

```bash
cd /vortexfs1/scratch/cameron.thompson/GMB_gom4_superD_Forward_Jul
sbatch --array=93-644%32 sbatch_fiscm_GMB_gom4_superD_Jul.sh

squeue -u $USER
sacct -j <JOBID> -X -n --state=COMPLETED | wc -l
sacct -j <JOBID> -X --state=FAILED,TIMEOUT,OUT_OF_MEMORY
```

At the GoM3 rate (3–4 releases/min at 32 concurrent) 552 releases take ~3 h of run time, plus queueing.

## 9. Check all output

```bash
bash check_fiscm_outputs.sh GMB_gom4_superD_Forward_Jul        # 644 / 644, one size, no errors
# failures: delete the bad .nc, then
sbatch --array=1-644%32 --export=ALL,SKIP_DONE=1 sbatch_fiscm_GMB_gom4_superD_Jul.sh
```

## 10. Move to share

```bash
df -h /vortexfs1/share/jilab                                   # ~9 GB needed
nohup rsync -a /vortexfs1/scratch/cameron.thompson/GMB_gom4_superD_Forward_Jul/GMB_gom4_superD_Forward_Jul \
      /vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/ > ~/rsync_GMB_gom4.log 2>&1 &
# when done:
S=/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/GMB_gom4_superD_Forward_Jul
find $S -name fiscm_group_001.nc | wc -l                           # 644
find $S -name fiscm_group_001.nc -printf '%s\n' | sort | uniq -c   # one size
```

## 11. Retention, full run (~7 min)

```bash
cd /vortexfs1/share/jilab/cthompson/BOF_PT
sbatch --export=ALL,PT_EXP_NAME=GMB_gom4_superD_Forward_Jul sbatch_retention_v3.sh
tail -f GMB_ret_v3_<JOBID>.out          # "644 release folders", QC summary all 0
```

Download with scp only — never open and re-save in Excel. MobaXterm local:

```bash
R=cameron.thompson@poseidon.whoi.edu:/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/GMB_gom4_superD_Forward_Jul
scp $R/PT_retention_GMB_gom4_superD_Forward_Jul.csv        /drives/c/Users/camer/Desktop/SPM_calanus_biomass/Context/NARW/
scp $R/PT_retention_curves_GMB_gom4_superD_Forward_Jul.csv /drives/c/Users/camer/Desktop/Particle_Tracking/Matlab_code/GMB_gom4_superD_Forward_Jul/
```

## 12. Full QC

RStudio: run `GMB_retention_gom4_QC.R` again; it now picks up the full file in Context/NARW. Outputs in `QC/`.

---

## Hand-back to WP10 (for the WP10 session)

1. `03_load_retention.R` reads the GoM4 file if present, binds rows, takes the era from Experiment. Rerun 01–10 from `00_settings.R` as the main run. Its header ("GoM4 … DEFERRED") and the `in_ret_gom4` comment ("not produced") need updating; its section 4 cross-check is GoM3-only and could add the GoM4 rows (2016–2022, Diapause1).
2. Hard-coded skips to remove:
   - `08_model_comparison.R` section 6 skips projection and era check for any specification containing `ret_GMB` (line ~379);
   - `10_perbin_models.R` section 6 projects only the six named snap models (line ~275), and `bins_gom4` / the `g4` filter exclude `ret_GMB` (lines ~95, ~271);
   - upstream of 10: `06_build_annual.R` section 1 joins bin-level retention for `era == "GoM3"` only (line ~142), so `bin_terms` has no GoM4 retention. 10 cannot project retention models until `bin_terms` carries GoM4 bin retention for 2017–2020.
   - 07 handles it automatically (projection runs when GoM4 values exist).
3. `06_build_annual.R`: add the 2016 GoM3-vs-GoM4 retention comparison next to the connectivity one (6a). Same definitions: ratio = GoM4 mean / GoM3 mean, r_daily across release days.
4. Pre-declared, not new tests: retention variable (`log(exposure_200)`), window (`lag4wk`) and rules are unchanged. GoM4 retention only adds the 2017–2020 projection and the era sensitivity for retention models.
5. Record in `methods_log.md`: the run, the QC, the 2016 comparison, and that GoM4 retention is no longer deferred (20 m still is).
