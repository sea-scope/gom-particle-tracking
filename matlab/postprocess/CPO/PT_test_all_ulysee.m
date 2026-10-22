%% this script is designed to create emsemble x and y of particle tracking simulation
clc;clear

addpath(genpath('/vortexfs1/home/cameron.thompson/mydata'))
addpath(genpath('/vortexfs1/home/cameron.thompson/mytoolbox'))

addpath(genpath('/srv/jilab/cthompson/mydata'))
addpath(genpath('/srv/jilab/cthompson/mytoolbox'))

load 'midcoast.csv'
load 'WB_Polygon.txt'
load 'SBNMS_40m_latlon.csv'
load 'GOM3_coast.mat'


% Create a logical index where rows meet your criteria
rowsToRemove = GOM3_coast(:, 2) < 40 | GOM3_coast(:, 2) > 45;

% Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

clear rowsToRemove

% xlim([-71.5, -68]);
% ylim([41, 44.5]);

[StandardStaX,StandardStaY] = sp_proj('1802','forward',SBNMS_40m_latlon(:,1),SBNMS_40m_latlon(:,2),'m');


% converting latitude and longitude to state projection 
[wbx,wby] = sp_proj('1802','forward',WB_Polygon(:,1),WB_Polygon(:,2),'m');
WB = [wbx,wby];

[mcx,mcy] = sp_proj('1802','forward',midcoast(:,1),midcoast(:,2),'m');
MC = [mcx,mcy] ;



% must run this code within the directory containing year directories
% Get the list of all files and folders in current directory
all_year_dirs = dir;

% Filter out just the directories
yeardirs = all_year_dirs([all_year_dirs.isdir] & ...
                                ~strcmp({all_year_dirs.name}, '.') & ...
                                ~strcmp({all_year_dirs.name}, '..'));


for q =1:length(yeardirs)


cd(yeardirs(q).name)

[~, current_directory_name, ~] = fileparts(pwd);
current_directory_name


% Get the list of all files and folders in current directory
all_files_and_folders = dir;

% Filter out just the directories
subdirs = all_files_and_folders([all_files_and_folders.isdir] & ...
                                ~strcmp({all_files_and_folders.name}, '.') & ...
                                ~strcmp({all_files_and_folders.name}, '..'));



PT_record = nan(length(subdirs), 3);




% Now iterate through each subdirectory
for k = 1:length(subdirs)
    % Change directory to the subdirectory
    cd(subdirs(k).name)
    

[~, current_directory_name, ~] = fileparts(pwd);

current_directory_name

year_str = current_directory_name(end-7:end-4);
year = str2double(year_str);



% Open the file
filename = 'standard_sta_fit.nml';
fid = fopen(filename, 'r');

%mem check
whos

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
backtrack_day=30;% the total model running date

fname=['./fiscm_group_001.nc'];

% Get the dimensions of the variable 'x' from the netCDF file
info = ncinfo(fname, 'x');
totalLength = info.Size(1);  % The size of 'x' in the first dimension

x=ncread(fname,'x');
y=ncread(fname,'y');

%mem check
whos

%% record if particle entered zones

num_particles = size(x, 1);
% Number of time intervals
num_time_intervals = size(x, 2);

% Indicator for each particle if it entered the polygon regions
entered_WB = false(num_particles, 1);
entered_MC = false(num_particles, 1); % Added for MC region



for i = 1:num_particles
    for t = 1:num_time_intervals
        % Check if the particle i at time t is inside the MC polygon
        if inpolygon(x(i, t), y(i, t), MC(:, 1), MC(:, 2))
            entered_MC(i) = true;
            break; % Break out of the time loop as soon as particle enters MC
        end
        
        % If the particle hasn't entered MC, then check if it's inside the WB polygon
        if inpolygon(x(i, t), y(i, t), WB(:, 1), WB(:, 2))
            entered_WB(i) = true;
            break; % no need to keep checking
        end
    end

%mem check
whos
end


% Display the indices of particles that entered the WB region
particles_entered_WB = find(entered_WB);
% Display the indices of particles that entered the MC region
particles_entered_MC = find(entered_MC);


% Calculate the percentage of particles that entered the WB region
percentage_entered_WB = (sum(entered_WB) / num_particles) * 100;
% Calculate the percentage of particles that entered the MC region
percentage_entered_MC = (sum(entered_MC) / num_particles) * 100;

clear particles_entered_WB particles_entered_MC

%convert state projection to latitude and longitude
[Lon, Lat] = sp_proj('1802','inverse',x,y,'m'); % convert to lonlat

N = length(x);

clear x y

NumThrd = 0;

dx = 1/120;
dy = 1/120; % 1/20 deg

Lon_axis = -74: dx :-63;
Lat_axis =  40: dy : 46;

[X_AXIS,Y_AXIS, XY_result] = density_xy(Lon,Lat,Lon_axis,Lat_axis);

clear Lat Lon

XY_result(XY_result <= NumThrd) = nan;

XY_density = log10(XY_result/N);

formattedDate = datestr(dateNum, 'dd mmm, yyyy');

% Set the renderer to 'painters' to handle off-screen rendering
set(0, 'DefaultFigureRenderer', 'painters');

titlename = ['SBNMS_track ' formattedDate];

figure('visible', 'off'); % Create figure that's not displayed
pcolor(X_AXIS, Y_AXIS, XY_density);
shading flat; 
hold on; 
plot(GOM3_coast(:,1), GOM3_coast(:,2), '-', 'color', [0.2 0.2 0.2], 'linewidth', 2);
scatter(-69.86333, 42.861666, 100, 'filled', 'MarkerFaceColor', '#77AC30');
scatter(-69.50, 43.75, 100, 'filled', 'MarkerFaceColor', '#77AC30');
plot(SBNMS_40m_latlon(:,1), SBNMS_40m_latlon(:,2), 'c:', 'linewidth', 2);
plot(WB_Polygon(:,1), WB_Polygon(:,2), 'b:', 'linewidth', 2);
plot(midcoast(1:2,1), midcoast(1:2,2), 'b--', 'linewidth', 2);
axis equal;
colormap(flipud(autumn));
xlim([-71.5, -68]);
ylim([41, 44.5]);
bar = colorbar;
set(get(bar,'title'), 'string', 'log_1_0(density)');
caxis([-4 -1]);
title(titlename);


%mem check
whos

figureHandle = gcf;
figureHandle.Units = 'inches';
figureHandle.Position = [1 1 8 6]; % Adjust the position and size as necessary

filename = ['SBNMS_track_' num2str(dateNum) '.png'];
saveas(figureHandle, filename, 'png');

%print(figureHandle, '-dpng', '-r600', filename);


% Store the computed percentages and DateNum into the matrix for this iteration
    PT_record(k, 1) = percentage_entered_WB;
    PT_record(k, 2) = percentage_entered_MC;
    PT_record(k, 3) = dateNum; % Assuming DateNum is computed somewhere in your outer loop

clear figureHandle gcf X_AXIS Y_AXIS XY_result XY_density


    % Return to the parent directory
    cd ..
end

filename = ['PT_record_', num2str(year), '.csv'];

writematrix(PT_record, filename);

cd ..

end 

