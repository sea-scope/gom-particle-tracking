%% code to generate images and account for particle location


clc;clear; close all;

% globally set to reduce computational load of figures
set(0, 'DefaultFigureRenderer', 'painters');

% if runnning localy use these paths
%addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
%addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))
% 
%addpath(genpath('C:\Users\camer\Desktop\Particle_Tracking\test\no_bio_depth_keeping2016'))

%on the server/vitrual machine, I'm not sure which actually works
%addpath(genpath('/vortexfs1/home/cameron.thompson/mydata'))
%addpath(genpath('/vortexfs1/home/cameron.thompson/mytoolbox'))

addpath(genpath('/srv/jilab-rw/cthompson/mydata'))
addpath(genpath('/srv/jilab-rw/cthompson/mytoolbox'))

%% files with polygons

% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Browns_line.txt'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Halifax_line.txt'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_deep_latlon.csv'
% % load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/BoF_ellipse.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_latlon.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_sp.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_latlon.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_sp.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_latlon.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_sp.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/BOF_latlon.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/WSS_broad.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/EGOM_broad.csv'
% 

AP_lease = [
    -68.80203   44.28093;
 -68.81 44.28160;
    -68.80559   44.28383;
    -68.80679   44.28315;
    -68.80203   44.28093
];

[AP_leaseX,AP_leaseY] = sp_proj('1802','forward',AP_lease(:,1),AP_lease(:,2),'m');



%% Make figure for plotting

load 'GOM3_coast.mat'

%Create a logical index where rows meet your criteria
rowsToRemove = GOM3_coast(:, 2) < 42 | GOM3_coast(:, 2) > 44.8;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

rowsToRemove = GOM3_coast(:, 1) < -71 | GOM3_coast(:, 1) > -67;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

clear rowsToRemove
f = figure('Visible', 'on');
f = figure();
set(f, 'color', 'w', 'Units', 'inches', 'Position', [1 1 8 6]); % Set figure size to 8x6 inches
hold on;

L(1) = fill(AP_lease(:,1), AP_lease(:,2), [0.7, 0.7, 0.7], 'EdgeColor', 'w'); 

axis equal; % Keep aspect ratio consistent

% need to plot location of stations

% Prince 5  Latitude:   44.9300     Longitude:   -66.8500
% Jordan Basin buoy  Lat: 43.5 Lon: -67.87
% NEC Buoy  Lat: 42.34 Lon: -65.9

% Plot coastlines
plot(GOM3_coast(:,1), GOM3_coast(:,2), '-', 'color', [0.2, 0.2, 0.2], 'linewidth', 1.5);



ax = gca;

clearvars -except shape f L ax 



% must run this code within the directory containing year directories
% Get the list of all files and folders in current directory
all_year_dirs = dir;

% Filter out just the directories
yeardirs = all_year_dirs([all_year_dirs.isdir] & ...
                                ~strcmp({all_year_dirs.name}, '.') & ...
                                ~strcmp({all_year_dirs.name}, '..'));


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
year = str2double(year_str);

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

x=ncread(fname,'x');
y=ncread(fname,'y');
h=ncread(fname,'h');
pt_depth=ncread(fname,'z');
pathlength=ncread(fname,'pathlength');


num_particles = size(x, 1);
num_time_intervals = 60;

steps = [5,10,15,20,25,30];


N = length(x);


for c = 1:6
s=steps(c);
%convert state projection to latitude and longitude
[Lon(:,c), Lat(:,c)] = sp_proj('1802','inverse',x(:,s),y(:,s),'m'); % convert to lonlat

end

NumThrd = 0;

clear x y

formattedDate = datestr(dateNum, 'dd mmm, yyyy');


%% FIGURES
% Make the figure visible for adding scatter plots
    set(f, 'Visible', 'on');
xlim(ax, [-70 -68]);
ylim(ax, [43.4 44.8]);
    % Add scatter plots to the existing figure
    myColormap = flipud(colormap(autumn(c)));
    %myColormap = myColormap(2:end, :);
    scatterPlots = gobjects(1, c); % Preallocate for scatter plot handles
    for t = 1:c
%         scatterPlots(t) = scatter(ax, Lon(:,t), Lat(:,t), 1, "filled", "o", "MarkerEdgeColor", "none", "MarkerFaceColor",  "MarkerFaceAlpha", 0.5, myColormap(t, :));
     scatterPlots(t) = scatter(ax, Lon(:,t), Lat(:,t), 0.7, "filled", "o", ...
    "MarkerEdgeColor", "none", "MarkerFaceColor", myColormap(t, :), ...
    "MarkerFaceAlpha", 0.5);

    end




    % Set the figure title
    titlename = ['Particles Released ' formattedDate];
    title(ax, titlename,'FontSize', 10);


% Concatenate L and scatterPlots handles
legendHandles = [L, scatterPlots];

% forming the legend text
% forming the legend text
%ss = {'Southern New England','Georges Bank','Gulf of Maine','Stellwagen Bank', 'Wilkinson Basin Time Series','Central Maine Time Series','MWRA - F22 Time Series','MWRA - F29 Time Series'};

% ss= {'Eastern GoM','Western SS','BoF','Jordan Basin','Browns Bank','Eastern SS','GMB 150 m','GMB 200 m','GB and NEC','Prince 5', 'Buoy M', 'Buoy N'};
% % no labeles for stations and buoys
% s = steps;
% ss(13:18) = strcat(cellstr(num2str(s(:))),'d post');
% 
% legend(legendHandles, ss(1:end),'Location', 'southeast');


% Define legend labels
ss = {'lease'}; % Empty strings for omitted labels

% Add post time labels
s = steps;
ss(2:7) = strcat(cellstr(num2str(s(:))), 'd post');

% Update legend by removing omitted labels from handles
validIdx = ~cellfun(@isempty, ss); % Find non-empty entries
legend(legendHandles(validIdx), ss(validIdx), 'Location', 'east','FontSize', 8);


% Save the modified figure


filename = ['PT_' datestr(dateNum, 'yyyymmdd') '.png'];
%saveas(f, filename, 'png');
print(f, filename, '-dpng', '-r300'); % 300 DPI

% Remove the scatter plots before the next iteration
delete(scatterPlots);

% Hide the figure again
set(f, 'Visible', 'off');


clear figureHandle lgd info Lat Lon polygonIndex pts

clear EGOM_05 EGOM_10 EGOM_15 EGOM_30 GB_05 GB_10 GB_15 GB_30 GOM_05 GOM_10 GOM_15 GOM_30 Out_05 Out_10 Out_15 Out_30 PT_record_05_d PT_record_10_d PT_record_15_d PT_record_30_d SB_05 SB_10 SB_15 SB_30 SNE_05 SNE_10 SNE_15 SNE_30 WGOM_05 WGOM_10 WGOM_15 WGOM_30 data date date_string day excel_date file month strata5 strata10 strata15 strata30 t




    % Return to the parent directory
    cd ..



end



clear all_files_and_folders subdirs 

cd ..



end 




