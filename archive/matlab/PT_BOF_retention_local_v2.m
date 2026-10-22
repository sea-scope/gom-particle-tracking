%% code to generate images and account for particle location

clc; clear; close all;

% globally set to reduce computational load of figures
set(0, 'DefaultFigureRenderer', 'painters');

% if running locally use these paths
addpath(genpath('C:/Users/camer/Desktop/vast_local/mytoolbox'))
addpath(genpath('C:/Users/camer/Desktop/vast_local/mydata'))

%% files with polygons
load 'C:/Users/camer/Desktop/vast_local/mydata/Browns_line.txt'
load 'C:/Users/camer/Desktop/vast_local/mydata/Halifax_line.txt'
load 'C:/Users/camer/Desktop/vast_local/mydata/JB_deep_latlon.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/GeorgesNEC_deep_latlon.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/GeorgesNEC_deep_sp.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/GMB_200_latlon.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/GMB_200_sp.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/GMB_150_latlon.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/GMB_150_sp.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/BOF_latlon.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/WSS_broad.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/EGOM_broad.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/JB_250_sp.csv'
load 'C:/Users/camer/Desktop/vast_local/mydata/JB_250_latlon.csv'

%% prepare shape object
[JB_x,JB_y] = sp_proj('1802','forward',JB_deep_latlon(:,1),JB_deep_latlon(:,2),'m');
[Browns_x,Browns_y] = sp_proj('1802','forward',Browns_line(:,1),Browns_line(:,2),'m');
[Halifax_x,Halifax_y] = sp_proj('1802','forward',Halifax_line(:,1),Halifax_line(:,2),'m');
[BOF_x,BOF_y] = sp_proj('1802','forward',BOF_latlon(:,1),BOF_latlon(:,2),'m');
[WSS_x,WSS_y] = sp_proj('1802','forward',WSS_broad(:,1),WSS_broad(:,2),'m');
[EGOM_x,EGOM_y] = sp_proj('1802','forward',EGOM_broad(:,1),EGOM_broad(:,2),'m');

shape(1)=polyshape(WSS_x,WSS_y);
shape(2)=polyshape(EGOM_x,EGOM_y);
shape(3)=polyshape(JB_x,JB_y);
shape(4)=polyshape(Browns_x,Browns_y);
shape(5)=polyshape(Halifax_x,Halifax_y);
shape(6)=polyshape(GeorgesNEC_deep_sp(:,1),GeorgesNEC_deep_sp(:,2));
shape(7)=polyshape(GMB_150_sp(:,1),GMB_150_sp(:,2));
shape(8)=polyshape(BOF_x,BOF_y);

clear cx cy j x y 

all_year_dirs = dir;
yeardirs = all_year_dirs([all_year_dirs.isdir] & ...
                         ~strcmp({all_year_dirs.name}, '.') & ...
                         ~strcmp({all_year_dirs.name}, '..'));

columns = ["Excel_Date", "Year", "Month", "Day", "Particles", "mean particle depth", "se particle depth", "mean path length", "se path length", "mean_retention_time", "median_retention_time"];
PT_retention = array2table(zeros(0, length(columns)), 'VariableNames', columns);

for q = 1:length(yeardirs)
cd(yeardirs(q).name)
all_files_and_folders = dir;
subdirs = all_files_and_folders([all_files_and_folders.isdir] & ...
                                 ~strcmp({all_files_and_folders.name}, '.') & ...
                                 ~strcmp({all_files_and_folders.name}, '..'));

