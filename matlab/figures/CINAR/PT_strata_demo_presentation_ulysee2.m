%% this script is designed to create emsemble x and y of particle tracking simulation
% this is the working version Jan 2, 2024

clc;clear; close all;

% globally set to reduce computational load of figures
set(0, 'DefaultFigureRenderer', 'painters');

% if runnning localy use these paths
 addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
 addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))
% 
%addpath(genpath('C:\Users\camer\Desktop\Particle_Tracking\test\no_bio_depth_keeping2016'))

%on the server/vitrual machine, I'm not sure which actually works
%addpath(genpath('/vortexfs1/home/cameron.thompson/mydata'))
%addpath(genpath('/vortexfs1/home/cameron.thompson/mytoolbox'))

%addpath(genpath('/srv/jilab/cthompson/mydata'))
%addpath(genpath('/srv/jilab/cthompson/mytoolbox'))

load EMstrata_v4.mat

%% Shape file with polygons

for j=14:47
    [x,y] =sp_proj('1802','forward',EMstrata_v4(j).x,EMstrata_v4(j).y,'m');  
    [cx,cy] =sp_proj('1802','forward',EMstrata_v4(j).cx,EMstrata_v4(j).cy,'m'); 
    shape(j) = polyshape(x,y); % polygons now saved in a polyshape object - easier to plot (see next section)
end

load 'SBNMS_40m_latlon.csv'


NS_box = [-70.168, 40.719;  % First corner
            -70.260, 40.641;  % Second corner
            -70.690, 40.973;  % Third corner
            -70.591, 41.048;  % Fourth corner
            -70.168, 40.719]; % Repeat the first corner to close the loop

[x,y] = sp_proj('1802','forward',NS_box(:,1),NS_box(:,2),'m');

shape(48) = polyshape(x,y);

subshape1 = union(shape(14:25)); % Contains polygons with indexes 14 to 25
subshape2 = union(shape(26:32)); % Contains polygons with indexes 26 to 32
subshape3 = union(shape([33:37,40, 41, 48])); % 
subshape4 = union(shape([38,39,42:47])); % 

clear cx cy j x y 


%% Make figure for plotting

CMTS_box = [-69.3755, 43.7680;  % First corner
            -69.3755, 43.6602;  % Second corner
            -69.5249, 43.6602;  % Third corner
            -69.5249, 43.7680;  % Fourth corner
            -69.3755, 43.7680]; % Repeat the first corner to close the loop

WBTS_box = [-69.7864, 42.9139;  % First corner
            -69.7864, 42.8061;  % Second corner
            -69.9336, 42.8061;  % Third corner
            -69.9336, 42.9139;  % Fourth corner
            -69.7864, 42.9139]; % Repeat the first corner to close the loop
% Define the coordinates for each point
WBTS = [-69.8616, 42.8627];
CMTS = [-69.50383333, 43.7495];
F22 = [-70.6176667, 42.4798333];
F29 = [-70.29, 42.1166667];


F29_box =   [ ...
    -70.32036, 42.13919; ...
    -70.25964, 42.13919; ...
    -70.25964, 42.09415; ...
    -70.32036, 42.09415; ...
    -70.32036, 42.13919];

load 'GOM3_coast.mat'

%Create a logical index where rows meet your criteria
rowsToRemove = GOM3_coast(:, 2) < 38 | GOM3_coast(:, 2) > 45;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

rowsToRemove = GOM3_coast(:, 1) < -74 | GOM3_coast(:, 1) > -65;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

clear rowsToRemove

EMstrata_v4(20).cx = EMstrata_v4(20).cx +.2;
EMstrata_v4(20).cy = EMstrata_v4(20).cy + .2;

EMstrata_v4(21).cx = EMstrata_v4(20).cx +.01;
EMstrata_v4(21).cy = EMstrata_v4(20).cy + .3;

EMstrata_v4(24).cx = EMstrata_v4(24).cx - 0.2;
EMstrata_v4(24).cy = EMstrata_v4(24).cy - 0.2;

