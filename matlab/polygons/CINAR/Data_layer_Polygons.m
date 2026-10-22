%% MATLAB code for coordinate location tracking and polygon assignment

clc; clear; close all;

% Add paths (adjust for your system)
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

%% Set input and output directories
input_dir = 'C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/Data/DFO_calanus_biomass_processed';
output_dir = 'C:/Users/camer/OneDrive - Woods Hole Oceanographic Institution/Data/DFO_calanus_biomass_polygons';

% Create output directory if it doesn't exist
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

%% Load polygon coordinate files
fprintf('Loading polygon coordinate files...\n');

% Load all coordinate files
Browns_line = load('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Browns_line.txt');
Halifax_line = load('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Halifax_line.txt');
JB_deep_latlon = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_deep_latlon.csv');
GeorgesNEC_deep_latlon = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_latlon.csv');
GeorgesNEC_deep_sp = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_sp.csv');
GMB_200_latlon = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_latlon.csv');
GMB_200_sp = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_sp.csv');
GMB_150_latlon = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_latlon.csv');
GMB_150_sp = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_sp.csv');
BOF_latlon = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/BOF_latlon.csv');
WSS_broad = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/WSS_broad.csv');
EGOM_broad = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/EGOM_broad.csv');
JB_250_sp = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_250_sp.csv');
JB_250_latlon = readmatrix('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_250_latlon.csv');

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

% Skip combined EcoMon regions for now - will handle individual polygons only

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

% Convert projected coordinates to lat/lon if needed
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

%% Get list of processed CSV files
csv_files = dir(fullfile(input_dir, '*_processed.csv'));
fprintf('Found %d processed CSV files to analyze\n', length(csv_files));

%% Process each CSV file
for file_idx = 1:length(csv_files)
    filename = csv_files(file_idx).name;
    fprintf('\n%s\n', repmat('=', 1, 60));
    fprintf('Processing file: %s\n', filename);
    
    % Read the CSV file
    filepath = fullfile(input_dir, filename);
    
    try
        % Read as table to preserve column names
        data_table_full = readtable(filepath);
        fprintf('Loaded data: %d rows x %d columns\n', height(data_table_full), width(data_table_full));
        
        % Check if required columns exist
        if ~ismember('X', data_table_full.Properties.VariableNames) || ~ismember('Y', data_table_full.Properties.VariableNames) || ~ismember('REGION', data_table_full.Properties.VariableNames)
            fprintf('Warning: Required columns (X, Y, REGION) not found in %s. Skipping.\n', filename);
            continue;
        end
        
        % Filter for only desired regions
        desired_regions = {'CCB', 'Fundy', 'GB', 'GOM', 'SNE', 'SS'};
        data_table = data_table_full(ismember(data_table_full.REGION, desired_regions), :);
        
        fprintf('After filtering for %s: %d rows remaining\n', strjoin(desired_regions, ', '), height(data_table));
        
        % Skip if no data remains after filtering
        if height(data_table) == 0
            fprintf('Warning: No data remaining after regional filtering for %s. Skipping.\n', filename);
            continue;
        end
        
        % Initialize new columns
        data_table.CINAR_poly = zeros(height(data_table), 1);
        data_table.EcoMon_poly = zeros(height(data_table), 1);
        
        % Process each row for CINAR polygons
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
        
        % Process each row for EcoMon polygons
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
        
        % Create output filename
        [~, base_name, ~] = fileparts(filename);
        output_filename = [base_name, '_polygons.csv'];
        output_filepath = fullfile(output_dir, output_filename);
        
        % Save the modified table
        writetable(data_table, output_filepath);
        
        % Print summary
        cinar_counts = histcounts(data_table.CINAR_poly, 0.5:8.5);
        ecomon_assigned = sum(data_table.EcoMon_poly > 0);
        
        fprintf('CINAR polygon assignments:\n');
        for i = 1:8
            if cinar_counts(i) > 0
                fprintf('  %s (%d): %d points\n', polygon_names{i}, i, cinar_counts(i));
            end
        end
        fprintf('  Unassigned: %d points\n', cinar_counts(1)); % Index 1 corresponds to value 0
        
        fprintf('EcoMon assignments: %d points assigned\n', ecomon_assigned);
        fprintf('Saved: %s\n', output_filename);
        
    catch ME
        fprintf('Error processing file %s: %s\n', filename, ME.message);
    end
end

fprintf('\n%s\n', repmat('=', 1, 60));
fprintf('Processing complete!\n');
fprintf('Output files saved to: %s\n', output_dir);

% %% Optional: Create summary plot
% figure;
% hold on;
% 
% % Plot all CINAR polygons
% colors = lines(8);
% for i = 1:8
%     plot(shape(i), 'FaceColor', colors(i, :), 'FaceAlpha', 0.3, 'EdgeColor', colors(i, :));
% end
% 
% % Add legend
% legend(polygon_names, 'Location', 'best');
% title('CINAR Polygon Regions');
% xlabel('Longitude');
% ylabel('Latitude');
% grid on;