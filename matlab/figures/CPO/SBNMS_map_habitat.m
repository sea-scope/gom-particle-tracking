%% extract rgb from image to define habitat, doesnt work because i couldn't align the coordinates correctly
%
clear all
clc
close all
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GOM3_grid.mat';


fname='C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/gom3_gridinfo.nc';
year=2016;
yearstr=num2str(year);
x_gom3 = ncread(fname,'x');
y_gom3 = ncread(fname,'y');
h_gom3 = ncread(fname,'h');

lon_gom3 = ncread(fname,'lon');
lat_gom3 = ncread(fname,'lat');

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/xy_coastline.mat'

%load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/StandardStaDomain.dat' % domain bry

load 'SBNMS.csv'
[StandardStaX,StandardStaY] = sp_proj('1802','forward',SBNMS(:,1),SBNMS(:,2),'m');

img = imread('C:/Users/camer/Desktop/vast_local/SBNMS_map.jpg');


% --- Georeferencing ---

% Known real-world coordinates
lat1 = 42;  % Bottom-left latitude (replace ... with actual value)
lon1 = -71.16666667;  % Bottom-left longitude
lat2 = 42.83333333;  % Top-right latitude
lon2 = -70;  % Top-right longitude

% lat1 = -3.15E+05;  % Bottom-left latitude (replace ... with actual value)
% lon1 = 8.15E+05;  % Bottom-left longitude
% lat2 = 9.14E+05;  % Top-right latitude
% lon2 = 485.1334;  % Top-right longitude



% Corresponding pixel positions in the image
xPixel1 = 107;  % e.g., 1 for the leftmost column
yPixel1 = 3746;  % e.g., end of the row dimension for the bottom row
xPixel2 = 3890;  % e.g., end of the column dimension for the rightmost column
yPixel2 = 100;  % e.g., 1 for the topmost row

% Compute conversion factors
latPerPixel = (lat2 - lat1) / (yPixel2 - yPixel1);
lonPerPixel = (lon2 - lon1) / (xPixel2 - xPixel1);

% --- Color Thresholding ---

% Define masks based on the given criteria
redMask = double(img(:,:,1)) <= 140;
blueMask = double(img(:,:,3)) <= 140;
greenMask = double(img(:,:,2)) >= 100;

% Combine masks
binaryMask = redMask & blueMask & greenMask;

% --- Coordinate Mapping ---

[yIdx, xIdx] = find(binaryMask);

% Convert pixel coordinates to real-world coordinates
latitudes = lat1 + (yPixel1 - yIdx) * latPerPixel;
longitudes = lon1 + (xIdx - xPixel1) * lonPerPixel;

% --- Filtering by Polygon ---

% Assuming [StandardStaX, StandardStaY] are your polygon coordinates
inPolygonMask = inpolygon(longitudes, latitudes, SBNMS(:,1), SBNMS(:,2));

% Filtered real-world coordinates inside the polygon and with desired color
filteredLatitudes = latitudes(inPolygonMask);
filteredLongitudes = longitudes(inPolygonMask);

% Now, 'filteredLatitudes' and 'filteredLongitudes' arrays contain the real-world coordinates of the desired pixels inside the polygon.


[greenX,greenY] = sp_proj('1802','forward',filteredLongitudes,filteredLatitudes,'m');

% Plotting for visualization (optional)
figure;
plot(x_gom3, y_gom3, 'b.'); % Original points
hold on;
fill(StandardStaX, StandardStaY, 'g', 'FaceAlpha', 0.3); % Original polygon
plot(greenX, greenY, 'ro'); % Filtered points



plot(x_polygon, y_polygon, 'k-', 'LineWidth', 1.5); % New polygon
legend('Grid Points', 'Original Polygon', 'Filtered Points', 'New Polygon');
hold off;













