%% this script is designed to create emsemble x and y of particle tracking simulation
% this is the working version Jan 2, 2024

clc;clear; close all;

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


% must run this code within the directory containing year directories
% Get the list of all files and folders in current directory
release_dir = dir;

% Filter out just the directories
depth_dir = release_dir([release_dir.isdir] & ...
                                ~strcmp({release_dir.name}, '.') & ...
                                ~strcmp({release_dir.name}, '..'));




% Now iterate through each subdirectory
for depth_m = 1:length(depth_dir)
    % Change directory to the subdirectory
    cd(depth_dir(depth_m).name)
    
clearvars -except shape f L ax subshape1 subshape2 subshape3 subshape4 depth_m depth_dir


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

cd ..


end

