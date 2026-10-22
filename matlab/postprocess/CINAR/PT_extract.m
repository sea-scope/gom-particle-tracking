clc;clear; close all;

% if runnning localy use these paths
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

%% code to generate images and account for particle location

% Select a particle index to visualize
particle_idx = 210; % Change this to the particle you want to inspect

year = 2013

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





[x_lon, y_lat] = sp_proj('1802','inverse',x,y,'m'); % convert to lonlat



% cd('C:\Users\camer\Desktop\Particle_Tracking\CINAR_results')
% % Define output file paths
% lon_filename = 'GMB_D_Back20200724_lon.csv';
% lat_filename = 'GMB_D_Back20200724_lat.csv';
% 
% % Save x (Longitude) to CSV
% writematrix(x, lon_filename);
% 
% % Save y (Latitude) to CSV
% writematrix(y, lat_filename);

cd('C:\Users\camer\Desktop\Particle_Tracking\CINAR_results')

% Define output file paths for GMB_15_Back20200403
%lon_filename = 'GMB_D_Back20200724_lon.csv';
%lat_filename = 'GMB_D_Back20200724_lat.csv';


lon_filename = 'GMB_15_Back20200403_lon.csv';
lat_filename = 'GMB_15_Back20200403_lat.csv';

% Save x (Longitude) and y (Latitude) to CSV for GMB_15_Back20200403
writematrix(x_lon, lon_filename);
writematrix(y_lat, lat_filename);