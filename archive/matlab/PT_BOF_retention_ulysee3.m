%% Particle Retention Analysis and Summary Output

clc; clear; close all;
set(0, 'DefaultFigureRenderer', 'painters');

%% Add Required Paths (Local or Server)
%addpath(genpath('C:/Users/camer/Desktop/vast_local/mytoolbox'))
%addpath(genpath('C:/Users/camer/Desktop/vast_local/mydata'))

% Uncomment if running on server
addpath(genpath('/srv/jilab-rw/cthompson/mytoolbox'))
addpath(genpath('/srv/jilab-rw/cthompson/mydata'))

%% Load Polygon Files
load '/srv/jilab-rw/cthompson/mydata/Browns_line.txt'
load '/srv/jilab-rw/cthompson/mydata/Halifax_line.txt'
load '/srv/jilab-rw/cthompson/mydata/JB_deep_latlon.csv'
load '/srv/jilab-rw/cthompson/mydata/GeorgesNEC_deep_latlon.csv'
load '/srv/jilab-rw/cthompson/mydata/GeorgesNEC_deep_sp.csv'
load '/srv/jilab-rw/cthompson/mydata/GMB_200_latlon.csv'
load '/srv/jilab-rw/cthompson/mydata/GMB_200_sp.csv'
load '/srv/jilab-rw/cthompson/mydata/GMB_150_latlon.csv'
load '/srv/jilab-rw/cthompson/mydata/GMB_150_sp.csv'
load '/srv/jilab-rw/cthompson/mydata/BOF_latlon.csv'
load '/srv/jilab-rw/cthompson/mydata/WSS_broad.csv'
load '/srv/jilab-rw/cthompson/mydata/EGOM_broad.csv'
load '/srv/jilab-rw/cthompson/mydata/JB_250_sp.csv'
load '/srv/jilab-rw/cthompson/mydata/JB_250_latlon.csv'

%% Prepare Polygon Shapes
[JB_x, JB_y] = sp_proj('1802', 'forward', JB_deep_latlon(:,1), JB_deep_latlon(:,2), 'm');
[Browns_x, Browns_y] = sp_proj('1802', 'forward', Browns_line(:,1), Browns_line(:,2), 'm');
[Halifax_x, Halifax_y] = sp_proj('1802', 'forward', Halifax_line(:,1), Halifax_line(:,2), 'm');
[BOF_x, BOF_y] = sp_proj('1802', 'forward', BOF_latlon(:,1), BOF_latlon(:,2), 'm');
[WSS_x, WSS_y] = sp_proj('1802', 'forward', WSS_broad(:,1), WSS_broad(:,2), 'm');
[EGOM_x, EGOM_y] = sp_proj('1802', 'forward', EGOM_broad(:,1), EGOM_broad(:,2), 'm');

shape(1) = polyshape(WSS_x, WSS_y);
shape(2) = polyshape(EGOM_x, EGOM_y);
shape(3) = polyshape(JB_x, JB_y);
shape(4) = polyshape(Browns_x, Browns_y);
shape(5) = polyshape(Halifax_x, Halifax_y);
shape(6) = polyshape(GeorgesNEC_deep_sp(:,1), GeorgesNEC_deep_sp(:,2));
shape(7) = polyshape(GMB_150_sp(:,1), GMB_150_sp(:,2));
shape(8) = polyshape(BOF_x, BOF_y);

clear cx cy j x y

%% Initialize Output Table
columns = ["Excel_Date", "Year", "Month", "Day", "Particles", ...
           "mean particle depth", "se particle depth", ...
           "mean path length", "se path length", ...
           "mean_retention_time", "median_retention_time"];

PT_retention = array2table(zeros(0, length(columns)), 'VariableNames', columns);

%% Loop Over Year Directories
all_year_dirs = dir;
yeardirs = all_year_dirs([all_year_dirs.isdir] & ~ismember({all_year_dirs.name}, {'.','..'}));

for q = 1:length(yeardirs)
    cd(yeardirs(q).name)
    subdirs = dir;
    subdirs = subdirs([subdirs.isdir] & ~ismember({subdirs.name}, {'.','..'}));

    for k = 1:length(subdirs)
        cd(subdirs(k).name)

        [~, current_directory_name, ~] = fileparts(pwd);
        year_str = current_directory_name(end-7:end-4);
        yr = str2double(year_str);


        %% Parse Start and End Times from NML File
        fid = fopen('standard_sta_fit.nml', 'r');
        if fid == -1
            error(['Failed to open file in directory: ', current_directory_name]);
        end
        fgetl(fid); line2 = fgetl(fid);
        token_beg = regexp(line2, 'beg_time_days\s*=\s*([\d.]+)', 'tokens');
        line3 = fgetl(fid);
        token_end = regexp(line3, 'end_time_days\s*=\s*([\d.]+)', 'tokens');
        fclose(fid);
        beg_time_days = str2double(token_beg{1}{1});
        end_time_days = str2double(token_end{1}{1});

        %% Calculate Model Dates
        dateNum = datenum(yr, 1, 0) + beg_time_days;
        date = datetime(datestr(dateNum, 'yyyymmdd'), 'InputFormat', 'yyyyMMdd');
        excel_date = days(date - datetime('1899-12-30'));
        mo = month(date);
        dy = day(date);

        %% Load Particle Data
        fname = './fiscm_group_001.nc';
        x = ncread(fname, 'x');
        y = ncread(fname, 'y');
        pt_depth = ncread(fname, 'z');
        pathlength = ncread(fname, 'pathlength');

        %% Retention Assessment
        [num_particles, ~] = size(x);
        polygonIndex = zeros(num_particles, 61);
        for st = 1:61
            pts = [x(:,st), y(:,st)];
            for i = 1:num_particles
                polygonIndex(i, st) = isinterior(shape(7), pts(i,1), pts(i,2));
            end
        end

        %% Time-to-Exit Conversion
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

        [fi, xi] = ecdf(time, 'Censoring', censored, 'Function','survivor');
        mean_retention_time = trapz(xi, fi);
        idx_median = find(fi <= 0.5, 1, 'first');
        median_retention_time = xi(idx_median);
        if isempty(idx_median)
            median_retention_time = NaN;
        end

        fprintf('  Subdir: %s | Date: %s | Median Retention: %.2f days\n', ...
          subdirs(k).name, datestr(date, 'yyyy-mm-dd'), median_retention_time);


        %% Assemble Output Row
        PT_retention_d = [excel_date, yr, mo, dy, num_particles, ...
            mean(pt_depth(:,61), 'omitnan'), std(pt_depth(:,61), 'omitnan')/sqrt(num_particles), ...
            mean(pathlength(:,61), 'omitnan'), std(pathlength(:,61), 'omitnan')/sqrt(num_particles), ...
            mean_retention_time, median_retention_time];

        PT_retention = [PT_retention; array2table(reshape(PT_retention_d, 1, []), 'VariableNames', cellstr(columns))];
        clear PT_retention_d

       cd ..
    end

    clear subdirs
    cd ..
end

writetable(PT_retention, 'PT_retention.csv');
