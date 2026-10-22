clc; clear; close all;

addpath(genpath('/srv/jilab-rw/cthompson/mydata'))
addpath(genpath('/srv/jilab-rw/cthompson/mytoolbox'))

all_year_dirs = dir;

% Filter out just the directories
yeardirs = all_year_dirs([all_year_dirs.isdir] & ...
                         ~strcmp({all_year_dirs.name}, '.') & ...
                         ~strcmp({all_year_dirs.name}, '..'));

% Initialize master arrays
All_Lon15 = []; All_Lat15 = [];
All_Lon30 = []; All_Lat30 = [];
All_Lon45 = []; All_Lat45 = [];
All_Lon60 = []; All_Lat60 = [];

for q = 1:length(yeardirs)
    cd(yeardirs(q).name)

    all_files_and_folders = dir;
    subdirs = all_files_and_folders([all_files_and_folders.isdir] & ...
                                    ~strcmp({all_files_and_folders.name}, '.') & ...
                                    ~strcmp({all_files_and_folders.name}, '..'));

    Year_Lon15 = []; Year_Lat15 = [];
    Year_Lon30 = []; Year_Lat30 = [];
    Year_Lon45 = []; Year_Lat45 = [];
    Year_Lon60 = []; Year_Lat60 = [];

    [~, current_directory_name, ~] = fileparts(pwd);
    disp(current_directory_name)

    year_str = current_directory_name(end-3:end);
    year = str2double(year_str);

    for k = 1:length(subdirs)
        cd(subdirs(k).name)

        fname = './fiscm_group_001.nc';
        if ~isfile(fname)
            cd ..; continue;
        end

        x = ncread(fname, 'x');
        y = ncread(fname, 'y');

        if size(x,2) >= 60
            [lon60, lat60] = sp_proj('1802','inverse', x(:,60), y(:,60), 'm');
            Year_Lon60 = [Year_Lon60; lon60(:)];
            Year_Lat60 = [Year_Lat60; lat60(:)];
        end
        if size(x,2) >= 45
            [lon45, lat45] = sp_proj('1802','inverse', x(:,45), y(:,45), 'm');
            Year_Lon45 = [Year_Lon45; lon45(:)];
            Year_Lat45 = [Year_Lat45; lat45(:)];
        end
        if size(x,2) >= 30
            [lon30, lat30] = sp_proj('1802','inverse', x(:,30), y(:,30), 'm');
            Year_Lon30 = [Year_Lon30; lon30(:)];
            Year_Lat30 = [Year_Lat30; lat30(:)];
        end
        if size(x,2) >= 15
            [lon15, lat15] = sp_proj('1802','inverse', x(:,15), y(:,15), 'm');
            Year_Lon15 = [Year_Lon15; lon15(:)];
            Year_Lat15 = [Year_Lat15; lat15(:)];
        end

        cd ..
    end

    % Save per-year CSVs
    writetable(table(Year_Lon15, Year_Lat15), sprintf('PT_coords_day15_%s.csv', year_str));
    writetable(table(Year_Lon30, Year_Lat30), sprintf('PT_coords_day30_%s.csv', year_str));
    writetable(table(Year_Lon45, Year_Lat45), sprintf('PT_coords_day45_%s.csv', year_str));
    writetable(table(Year_Lon60, Year_Lat60), sprintf('PT_coords_day60_%s.csv', year_str));

    % Append to master
    All_Lon15 = [All_Lon15; Year_Lon15]; All_Lat15 = [All_Lat15; Year_Lat15];
    All_Lon30 = [All_Lon30; Year_Lon30]; All_Lat30 = [All_Lat30; Year_Lat30];
    All_Lon45 = [All_Lon45; Year_Lon45]; All_Lat45 = [All_Lat45; Year_Lat45];
    All_Lon60 = [All_Lon60; Year_Lon60]; All_Lat60 = [All_Lat60; Year_Lat60];

    cd ..
end

% Save full master files
writetable(table(All_Lon15, All_Lat15), 'PT_coords_day15_all_years.csv');
writetable(table(All_Lon30, All_Lat30), 'PT_coords_day30_all_years.csv');
writetable(table(All_Lon45, All_Lat45), 'PT_coords_day45_all_years.csv');
writetable(table(All_Lon60, All_Lat60), 'PT_coords_day60_all_years.csv');
