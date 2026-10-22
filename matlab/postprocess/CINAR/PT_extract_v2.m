clc; clear; close all;

%% Add paths for any local toolbox dependencies if needed
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

%% Get list of subdirectories matching the expected pattern
main_dir = pwd;
dinfo = dir(fullfile(main_dir, 'standardsta_fit_*'));
subdirs = dinfo([dinfo.isdir]);

for k = 1:length(subdirs)
    subdir_name = subdirs(k).name;
    subdir_path = fullfile(main_dir, subdir_name);
    cd(subdir_path);

    try
        %% Extract date from folder name
        date_token = regexp(subdir_name, 'standardsta_fit_(\d{8})', 'tokens');
        if isempty(date_token)
            warning(['Skipping directory (bad name): ' subdir_name]);
            continue;
        end

        date_str = date_token{1}{1};  % e.g., '20200403'
        year = str2double(date_str(1:4));

        %% Read .nml file
        fid = fopen('standard_sta_fit.nml', 'r');
        if fid == -1
            warning(['Could not open NML file in ', subdir_name]);
            continue;
        end

        fgetl(fid); % skip line 1
        line2 = fgetl(fid);
        line3 = fgetl(fid);
        fclose(fid);

        beg_match = regexp(line2, 'beg_time_days\s*=\s*([\d.]+)', 'tokens');
        end_match = regexp(line3, 'end_time_days\s*=\s*([\d.]+)', 'tokens');

        if isempty(beg_match) || isempty(end_match)
            warning(['Could not parse NML in ', subdir_name]);
            continue;
        end

        beg_time_days = str2double(beg_match{1}{1});
        end_time_days = str2double(end_match{1}{1});
        tstart = datenum(year, 1, 0) + beg_time_days;
        tend = datenum(year, 1, 0) + end_time_days;

        %% Read NetCDF coordinates and depths
        nc_file = 'fiscm_group_001.nc';
        if ~isfile(nc_file)
            warning(['NetCDF file missing in ', subdir_name]);
            continue;
        end

        x = ncread(nc_file, 'x');
        y = ncread(nc_file, 'y');
        h = ncread(nc_file, 'h');   % bottom depth
        z = ncread(nc_file, 'z');   % particle depth (2D)

        %% Convert to lon/lat
        [x_lon, y_lat] = sp_proj('1802', 'inverse', x, y, 'm');

        %% Write output
        lon_filename = ['PT_' date_str '_lon.csv'];
        lat_filename = ['PT_' date_str '_lat.csv'];
        bottom_filename = ['PT_' date_str '_bottom_depth.csv'];
        particle_filename = ['PT_' date_str '_particle_depth.csv'];

        writematrix(x_lon, lon_filename);
        writematrix(y_lat, lat_filename);
        writematrix(h, bottom_filename);
        writematrix(z, particle_filename);

        disp(['Saved in ', subdir_name, ': ', ...
              lon_filename, ', ', ...
              lat_filename, ', ', ...
              bottom_filename, ', ', ...
              particle_filename]);

    catch ME
        warning(['Error in directory ', subdir_name, ': ', ME.message]);
    end

    %% Return to parent directory
    cd(main_dir);
end
