# Run sheet: one particle-tracking experiment, start to finish

Commands only; `README.md` explains each step. Replace `<EXP>` with the experiment name (e.g. `GMB_gom4_superD_Forward_Jul`), `<JOBID>` with the number `sbatch` prints. Worked example with real output: `experiments/GMB_gom4_superD_Forward_Jul/RUNBOOK.md` (Oct 2026).

Where to type each block:
- **local**: MobaXterm *local* terminal (prompt `/home/mobaxterm`, C: drive = `/drives/c/`), or Git Bash (`/c/`)
- **poseidon**: MobaXterm SSH session, `ssh cameron.thompson@poseidon.whoi.edu` (WHOI network or VPN). First thing each session: `bind 'set enable-bracketed-paste off'`

Copy only the command, never the prompt's `$`, and replace every `<...>` placeholder.

---

## 1. Inputs (MATLAB, local)

1. Copy the closest ensemble script in `matlab/setup/CINAR/` to `Ensemble_<EXP>.m`; set years, release window, depth settings, forcing (README section 6).
2. Set the output folder (line ~191) to `.../PT_workflow/experiments/<EXP>/<EXP>/no_bio_depth_keeping<year>/...`.
3. Run it.
4. GoM4 twin of a GoM3 run: diff the inputs (`hpc/check_gom4_inputs.sh`; edit its expected counts and dates first). Expect only the `forcing_file` line to differ.
5. Copy `hpc/sbatch_fiscm_array_template.sh` to `experiments/<EXP>/sbatch_fiscm_<EXP>.sh`; set `--job-name`, `--output` and `INPUT_DIR`.

## 2. Transfer (local)

```bash
cd /drives/c/Users/camer/Desktop/Particle_Tracking/PT_workflow/experiments
tar -czf <EXP>.tar.gz --exclude=QC <EXP>
scp <EXP>.tar.gz cameron.thompson@poseidon.whoi.edu:/vortexfs1/scratch/cameron.thompson/
```

## 3. Unpack and pre-flight (poseidon)

```bash
cd /vortexfs1/scratch/cameron.thompson/
tar -xzf <EXP>.tar.gz
cd <EXP>
sed -i 's/\r$//' *.sh                                            # strip Windows line endings (harmless if none)
find <EXP> -name standard_sta_fit.nml | wc -l                     # = years x release days
# forcing present (edit years/months): prints only missing files
for f in /vortexfs1/share/jilab/gom4_hourly/gom4_20{16..22}{06..12}.nc; do [ -f "$f" ] || echo "MISSING $f"; done
ls -l --time-style=long-iso /vortexfs1/home/cameron.thompson/fiscm_gom/trunk/fiscm   # build date 2025-02-27
```

Then **local**: delete `experiments/<EXP>/<EXP>/` and `experiments/<EXP>.tar.gz`. The inputs now live on poseidon and travel to share with the outputs.

## 4. Run FISCM (poseidon)

```bash
cd /vortexfs1/scratch/cameron.thompson/<EXP>
N=$(find <EXP> -name standard_sta_fit.nml | wc -l)
sbatch --array=1-$N%32 sbatch_fiscm_<EXP>.sh
```

New configuration only: `--array=1` first and check it (README section 8). Rerun with inputs confirmed identical to a run that worked: submit everything.

Monitor:

```bash
squeue -u $USER
sacct -j <JOBID> -X -n --state=COMPLETED | wc -l
sacct -j <JOBID> -X --state=FAILED,TIMEOUT,OUT_OF_MEMORY
```

About 3–4 releases per minute at 32 concurrent, plus queue time.

## 5. Check outputs (poseidon)

```bash
bash check_fiscm_outputs.sh <EXP>        # copy from hpc/ if not in the tar
```

Pass: equal counts, no MISSING, ONE size (13,470,432 bytes for 2,509 particles × 61 days), no error logs. Failures only: delete the bad `.nc`, then `sbatch --array=1-$N%32 --export=ALL,SKIP_DONE=1 sbatch_fiscm_<EXP>.sh`.

## 6. Move to share (poseidon)

```bash
df -h /vortexfs1/share/jilab
nohup rsync -a /vortexfs1/scratch/cameron.thompson/<EXP>/<EXP> /vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/ > ~/rsync_<EXP>.log 2>&1 &
```

Done when the shell prints `[1]+ Done ... rsync` (not a Slurm job) and the log is empty. Then:

```bash
S=/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/<EXP>
find $S -name fiscm_group_001.nc | wc -l
find $S -name fiscm_group_001.nc -printf '%s\n' | sort | uniq -c
```

## 7. Post-process

**Retention** (forward GMB runs), poseidon:

```bash
cd /vortexfs1/share/jilab/cthompson/BOF_PT
sbatch --export=ALL,PT_EXP_NAME=<EXP> sbatch_retention_v3.sh
tail -f logs/GMB_ret_v3_<JOBID>.out           # Ctrl+C before typing anything else
```

Pass: `<N> release folders`, missing 0, truncated 0, bad particles 0. "Seeds outside GMB_200 at day 0" = every release is expected (tide moves ~3% across the edge before the first snapshot).

If the script or sbatch changed, first copy them up (local, from `PT_workflow/`):
`scp matlab/postprocess/CINAR/PT_GMB_retention_v3.m hpc/sbatch_retention_v3.sh cameron.thompson@poseidon.whoi.edu:/vortexfs1/share/jilab/cthompson/BOF_PT/`

**Connectivity**: README section 12.

## 8. Download (local, never via Excel)

```bash
R=cameron.thompson@poseidon.whoi.edu:/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/<EXP>
scp $R/PT_retention_<EXP>.csv        /drives/c/Users/camer/Desktop/SPM_calanus_biomass/Context/NARW/
scp $R/PT_retention_curves_<EXP>.csv /drives/c/Users/camer/Desktop/Particle_Tracking/PT_workflow/experiments/<EXP>/
```

## 9. QC and record (RStudio, local)

- Run the QC / figure script in `r/retention/` (GoM4 twin: `GMB_retention_gom4_QC.R`, edit its file names for a new pair).
- Add the experiment to the table in README section 5, and write `experiments/<EXP>/notes.md`: what ran, when, QC result.
- Hand any results used elsewhere (e.g. WP10) to that project's log.

---

## Lessons from the 2026 retention reruns

- Scripts edited on Windows: run `sed -i 's/\r$//'` on poseidon before `sbatch`.
- Placeholders (`<JOBID>`, `<EXP>`) pasted literally give `No such file or directory`.
- `scp` to `/drives/c/...` works only in the MobaXterm local terminal.
- `tail -f` swallows anything pasted after it; Ctrl+C first.
- `sacct` COMPLETED ≠ FISCM success; the file checks are the test.
- GoM4 and GoM3 outputs are the same size and run at about the same speed.
- A first-year gate before the rest of a verified rerun cost a day and found nothing; skip it unless the configuration is new.
