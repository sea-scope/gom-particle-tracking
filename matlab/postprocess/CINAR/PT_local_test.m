clc;clear; close all;

% if runnning localy use these paths
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

%% code to generate images and account for particle location

% Select a particle index to visualize
particle_idx = 210; % Change this to the particle you want to inspect

year = 2012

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
dateNum = datenum(year, 1, 0) + beg_time_days;

% Convert serial date number to date string
dateString = datestr(dateNum, 'mm/dd/yyyy');

tstart = datenum(year, 1, 0) + beg_time_days;
tend = datenum(year, 1, 0) + end_time_days;
backtrack_day=90;% the total model running date

enddatestring = datestr(tend, 'mm/dd/yyyy');

fname=['./fiscm_group_001.nc'];

% Get the dimensions of the variable 'x' from the netCDF file
info = ncinfo(fname, 'x');
totalLength = info.Size(1);  % The size of 'x' in the first dimension

info = ncinfo(fname);

% Display all variable names wf
varNames = {info.Variables.Name}

time=ncread(fname,'time');
x=ncread(fname,'x');
y=ncread(fname,'y');
depth=ncread(fname,'h');
pt_depth=ncread(fname,'z');
pathlength=ncread(fname,'pathlength');
sigma=ncread(fname,'s');
w=ncread(fname,'w');

% Get the number of timesteps
timesteps = 1:size(depth, 2); % Assuming columns are timesteps

% Extract depth data for the selected particle
depth_particle = depth(particle_idx, :);
pt_depth_particle = -1*pt_depth(particle_idx, :);

% Create the figure
fig_d = figure;
hold on;
plot(timesteps, depth_particle, '-b', 'LineWidth', 2, 'DisplayName', 'Seafloor Depth (h)');
plot(timesteps, pt_depth_particle, '-r', 'LineWidth', 2, 'DisplayName', 'Particle Depth (z)');

% Labels and title
xlabel('Time Step');
ylabel('Depth (m)');
title(['Depth Profile of Particle ', num2str(particle_idx)]);
legend;
grid on;
ylim([0 300]);
set(gca, 'YDir', 'reverse'); % Depth increases downward in oceanographic data

movegui('center');
hold off;




%% Load and Filter Coastline Data
load 'GOM3_coast.mat';

% Filter coastline points to desired region
rowsToRemove = GOM3_coast(:, 2) < 40 | GOM3_coast(:, 2) > 45;
GOM3_coast(rowsToRemove, :) = [];

rowsToRemove = GOM3_coast(:, 1) < -71 | GOM3_coast(:, 1) > -66;
GOM3_coast(rowsToRemove, :) = [];

clear rowsToRemove



%% Create Figure for Map and Particle Plotting
f = figure('Visible', 'on');
set(f, 'color', 'w', 'Units', 'inches', 'Position', [1 1 8 6]); % Set figure size to 8x6 inches
hold on;

% Plot coastlines
plot(GOM3_coast(:,1), GOM3_coast(:,2), '-', 'color', [0.3, 0.3, 0.3], 'linewidth', 2);

%% Convert Particle Coordinates from sp to lat/lon
[lon, lat] = sp_proj('1802', 'inverse', x, y, 'm');

%% Scatter Plot of Particle Positions Every 5 Timesteps
time_steps_to_plot = 1:1:size(lon, 2); % Every 1 timesteps

% Normalize time steps for color mapping
colors = parula(length(time_steps_to_plot)); % Use colormap for time

for i = 1:length(time_steps_to_plot)
    t = time_steps_to_plot(i);
    scatter(lon(particle_idx, t), lat(particle_idx, t), 10, colors(i, :), 'filled'); % Adjust size as needed
end

% Add a colorbar to indicate time progression
colormap(parula);
c = colorbar;
c.Ticks = linspace(0, 1, 5);
c.TickLabels = round(linspace(time_steps_to_plot(1), time_steps_to_plot(end), 5));
c.Label.String = 'Timestep';

% Labels and Formatting
xlabel('Longitude');
ylabel('Latitude');
title('Particle Trajectories Over Time');
grid on;
movegui('center');
hold off;

fig_w = figure;
hist(w(particle_idx,:))
hold on
title('Veritcal Velocity')
hold off
movegui('center');

fig_d = figure;

hist(pt_depth_particle-depth(particle_idx,:))
hold on
title('distance from bottom')
hold off
movegui('center');