EMstrata_v4(32).cx = EMstrata_v4(32).cx - 0.5;
EMstrata_v4(32).cy = EMstrata_v4(32).cy + 0.05;

EMstrata_v4(33).cx = EMstrata_v4(33).cx - 0.2;
EMstrata_v4(33).cy = EMstrata_v4(33).cy - 0.2;

EMstrata_v4(35).cx = EMstrata_v4(35).cx + 0.1;
EMstrata_v4(35).cy = EMstrata_v4(35).cy - 0.3;

EMstrata_v4(38).cx = EMstrata_v4(38).cx - 0.7;
EMstrata_v4(38).cy = EMstrata_v4(38).cy + 0.1;

EMstrata_v4(40).cx = EMstrata_v4(40).cx - 0.35;
EMstrata_v4(40).cy = EMstrata_v4(40).cy - 0.1;

EMstrata_v4(45).cx = EMstrata_v4(45).cx - 0.3;
EMstrata_v4(45).cy = EMstrata_v4(45).cy - 0.1;


% Eastern gulf 32, 38, 39, 47, 42, 43, 44, 46

f = figure('Visible', 'off');
set(f, 'color', 'w', 'Units', 'inches', 'Position', [1 1 8 6]); % Set figure size to 8x6 inches
hold on;

% Loop for filling polygons
for j = 14:47
    x = EMstrata_v4(j).x;
    y = EMstrata_v4(j).y;  

    if j > 13 && j <= 25 % SNE
        L(1) = fill(x, y, [0.7, 0.7, 0.3], 'EdgeColor', [0.8, 0.8, 0.4], 'LineWidth', 1.4); % yellow
    elseif j > 25 && j <= 32 % GB
        L(2) = fill(x, y, [0.5, 0.6, 0.4], 'EdgeColor',  [0.6, 0.7, 0.5], 'LineWidth', 1.4); % green
    elseif j > 32 % GOM
        L(3) = fill(x, y, [0.2, 0.5, 0.5], 'EdgeColor', [0.3, 0.6, 0.6], 'LineWidth', 1.4); % teal
    end
end

L(4) = fill(SBNMS_40m_latlon(:,1), SBNMS_40m_latlon(:,2), [0.3, 0.5, 0.7], 'EdgeColor', [0.4, 0.6, 0.8], 'LineWidth', .8); % blue

% Plot each point with a unique marker and attractive, contrasting colors
 L(5) = plot(WBTS(1), WBTS(2), 's', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0.6, 0.0, 0.6], 'MarkerSize', 8); % 
 L(6) = plot(CMTS(1), CMTS(2), 'p', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [1, 0.843, 0], 'MarkerSize', 10); % 
% L(7) = plot(F22(1), F22(2), 'd', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'm' , 'MarkerSize', 6); % 
% L(8) = plot(F29(1), F29(2), '^', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'm', 'MarkerSize', 6); % 


% Plot coastlines
plot(GOM3_coast(:,1), GOM3_coast(:,2), '-', 'color', [0.3, 0.3, 0.3], 'linewidth', 2);

% Loop for adding text
for j = 18:47
    x = EMstrata_v4(j).x;
    y = EMstrata_v4(j).y;  
    cx = EMstrata_v4(j).cx;
    cy = EMstrata_v4(j).cy;  

    if j > 13 && j <= 25 % SNE
        text(cx, cy, num2str(j), 'FontWeight', 'bold', 'Color', [0.99, 0.99, 0.55]);
    elseif j > 25 && j <= 32 % GB
        text(cx, cy, num2str(j), 'FontWeight', 'bold', 'Color', [0.77, 0.88, 0.66]);
    elseif j > 32 % GOM
        text(cx, cy, num2str(j), 'FontWeight', 'bold', 'Color', [0.44, 0.77, 0.77]);
    end
end


% To save the figure to a high-resolution file
%print(f, 'my_figure.png', '-dpng', '-r600'); % Save as PNG with 300 DPI
%set(f, 'Visible', 'on');

