

clc;clear; close all;

file_path = 'C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/Data/DFO_calanus_biomass_processed/Bioenergy_1999_04_3D_processed.csv';
data_table_full = readtable(file_path);

% Check what REGION values exist
unique_regions = unique(data_table_full.REGION);
fprintf('All REGION values found: %s\n', strjoin(string(unique_regions), ', '));

% Filter for only the desired regions
desired_regions = {'CCB', 'Fundy', 'GB', 'GOM', 'SNE', 'SS'};

data_table = data_table_full(ismember(data_table_full.REGION, desired_regions), :);

fprintf('\nAfter filtering for %s:\n', strjoin(desired_regions, ', '));
fprintf('Filtered data: %d rows x %d columns\n', height(data_table), width(data_table));

% Show count by region
region_counts = groupcounts(data_table, 'REGION');
fprintf('\nRows per region:\n');
disp(region_counts);

% Show first few rows
fprintf('\nFirst 3 rows of filtered data:\n');
disp(data_table(1:3, :));
%% Test version - Polygon assignment for current workspace dataframe

% This assumes you already have a table/dataframe loaded in workspace
% Just change 'data_table' to whatever your variable is called

%% Add paths (adjust for your system)
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

%% Load polygon coordinate files
fprintf('Loading polygon coordinate files...\n');

% Load all coordinate files
Browns_line = load('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Browns_line.txt');
Halifax_line = load('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Halifax_line.txt');
JB_deep_latlon = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_deep_latlon.csv');
GeorgesNEC_deep_sp = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_sp.csv');
GMB_150_sp = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_sp.csv');
BOF_latlon = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/BOF_latlon.csv');
WSS_broad = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/WSS_broad.csv');
EGOM_broad = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/EGOM_broad.csv');

%% Prepare EcoMon shape objects
fprintf('Loading EcoMon polygons...\n');
load('EMstrata_v4.mat');

% Create EcoMon polyshape objects
EcoMonshape = polyshape.empty;
for j = 14:47
    x = EMstrata_v4(j).x;
    y = EMstrata_v4(j).y;
    EcoMonshape(j) = polyshape(x, y);
end

%% Prepare CINAR shape objects
fprintf('Creating CINAR polygon shapes...\n');

% Extract coordinates
JB_x = JB_deep_latlon(:, 1);
JB_y = JB_deep_latlon(:, 2);
Browns_x = Browns_line(:, 1);
Browns_y = Browns_line(:, 2);
Halifax_x = Halifax_line(:, 1);
Halifax_y = Halifax_line(:, 2);
BOF_x = BOF_latlon(:, 1);
BOF_y = BOF_latlon(:, 2);
WSS_x = WSS_broad(:, 1);
WSS_y = WSS_broad(:, 2);
EGOM_x = EGOM_broad(:, 1);
EGOM_y = EGOM_broad(:, 2);

% Convert projected coordinates to lat/lon
[GMB150_x, GMB150_y] = sp_proj('1802', 'inverse', GMB_150_sp(:, 1), GMB_150_sp(:, 2), 'm');
[GeorgesNEC_deep_x, GeorgesNEC_deep_y] = sp_proj('1802', 'inverse', GeorgesNEC_deep_sp(:, 1), GeorgesNEC_deep_sp(:, 2), 'm');

% Create CINAR polyshape objects
shape(1) = polyshape(WSS_x, WSS_y);        % WSS
shape(2) = polyshape(EGOM_x, EGOM_y);      % EGOM
shape(3) = polyshape(JB_x, JB_y);          % JB
shape(4) = polyshape(Browns_x, Browns_y);  % Browns Bank
shape(5) = polyshape(Halifax_x, Halifax_y); % Halifax
shape(6) = polyshape(GeorgesNEC_deep_x, GeorgesNEC_deep_y); % Georges NEC
shape(7) = polyshape(GMB150_x, GMB150_y);  % GMB 150
shape(8) = polyshape(BOF_x, BOF_y);        % BOF

% Define polygon names for reference
polygon_names = {'WSS', 'EGOM', 'JB', 'Browns', 'Halifax', 'GeorgesNEC', 'GMB150', 'BOF'};

fprintf('Polygon setup complete!\n');