for k = 1:length(subdirs)
    cd(subdirs(k).name)
    [~, current_directory_name, ~] = fileparts(pwd);
    current_directory_name
    year_str = current_directory_name(end-7:end-4);
    yr = str2double(year_str);

    fid = fopen('standard_sta_fit.nml', 'r');
    if fid == -1
        error(['Failed to open file in directory: ', current_directory_name]);
    end

    fgetl(fid);
    line2 = fgetl(fid);
    tokens = regexp(line2, 'beg_time_days\s*=\s*([\d.]+)', 'tokens');
    beg_time_days = str2double(tokens{1}{1});

    line3 = fgetl(fid);
    tokens = regexp(line3, 'end_time_days\s*=\s*([\d.]+)', 'tokens');
    end_time_days = str2double(tokens{1}{1});
    fclose(fid);

    dateNum = datenum(yr, 1, 0) + beg_time_days;
    tstart = datenum(yr, 1, 0) + beg_time_days;
    tend = datenum(yr, 1, 0) + end_time_days;
    backtrack_day = 90;

    fname = './fiscm_group_001.nc';
    x = ncread(fname, 'x');
    y = ncread(fname, 'y');
    h = ncread(fname, 'h');
    pt_depth = ncread(fname, 'z');
    pathlength = ncread(fname, 'pathlength');

    num_particles = size(x, 1);
    polygonIndex = zeros(num_particles, 61);

    for st = 1:61
        pts = [x(:, st), y(:, st)];
        for i = 1:num_particles
            if isinterior(shape(7), pts(i,1), pts(i,2))
                polygonIndex(i, st) = 1;
            end
        end
    end

    time = zeros(num_particles, 1);
    censored = false(num_particles, 1);
    for i = 1:num_particles
        left_idx = find(polygonIndex(i,:) == 0, 1, 'first');
        if isempty(left_idx)
            time(i) = 61;
            censored(i) = true;
        else
            time(i) = left_idx;
        end
    end

    [fi_km, xi_km] = ecdf(time, 'Censoring', censored, 'Function','survivor');

    figure;
    stairs(xi_km, fi_km, 'LineWidth', 2);
    xlim([1 60]); ylim([0 1]);
    xlabel('Time (days)'); ylabel('Survival probability (P[retained])');
    title(sprintf('Kaplan-Meier Retention Curve: %s', current_directory_name), 'Interpreter', 'none');
    grid on;

    mean_retention_km = trapz(xi_km, fi_km);
    fprintf('KM-based mean retention time (AUC): %.2f days\n', mean_retention_km);
    idx_km_median = find(fi_km <= 0.5, 1, 'first');
    median_retention_km = xi_km(idx_km_median); if isempty(idx_km_median), median_retention_km = NaN; end

    xi_interp = 1:60;
    [~, unique_idx] = unique(xi_km, 'last');
    fi_interp = interp1(xi_km(unique_idx), fi_km(unique_idx), xi_interp, 'previous', 'extrap');

    hold on;
    stairs(xi_interp, fi_interp, '--r', 'LineWidth', 1.5);
    legend('KM curve', 'Interpolated (daily)', 'Location', 'southwest');

    mean_retention_interp = trapz(xi_interp, fi_interp);
    idx_interp_median = find(fi_interp <= 0.5, 1, 'first');
    median_retention_interp = xi_interp(idx_interp_median); if isempty(idx_interp_median), median_retention_interp = NaN; end
    fprintf('Interpolated mean retention time: %.2f days\n', mean_retention_interp);

    date_string = datestr(dateNum, 'yyyymmdd');
    date = datetime(date_string, 'InputFormat', 'yyyyMMdd');
    excel_date = days(date - datetime('1899-12-30'));
    mo = month(date);
    dy = day(date);

    PT_retention_d = [excel_date, yr, mo, dy, num_particles, mean(pt_depth(:,61), 'omitnan'), std(pt_depth(:,61), 'omitnan')/sqrt(num_particles), mean(pathlength(:,61), 'omitnan'), std(pathlength(:,61), 'omitnan')/sqrt(num_particles), mean_retention_km, median_retention_km];
    PT_retention = [PT_retention; array2table(PT_retention_d, 'VariableNames', columns)];
    clear PT_retention_d

    cd ..
end

clear all_files_and_folders subdirs 
cd ..
writetable(PT_retention, ['PT_retention' num2str(yr) '.csv']);
end

writetable(PT_retention, 'PT_retention.csv');
