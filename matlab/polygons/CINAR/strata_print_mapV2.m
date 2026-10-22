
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

% Define the coordinates for each point
WBTS = [-69.8616, 42.8627];
CMTS = [-69.50383333, 43.7495];
F22 = [-70.6176667, 42.4798333];
F29 = [-70.29, 42.1166667];
B01 = [-70.4265, 43.1795];
I01 = [-68.1128, 44.1032];
E01 = [-69.356, 43.7150];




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
    elseif ismember(j, [33, 34, 35, 36, 37, 40, 41]) % WGOM
    L(3) = fill(x, y, [0.2, 0.5, 0.5], 'EdgeColor', [0.3, 0.6, 0.6], 'LineWidth', 1.4); % teal
    elseif ismember(j, [38, 39, 42, 43, 44, 45, 46, 47]) % EGOM
        L(4) = fill(x, y, [0.1, 0.6, 0.7], 'EdgeColor', [0.2, 0.7, 0.8], 'LineWidth', 1.4); % teal

    end
end


    
42:47

% Additional fills
L(5) = fill(SBNMS_40m_latlon(:,1), SBNMS_40m_latlon(:,2), [0.3, 0.5, 0.7], 'EdgeColor', [0.4, 0.6, 0.8], 'LineWidth', .8); % blue
% 
% L(5) = fill(WBTS_box(:,1), WBTS_box(:,2), [0.4, 0.0, 0.4], 'EdgeColor', [0.6, 0.1, 0.6], 'LineWidth', .8); % cyan
% L(6) = fill(CMTS_box(:,1), CMTS_box(:,2), [0.4, 0.0, 0.4], 'EdgeColor', [0.6, 0.1, 0.6], 'LineWidth', .8); % cyan
% L(7) = fill(F29_box(:,1), F29_box(:,2), [0.4, 0.0, 0.4], 'EdgeColor', [0.6, 0.1, 0.6], 'LineWidth', .8); % cyan
% L(8) = fill(F22_box(:,1), F22_box(:,2), [0.4, 0.0, 0.4], 'EdgeColor', [0.6, 0.1, 0.6], 'LineWidth', .8); % cyan


% Plot each point with a unique marker and attractive, contrasting colors
L(6) = plot(WBTS(1), WBTS(2), 's', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0.6, 0.0, 0.6], 'MarkerSize', 8); % 
L(7) = plot(CMTS(1), CMTS(2), 'p', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0.6, 0.0, 0.6], 'MarkerSize', 10); % 
L(8) = plot(F22(1), F22(2), 'd', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'm' , 'MarkerSize', 6); % 
L(9) = plot(F29(1), F29(2), '^', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'm', 'MarkerSize', 6); % 

% L(10) = plot(B01(1), B01(2), 'o', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [1, 0.6, 0], 'MarkerSize', 6); % orange
% L(11) = plot(E01(1), E01(2), 'v', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0.6, 0.1, 0.1], 'MarkerSize', 6); % dark red
% L(12) = plot(I01(1), I01(2), 'h', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0.9, 0.3, 0.1], 'MarkerSize', 6); % reddish-orange

L(10) = plot(B01(1), B01(2), 'o', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [1, 0.843, 0], 'MarkerSize', 6, 'LineWidth', 1.5); % orange
L(11) = plot(E01(1), E01(2), 'v', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [1, 0.843, 0],  'MarkerSize', 6, 'LineWidth', 1.5); % dark red
L(12) = plot(I01(1), I01(2), 'h', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [1, 0.843, 0],  'MarkerSize', 6, 'LineWidth', 1.5); % reddish-orange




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
ss = {'Southern New England','Georges Bank','Western Gulf of Maine','Eastern Gulf of Maine','Stellwagen Bank', 'Wilkinson Basin Time Series','Central Maine Time Series','MWRA - F22 Time Series','MWRA - F29 Time Series','Buoy B01','Buoy E01','Buoy I01'};


legend(legendHandles, ss(1:end),'Location', 'northwest');

set(f, 'color', 'w', 'Units', 'inches', 'Position', [1 1 8 6]); % Set figure size to 8x6 inches
%set(f, 'color', 'w', 'Units', 'inches', 'Position', [1.3 1.1 7.8 8.2]); % Set figure size to 8x6 inches



filename = ['Strata_map.png'];

print(f, filename, '-dpng', '-r900');

filename = ['Strata_map.pdf'];

print(f, filename, '-dpdf', '-r600');





% Plot your data here
% plot(x, y); % Example plot command, replace with your actual plotting code
% 
% legend('off'); % Turn off the legend
% xlim([-72 -68]); % Set x limits
% ylim([41 44.5]); % Set y limits



