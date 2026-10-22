
%
clear all
clc
close all
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))


%load '/Users/zhengchenzang/Desktop/Gbank/plot_script/map_station/data_files/GOM3_grid.mat'
fname='C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/gom3_gridinfo.nc';
year=2016;
yearstr=num2str(year);
x_gom3 = ncread(fname,'x');
y_gom3 = ncread(fname,'y');
h_gom3 = ncread(fname,'h');
path = ncread(fname,'pathlength');

lon_gom3 = ncread(fname,'lon');
lat_gom3 = ncread(fname,'lat');

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/xy_coastline.mat'

%load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/StandardStaDomain.dat' % domain bry
figure
scatter(x_gom3,y_gom3,5,h_gom3,'.')
caxis([0 300])
colormap jet(22)
colorbar
hold on
plot(x_coastline,y_coastline,'k-','LineWidth',1)


Browns_lon = [-65.36,-65.36,-64.8];
Browns_lat = [41,43.5, 44.8];
[Browns_x,Browns_y] = sp_proj('1802','forward',Browns_lon,Browns_lat,'m');
plot(Browns_x,Browns_y, 'k-','LineWidth',1)
scatter(Browns_x,Browns_y,'black','filled','diamond')

Georges_box =[1291800,-35010.8;
1258620,-116020;
1007930,-126320;
1034200,-12450;
1055090,10350.6;
1129000,35990.1;
1180630,57231.6;
1291800,-35010.8];


plot(Georges_box(:,1),Georges_box(:,2),'k-')

StandardStaX=Georges_box(:,1);
StandardStaY=Georges_box(:,2);

% Find points within the polygon
inPolygon = inpolygon(x_gom3, y_gom3, StandardStaX, StandardStaY);

% Get the x, y, and h values for points inside the polygon
x_inside = x_gom3(inPolygon);
y_inside = y_gom3(inPolygon);
h_inside = h_gom3(inPolygon);

mean(h_inside)
hist(h_inside)

% Filter the coordinates where h_inside >= 40
filterIdx = h_inside > 250;
x_filtered = x_inside(filterIdx);
y_filtered = y_inside(filterIdx);

% Convert the filtered coordinates to double
x_filtered = double(x_filtered);
y_filtered = double(y_filtered);

% Find the boundary of the filtered points
S = 0.5; % Shrink factor; adjust as needed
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
legend('Depth Coordinates', 'SBNMS', '40 m or less', 'Stellwagen Bank');
axis equal;  % This ensures equal data unit lengths along each axis direction

ax = gca;  % Get the current axes handle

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
filename = 'GeorgesNEC_deep_sp.csv';
writematrix(data_to_save, filename);



[lon_polygon, lat_polygon] = sp_proj('1802', 'inverse', x_polygon, y_polygon, 'm');

% Concatenate the two columns of converted coordinates
latlon_data = [lon_polygon, lat_polygon];

% Save to CSV file
filename_latlon = 'GeorgesNEC_deep_latlon.csv';
writematrix(latlon_data, filename_latlon);




