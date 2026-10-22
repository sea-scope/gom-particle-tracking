%% code to generate images and account for particle location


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

%addpath(genpath('/srv/jilab-rw/cthompson/mydata'))
%addpath(genpath('/srv/jilab-rw/cthompson/mytoolbox'))

%% files with polygons

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Browns_line.txt'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Halifax_line.txt'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_deep_latlon.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/BoF_ellipse.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/BOF_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/WSS_broad.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/EGOM_broad.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_250_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_250_latlon.csv'
% 
% load '/srv/jilab-rw/cthompson/mydata/Browns_line.txt'
% load '/srv/jilab-rw/cthompson/mydata/Halifax_line.txt'
% load '/srv/jilab-rw/cthompson/mydata/JB_deep_latlon.csv'
% %load '/srv/jilab-rw/cthompson/mydata/BoF_ellipse.csv'
% load '/srv/jilab-rw/cthompson/mydata/GeorgesNEC_deep_latlon.csv'
% load '/srv/jilab-rw/cthompson/mydata/GeorgesNEC_deep_sp.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_200_latlon.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_200_sp.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_150_latlon.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_150_sp.csv'
% load '/srv/jilab-rw/cthompson/mydata/BOF_latlon.csv'

%% Need to include station and buoy locations
% halifax line
% brown's line
% Prince 5  Latitude:   44.9300     Longitude:   -66.8500
% Jordan Basin buoy  Lat: 43.5 Lon: -67.87
% NEC Buoy  Lat: 42.34 Lon: -65.9
% 

BBL = [
    -65.48   43.25;
    -65.48   43.00;
    -65.4833 42.76;
    -65.4833 42.45;
    -65.5    42.1333;
    -65.51   42.00;
    -65.35   41.8667
];




H2 =[-63.3167 44.2667 ];

%% prepare shape object
[JB_x,JB_y] = sp_proj('1802','forward',JB_deep_latlon(:,1),JB_deep_latlon(:,2),'m');
[Browns_x,Browns_y] = sp_proj('1802','forward',Browns_line(:,1),Browns_line(:,2),'m');
[Halifax_x,Halifax_y] = sp_proj('1802','forward',Halifax_line(:,1),Halifax_line(:,2),'m');
[BOF_x,BOF_y] = sp_proj('1802','forward',BOF_latlon(:,1),BOF_latlon(:,2),'m');
[WSS_x,WSS_y] = sp_proj('1802','forward',WSS_broad(:,1),WSS_broad(:,2),'m');
[EGOM_x,EGOM_y] = sp_proj('1802','forward',EGOM_broad(:,1),EGOM_broad(:,2),'m');



shape(1)=polyshape(WSS_x,WSS_y);
shape(2)=polyshape(EGOM_x,EGOM_y);
shape(3)=polyshape(JB_x,JB_y);
shape(4)=polyshape(Browns_x,Browns_y);
shape(5)=polyshape(Halifax_x,Halifax_y);
shape(6)=polyshape(GeorgesNEC_deep_sp(:,1),GeorgesNEC_deep_sp(:,2));
shape(7)=polyshape(GMB_150_sp(:,1),GMB_150_sp(:,2));
shape(8)=polyshape(BOF_x,BOF_y);




clear cx cy j x y 


%% Make figure for plotting

load 'GOM3_coast.mat'

%Create a logical index where rows meet your criteria
rowsToRemove = GOM3_coast(:, 2) < 40 | GOM3_coast(:, 2) > 47;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

rowsToRemove = GOM3_coast(:, 1) < -71 | GOM3_coast(:, 1) > -60;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

clear rowsToRemove
f = figure('Visible', 'off');
%f = figure();
set(f, 'color', 'w', 'Units', 'inches', 'Position', [1 1 8 6]); % Set figure size to 8x6 inches
hold on;

color1 = [0.6, 0.8, 0.5];  % Pale Mint

color2 = [0.4, 0.5, 0.6];  % Dark Aqua
color3 = [0.4, 0.5, 0.9];  % Soft Turquoise
color4 = [0.5, 0.6, 0.5];  % Light Seafoam

color5 = [0.8, 0.6, 0.4];  % Deep Teal


