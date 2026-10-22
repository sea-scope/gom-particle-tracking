%% PT_GMB_retention_v3.m
%
% Retention of GMB forward-tracked particles, one output row per release.
%
% Rewrite of PT_BOF_retention_ulysee3.m (Aug 2025), which produced the numbers in
% PT_retention_all.csv. That script is left unchanged as the record of those numbers.
%
% What changed from the 2025 version
%   1. Mean retention = restricted mean over the tracking period, mean(min(exit_day, horizon)).
%      The 2025 version integrated the ecdf survivor curve with trapz. ecdf's curve starts at
%      the first exit, not day 0, so the value came out as (true mean - earliest exit day),
%      and a release where no particle left scored 0.
%   2. Exit time is in days since release (snapshot 1 = day 0). The 2025 version used the
%      snapshot index, which is one day high.
%   3. Retention is computed against two polygons: GMB_200 (the release area) and GMB_150
%      (the polygon used in 2025).
%   4. Particles with missing (NaN) positions are excluded and counted, instead of being
%      scored as having left. A run that died partway shows up in n_bad_particles.
%   5. Tracking horizon comes from the namelist, not a hard-coded 61 snapshots. A file with
%      fewer snapshots than the namelist asked for is flagged as truncated.
%   6. old_method_mean_150 repeats the 2025 calculation exactly, so rows can be checked
%      against PT_retention_all.csv (same settings + same release date should match).
%   7. Experiment name goes into every row and into the output file name.
%   8. exposure_200 / exposure_150: days spent inside the polygon over the tracking period,
%      counting particles that leave and come back (first-exit retention does not). Meant for
%      GMB_200, where tidal excursion carries particles across the edge within a day or two.
%   9. A second file, PT_retention_curves_<exp>.csv, holds the daily curves behind the
%      summaries: one row per release x day (0..horizon) with S200/S150 (fraction that has
%      never left) and occ200/occ150 (fraction inside that day). Survival-curve figures and
%      any other curve-based metric (e.g. e-folding time) can be made from it in R.
%
% Outputs (in exp_dir):
%   PT_retention_<exp>.csv         one row per release
%   PT_retention_curves_<exp>.csv  one row per release x day
%
% Expects:  exp_dir/no_bio_depth_keepingYYYY/standardsta_fit_YYYYMMDD/fiscm_group_001.nc
% Needs:    Statistics and Machine Learning Toolbox (ecdf, only for old_method_mean_150)
%
% On poseidon (post-processing runs there as a Slurm job; ulysse3 was used in the past):
%   sbatch sbatch_retention_v3.sh                                                  (GoM3 Jul run)
%   sbatch --export=ALL,PT_EXP_NAME=GMB_gom4_superD_Forward_Jul sbatch_retention_v3.sh   (GoM4)

clc; clear; close all;


%% ---- Settings (edit these) -----------------------------------------------------------

% 'local' (this PC), 'ulysse3', or 'poseidon'.
% The poseidon sbatch script (sbatch_retention_v3.sh) sets the environment variable
% PT_RUN_LOCATION=poseidon. Anywhere else nothing sets it, so the default below applies.
run_location = getenv('PT_RUN_LOCATION');
if isempty(run_location)
    run_location = 'local';
end
fprintf('run_location = %s\n', run_location);

if strcmp(run_location, 'local')
    poly_dir = 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data';
    % test folder: 6 releases with known 2025 answers in its PT_retention.csv
    exp_dir  = 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/test_releases/GMB_gom4_superD_Forward';
    exp_name = 'TEST_superD';
elseif strcmp(run_location, 'ulysse3')
    poly_dir = '/srv/jilab-rw/cthompson/mydata';
    exp_dir  = '/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/GMB_superD_Forward_Jul';
    exp_name = 'GMB_superD_Forward_Jul';
elseif strcmp(run_location, 'poseidon')
    poly_dir = '/vortexfs1/share/jilab/cthompson/BOF_PT';   % GMB_200_sp.csv + GMB_150_sp.csv copied here
    % experiment: PT_EXP_NAME from the sbatch command line, default = the GoM3 Jul rerun
    %   sbatch --export=ALL,PT_EXP_NAME=GMB_gom4_superD_Forward_Jul sbatch_retention_v3.sh
    exp_name = getenv('PT_EXP_NAME');
    if isempty(exp_name)
        exp_name = 'GMB_superD_Forward_Jul';
    end
    % folder holding the no_bio_depth_keeping* folders: PT_output/<exp_name> on share, unless
    % PT_EXP_DIR points elsewhere (e.g. one year folder on scratch, for a first-year check)
    exp_dir = getenv('PT_EXP_DIR');
    if isempty(exp_dir)
        exp_dir = ['/vortexfs1/share/jilab/cthompson/BOF_PT/PT_output/' exp_name];
    end
