%% this script is designed to create emsemble x and y of particle tracking simulation
clc;clear


%% need to modify the script so that it can extract the appropriate date and time from the files
% seemingly can't insert a year line into the .nc files to extract later,
% must updat year manually

year=2015;
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

load 'midcoast.csv'
load 'WB_Polygon.txt'

% converting latitude and longitude to state projection 
[wbx,wby] = sp_proj('1802','forward',WB_Polygon(:,1),WB_Polygon(:,2),'m');
WB = [wbx,wby];

[mcx,mcy] = sp_proj('1802','forward',midcoast(:,1),midcoast(:,2),'m');
MC = [mcx,mcy] ;


%% could create a for loop here to itiveraly go into multiple directories separated by date
% Assuming you are in the parent directory

% Get the list of all files and folders in current directory
all_files_and_folders = dir;

% Filter out just the directories
subdirs = all_files_and_folders([all_files_and_folders.isdir] & ...
                                ~strcmp({all_files_and_folders.name}, '.') & ...
                                ~strcmp({all_files_and_folders.name}, '..'));

% Initialize matrix with zeros
% Columns: 1-WB percentage, 2-MC percentage, 3-DateNum
recorded_matrix = zeros(length(subdirs), 3);

% Now iterate through each subdirectory
for k = 1:length(subdirs)
    % Change directory to the subdirectory
    cd(subdirs(k).name)
    
d_check = pwd

clear x y dateNum tstart tend   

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

% eval(['x_', datestr(tstart, 'yyyymmdd'), ' = [];']);
% eval(['y_', datestr(tstart, 'yyyymmdd'), ' = [];']);
% eval(['x_surface_', datestr(tstart, 'yyyymmdd'), ' = [];']);
% eval(['y_surface_', datestr(tstart, 'yyyymmdd'), ' = [];']);

fname=['./fiscm_group_001.nc'];

% Get the dimensions of the variable 'x' from the netCDF file
info = ncinfo(fname, 'x');
totalLength = info.Size(1);  % The size of 'x' in the first dimension

% Calculate the starting index for the last fourth
%Deep = totalLength - floor(totalLength/4) + 1;  % Start of the last quarter

% x=ncread(fname,'x',[1,Inf],[Inf,1]);
% y=ncread(fname,'y',[1,Inf],[Inf,1]);

x=ncread(fname,'x');
y=ncread(fname,'y');


% x_surface=ncread(fname,'x',[1,backtrack_day+1],[length(x)/4,1]);% only 1/4 are released at surface see initial
% y_surface=ncread(fname,'y',[1,backtrack_day+1],[length(y)/4,1]);% only 1/4 are released at surface see initial
% x_deep=ncread(fname,'x',[Deep,backtrack_day+1],[inf,1]);% only 1/4 are released at surface see initial
% y_deep=ncread(fname,'y',[Deep,backtrack_day+1],[inf,1]);% only 1/4 are released at surface see initial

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

%filename = ['ensemble_', datestr(tstart, 'yyyymmdd'), '.mat'];


%% record if particle entered zones

num_particles = size(x, 1);
% Number of time intervals
num_time_intervals = size(x, 2);

% Indicator for each particle if it entered the polygon regions
entered_WB = false(num_particles, 1);
entered_MC = false(num_particles, 1); % Added for MC region

for i = 1:num_particles
    for t = 1:num_time_intervals
        % Check if the particle i at time t is inside the WB polygon
        if inpolygon(x(i, t), y(i, t), WB(:, 1), WB(:, 2))
            entered_WB(i) = true;
        end
        
        % Check if the particle i at time t is inside the MC polygon
        if inpolygon(x(i, t), y(i, t), MC(:, 1), MC(:, 2)) % Assume MC matrix is defined similarly to WB
            entered_MC(i) = true;
        end
        
        if entered_WB(i) || entered_MC(i)
            break; % No need to check further for this particle if it entered both regions
        end
    end
end

% Display the indices of particles that entered the WB region
particles_entered_WB = find(entered_WB);
% Display the indices of particles that entered the MC region
particles_entered_MC = find(entered_MC);

% Calculate the percentage of particles that entered the WB region
percentage_entered_WB = (sum(entered_WB) / num_particles) * 100;
% Calculate the percentage of particles that entered the MC region
percentage_entered_MC = (sum(entered_MC) / num_particles) * 100;

%convert state projection to latitude and longitude
[Lon, Lat] = sp_proj('1802','inverse',x,y,'m'); % convert to lonlat

% Display the percentages (if needed)
fprintf('Percentage of particles that entered the WB region: %.2f%%\n', percentage_entered_WB);
fprintf('Percentage of particles that entered the MC region: %.2f%%\n', percentage_entered_MC);



filename = ['ensemble', '.mat'];
%save(filename, 'x', 'y', 'x_surface', 'y_surface', 'x_deep', 'y_deep');
save(filename, 'Lon','Lat','x', 'y','dateNum','percentage_entered_WB','percentage_entered_MC');

% Store the computed percentages and DateNum into the matrix for this iteration
    recorded_matrix(k, 1) = percentage_entered_WB;
    recorded_matrix(k, 2) = percentage_entered_MC;
    recorded_matrix(k, 3) = dateNum; % Assuming DateNum is computed somewhere in your outer loop

    % Return to the parent directory
    cd ..
end


csvwrite('record.csv', recorded_matrix);
