
clc; clear; close all;

%% Paths
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

%% Load EM strata and extract GOM boundaries
load EMstrata_v4.mat

% Visualize strata polygons
f = figure('Visible', 'on');
set(f, 'color', 'w', 'Units', 'inches', 'Position', [1 1 8 6]);
hold on;

for j = 14:47
    x = EMstrata_v4(j).x;
    y = EMstrata_v4(j).y;  

    if j > 13 && j <= 25 % SNE
        L(1) = fill(x, y, [0.7, 0.7, 0.3], 'EdgeColor', [0.8, 0.8, 0.4], 'LineWidth', 1.4);
    elseif j > 25 && j <= 32 % GB
        L(2) = fill(x, y, [0.5, 0.6, 0.4], 'EdgeColor',  [0.6, 0.7, 0.5], 'LineWidth', 1.4);
    elseif j > 32 % GOM
        L(3) = fill(x, y, [0.2, 0.5, 0.5], 'EdgeColor', [0.3, 0.6, 0.6], 'LineWidth', 1.4);
    end
end

for j = 14:47
    cx = EMstrata_v4(j).cx;
    cy = EMstrata_v4(j).cy;

    if j > 13 && j <= 25
        text(cx, cy, num2str(j), 'FontWeight', 'bold', 'Color', [0.99, 0.99, 0.55]);
    elseif j > 25 && j <= 32
        text(cx, cy, num2str(j), 'FontWeight', 'bold', 'Color', [0.77, 0.88, 0.66]);
    elseif j > 32
        text(cx, cy, num2str(j), 'FontWeight', 'bold', 'Color', [0.44, 0.77, 0.77]);
    end
end

legend(L, {'Southern New England','Georges Bank','Gulf of Maine'}, 'Location', 'northwest');
title('EM Strata Polygons');
axis equal;

%% Build GOM polygon from strata
gom_x = [];
gom_y = [];

for j = 33:47
    gom_x = [gom_x; EMstrata_v4(j).x(:); NaN];
    gom_y = [gom_y; EMstrata_v4(j).y(:); NaN];
end

[StandardStaX, StandardStaY] = sp_proj('1802', 'forward', gom_x, gom_y, 'm');

%% Load FVCOM grid and coastline
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GOM3_grid.mat';
fname = 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/gom3_gridinfo.nc';
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/xy_coastline.mat'

x_gom3 = ncread(fname,'x');
y_gom3 = ncread(fname,'y');
h_gom3 = ncread(fname,'h');
lon_gom3 = ncread(fname,'lon');
lat_gom3 = ncread(fname,'lat');

%% Select FVCOM points in GOM polygon
inPolygon = inpolygon(x_gom3, y_gom3, StandardStaX, StandardStaY);
x_inside = x_gom3(inPolygon);
y_inside = y_gom3(inPolygon);
h_inside = h_gom3(inPolygon);

fprintf('Mean depth of GOM polygon points: %.2f m\n', mean(h_inside));

%% Filter for deep water only
filterIdx = h_inside > 80;
x_filtered = double(x_inside(filterIdx));
y_filtered = double(y_inside(filterIdx));

%% Create a boundary around deep GOM region
S = 0.75;
k = boundary(x_filtered, y_filtered, S);
x_polygon = x_filtered(k);
y_polygon = y_filtered(k);

%% Plot for confirmation
figure;
plot(x_gom3, y_gom3, 'b.'); hold on;
fill(StandardStaX, StandardStaY, 'g', 'FaceAlpha', 0.3); % Original GOM strata
plot(x_filtered, y_filtered, 'ro'); % Deep water points
plot(x_polygon, y_polygon, 'k-', 'LineWidth', 1.5); % Final polygon
plot(x_coastline, y_coastline, 'k-', 'LineWidth', 1)


% Project the point to FVCOM x/y
[pt_x, pt_y] = sp_proj('1802', 'forward', -69.5117, 43.7448, 'm');

% Plot the point
plot(pt_x, pt_y, 'kp', 'MarkerSize', 10, 'MarkerFaceColor', 'y');
text(pt_x + 1000, pt_y + 1000, 'CMTS', 'FontSize', 10, 'Color', 'k');



legend('FVCOM Grid', 'GOM Polygon', '>50 m Depth', 'Boundary', 'Coastline');
title('Subdomain for FISCM Ensemble');
axis equal;
movegui('center');

%% Optional save

[lon_polygon, lat_polygon] = sp_proj('1802', 'inverse', x_polygon, y_polygon, 'm');

% Concatenate the two columns of converted coordinates
latlon_data = [lon_polygon, lat_polygon];

% Save to CSV file
filename_latlon = 'GoM80.csv';
writematrix(latlon_data, filename_latlon);
