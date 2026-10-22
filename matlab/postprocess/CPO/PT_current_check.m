%% this script is designed to create emsemble x and y of particle tracking simulation
clc;clear; close all;

% globally set to reduce computational load of figures
set(0, 'DefaultFigureRenderer', 'painters');

% if runnning localy use these paths
% addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
% addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))
% 

%on the server/vitrual machine, I'm not sure which actually works
addpath(genpath('/vortexfs1/home/cameron.thompson/mydata'))
addpath(genpath('/vortexfs1/home/cameron.thompson/mytoolbox'))

addpath(genpath('/srv/jilab/cthompson/mydata'))
addpath(genpath('/srv/jilab/cthompson/mytoolbox'))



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

enddatestring = datestr(tend, 'mm/dd/yyyy');

fname=['./fiscm_group_001.nc'];

% Get the dimensions of the variable 'x' from the netCDF file
info = ncinfo(fname, 'x');
totalLength = info.Size(1);  % The size of 'x' in the first dimension

x_all=ncread(fname,'x');
y_all=ncread(fname,'y');
u_all=ncread(fname,'u');
v_all=ncread(fname,'v');

% Assuming 'u' and 'v' are your east-west and north-south current components
% and they are of the same size

x=x_all(:,1);
y=y_all(:,1);
u=u_all(:,1);
v=v_all(:,1);
% Calculate current speed

speed = sqrt(u.^2 + v.^2);

% Calculate current direction
% The direction is given in degrees from north (0 degrees means flowing north, 90 degrees means flowing east)
direction = atan2d(u, v);

% Adjusting direction to ensure it is in the range [0, 360]
direction(direction < 0) = direction(direction < 0) + 360;



% pts(:,1)=x;
% pts(:,2)=y;

%% record if particle entered zones

% Assume polyShapes is an array of polyshape objects representing your polygons
% pts is an Nx2 matrix of points to check, where each row is [x y]

% Assume Strata_shapes is an array of polyshape objects
% pts is an Nx2 matrix of points to check, where each row is [x y]

% Initialize array to store polygon indices, 
%%
num_particles = size(x, 1);

%convert state projection to latitude and longitude
[Lon, Lat] = sp_proj('1802','inverse',x,y,'m'); % convert to lonlat


scatter(Lon, Lat)
NumThrd = 0;

clear x y

formattedDate = datestr(dateNum, 'dd mmm, yyyy');




%% FIGURES
% Make the figure visible for adding scatter plots
    set(f, 'Visible', 'on');

    % Add scatter plots to the existing figure
    myColormap = flipud(colormap(autumn(c+1)));
    myColormap = myColormap(2:end, :);
    scatterPlots = gobjects(1, c); % Preallocate for scatter plot handles
    for t = 1:c
        scatterPlots(t) = scatter(ax, Lon(:,t), Lat(:,t), 1.5, "filled", "o", "MarkerEdgeColor", "none", "MarkerFaceColor", myColormap(t, :));
    end


    % Set the figure title
    titlename = ['Particles Released ' formattedDate];
    title(ax, titlename);


% Concatenate L and scatterPlots handles
legendHandles = [L, scatterPlots];

% forming the legend text
ss = {'Southern New England','Georges Bank','Gulf of Maine','Stellwagen Bank', 'Wilkinson Basin Release Zone'};
s = 15:15:num_time_intervals;
ss(6:9) = strcat(cellstr(num2str(s(:))),' Days After Release');

legend(legendHandles, ss(1:end),'Location', 'northwest');

% Save the modified figure
%filename = ['Forward_track_' datestr(dateNum, 'yyyymmdd') '_' num2str(q) '.png'];
% wierd name addition num2str()q was included in first run on wb15m 

filename = ['Forward_track_' datestr(dateNum, 'yyyymmdd') '.png'];
saveas(f, filename, 'png');

% Remove the scatter plots before the next iteration
delete(scatterPlots);

% Hide the figure again
set(f, 'Visible', 'off');

% polyindex tracks the location of each particle for the days 15:15:60
% need to summarize for all iterated days
%% need to edit this section to work or save to csv and do it in r

