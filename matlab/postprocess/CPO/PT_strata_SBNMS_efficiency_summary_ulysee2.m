%% this script is designed to create emsemble x and y of particle tracking simulation
% this is the working version Jan 2, 2024

clc;clear; close all;

% globally set to reduce computational load of figures
set(0, 'DefaultFigureRenderer', 'painters');

% if runnning localy use these paths
% addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
% addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))
% 
%addpath(genpath('C:\Users\camer\Desktop\Particle_Tracking\test\no_bio_depth_keeping2016'))

%on the server/vitrual machine, I'm not sure which actually works
addpath(genpath('/vortexfs1/home/cameron.thompson/mydata'))
addpath(genpath('/vortexfs1/home/cameron.thompson/mytoolbox'))

addpath(genpath('/srv/jilab/cthompson/mydata'))
addpath(genpath('/srv/jilab/cthompson/mytoolbox'))

load EMstrata_v4.mat

%% Shape file with polygons

for j=14:47
    [x,y] =sp_proj('1802','forward',EMstrata_v4(j).x,EMstrata_v4(j).y,'m');  
    [cx,cy] =sp_proj('1802','forward',EMstrata_v4(j).cx,EMstrata_v4(j).cy,'m'); 
    shape(j) = polyshape(x,y); % polygons now saved in a polyshape object - easier to plot (see next section)
end

load 'SBNMS_40m_latlon.csv'
[x,y] = sp_proj('1802','forward',SBNMS_40m_latlon(:,1),SBNMS_40m_latlon(:,2),'m');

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

% Additional fills
L(4) = fill(SBNMS_40m_latlon(:,1), SBNMS_40m_latlon(:,2), [0.3, 0.5, 0.7], 'EdgeColor', [0.4, 0.6, 0.8], 'LineWidth', .8); % blue

% Plot each point with a unique marker and attractive, contrasting colors
L(5) = plot(WBTS(1), WBTS(2), 's', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0.6, 0.0, 0.6], 'MarkerSize', 8); % 
L(6) = plot(CMTS(1), CMTS(2), 'p', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [1, 0.843, 0], 'MarkerSize', 10); % 
L(7) = plot(F22(1), F22(2), 'd', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'm' , 'MarkerSize', 6); % 
L(8) = plot(F29(1), F29(2), '^', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'm', 'MarkerSize', 6); % 


% Plot coastlines
plot(GOM3_coast(:,1), GOM3_coast(:,2), '-', 'color', [0.3, 0.3, 0.3], 'linewidth', 2);

% Loop for adding text
for j = 14:47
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


columns = ["Excel_Date", "Year", "Month", "Day", strcat("Strata_", string(14:48)), "SNE", "GB", "GOM", "WGOM", "EGOM", "SB", "Out"];
PT_record_05 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_10 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_15 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_20 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_25 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_30 = array2table(zeros(0, length(columns)), 'VariableNames', columns);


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
num_time_intervals = 30;

steps = [5,10,15,20,25,30];

polygonIndex = zeros(num_particles, 6); % based on[5,10,15,20,25,30];


pd =1;

for st=1:6
    
    
    pday = steps(st);

    pts(:,1)=x(:,pday);
    pts(:,2)=y(:,pday);


for i = 1:num_particles
    pt = pts(i, :);
    % pt = [890000,-70000]
    if isinterior(subshape3, pt(1), pt(2))
        % Check which specific polygon in subshape3 it's in
        for j = [48, 33:37, 40, 41]
            if isinterior(shape(j), pt(1), pt(2))
                polygonIndex(i, pd) = j;
                break;
            end
        end
    elseif isinterior(subshape1, pt(1), pt(2))
        % Check which specific polygon in subshape1 it's in
        for j = 14:25
            if isinterior(shape(j), pt(1), pt(2))
                polygonIndex(i, pd) = j;
                break;
            end
        end
    elseif isinterior(subshape2, pt(1), pt(2))
        % Check which specific polygon in subshape2 it's in
        for j = 26:32
            if isinterior(shape(j), pt(1), pt(2))
                polygonIndex(i, pd) = j;
                break;
            end
        end

    elseif isinterior(subshape4, pt(1), pt(2))
        % Check which specific polygon in subshape4 it's in
        for j = [39, 38, 42:47]
            if isinterior(shape(j), pt(1), pt(2))
                polygonIndex(i, pd) = j;
                break;
            end
        end
    end
    % If no polygon is found, polygonIndex(i) remains 0