L(1) = fill(EGOM_broad(:,1), EGOM_broad(:,2), color1, 'EdgeColor', 'none'); % Gray (BOF)
L(2) = fill(WSS_broad(:,1), WSS_broad(:,2), color2, 'EdgeColor', 'none'); % Gray (BOF)
L(3) = fill(BOF_latlon(:,1), BOF_latlon(:,2), color3, 'EdgeColor', 'none'); % Gray (BOF)
L(4) = fill(JB_deep_latlon(:,1), JB_deep_latlon(:,2), [0.5, 0.5, 0.5], 'EdgeColor', 'w'); 
L(5) = fill(Browns_line(:,1), Browns_line(:,2), color4, 'EdgeColor', 'none'); % Olive Green
L(6) = fill(Halifax_line(:,1), Halifax_line(:,2), color5, 'EdgeColor', 'none'); % Muted Purple-Blue (Scotia Shelf)
L(7) = fill(GMB_150_latlon(:,1), GMB_150_latlon(:,2), [0.7, 0.7, 0.7], 'EdgeColor', 'w'); 

%L(8) = fill(JB_250_latlon(:,1), JB_250_latlon(:,2), [0.7, 0.7, 0.7], 'EdgeColor', 'w'); 
%plot(BBL(3:6,1), BBL(3:6,2), 'Color', [0.9, 0.9, 0.9], 'LineWidth', 3);
%L(8) = plot(BBL(3:6,1), BBL(3:6,2), 'Color', 'm', 'LineWidth', 2);
L(8) = plot(H2(1), H2(2), 's', 'MarkerEdgeColor', [0.9, 0.9, 0.9], 'MarkerFaceColor', 'm', 'MarkerSize', 7); % magenta



L(9) = fill(GeorgesNEC_deep_latlon(:,1), GeorgesNEC_deep_latlon(:,2), [0.8, 0.8, 0.8], 'EdgeColor', 'w'); 


axis equal; % Keep aspect ratio consistent

% need to plot location of stations

% Prince 5  Latitude:   44.9300     Longitude:   -66.8500
% Jordan Basin buoy  Lat: 43.5 Lon: -67.87
% NEC Buoy  Lat: 42.34 Lon: -65.9

% Plot coastlines
plot(GOM3_coast(:,1), GOM3_coast(:,2), '-', 'color', [0.2, 0.2, 0.2], 'linewidth', 1.5);

% Brown's line stations, color contrast L(2)
%L(5) = plot(WBTS(1), WBTS(2), 's', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0.6, 0.0, 0.6], 'MarkerSize', 8); % 
 % Halifax line stations, color contrast L(3)
 % L(6) = plot(CMTS(1), CMTS(2), 'p', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [1, 0.843, 0], 'MarkerSize', 10); % 
% Prince 5 station - Contrast against GMB 150 (deep ocean blue)
L(10) = plot(-66.8500, 44.9300, 'd', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0, 1, 0], 'MarkerSize', 6); % green

% Jordan Basin Buoy M - Contrast against JB Deep (dark blue-gray)
L(11) = plot(-67.87, 43.5, '^', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0, 1, 1], 'MarkerSize', 6); % Cyan

% Northeast Channel Buoy N - Contrast against Georges NEC (cool gray)
L(12) = plot(-65.9, 42.34, 'v', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0, 0, 1], 'MarkerSize', 6); % Deep Blue


% 
% % Loop for adding text
% for j = 14:47
%     x = EMstrata_v4(j).x;
%     y = EMstrata_v4(j).y;  
%     cx = EMstrata_v4(j).cx;
%     cy = EMstrata_v4(j).cy;  
% 
%     if j > 13 && j <= 25 % SNE
%         text(cx, cy, num2str(j), 'FontWeight', 'bold', 'Color', [0.99, 0.99, 0.55]);
%     elseif j > 25 && j <= 32 % GB
%         text(cx, cy, num2str(j), 'FontWeight', 'bold', 'Color', [0.77, 0.88, 0.66]);
%     elseif j > 32 % GOM
%         text(cx, cy, num2str(j), 'FontWeight', 'bold', 'Color', [0.44, 0.77, 0.77]);
%     end
% end

% To save the figure to a high-resolution file
%print(f, 'my_figure.png', '-dpng', '-r600'); % Save as PNG with 300 DPI
%
set(f, 'Visible', 'on');


ax = gca;

clearvars -except shape f L ax 



% must run this code within the directory containing year directories
% Get the list of all files and folders in current directory
all_year_dirs = dir;

% Filter out just the directories
yeardirs = all_year_dirs([all_year_dirs.isdir] & ...
                                ~strcmp({all_year_dirs.name}, '.') & ...
                                ~strcmp({all_year_dirs.name}, '..'));


