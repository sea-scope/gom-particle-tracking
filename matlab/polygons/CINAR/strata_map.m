%% this script is designed to create emsemble x and y of particle tracking simulation
% this is the working version Jan 2, 2024

clc;clear; close all;

addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))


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


F29_box =   [ ...
    -70.32036, 42.13919; ...
    -70.25964, 42.13919; ...
    -70.25964, 42.09415; ...
    -70.32036, 42.09415; ...
    -70.32036, 42.13919];

F22_box = [ ...
    -70.64824, 42.50235; ...
    -70.58716, 42.50235; ...
    -70.58716, 42.45731; ...
    -70.64824, 42.45731; ...
    -70.64824, 42.50235];

% 
% F22
% 42.4798333	-70.6176667
% 
% F29
% 42.1166667	-70.29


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
f = figure('Visible', 'on');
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
L(5) = fill(WBTS_box(:,1), WBTS_box(:,2), [0.4, 0.0, 0.4], 'EdgeColor', [0.6, 0.1, 0.6], 'LineWidth', .8); % cyan
L(6) = fill(CMTS_box(:,1), CMTS_box(:,2), [0.4, 0.0, 0.4], 'EdgeColor', [0.6, 0.1, 0.6], 'LineWidth', .8); % cyan
L(7) = fill(F29_box(:,1), F29_box(:,2), [0.4, 0.0, 0.4], 'EdgeColor', [0.6, 0.1, 0.6], 'LineWidth', .8); % cyan
L(8) = fill(F22_box(:,1), F22_box(:,2), [0.4, 0.0, 0.4], 'EdgeColor', [0.6, 0.1, 0.6], 'LineWidth', .8); % cyan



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

% Concatenate L and scatterPlots handles
legendHandles = [L];

% forming the legend text
ss = {'Southern New England','Georges Bank','Gulf of Maine','Stellwagen Bank', 'Wilkinson Basin Release Zone','Central Maine Release Zone'};


legend(legendHandles, ss(1:end),'Location', 'northwest');


filename = ['Strata_map.png'];
saveas(f, filename, 'png');





f = figure('Visible', 'on');
set(f, 'color', 'w', 'Units', 'inches', 'Position', [1 1 8 6]); % Set figure size to 8x6 inches
hold on;

% Plot your data here
% plot(x, y); % Example plot command, replace with your actual plotting code

legend('off'); % Turn off the legend
xlim([-72 -68]); % Set x limits
ylim([41 44.5]); % Set y limits






% Initialize cell array for area and name storage
areaData = {};

% Calculate areas for individual polyshape objects in the specified range
for i = 14:48
    temp_shape = shape(i);
    areaValue = area(temp_shape); % Correct use of area function
    areaData{end+1, 1} = areaValue; % Store area value
    areaData{end, 2} = ['Strata_', num2str(i)]; % Store corresponding name
end

% Adjustments for specific Strata areas
% Find the indices for Strata_36, Strata_38, Strata_39, and Strata_48 in areaData
idx_36 = find(strcmp(areaData(:,2), 'Strata_36'));
idx_38 = find(strcmp(areaData(:,2), 'Strata_38'));
idx_39 = find(strcmp(areaData(:,2), 'Strata_39'));
idx_48 = find(strcmp(areaData(:,2), 'Strata_48'));

% Perform the specified area adjustments
areaData{idx_36, 1} = areaData{idx_36, 1} - areaData{idx_48, 1}; % Strata_36 = Strata_36 - Strata_48
areaData{idx_38, 1} = areaData{idx_38, 1} - areaData{idx_39, 1}; % Strata_38 = Strata_38 - Strata_39

% Define the region indices for SNE, GB, WGOM, EGOM
regionIndices = {
    14:25, % SNE
    26:32, % GB
    [33:37, 40, 41, 48], % WGOM
    [38, 39, 42:47] % EGOM
};
regionNames = {'SNE', 'GB', 'WGOM', 'EGOM'};

% Calculate area for each region by unioning specified shapes
for r = 1:length(regionNames)
    % Initialize an empty polyshape for the region
    regionShape = polyshape();
    for idx = regionIndices{r}
        regionShape = union(regionShape, shape(idx));
    end
    regionArea = area(regionShape); % Calculate area of the unioned region
    areaData{end+1, 1} = regionArea; % Store area value
    areaData{end, 2} = regionNames{r}; % Store region name
end

% Calculate the total area of the defined regions (SNE, GB, WGOM, EGOM)
totalRegionArea = sum([areaData{end-3:end, 1}]);

% Add two new columns for 'portion of total' and 'portion of region'
for i = 1:size(areaData, 1)
    areaData{i, 3} = areaData{i, 1} / totalRegionArea; % Portion of total
    areaData{i, 4} = NaN; % Initialize 'portion of region' with NaN
end
% Extract the third column as a numeric array and then sum it
sumValues = sum(cell2mat(areaData(end-3:end, 3)));

% Calculate 'portion of region' for each Strata
for r = 1:length(regionNames)
    regionArea = areaData{end-length(regionNames)+r, 1}; % Area of the current region
    for idx = regionIndices{r}
        strataIndex = find(strcmp(areaData(:,2), ['Strata_', num2str(idx)]));
        if ~isempty(strataIndex)
            areaData{strataIndex, 4} = areaData{strataIndex, 1} / regionArea; % Calculate portion of region
        end
    end
end

% Update 'portion of region' for regions to NaN, as they don't belong to a larger region
for r = 1:length(regionNames)
    regionIndex = find(strcmp(areaData(:,2), regionNames{r}));
    areaData{regionIndex, 4} = NaN; % Regions do not have a 'portion of region'
end

% Convert areaData to a table and adjust column names to include new calculations
areaTable = cell2table(areaData, 'VariableNames', {'Area', 'Name', 'PortionOfTotal', 'PortionOfRegion'});

% Save the table as a CSV file
writetable(areaTable, 'strata_areas.csv');