end


pd = pd +1;

end
% Number of time intervals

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

    % Add scatter plots to the existing figure
    myColormap = flipud(colormap(autumn(c)));
    %myColormap = myColormap(2:end, :);
    scatterPlots = gobjects(1, c); % Preallocate for scatter plot handles
    for t = 1:c
%         scatterPlots(t) = scatter(ax, Lon(:,t), Lat(:,t), 1, "filled", "o", "MarkerEdgeColor", "none", "MarkerFaceColor",  "MarkerFaceAlpha", 0.5, myColormap(t, :));
     scatterPlots(t) = scatter(ax, Lon(:,t), Lat(:,t), 0.5, "filled", "o", ...
    "MarkerEdgeColor", "none", "MarkerFaceColor", myColormap(t, :), ...
    "MarkerFaceAlpha", 0.5);

    end


    % Set the figure title
    titlename = ['Particles Released ' formattedDate];
    title(ax, titlename);


% Concatenate L and scatterPlots handles
legendHandles = [L, scatterPlots];

% forming the legend text
% forming the legend text
ss = {'Southern New England','Georges Bank','Gulf of Maine','Stellwagen Bank', 'Wilkinson Basin Time Series','Central Maine Time Series','MWRA - F22 Time Series','MWRA - F29 Time Series'};

s = steps;
ss(9:14) = strcat(cellstr(num2str(s(:))),' Days After Release');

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
    strata5 = zeros(1, 48);
    strata10 = zeros(1, 48);
    strata15 = zeros(1, 48);
    strata20 = zeros(1, 48);
    strata25 = zeros(1, 48);
    strata30 = zeros(1, 48);

    for t = 14:48
        strata5(t) = sum(polygonIndex(:,1) == t);
        strata10(t) = sum(polygonIndex(:,2) == t);
        strata15(t) = sum(polygonIndex(:,3) == t);
        strata20(t) = sum(polygonIndex(:,4) == t);
        strata25(t) = sum(polygonIndex(:,5) == t);
        strata30(t) = sum(polygonIndex(:,6) == t);
    end

    % Calculate the number of particles in the sub-regions for each strata
    SNE_05 = sum(strata5(14:25));
    GB_05 = sum(strata5(26:32));
    GOM_05 = sum(strata5(33:48));
    WGOM_05 = sum(strata5([33:37, 40, 41, 48]));
    EGOM_05 = sum(strata5([38, 39, 42:47]));
    SB_05 = strata5(48);
    Out_05 = total - sum(strata5(14:48));

    SNE_10 = sum(strata10(14:25));
    GB_10 = sum(strata10(26:32));
    GOM_10 = sum(strata10(33:48));
    WGOM_10 = sum(strata10([33:37, 40, 41, 48]));
    EGOM_10 = sum(strata10([38, 39, 42:47]));
    SB_10 = strata10(48);
    Out_10 = total - sum(strata10(14:48));

    SNE_15 = sum(strata15(14:25));
    GB_15 = sum(strata15(26:32));
    GOM_15 = sum(strata15(33:48));
    WGOM_15 = sum(strata15([33:37, 40, 41, 48]));
    EGOM_15 = sum(strata15([38, 39, 42:47]));
    SB_15 = strata15(48);
    Out_15 = total - sum(strata15(14:48));

    SNE_20 = sum(strata20(14:25));
    GB_20 = sum(strata20(26:32));
    GOM_20 = sum(strata20(33:48));
    WGOM_20 = sum(strata20([33:37, 40, 41, 48]));
    EGOM_20 = sum(strata20([38, 39, 42:47]));
    SB_20 = strata20(48);
    Out_20 = total - sum(strata20(14:48));

    SNE_25 = sum(strata25(14:25));
    GB_25 = sum(strata25(26:32));
    GOM_25 = sum(strata25(33:48));
    WGOM_25 = sum(strata25([33:37, 40, 41, 48]));
    EGOM_25 = sum(strata25([38, 39, 42:47]));
    SB_25 = strata25(48);
    Out_25 = total - sum(strata25(14:48));

    SNE_30 = sum(strata30(14:25));
    GB_30 = sum(strata30(26:32));
    GOM_30 = sum(strata30(33:48));
    WGOM_30 = sum(strata30([33:37, 40, 41, 48]));
    EGOM_30 = sum(strata30([38, 39, 42:47]));
    SB_30 = strata30(48);
    Out_30 = total - sum(strata30(14:48));

    strata5(36) = strata5(36) + strata5(48);
    strata10(36) = strata10(36) + strata10(48);
    strata15(36) = strata15(36) + strata15(48);
    strata20(36) = strata20(36) + strata20(48);
    strata25(36) = strata25(36) + strata25(48);
    strata30(36) = strata30(36) + strata30(48);

    % Create the vectors for each day
    PT_record_05_d = [excel_date, year, month, day, strata5(14:48), SNE_05, GB_05, GOM_05, WGOM_05, EGOM_05, SB_05, Out_05];
    PT_record_10_d = [excel_date, year, month, day, strata10(14:48), SNE_10, GB_10, GOM_10, WGOM_10, EGOM_10, SB_10, Out_10];
    PT_record_15_d = [excel_date, year, month, day, strata15(14:48), SNE_15, GB_15, GOM_15, WGOM_15, EGOM_15, SB_15, Out_15];
    PT_record_20_d = [excel_date, year, month, day, strata20(14:48), SNE_20, GB_20, GOM_20, WGOM_20, EGOM_20, SB_20, Out_20];
    PT_record_25_d = [excel_date, year, month, day, strata25(14:48), SNE_25, GB_25, GOM_25, WGOM_25, EGOM_25, SB_25, Out_25];
    PT_record_30_d = [excel_date, year, month, day, strata30(14:48), SNE_30, GB_30, GOM_30, WGOM_30, EGOM_30, SB_30, Out_30];


    
    % Append the data to the respective tables
    PT_record_05 = [PT_record_05; array2table(PT_record_05_d, 'VariableNames', columns)];
    PT_record_10 = [PT_record_10; array2table(PT_record_10_d, 'VariableNames', columns)];
    PT_record_15 = [PT_record_15; array2table(PT_record_15_d, 'VariableNames', columns)];
    PT_record_20 = [PT_record_20; array2table(PT_record_20_d, 'VariableNames', columns)];
    PT_record_25 = [PT_record_25; array2table(PT_record_25_d, 'VariableNames', columns)];
    PT_record_30 = [PT_record_30; array2table(PT_record_30_d, 'VariableNames', columns)];