%columns = ["Excel_Date", "Year", "Month", "Day", "JB", "Browns", "Halifax","NEC_deep","GMB_150","BOF","Particles","mean particle depth", "se particle depth","mean path length", "se path length"];

columns = ["Excel_Date", "Year", "Month", "Day", "Particles","mean particle depth", "se particle depth","mean path length", "se path length" ...
"WSS","EGOM","JB","Browns","Halifax","GB_NEC","GMB_150","BOF"];



% gmb 150 - 7
% jb-3
% georges NEC-6
% bof-8
% wss broad- 1
% egom broad - 2
% browns bank - 4
% Halifax - 5



% gmb 200
% gmb 150
% jb
% georges NEC
% bof
% wss broad
% egom broad
% browns bank
% Halifax



PT_record_10 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_20 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_30 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_40 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_50 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_60 = array2table(zeros(0, length(columns)), 'VariableNames', columns);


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
num_time_intervals = 60;

steps = [10,20,30,40,50,60];

polygonIndex = zeros(num_particles, 6); % 6 time steps, one for each check

pd = 1; % Track time step index

for st = 1:6
    pday = steps(st);

    % Initialize `pts` correctly
    pts = zeros(num_particles, 2);
    pts(:,1) = x(:, pday);
    pts(:,2) = y(:, pday);

% gmb 150 - 7
% jb-3
% georges NEC-6
% bof-8
% wss broad- 1
% egom broad - 2
% browns bank - 4
% Halifax - 5

    for i = 1:num_particles
        pt = pts(i, :); % Extract the current particle’s position

        % Check each shape in order and exit once assigned
        if isinterior(shape(7), pt(1), pt(2))  % GMB 150
            polygonIndex(i, pd) = 7;
        elseif isinterior(shape(3), pt(1), pt(2))  % JB
            polygonIndex(i, pd) = 3;
        elseif isinterior(shape(6), pt(1), pt(2))  % Georges NEC
            polygonIndex(i, pd) = 6;
        elseif isinterior(shape(8), pt(1), pt(2))  % BOF
            polygonIndex(i, pd) = 8;
        elseif isinterior(shape(1), pt(1), pt(2))  % WSS
            polygonIndex(i, pd) = 1;
        elseif isinterior(shape(2), pt(1), pt(2))  % EGOM
            polygonIndex(i, pd) = 2;            
        elseif isinterior(shape(4), pt(1), pt(2))  % Browns
            polygonIndex(i, pd) = 4;
        elseif isinterior(shape(5), pt(1), pt(2))  % Halifax
            polygonIndex(i, pd) = 5;
        else
            polygonIndex(i, pd) = 0; % No polygon match
        end
    end

    pd = pd + 1; % Move to next timestep
end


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
xlim(ax, [-71 -58]);
ylim(ax, [41 46.]);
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
ss = {'Eastern GoM', 'Western SS', 'BoF', '', 'Browns Bank', 'Eastern SS', ...
      '', 'Halifax 2', '', 'Prince 5', 'Buoy M', 'Buoy N'}; % Empty strings for omitted labels

% Add post time labels
s = steps;
ss(13:18) = strcat(cellstr(num2str(s(:))), 'd post');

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
    % number of columns for number of strata/shapes recorded
    strata10 = zeros(1, 6);
    strata20 = zeros(1, 6);
    strata30 = zeros(1, 6);
    strata40 = zeros(1, 6);
    strata50 = zeros(1, 6);
    strata60 = zeros(1, 6);


% gmb 150 - 7
% jb-3
% georges NEC-6
% bof-8
% wss broad- 1
% egom broad - 2
% browns bank - 4
% Halifax - 5



    for t = 1:8
        strata10(t) = sum(polygonIndex(:,1) == t);
        strata20(t) = sum(polygonIndex(:,2) == t);
        strata30(t) = sum(polygonIndex(:,3) == t);
        strata40(t) = sum(polygonIndex(:,4) == t);
        strata50(t) = sum(polygonIndex(:,5) == t);
        strata60(t) = sum(polygonIndex(:,6) == t);
    end

    % Calculate the number of particles in the sub-regions for each strata


  % 
