%% this script is designed to create emsemble x and y of particle tracking simulation
clc;clear


%% need to modify the script so that it can extract the appropriate date and time from the files
% seemingly can't insert a year line into the .nc files to extract later,
% must updat year manually

year=2016;


%% could create a for loop here to itiveraly go into multiple directories separated by date

% Open the file
filename = 'standard_sta_fit.nml';
fid = fopen(filename, 'r');

% Ensure the file is opened successfully
if fid == -1
    error('Failed to open file.');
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
backtrack_day=30;% the total model running date

eval(['x_', datestr(tstart, 'yyyymmdd'), ' = [];']);
eval(['y_', datestr(tstart, 'yyyymmdd'), ' = [];']);
eval(['x_surface_', datestr(tstart, 'yyyymmdd'), ' = [];']);
eval(['y_surface_', datestr(tstart, 'yyyymmdd'), ' = [];']);

fname=['./fiscm_group_001.nc'];

% Get the dimensions of the variable 'x' from the netCDF file

ncdisp(fname)

ncinfo(fname)


data = ncread(fname, 'h');






info = ncinfo(fname, 'x');
totalLength = info.Size(1);  % The size of 'x' in the first dimension

% Calculate the starting index for the last fourth
Deep = totalLength - floor(totalLength/4) + 1;  % Start of the last quarter

x=ncread(fname,'x',[1,backtrack_day+1],[Inf,1]);
y=ncread(fname,'y',[1,backtrack_day+1],[Inf,1]);

x_surface=ncread(fname,'x',[1,backtrack_day+1],[length(x)/4,1]);% only 1/4 are released at surface see initial
y_surface=ncread(fname,'y',[1,backtrack_day+1],[length(y)/4,1]);% only 1/4 are released at surface see initial

x_deep=ncread(fname,'x',[Deep,backtrack_day+1],[inf,1]);% only 1/4 are released at surface see initial
y_deep=ncread(fname,'y',[Deep,backtrack_day+1],[inf,1]);% only 1/4 are released at surface see initial



x = ncread(fname, 'x');
y = ncread(fname, 'y');
s = ncread(fname, 's');
z = ncread(fname, 'z');
data = ncread(fname, 'h');




% for t=1:tend-tstart+1
% time=datestr((tstart+t-1),'yyyymmdd');
% 
% eval(['x_',num2str(year),'0101_',num2str(year),'0601=[x_',num2str(year),'0101_',num2str(year),'0601;x];'])
% eval(['y_',num2str(year),'0101_',num2str(year),'0601=[y_',num2str(year),'0101_',num2str(year),'0601;y];'])
% 
% eval(['x_surface_',num2str(year),'0101_',num2str(year),'0601=[x_surface_',num2str(year),'0101_',num2str(year),'0601;x_surface];'])
% eval(['y_surface_',num2str(year),'0101_',num2str(year),'0601=[y_surface_',num2str(year),'0101_',num2str(year),'0601;y_surface];'])
% 
% end

%eval(['save ensemble_',num2str(year),'0101_',num2str(year),'0601 x_',num2str(year),'0101_',num2str(year),'0601 y_',num2str(year),'0101_',num2str(year),'0601 x_surface_',num2str(year),'0101_',num2str(year),'0601 y_surface_',num2str(year),'0101_',num2str(year),'0601'])

filename = ['ensemble_', datestr(tstart, 'yyyymmdd'), '.mat'];
save(filename, 'x', 'y', 'x_surface', 'y_surface', 'x_deep', 'y_deep');