else
    error('Unknown run_location: %s', run_location);
end

% output goes next to the year folders, named after the experiment
out_file = fullfile(exp_dir, ['PT_retention_' exp_name '.csv']);


%% ---- Polygons ------------------------------------------------------------------------
% Both files are state-plane metres (same coordinates as FISCM x/y), one vertex per row.
% GMB_200: 200 m isobath, the release area (Ensemble_GMB_D_Forward.m seeds inside it).
% GMB_150: 150 m isobath, ~10x larger; the retention polygon used in 2025.

P200 = load(fullfile(poly_dir, 'GMB_200_sp.csv'));
P150 = load(fullfile(poly_dir, 'GMB_150_sp.csv'));

poly200 = polyshape(P200(:,1), P200(:,2));
poly150 = polyshape(P150(:,1), P150(:,2));


%% ---- Find release folders ------------------------------------------------------------
% Every release folder holds a namelist; list those rather than every directory, so a
% release with a missing .nc still gets a row (flagged) instead of silently vanishing.

nml_files = dir(fullfile(exp_dir, '**', 'standard_sta_fit.nml'));
[~, order] = sort({nml_files.folder});       % year then date folder names sort chronologically
nml_files  = nml_files(order);
n_rel      = numel(nml_files);

fprintf('%s: %d release folders in %s\n', exp_name, n_rel, exp_dir);


%% ---- Preallocate one value per release -------------------------------------------------

Excel_Date          = nan(n_rel, 1);
Year                = nan(n_rel, 1);
Month               = nan(n_rel, 1);
Day                 = nan(n_rel, 1);
Particles           = nan(n_rel, 1);
n_bad_particles     = nan(n_rel, 1);   % particles with any NaN position (excluded below)
horizon_days        = nan(n_rel, 1);   % days tracked, from the namelist
n_snapshots         = nan(n_rel, 1);   % snapshots actually in the file (should be horizon + 1)
mean_depth          = nan(n_rel, 1);   % at the last snapshot, all particles (as in 2025)
se_depth            = nan(n_rel, 1);
mean_path           = nan(n_rel, 1);
se_path             = nan(n_rel, 1);
mean_ret_200        = nan(n_rel, 1);   % days
median_ret_200      = nan(n_rel, 1);   % days; NaN if more than half never left
frac_ret_200        = nan(n_rel, 1);   % fraction still inside at the end of tracking
n_out_day0_200      = nan(n_rel, 1);   % QC: good particles outside GMB_200 at release (expect 0)
mean_ret_150        = nan(n_rel, 1);
median_ret_150      = nan(n_rel, 1);
frac_ret_150        = nan(n_rel, 1);
old_method_mean_150 = nan(n_rel, 1);   % 2025 calculation, for checking against the old file
exposure_200        = nan(n_rel, 1);   % days inside GMB_200, counting returns
exposure_150        = nan(n_rel, 1);   % days inside GMB_150, counting returns

% daily curves, one vector per release (left empty for missing/truncated releases)
S200_list   = cell(n_rel, 1);          % fraction that has never left GMB_200, day 0..horizon
S150_list   = cell(n_rel, 1);
occ200_list = cell(n_rel, 1);          % fraction inside GMB_200 on that day, returns counted
occ150_list = cell(n_rel, 1);


%% ---- Loop over releases ----------------------------------------------------------------