%% Check if data exists and has required columns
if ~exist('data_table', 'var')
    error('No data_table found! Please load your data first or change the variable name above.');
end

fprintf('Working with data: %d rows x %d columns\n', height(data_table), width(data_table));

% Check if X and Y columns exist
if ~ismember('X', data_table.Properties.VariableNames) || ~ismember('Y', data_table.Properties.VariableNames)
    error('X and/or Y columns not found! Available columns: %s', strjoin(data_table.Properties.VariableNames, ', '));
end

%% Initialize new columns
fprintf('Adding polygon assignment columns...\n');
data_table.CINAR_poly = zeros(height(data_table), 1);
data_table.EcoMon_poly = zeros(height(data_table), 1);

%% Process each row for CINAR polygons
fprintf('Assigning CINAR polygons...\n');
for i = 1:height(data_table)
    if mod(i, 1000) == 0  % Progress indicator
        fprintf('  Processing row %d of %d\n', i, height(data_table));
    end
    
    pt_x = data_table.X(i);
    pt_y = data_table.Y(i);
    
    % Skip if coordinates are NaN
    if isnan(pt_x) || isnan(pt_y)
        continue;
    end
    
    % Check each CINAR shape in priority order
    for shape_idx = [7, 3, 6, 8, 1, 2, 4, 5] % Priority: GMB150, JB, GeorgesNEC, BOF, WSS, EGOM, Browns, Halifax
        if isinterior(shape(shape_idx), pt_x, pt_y)
            data_table.CINAR_poly(i) = shape_idx;
            break;
        end
    end
end

%% Process each row for EcoMon polygons
fprintf('Assigning EcoMon polygons...\n');
for i = 1:height(data_table)
    if mod(i, 1000) == 0  % Progress indicator
        fprintf('  Processing row %d of %d\n', i, height(data_table));
    end
    
    pt_x = data_table.X(i);
    pt_y = data_table.Y(i);
    
    % Skip if coordinates are NaN
    if isnan(pt_x) || isnan(pt_y)
        continue;
    end
    
    % Check individual EcoMon polygons
    for j = 14:47
        if ~isempty(EcoMonshape(j).Vertices) && isinterior(EcoMonshape(j), pt_x, pt_y)
            data_table.EcoMon_poly(i) = j;
            break; % Exit once assigned
        end
    end
end

%% Print summary results
fprintf('\n%s\n', repmat('=', 1, 50));
fprintf('Polygon assignment complete!\n');

% CINAR summary
cinar_counts = histcounts(data_table.CINAR_poly, -0.5:8.5);
fprintf('\nCINAR polygon assignments:\n');
fprintf('  Unassigned: %d points\n', cinar_counts(1));
for i = 1:8
    if cinar_counts(i+1) > 0
        fprintf('  %s (%d): %d points\n', polygon_names{i}, i, cinar_counts(i+1));
    end
end

% EcoMon summary
ecomon_assigned = sum(data_table.EcoMon_poly > 0);
ecomon_unassigned = sum(data_table.EcoMon_poly == 0);
fprintf('\nEcoMon assignments:\n');
fprintf('  Assigned: %d points\n', ecomon_assigned);
fprintf('  Unassigned: %d points\n', ecomon_unassigned);

% Show unique EcoMon polygon IDs that were assigned
unique_ecomon = unique(data_table.EcoMon_poly(data_table.EcoMon_poly > 0));
if ~isempty(unique_ecomon)
    fprintf('  EcoMon polygons with assignments: %s\n', mat2str(unique_ecomon));
end

fprintf('\nNew columns added: CINAR_poly, EcoMon_poly\n');
fprintf('Updated data: %d rows x %d columns\n', height(data_table), width(data_table));

%% Optional: Quick visualization
fprintf('\nCreating test plot...\n');
figure;
subplot(1,2,1);
scatter(data_table.X, data_table.Y, 10, data_table.CINAR_poly, 'filled');
colorbar;
title('CINAR Polygon Assignments');
xlabel('Longitude');
ylabel('Latitude');

subplot(1,2,2);
scatter(data_table.X, data_table.Y, 10, data_table.EcoMon_poly, 'filled');
colorbar;
title('EcoMon Polygon Assignments');
xlabel('Longitude');
ylabel('Latitude');

fprintf('\nTest complete! Check the plots and summary above.\n');