%% code to generate images and account for particle location


clc;clear; close all;

addpath(genpath('/srv/jilab-rw/cthompson/mydata'))
addpath(genpath('/srv/jilab-rw/cthompson/mytoolbox'))

all_year_dirs = dir;

% Filter out just the directories
yeardirs = all_year_dirs([all_year_dirs.isdir] & ...
                                ~strcmp({all_year_dirs.name}, '.') & ...
                                ~strcmp({all_year_dirs.name}, '..'));


% fill this in
All_Lon15 = [];
All_Lat15 = [];


for q =1:length(yeardirs)


cd(yeardirs(q).name)


% Get the list of all files and folders in current directory
all_files_and_folders = dir;

% Filter out just the directories
subdirs = all_files_and_folders([all_files_and_folders.isdir] & ...
                                ~strcmp({all_files_and_folders.name}, '.') & ...
                                ~strcmp({all_files_and_folders.name}, '..'));


Year_Lon15 = [];
Year_Lat15 = [];
Year_Lon30 = [];
Year_Lat30 = [];
Year_Lon45 = [];
Year_Lat45 = [];
Year_Lon60 = [];
Year_Lat60 = [];
% Now iterate through each subdirectory



[~, current_directory_name, ~] = fileparts(pwd);

current_directory_name

year_str = current_directory_name(end-3:end);
year = str2double(year_str);

for k = 1:length(subdirs)
    % Change directory to the subdirectory
    cd(subdirs(k).name)
    

fname=['./fiscm_group_001.nc'];

% Get the dimensions of the variable 'x' from the netCDF file
info = ncinfo(fname, 'x');
totalLength = info.Size(1);  % The size of 'x' in the first dimension

x=ncread(fname,'x');
y=ncread(fname,'y');
%h=ncread(fname,'h');
%pt_depth=ncread(fname,'z');
%pathlength=ncread(fname,'pathlength');

            x15 = x(:,60);
            y15 = y(:,60);
            x30 = x(:,60);
            y30 = y(:,60);
            x45 = x(:,60);
            y45 = y(:,60);
            x60 = x(:,60);
            y60 = y(:,60);
            

            [lon, lat] = sp_proj('1802','inverse',x60,y60,'m');
%fill in for other days


            
% fix this

Year_Lon15 = [Year_Lon; lon(:)];
Year_Lat15 = [];
Year_Lon30 = [];
Year_Lat30 = [];
Year_Lon45 = [];
Year_Lat45 = [];
Year_Lon60 = [];
Year_Lat60 = [];



            cd ..

end
    % fix this 
    % Save per-year CSV
    T = table(Year_Lon, Year_Lat);
    writetable(T, sprintf('PT_coords_day60_%s.csv', year_str));

    % Append to master
% fill this out
    All_Lon15 = [All_Lon15; Year_Lon15];
    All_Lat15 = [All_Lat15; Year_Lat15];

    cd ..
end

% Save full master file
% fill this out
master15 = table(All_Lon15, All_Lat15);
writetable(master15, 'PT_coords_day15_all_years.csv');
