%filename = ['polygonIndex' datestr(dateNum, 'yyyymmdd') '_' num2str(q) '.csv'];
%writematrix(polygonIndex, filename);


    %polygonIndex;
    %data = readtable(file_list{i}, 'ReadVariableNames', false);
    %data.Properties.VariableNames = {"Day_15", "Day_30", "Day_45", "Day_60"};
    % Extract date information
    date_string = datestr(dateNum, 'yyyymmdd');
    date = datetime(date_string, 'InputFormat', 'yyyyMMdd');
    excel_date = days(date - datetime('1899-12-30'));
    yr = year;
    month = month(date);
    day = day(date);
    total = N;
    % Initialize strata vectors
    strata15 = zeros(1, 48);
    strata30 = zeros(1, 48);
    strata45 = zeros(1, 48);
    strata60 = zeros(1, 48);

    for t = 14:48
        strata15(t) = sum(polygonIndex(:,1) == t);
        strata30(t) = sum(polygonIndex(:,2) == t);
        strata45(t) = sum(polygonIndex(:,3) == t);
        strata60(t) = sum(polygonIndex(:,4) == t);
    end

    % Calculate the number of particles in the sub-regions for each strata
    SNE_15 = sum(strata15(14:25));
    GB_15 = sum(strata15(26:32));
    GOM_15 = sum(strata15(33:48));
    WGOM_15 = sum(strata15([33:37, 40, 41, 48]));
    EGOM_15 = sum(strata15([38, 39, 42:47]));
    SB_15 = strata15(48);
    Out_15 = total - sum(strata15(14:48));

    SNE_30 = sum(strata30(14:25));
    GB_30 = sum(strata30(26:32));
    GOM_30 = sum(strata30(33:48));
    WGOM_30 = sum(strata30([33:37, 40, 41, 48]));
    EGOM_30 = sum(strata30([38, 39, 42:47]));
    SB_30 = strata30(48);
    Out_30 = total - sum(strata30(14:48));

    SNE_45 = sum(strata45(14:25));
    GB_45 = sum(strata45(26:32));
    GOM_45 = sum(strata45(33:48));
    WGOM_45 = sum(strata45([33:37, 40, 41, 48]));
    EGOM_45 = sum(strata45([38, 39, 42:47]));
    SB_45 = strata45(48);
    Out_45 = total - sum(strata45(14:48));

    SNE_60 = sum(strata60(14:25));
    GB_60 = sum(strata60(26:32));
    GOM_60 = sum(strata60(33:48));
    WGOM_60 = sum(strata60([33:37, 40, 41, 48]));
    EGOM_60 = sum(strata60([38, 39, 42:47]));
    SB_60 = strata60(48);
    Out_60 = total - sum(strata60(14:48));

    strata15(36) = strata15(36) + strata15(48);
    strata30(36) = strata30(36) + strata30(48);
    strata45(36) = strata45(36) + strata45(48);
    strata60(36) = strata60(36) + strata60(48);

    % Create the vectors for each day
    PT_record_15_d = [excel_date, year, month, day, strata15(14:48), SNE_15, GB_15, GOM_15, WGOM_15, EGOM_15, SB_15, Out_15];
    PT_record_30_d = [excel_date, year, month, day, strata30(14:48), SNE_30, GB_30, GOM_30, WGOM_30, EGOM_30, SB_30, Out_30];
    PT_record_45_d = [excel_date, year, month, day, strata45(14:48), SNE_45, GB_45, GOM_45, WGOM_45, EGOM_45, SB_45, Out_45];
    PT_record_60_d = [excel_date, year, month, day, strata60(14:48), SNE_60, GB_60, GOM_60, WGOM_60, EGOM_60, SB_60, Out_60];

    % Append the data to the respective tables
    PT_record_15 = [PT_record_15; array2table(PT_record_15_d, 'VariableNames', columns)];
    PT_record_30 = [PT_record_30; array2table(PT_record_30_d, 'VariableNames', columns)];
    PT_record_45 = [PT_record_45; array2table(PT_record_45_d, 'VariableNames', columns)];
    PT_record_60 = [PT_record_60; array2table(PT_record_60_d, 'VariableNames', columns)];



clear figureHandle lgd info Lat Lon polygonIndex pts

clear EGOM_15 EGOM_30 EGOM_45 EGOM_60 GB_15 GB_30 GB_45 GB_60 GOM_15 GOM_30 GOM_45 GOM_60 Out_15 Out_30 Out_45 Out_60 PT_record_15_d PT_record_30_d PT_record_45_d PT_record_60_d SB_15 SB_30 SB_45 SB_60 SNE_15 SNE_30 SNE_45 SNE_60 WGOM_15 WGOM_30 WGOM_45 WGOM_60 data date date_string day excel_date file month strata15 strata30 strata45 strata60 t




    % Return to the parent directory
    cd ..



end



clear all_files_and_folders subdirs 

cd ..

end 



writetable(PT_record_15, 'PT_record_15.csv');
writetable(PT_record_30, 'PT_record_30.csv');
writetable(PT_record_45, 'PT_record_45.csv');
writetable(PT_record_60, 'PT_record_60.csv');



