%% code to generate images and account for particle location


clc;clear; close all;

% globally set to reduce computational load of figures
set(0, 'DefaultFigureRenderer', 'painters');

% if runnning localy use these paths
addpath(genpath('C:/Users/camer/Desktop/vast_local/mytoolbox'))
addpath(genpath('C:/Users/camer/Desktop/vast_local/mydata'))
% 
%addpath(genpath('C:\Users\camer\Desktop\Particle_Tracking\test\no_bio_depth_keeping2016'))

%on the server/vitrual machine, I'm not sure which actually works
%addpath(genpath('/vortexfs1/home/cameron.thompson/mydata'))
%addpath(genpath('/vortexfs1/home/cameron.thompson/mytoolbox'))

%addpath(genpath('/srv/jilab-rw/cthompson/mydata'))
%addpath(genpath('/srv/jilab-rw/cthompson/mytoolbox'))

%% files with polygons

load 'C:/Users/camer/Desktop/vast_local/mydata/Browns_line.txt'
load 'C:/Users/camer/Desktop/vast_local/mydata/Halifax_line.txt'
load 'C:/Users/camer/Desktop/vast_local/mydata/JB_deep_latlon.csv'
% load 'C:/Users/camer/Desktop/vast_local/mydata/BoF_ellipse.csv'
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
% 
% load '/srv/jilab-rw/cthompson/mydata/Browns_line.txt'
% load '/srv/jilab-rw/cthompson/mydata/Halifax_line.txt'
% load '/srv/jilab-rw/cthompson/mydata/JB_deep_latlon.csv'
% %load '/srv/jilab-rw/cthompson/mydata/BoF_ellipse.csv'
% load '/srv/jilab-rw/cthompson/mydata/GeorgesNEC_deep_latlon.csv'
% load '/srv/jilab-rw/cthompson/mydata/GeorgesNEC_deep_sp.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_200_latlon.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_200_sp.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_150_latlon.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_150_sp.csv'
% load '/srv/jilab-rw/cthompson/mydata/BOF_latlon.csv'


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

% must run this code within the directory containing year directories
% Get the list of all files and folders in current directory
all_year_dirs = dir;

% Filter out just the directories
yeardirs = all_year_dirs([all_year_dirs.isdir] & ...
                                ~strcmp({all_year_dirs.name}, '.') & ...
                                ~strcmp({all_year_dirs.name}, '..'));


%columns = ["Excel_Date", "Year", "Month", "Day", "JB", "Browns", "Halifax","NEC_deep","GMB_150","BOF","Particles","mean particle depth", "se particle depth","mean path length", "se path length"];

columns = ["Excel_Date", "Year", "Month", "Day", "Particles","mean particle depth", "se particle depth","mean path length", "se path length" ...
"mean_retention_time","median_retention_time"];

PT_retention = array2table(zeros(0, length(columns)), 'VariableNames', columns);

for q =1:length(yeardirs)

cd(yeardirs(q).name)

% Get the list of all files and folders in current directory
all_files_and_folders = dir;

% Filter out just the directories
subdirs = all_files_and_folders([all_files_and_folders.isdir] & ...
                                ~strcmp({all_files_and_folders.name}, '.') & ...
                                ~strcmp({all_files_and_folders.name}, '..'));

% Now iterate through each subdirectory
for k = 1:length(subdirs)
    % Change directory to the subdirectory
    cd(subdirs(k).name)
    

[~, current_directory_name, ~] = fileparts(pwd);

current_directory_name

year_str = current_directory_name(end-7:end-4);
yr = str2double(year_str);

% Open the file
filename = 'standard_sta_fit.nml';
fid = fopen(filename, 'r');

% Ensure the file is opened successfully
if fid == -1
    errorMsg = ['Failed to open file in directory: ', current_directory_name];
    error(errorMsg);
end


% Read the second line to get the beg_time_days value
fgetl(fid); % Skip the first line
line2 = fgetl(fid);
tokens = regexp(line2, 'beg_time_days\s*=\s*([\d.]+)', 'tokens');
if ~isempty(tokens)
    beg_time_days = str2double(tokens{1}{1});
else
    error('Failed to extract beg_time_days from the second line.');
end

% Read the third line to get the end_time_days value
line3 = fgetl(fid);
tokens = regexp(line3, 'end_time_days\s*=\s*([\d.]+)', 'tokens');
if ~isempty(tokens)
    end_time_days = str2double(tokens{1}{1});