tic
for r = 1:n_rel

    rel_dir = nml_files(r).folder;
    [~, rel_name] = fileparts(rel_dir);                 % e.g. standardsta_fit_19870701

    % --- release date from the folder name ---
    rel_date      = datetime(rel_name(end-7:end), 'InputFormat', 'yyyyMMdd');
    Excel_Date(r) = days(rel_date - datetime(1899, 12, 30));
    Year(r)       = year(rel_date);
    Month(r)      = month(rel_date);
    Day(r)        = day(rel_date);

    % --- tracking length the namelist asked for ---
    nml_txt = fileread(fullfile(rel_dir, 'standard_sta_fit.nml'));
    beg_tok = regexp(nml_txt, 'beg_time_days\s*=\s*([\d.]+)', 'tokens', 'once');
    end_tok = regexp(nml_txt, 'end_time_days\s*=\s*([\d.]+)', 'tokens', 'once');
    horizon = str2double(end_tok{1}) - str2double(beg_tok{1});
    horizon_days(r) = horizon;

    % --- FISCM output present? ---
    nc_file = fullfile(rel_dir, 'fiscm_group_001.nc');
    if ~isfile(nc_file)
        n_snapshots(r) = 0;
        fprintf('%4d/%d %s  MISSING fiscm_group_001.nc\n', r, n_rel, rel_name);
        continue
    end

    % --- read particle tracks: rows = particles, columns = daily snapshots (day 0 first) ---
    % (double() because the file may store single precision; polyshape tests want double)
    % (ncread turns _FillValue entries into NaN, which is what the bad-particle check catches)
    x          = double(ncread(nc_file, 'x'));
    y          = double(ncread(nc_file, 'y'));
    pt_depth   = double(ncread(nc_file, 'z'));
    pathlength = double(ncread(nc_file, 'pathlength'));

    [np, nt]       = size(x);
    Particles(r)   = np;
    n_snapshots(r) = nt;

    % --- depth and path length at the last snapshot (same as 2025: all particles) ---
    mean_depth(r) = mean(pt_depth(:, end), 'omitnan');
    se_depth(r)   = std(pt_depth(:, end), 'omitnan') / sqrt(np);
    mean_path(r)  = mean(pathlength(:, end), 'omitnan');
    se_path(r)    = std(pathlength(:, end), 'omitnan') / sqrt(np);

    % --- truncated run? (fewer snapshots than the namelist asked for) ---
    if nt - 1 < horizon
        fprintf('%4d/%d %s  TRUNCATED: %d snapshots, expected %d\n', r, n_rel, rel_name, nt, horizon + 1);
        continue
    end

    % --- particles with missing positions are excluded, not scored as leaving ---
    is_bad             = any(~isfinite(x) | ~isfinite(y), 2);
    good               = ~is_bad;
    n_bad_particles(r) = sum(is_bad);

    % --- inside/outside each polygon at every snapshot (all points in one call) ---
    in200 = reshape(isinterior(poly200, x(:), y(:)), np, nt);
    in150 = reshape(isinterior(poly150, x(:), y(:)), np, nt);


    % --- GMB_200 retention ---------------------------------------------------------------
    % exit day = first daily snapshot where the particle is outside (it left sometime in the
    % preceding day). Particles never outside are censored: exit = Inf.
    out200            = ~in200(good, 1:horizon+1);
    left200           = any(out200, 2);
    [~, first_out]    = max(out200, [], 2);          % max on logicals returns the first true
    exit200           = first_out - 1;               % snapshot index -> days since release
    exit200(~left200) = Inf;

    % fraction still inside (never yet left) at day 0, 1, ..., horizon
    S200 = zeros(horizon + 1, 1);
    for t = 0:horizon
        S200(t + 1) = mean(exit200 > t);
    end

    mean_ret_200(r) = mean(min(exit200, horizon));   % = area under S200 from day 0
    idx = find(S200 <= 0.5, 1, 'first');
    if isempty(idx)
        median_ret_200(r) = NaN;                     % more than half never left
    else
        median_ret_200(r) = idx - 1;
    end
    frac_ret_200(r)   = S200(end);
    n_out_day0_200(r) = sum(~in200(good, 1));

    % exposure: fraction of particles inside on each day, whether or not they left earlier.
    % Each daily snapshot stands for one day (days 0..horizon-1), the same way the mean
    % retention above equals sum(S200(1:horizon)).
    % (snapshots are at the same clock time each day, so they sample the tide at a slowly
    % shifting phase; day-to-day wiggles in occ200 partly reflect that)
    occ200          = mean(in200(good, 1:horizon+1), 1)';
    exposure_200(r) = sum(occ200(1:horizon));

    S200_list{r}   = S200;
    occ200_list{r} = occ200;


    % --- GMB_150 retention (same steps) -----------------------------------------------------
    out150            = ~in150(good, 1:horizon+1);
    left150           = any(out150, 2);
    [~, first_out]    = max(out150, [], 2);
    exit150           = first_out - 1;
    exit150(~left150) = Inf;

    S150 = zeros(horizon + 1, 1);
    for t = 0:horizon
        S150(t + 1) = mean(exit150 > t);
    end

    mean_ret_150(r) = mean(min(exit150, horizon));
    idx = find(S150 <= 0.5, 1, 'first');
    if isempty(idx)
        median_ret_150(r) = NaN;
    else
        median_ret_150(r) = idx - 1;
    end
    frac_ret_150(r) = S150(end);

    occ150          = mean(in150(good, 1:horizon+1), 1)';
    exposure_150(r) = sum(occ150(1:horizon));

    S150_list{r}   = S150;
    occ150_list{r} = occ150;


    % --- 2025 calculation, unchanged, for checking against PT_retention_all.csv ------------
    % all particles, snapshot-index times, censored at nt, trapz over the ecdf survivor curve
    time_old = zeros(np, 1);
    cens_old = false(np, 1);
    for i = 1:np
        k = find(in150(i, :) == 0, 1, 'first');
        if isempty(k)
            time_old(i) = nt;
            cens_old(i) = true;
        else
            time_old(i) = k;
        end
    end
    % ecdf needs the Statistics toolbox; without it this check column is left NaN
    if license('test', 'Statistics_Toolbox')
        [fi, xi] = ecdf(time_old, 'Censoring', cens_old, 'Function', 'survivor');
        old_method_mean_150(r) = trapz(xi, fi);
    end


    fprintf('%4d/%d %s  ret200 %5.1f  exp200 %5.1f  ret150 %5.1f  exp150 %5.1f  (old %5.1f)  bad %d\n', ...
        r, n_rel, rel_name, mean_ret_200(r), exposure_200(r), mean_ret_150(r), exposure_150(r), ...
        old_method_mean_150(r), n_bad_particles(r));
