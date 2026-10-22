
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
year=2016;
yearstr=num2str(year);
x_gom3 = ncread(fname,'x');
y_gom3 = ncread(fname,'y');
h_gom3 = ncread(fname,'h');

lon_gom3 = ncread(fname,'lon');
lat_gom3 = ncread(fname,'lat');

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/xy_coastline.mat'

%load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/StandardStaDomain.dat' % domain bry

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_Polygon.txt'

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Browns_line.txt'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Halifax_line.txt'



HC_Polygon = [
    -72.48, 39.69;
    -72.36, 39.63;
    -72.37, 39.48;
    -72.47, 39.53;
    -72.50, 39.66;
    -72.48, 39.69
];




[StandardStaX,StandardStaY] = sp_proj('1802','forward',HC_Polygon(:,1),HC_Polygon(:,2),'m');
[Browns_x,Browns_y] = sp_proj('1802','forward',Browns_line(:,1),Browns_line(:,2),'m');
[Halifax_x,Halifax_y] = sp_proj('1802','forward',Halifax_line(:,1),Halifax_line(:,2),'m');

[JBB_x,JBB_y]=sp_proj('1802','forward',-67.87,43.5,'m');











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
filterIdx = h_inside > 350;
x_filtered = x_inside(filterIdx);
y_filtered = y_inside(filterIdx);

% Convert the filtered coordinates to double
x_filtered = double(x_filtered);
y_filtered = double(y_filtered);

% Find the boundary of the filtered points
S = 0.75; % Shrink factor; adjust as needed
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
plot(JBB_x, JBB_y, '^', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', [0, 1, 1], 'MarkerSize', 6); % Cyan
legend('Depth Coordinates', 'Jordan Basin', '200 m or more', 'polygon');
axis equal;  % This ensures equal data unit lengths along each axis direction

ax = gca;  % Get the current axes handle
movegui('center');













% % Get the x and y ticks
% xTicks = ax.XTick;
% yTicks = ax.YTick;
% 
% % Convert xTicks to longitude using the lower yLim value as a constant
% [lonXTicks, ~] = sp_proj('1802', 'inverse', xTicks, repmat(yLim(1), size(xTicks)), 'm');
% 
% % Convert yTicks to latitude using the lower xLim value as a constant
% [~, latYTicks] = sp_proj('1802', 'inverse', repmat(xLim(1), size(yTicks)), yTicks, 'm');
% 
% % Set the tick labels to the converted values
% ax.XTickLabel = arrayfun(@(x) sprintf('%.2f', x), lonXTicks, 'UniformOutput', false);
% ax.YTickLabel = arrayfun(@(x) sprintf('%.2f', x), latYTicks, 'UniformOutput', false);
% 
% xlabel('Longitude');
% ylabel('Latitude');
% 


% Concatenate the two columns
data_to_save = [x_polygon, y_polygon];

% Save to CSV file
filename = 'HC_350_sp.csv';
writematrix(data_to_save, filename);



[lon_polygon, lat_polygon] = sp_proj('1802', 'inverse', x_polygon, y_polygon, 'm');

% Concatenate the two columns of converted coordinates
latlon_data = [lon_polygon, lat_polygon];

% Save to CSV file
filename_latlon = 'HC_250_latlon.csv';
writematrix(latlon_data, filename_latlon);