ax = gca;


clearvars -except shape f L ax subshape1 subshape2 subshape3 subshape4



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

steps = [1:45];

N = length(x);


for c = 1:45
s=steps(c);
%convert state projection to latitude and longitude
[Lon(:,c), Lat(:,c)] = sp_proj('1802','inverse',x(:,s),y(:,s),'m'); % convert to lonlat

end

NumThrd = 0;

clear x y

formattedDate = datestr(dateNum, 'dd mmm, yyyy');



%% FIGURES
dark_orange = [0.8, 0.4, 0];  % RGB values for dark orange

for t = 1:45


% Make the figure visible for adding scatter plots
    set(f, 'Visible', 'on');


    scatterPlots = gobjects(1); % Preallocate for scatter plot handles

%    scatterPlots(t) = scatter(ax, Lon(:,t), Lat(:,t), 1, "filled", "o", "MarkerEdgeColor", "none", "MarkerFaceColor",  "MarkerFaceAlpha", 0.5, myColormap(t, :));
     scatterPlots = scatter(ax, Lon(:,t), Lat(:,t), 0.75, "filled", "o", ...
    "MarkerEdgeColor", "none", "MarkerFaceColor", dark_orange, ...
    "MarkerFaceAlpha", 0.5);


    % Set the figure title
    titlename = ['Particles Released ' formattedDate];
    title(ax, titlename);


% Concatenate L and scatterPlots handles
legendHandles = [L, scatterPlots];

% forming the legend text
% forming the legend text
%ss = {'Southern New England','Georges Bank','Gulf of Maine','Stellwagen Bank', 'Wilkinson Basin Time Series','Central Maine Time Series','MWRA - F22 Time Series','MWRA - F29 Time Series'};
ss = {'Southern New England','Georges Bank','Gulf of Maine','SBNMS','Wilkinson Basin Time Series','Central Maine Time Series','Calanus Particles'};

legend(legendHandles, ss(1:end),'Location', 'southeast');

% Save the modified figure
%filename = ['Forward_track_' datestr(dateNum, 'yyyymmdd') '_' num2str(q) '.png'];
% wierd name addition num2str()q was included in first run on wb15m 


% Set axis limits
xlim([-72, -65]); % Longitude limits
ylim([40, 45]);   % Latitude limits





filename = [datestr(dateNum+t, 'yyyymmdd') '.png'];
saveas(f, filename, 'png');

% Remove the scatter plots before the next iteration
delete(scatterPlots);

% Hide the figure again
set(f, 'Visible', 'off');

% polyindex tracks the location of each particle for the days 15:15:60
% need to summarize for all iterated days
%% need to edit this section to work or save to csv and do it in r

end

clear figureHandle lgd info Lat Lon polygonIndex pts

clear EGOM_05 EGOM_10 EGOM_15 EGOM_30 GB_05 GB_10 GB_15 GB_30 GOM_05 GOM_10 GOM_15 GOM_30 Out_05 Out_10 Out_15 Out_30 PT_record_05_d PT_record_10_d PT_record_15_d PT_record_30_d SB_05 SB_10 SB_15 SB_30 SNE_05 SNE_10 SNE_15 SNE_30 WGOM_05 WGOM_10 WGOM_15 WGOM_30 data date date_string day excel_date file month strata5 strata10 strata15 strata30 t

png_files = dir(['*.png']);

    filename = [datestr(dateNum, 'yyyymmdd') '.gif'];

    for idx = 1:length(png_files)
        % Read the current image
        current_image = imread(png_files(idx).name);
        [A, map] = rgb2ind(current_image, 256);

        % Write to GIF
        if idx == 1
            imwrite(A, map, filename, 'gif', 'LoopCount', Inf, 'DelayTime', 0.2);
        else
            imwrite(A, map, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.2);
        end
        
        % Clear memory for the current image and the indexed image
        clear current_image A
    end
    
    
    % Clear png_files for the next iteration
    clear png_files



clear all_files_and_folders subdirs 

cd ..

end 