% Create the PT_record matrices with additional columns for statistics
PT_record_10_d = [excel_date, year, month, day, N, mean(pt_depth(:,10), 'omitnan'), std(pt_depth(:,10), 'omitnan')/sqrt(num_particles), mean(pathlength(:,10), 'omitnan'), std(pathlength(:,10), 'omitnan')/sqrt(num_particles),strata10(1:8) ];
PT_record_20_d = [excel_date, year, month, day, N, mean(pt_depth(:,20), 'omitnan'), std(pt_depth(:,20), 'omitnan')/sqrt(num_particles), mean(pathlength(:,20), 'omitnan'), std(pathlength(:,20), 'omitnan')/sqrt(num_particles),strata20(1:8) ];
PT_record_30_d = [excel_date, year, month, day, N, mean(pt_depth(:,30), 'omitnan'), std(pt_depth(:,30), 'omitnan')/sqrt(num_particles), mean(pathlength(:,30), 'omitnan'), std(pathlength(:,30), 'omitnan')/sqrt(num_particles),strata30(1:8) ];
PT_record_40_d = [excel_date, year, month, day, N, mean(pt_depth(:,40), 'omitnan'), std(pt_depth(:,40), 'omitnan')/sqrt(num_particles), mean(pathlength(:,40), 'omitnan'), std(pathlength(:,40), 'omitnan')/sqrt(num_particles),strata40(1:8) ];
PT_record_50_d = [excel_date, year, month, day, N, mean(pt_depth(:,50), 'omitnan'), std(pt_depth(:,50), 'omitnan')/sqrt(num_particles), mean(pathlength(:,50), 'omitnan'), std(pathlength(:,50), 'omitnan')/sqrt(num_particles),strata50(1:8) ];
PT_record_60_d = [excel_date, year, month, day, N, mean(pt_depth(:,60), 'omitnan'), std(pt_depth(:,60), 'omitnan')/sqrt(num_particles), mean(pathlength(:,60), 'omitnan'), std(pathlength(:,60), 'omitnan')/sqrt(num_particles),strata60(1:8) ];

    
%mean pathlength at columnns = steps % 10,20,30,40,50,60 
%standard error pathlength at columnns = steps
%mean pt_depth at columnns = steps
%standard error pt_depth at columnns = steps




    % Append the data to the respective tables
    PT_record_10 = [PT_record_10; array2table(PT_record_10_d, 'VariableNames', columns)];
    PT_record_20 = [PT_record_20; array2table(PT_record_20_d, 'VariableNames', columns)];
    PT_record_30 = [PT_record_30; array2table(PT_record_30_d, 'VariableNames', columns)];
    PT_record_40 = [PT_record_40; array2table(PT_record_40_d, 'VariableNames', columns)];
    PT_record_50 = [PT_record_50; array2table(PT_record_50_d, 'VariableNames', columns)];
    PT_record_60 = [PT_record_60; array2table(PT_record_60_d, 'VariableNames', columns)];

 %  % polygon/strata columns
%     JB
% Browns
% Halifax
% Georges
% GMB 150

clear figureHandle lgd info Lat Lon polygonIndex pts

clear EGOM_05 EGOM_10 EGOM_15 EGOM_30 GB_05 GB_10 GB_15 GB_30 GOM_05 GOM_10 GOM_15 GOM_30 Out_05 Out_10 Out_15 Out_30 PT_record_05_d PT_record_10_d PT_record_15_d PT_record_30_d SB_05 SB_10 SB_15 SB_30 SNE_05 SNE_10 SNE_15 SNE_30 WGOM_05 WGOM_10 WGOM_15 WGOM_30 data date date_string day excel_date file month strata5 strata10 strata15 strata30 t




    % Return to the parent directory
    cd ..



end



clear all_files_and_folders subdirs 

cd ..
writetable(PT_record_10, ['PT_record_10_' num2str(year) '.csv']);
writetable(PT_record_20, ['PT_record_20_' num2str(year) '.csv']);
writetable(PT_record_30, ['PT_record_30_' num2str(year) '.csv']);
writetable(PT_record_40, ['PT_record_40_' num2str(year) '.csv']);
writetable(PT_record_50, ['PT_record_50_' num2str(year) '.csv']);
writetable(PT_record_60, ['PT_record_60_' num2str(year) '.csv']);



end 

writetable(PT_record_10, 'PT_record_10.csv');
writetable(PT_record_20, 'PT_record_20.csv');
writetable(PT_record_30, 'PT_record_30.csv');
writetable(PT_record_40, 'PT_record_40.csv');
writetable(PT_record_50, 'PT_record_50.csv');
writetable(PT_record_60, 'PT_record_60.csv');



