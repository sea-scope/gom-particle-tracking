clear all
clc
close all


%%% directory

year = 1978;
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

fname=['fiscm_group_001.nc'];
info = ncinfo(fname);
% Get the dimensions of the variable 'x' from the netCDF file
info = ncinfo(fname, 'x');
totalLength = info.Size(1);  % The size of 'x' in the first dimension

x=ncread(fname,'x');
y=ncread(fname,'y');

sp_x=x;
sp_y=y;

[x(:,:), y(:,:)] = sp_proj('1802','inverse',sp_x(:,:),sp_y(:,:),'m'); % convert to lonlat


% Assume x, y have dimensions [numParticles, numTimesteps].
% Rows = particles, columns = time steps.

% Compute means and variances at each time step
mean_x = mean(x, 1);  % 1 x numTimesteps
mean_y = mean(y, 1);
var_x  = var(x, 0, 1);  % 1 x numTimesteps
var_y  = var(y, 0, 1);



% Plot each time step's mean and show variance with error bars
[numParticles, numTimesteps] = size(x);

figure; hold on;
cmap = jet(numTimesteps);  % sequential colormap
for t = 1:numTimesteps
    % Plot the mean as a colored marker
    plot(mean_x(t), mean_y(t), 'o',...
        'Color', cmap(t,:), 'MarkerFaceColor', cmap(t,:));
    
    % Add horizontal and vertical error bars = +/- sqrt(var)
    line([mean_x(t)-sqrt(var_x(t)), mean_x(t)+sqrt(var_x(t))], ...
         [mean_y(t), mean_y(t)], 'Color', cmap(t,:));
    line([mean_x(t), mean_x(t)], ...
         [mean_y(t)-sqrt(var_y(t)), mean_y(t)+sqrt(var_y(t))], 'Color', cmap(t,:));
end
colorbar('Ticks',linspace(0,1,numTimesteps),...
         'TickLabels',1:numTimesteps);
colormap(cmap);
xlabel('Mean X');
ylabel('Mean Y');
title('Mean Particle Positions and Variance by Time Step');





addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

load 'GOM3_coast.mat'

%Create a logical index where rows meet your criteria
rowsToRemove = GOM3_coast(:, 2) < 38 | GOM3_coast(:, 2) > 45;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

rowsToRemove = GOM3_coast(:, 1) < -74 | GOM3_coast(:, 1) > -65;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];




% Plot coastlines
plot(GOM3_coast(:,1), GOM3_coast(:,2), '-', 'color', [0.3, 0.3, 0.3], 'linewidth', 2);





set(gcf, 'Position', [100, 100, 560, 420]); % Resets to a visible position