end
toc


%% ---- Write output ----------------------------------------------------------------------

Experiment = repmat(string(exp_name), n_rel, 1);

% the four depth/path columns keep their 2025 names
T = table(Excel_Date, Year, Month, Day, Particles, n_bad_particles, horizon_days, n_snapshots, ...
    mean_depth, se_depth, mean_path, se_path, ...
    mean_ret_200, median_ret_200, frac_ret_200, n_out_day0_200, exposure_200, ...
    mean_ret_150, median_ret_150, frac_ret_150, exposure_150, old_method_mean_150, Experiment, ...
    'VariableNames', {'Excel_Date', 'Year', 'Month', 'Day', 'Particles', 'n_bad_particles', ...
    'horizon_days', 'n_snapshots', ...
    'mean particle depth', 'se particle depth', 'mean path length', 'se path length', ...
    'mean_ret_200', 'median_ret_200', 'frac_ret_200', 'n_out_day0_200', 'exposure_200', ...
    'mean_ret_150', 'median_ret_150', 'frac_ret_150', 'exposure_150', 'old_method_mean_150', ...
    'Experiment'});

writetable(T, out_file);
fprintf('Wrote %s\n', out_file);


%% ---- Write daily curves (one row per release x day) ---------------------------------------
% t_day = days since release (0..horizon).
% S200 / S150     = fraction of particles that have never left the polygon by that day
%                   (the survival curve; mean_ret_* = sum of S over days 0..horizon-1)
% occ200 / occ150 = fraction of particles inside the polygon that day, returns counted
%                   (exposure_* = sum of occ over days 0..horizon-1)

curve_file = fullfile(exp_dir, ['PT_retention_curves_' exp_name '.csv']);

% count rows first so the columns can be preallocated
n_curve_rows = sum(cellfun(@numel, S200_list));

c_Excel_Date = nan(n_curve_rows, 1);
c_Year       = nan(n_curve_rows, 1);
c_Month      = nan(n_curve_rows, 1);
c_Day        = nan(n_curve_rows, 1);
c_t_day      = nan(n_curve_rows, 1);
c_S200       = nan(n_curve_rows, 1);
c_S150       = nan(n_curve_rows, 1);
c_occ200     = nan(n_curve_rows, 1);
c_occ150     = nan(n_curve_rows, 1);

row = 0;
for r = 1:n_rel
    if isempty(S200_list{r})
        continue                                   % missing or truncated release: no curve
    end
    nd  = numel(S200_list{r});
    idx = row + (1:nd);

    c_Excel_Date(idx) = Excel_Date(r);
    c_Year(idx)       = Year(r);
    c_Month(idx)      = Month(r);
    c_Day(idx)        = Day(r);
    c_t_day(idx)      = (0:nd-1)';
    c_S200(idx)       = S200_list{r};
    c_S150(idx)       = S150_list{r};
    c_occ200(idx)     = occ200_list{r};
    c_occ150(idx)     = occ150_list{r};

    row = row + nd;
end

C = table(c_Excel_Date, c_Year, c_Month, c_Day, c_t_day, c_S200, c_S150, c_occ200, c_occ150, ...
    'VariableNames', {'Excel_Date', 'Year', 'Month', 'Day', 't_day', 'S200', 'S150', 'occ200', 'occ150'});

writetable(C, curve_file);
fprintf('Wrote %s (%d rows)\n', curve_file, n_curve_rows);


%% ---- QC summary ------------------------------------------------------------------------

fprintf('\nQC for %s\n', exp_name);
fprintf('  releases:                  %d\n', n_rel);
fprintf('  missing .nc:               %d\n', sum(n_snapshots == 0));
fprintf('  truncated:                 %d\n', sum(n_snapshots > 0 & n_snapshots - 1 < horizon_days));
fprintf('  releases with bad particles: %d\n', sum(n_bad_particles > 0));
fprintf('  releases with seeds outside GMB_200 at day 0: %d\n', sum(n_out_day0_200 > 0));