clear figureHandle lgd info Lat Lon polygonIndex pts

clear EGOM_05 EGOM_10 EGOM_15 EGOM_30 GB_05 GB_10 GB_15 GB_30 GOM_05 GOM_10 GOM_15 GOM_30 Out_05 Out_10 Out_15 Out_30 PT_record_05_d PT_record_10_d PT_record_15_d PT_record_30_d SB_05 SB_10 SB_15 SB_30 SNE_05 SNE_10 SNE_15 SNE_30 WGOM_05 WGOM_10 WGOM_15 WGOM_30 data date date_string day excel_date file month strata5 strata10 strata15 strata30 t




    % Return to the parent directory
    cd ..



end



clear all_files_and_folders subdirs 

cd ..

writetable(PT_record_05, ['PT_record_05_' num2str(year) '.csv']);
writetable(PT_record_10, ['PT_record_10_' num2str(year) '.csv']);
writetable(PT_record_15, ['PT_record_15_' num2str(year) '.csv']);
writetable(PT_record_20, ['PT_record_20_' num2str(year) '.csv']);
writetable(PT_record_25, ['PT_record_25_' num2str(year) '.csv']);
writetable(PT_record_30, ['PT_record_30_' num2str(year) '.csv']);



end 

writetable(PT_record_05, 'PT_record_05.csv');
writetable(PT_record_10, 'PT_record_10.csv');
writetable(PT_record_15, 'PT_record_15.csv');
writetable(PT_record_20, 'PT_record_20.csv');
writetable(PT_record_25, 'PT_record_25.csv');
writetable(PT_record_30, 'PT_record_30.csv');



