%% this code is designed to plot particle tracking results (density; Fig.4 in Ji et al. 2017)
clc;clear
%%addpath('/Users/zhengchenzang/Desktop/Gbank/plot_script/map_station/data_files')
%%addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GOM3_coast.mat'
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))


%% could create a for loop here to itiveraly go into multiple directories separated by date
% Assuming you are in the parent directory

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
    

filename = 'ensemble.mat';
load 'ensemble.mat'; % see create_ensemble_data.m

% Extract the date portion from the filename
dateStr = filename(10:end-4); % Removes the 'ensemble_' prefix and '.mat' suffix

% If you want to convert the dateStr to a datenum or datetime for further processing:
tstart = datenum(dateStr, 'yyyymmdd');


%tstart=datenum(2016,01,01); tend=datenum(2016,06,01);


[Lon, Lat] = sp_proj('1802','inverse',x,y,'m'); % convert to lonlat


N = length(x);
NumThrd = 0;


dx = 1/20;
dy = 1/20; % 1/20 deg

Lon_axis = -74: dx :-63;
Lat_axis =  40: dy : 46;

[X_AXIS,Y_AXIS, XY_result] = density_xy(Lon_surface,Lat_surface,Lon_axis,Lat_axis);

XY_result(XY_result <= NumThrd) = nan;
  
% deep
[X_AXISd,Y_AXISd, XY_resultd] = density_xy(Lon_deep,Lat_deep,Lon_axis,Lat_axis);

XY_resultd(XY_resultd <= NumThrd) = nan;
  

addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking'))
  
load 'SBNMS_40m_latlon.csv'
load 'WB_Polygon.txt'

SBNMS = SBNMS_40m_latlon;
WB = WB_Polygon;


[StandardStaX,StandardStaY] = sp_proj('1802','forward',SBNMS(:,1),SBNMS(:,2),'m');





    % Return to the parent directory
    cd ..
end




