
% Generate fiscm nml file for ensemble runs
%
% changed by John from prep 
% JB_Polygon
clear all
clc
close all
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GOM3_grid.mat';


fname='C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/gom3_gridinfo.nc';

x_gom3 = ncread(fname,'x');
y_gom3 = ncread(fname,'y');
h_gom3 = ncread(fname,'h');

lon_gom3 = ncread(fname,'lon');
lat_gom3 = ncread(fname,'lat');

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/xy_coastline.mat'

%load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/StandardStaDomain.dat' % domain bry

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_poly.txt'

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Browns_line.txt'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Halifax_line.txt'

[StandardStaX,StandardStaY] = sp_proj('1802','forward',GMB_poly(:,1),GMB_poly(:,2),'m');
[Browns_x,Browns_y] = sp_proj('1802','forward',Browns_line(:,1),Browns_line(:,2),'m');
[Halifax_x,Halifax_y] = sp_proj('1802','forward',Halifax_line(:,1),Halifax_line(:,2),'m');

data = [
    1128490  200752;
    1133190  158130;
    1149070  115080;
    1201970  122040;
    1253840  231818;
    1215830  269262;
    1128490  200752
];

StandardStaX=data(:,1)
StandardStaY=data(:,2)

% Given coordinates
% StandardStaX = [...]; % Your values for StandardStaX
% StandardStaY = [...]; % Your values for StandardStaY
% x_gom3 = [...]; % Your values for x_gom3
% y_gom3 = [...]; % Your values for y_gom3
% h_gom3 = [...]; % Your values for h_gom3

% Find points within the polygon
inPolygon = inpolygon(x_gom3, y_gom3, StandardStaX, StandardStaY);

% Get the x, y, and h values for points inside the polygon
x_inside = x_gom3(inPolygon);
y_inside = y_gom3(inPolygon);
h_inside = h_gom3(inPolygon);

mean(h_inside)
hist(h_inside)

% Filter the coordinates where h_inside >= 40
filterIdx = h_inside > 150;
x_filtered = x_inside(filterIdx);
y_filtered = y_inside(filterIdx);


% Convert the filtered coordinates to double
x_filtered = double(x_filtered);
y_filtered = double(y_filtered);

%find this row and remove it
% Define condition to keep only x values >= 1146930
keep_idx = x_filtered >= 1146930;

% Apply the filter
x_filtered = x_filtered(keep_idx);
y_filtered = y_filtered(keep_idx);

% Find the boundary of the filtered points
S = .2; % Shrink factor; adjust as needed
k = boundary(x_filtered, y_filtered, S);

% Coordinates of the new polygon
x_polygon = x_filtered(k);
y_polygon = y_filtered(k);

% Plotting for visualization (optional)
figure;
plot(x_gom3, y_gom3, 'b.'); % Original points
hold on;
fill(StandardStaX, StandardStaY, 'g', 'FaceAlpha', 0.3); % Original polygon
plot(x_filtered, y_filtered, 'ro'); % Filtered points
plot(x_polygon, y_polygon, 'k-', 'LineWidth', 1.5); % New polygon
plot(x_coastline,y_coastline,'k-','LineWidth',1)
plot(Browns_x,Browns_y,'k-')
plot(Halifax_x,Halifax_y,'k-')

legend('Depth Coordinates', 'Jordan Basin', '200 m or more', 'polygon');
axis equal;  % This ensures equal data unit lengths along each axis direction

ax = gca;  % Get the current axes handle
movegui('center');



% Concatenate the two columns
data_to_save = [x_polygon, y_polygon];

% Save to CSV file
filename = 'GMB_150_sp.csv';
writematrix(data_to_save, filename);



[lon_polygon, lat_polygon] = sp_proj('1802', 'inverse', x_polygon, y_polygon, 'm');

% Concatenate the two columns of converted coordinates
latlon_data = [lon_polygon, lat_polygon];

% Save to CSV file
filename_latlon = 'GMB_150_latlon.csv';
writematrix(latlon_data, filename_latlon);



