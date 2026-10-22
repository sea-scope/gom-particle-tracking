% Clear environment
clearvars; clc; close all;

% Add necessary paths
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

% Load grid data
fname = 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/gom3_gridinfo.nc';

x_gom3 = ncread(fname, 'x');
y_gom3 = ncread(fname, 'y');
h_gom3 = ncread(fname, 'h'); % Bathymetry (depth)
lon_gom3 = ncread(fname, 'lon');
lat_gom3 = ncread(fname, 'lat');

% Load coastline data
load('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/xy_coastline.mat')

%% Generate Ellipse

% Given bounding coordinates
lat1 = 44.575; lon1 = -66.525; % SW corner
lat2 = 44.725; lon2 = -66.375; % NW corner

% Compute ellipse center
lat_c = mean([lat1, lat2]);
lon_c = mean([lon1, lon2]);

% Compute semi-major axis (actual distance)
a_km = distance('gc', lat1, lon1, lat2, lon2) / 2;

% Semi-minor axis (4 km total width)
b_km = 4 / 2;

% Convert km to degrees
km_per_deg_lat = 111; 
km_per_deg_lon = 85; % Approximate at 44.65°N
b_lat = b_km / km_per_deg_lat; % Convert km to degrees latitude
b_lon = b_km / km_per_deg_lon; % Convert km to degrees longitude

% Compute rotation angle
theta = atan2d(lat2 - lat1, lon2 - lon1);

% Generate ellipse points
t = linspace(0, 2*pi, 100);
X = (a_km / km_per_deg_lat) * cos(t); % Major axis in latitude degrees
Y = (b_km / km_per_deg_lon) * sin(t); % Minor axis in longitude degrees

% Rotate ellipse
R = [cosd(theta), -sind(theta); sind(theta), cosd(theta)];
rotated_coords = R * [X; Y];

% Shift to center
lat_ellipse = lat_c + rotated_coords(1, :);
lon_ellipse = lon_c + rotated_coords(2, :);


data_to_save = [lon_ellipse', lat_ellipse'];

% Save to CSV file
filename = 'BoF_ellipse.csv';
writematrix(data_to_save, filename);

% Compute the enclosed area
A_km2 = areaint(lat_ellipse, lon_ellipse, referenceEllipsoid('wgs84')) / 1e6;
fprintf('Computed Ellipse Area: %.2f km^2\n', A_km2);



% Convert ellipse to projected coordinates
[GMB_x, GMB_y] = sp_proj('1802', 'forward', lon_ellipse, lat_ellipse, 'm');

%% Find Mean Depth Within Ellipse

% Find depth points inside the polygon
inPolygonMask = isPointInPolygon([x_gom3, y_gom3], [GMB_x, GMB_y]);

% Extract depths inside the ellipse
h_subdomain = h_gom3(inPolygonMask);
if isempty(h_subdomain)
    warning('No depth values found inside the ellipse. Check projection and grid alignment.');
else
    h_subdomain_mean = mean(h_subdomain, 'omitnan'); % Avoid NaN errors
    fprintf('Mean Water Depth in Subdomain: %.2f m\n', h_subdomain_mean);
end

%% Generate Points Filling the Ellipse

% Define bounding box for grid
Xmin = ceil(min(GMB_x)/1000) * 1000;
Xmax = floor(max(GMB_x)/1000) * 1000;
Ymin = ceil(min(GMB_y)/1000) * 1000;
Ymax = floor(max(GMB_y)/1000) * 1000;

% Define grid resolution
XY_incr = 150; % 150 m spacing

% Generate mesh grid
[XP, YP] = meshgrid(Xmin:XY_incr:Xmax, Ymin:XY_incr:Ymax);

% Check if grid points are within the ellipse polygon
isInEllipse = isPointInPolygon([XP(:), YP(:)], [GMB_x, GMB_y]);
IndSW = find(isInEllipse == 1);

% If the polygon is not filling properly, check coordinate system issues
if isempty(IndSW)
    warning('No points detected inside the ellipse polygon. Check coordinate system alignment.');
end

%% Plot Results

figure; hold on; grid on;

% Plot bathymetry
scatter(x_gom3, y_gom3, 5, h_gom3, '.');
caxis([0 1000]); colormap jet(22); colorbar;

% Plot coastline
plot(x_coastline, y_coastline, 'k-', 'LineWidth', 1);

% Plot ellipse boundary
plot(GMB_x, GMB_y, 'b-', 'LineWidth', 2);

% Plot filled points inside ellipse
scatter(XP(IndSW), YP(IndSW), 10, 'r', 'filled');

xlabel('X (m)'); ylabel('Y (m)');
title('Ellipse and Depth Points');
axis equal;
hold off;

movegui('center');