else
    error('Failed to extract end_time_days from the third line.');
end

% Close the file
fclose(fid);

% Convert year and DOY to serial date number
dateNum = datenum(yr, 1, 0) + beg_time_days;

% Convert serial date number to date string
dateString = datestr(dateNum, 'mm/dd/yyyy');

tstart = datenum(yr, 1, 0) + beg_time_days;
tend = datenum(yr, 1, 0) + end_time_days;
backtrack_day=90;% the total model running date

enddatestring = datestr(tend, 'mm/dd/yyyy');

fname=['./fiscm_group_001.nc'];

% Get the dimensions of the variable 'x' from the netCDF file
info = ncinfo(fname, 'x');
totalLength = info.Size(1);  % The size of 'x' in the first dimension

x=ncread(fname,'x');
y=ncread(fname,'y');
h=ncread(fname,'h');
pt_depth=ncread(fname,'z');
pathlength=ncread(fname,'pathlength');

%% record if particle left


num_particles = size(x, 1);
num_time_intervals = 61;

steps = 1:61;

polygonIndex = zeros(num_particles, 61); % 6 time steps, one for each check

pd = 1; % Track time step index

for st = 1:61
    pday = steps(st);

    % Initialize `pts` correctly
    pts = zeros(num_particles, 2);
    pts(:,1) = x(:, pday);
    pts(:,2) = y(:, pday);

    for i = 1:num_particles
        pt = pts(i, :); % Extract the current particle’s position

        % Check each shape in order and exit once assigned
        if isinterior(shape(7), pt(1), pt(2))  % GMB 150
            polygonIndex(i, pd) = 1;
        else
            polygonIndex(i, pd) = 0; % No polygon match
        end
    end

    pd = pd + 1; % Move to next timestep
end


% rows = particles, cols = days 1–60
[num_particles, num_days] = size(polygonIndex);

% Preallocate
time = zeros(num_particles, 1);       % Time to event or censoring
censored = false(num_particles, 1);   % 0 = event occurred (exit), 1 = censored (still retained at day 60)

for i = 1:num_particles
    left_idx = find(polygonIndex(i,:) == 0, 1, 'first');
    if isempty(left_idx)
        % Never left
        time(i) = num_days;
        censored(i) = true;
    else
        % Left on this day
        time(i) = left_idx;
        censored(i) = false;
    end
end

% Empirical survival function
[fi, xi] = ecdf(time, 'Censoring', censored, 'Function','survivor');

% Plot it

figure;
stairs(xi, fi, 'LineWidth', 2);
xlim([1 60]);
ylim([0 1]);
xlabel('Time (days)');
ylabel('Survival probability (P[retained])');
title(sprintf('Kaplan-Meier Retention Curve: %s', current_directory_name), 'Interpreter', 'none');
grid on;


mean_retention_time = trapz(xi, fi);
fprintf('Mean retention time (AUC): %.2f days\n', mean_retention_time);

% Find where survival curve drops below 0.5
idx_median = find(fi <= 0.5, 1, 'first');
if isempty(idx_median)
    fprintf('Survival never drops below 0.5 — median retention time not reached within 60 days.\n');
    median_retention_time = NaN;
else
    median_retention_time = xi(idx_median);
    fprintf('Median retention time: %.2f days\n', median_retention_time);
end



    date_string = datestr(dateNum, 'yyyymmdd');
    date = datetime(date_string, 'InputFormat', 'yyyyMMdd');
    excel_date = days(date - datetime('1899-12-30'));
    %yr = yr;
    mo = month(date);
    dy = day(date);
    total = num_particles;

 
% Create the PT_record matrices with additional columns for statistics
PT_retention_d = [excel_date, yr, mo, dy, num_particles, mean(pt_depth(:,61), 'omitnan'), std(pt_depth(:,61), 'omitnan')/sqrt(num_particles), mean(pathlength(:,61), 'omitnan'), std(pathlength(:,61), 'omitnan')/sqrt(num_particles),mean_retention_time, median_retention_time];
    

    % Append the data to the respective tables
    PT_retention = [PT_retention; array2table(PT_retention_d, 'VariableNames', columns)];
    clear PT_retention_d

    % Return to the parent directory
    cd ..



end



clear all_files_and_folders subdirs 

cd ..
writetable(PT_retention, ['PT_retention' num2str(yr) '.csv']);



end 

writetable(PT_retention, 'PT_retention.csv');


