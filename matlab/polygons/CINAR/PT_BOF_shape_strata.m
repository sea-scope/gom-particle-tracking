%% code to generate images and account for particle location


clc;clear; close all;

% globally set to reduce computational load of figures
set(0, 'DefaultFigureRenderer', 'painters');

% if runnning localy use these paths
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))
% 
%addpath(genpath('C:\Users\camer\Desktop\Particle_Tracking\test\no_bio_depth_keeping2016'))

%on the server/vitrual machine, I'm not sure which actually works
%addpath(genpath('/vortexfs1/home/cameron.thompson/mydata'))
%addpath(genpath('/vortexfs1/home/cameron.thompson/mytoolbox'))

%addpath(genpath('/srv/jilab-rw/cthompson/mydata'))
%addpath(genpath('/srv/jilab-rw/cthompson/mytoolbox'))

%% files with polygons

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Browns_line.txt'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/Halifax_line.txt'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_deep_latlon.csv'
% load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/BoF_ellipse.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/BOF_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/WSS_broad.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/EGOM_broad.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/EGOM.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/WGOM.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GB.csv'


%% Need to include station and buoy locations
% halifax line
% brown's line
% Prince 5  Latitude:   44.9300     Longitude:   -66.8500
% Jordan Basin buoy  Lat: 43.5 Lon: -67.87
% NEC Buoy  Lat: 42.34 Lon: -65.9
% 



%% prepare shape object
[JB_x,JB_y] = sp_proj('1802','forward',JB_deep_latlon(:,1),JB_deep_latlon(:,2),'m');
[Browns_x,Browns_y] = sp_proj('1802','forward',Browns_line(:,1),Browns_line(:,2),'m');
[Halifax_x,Halifax_y] = sp_proj('1802','forward',Halifax_line(:,1),Halifax_line(:,2),'m');
[BOF_x,BOF_y] = sp_proj('1802','forward',BOF_latlon(:,1),BOF_latlon(:,2),'m');
[WSS_x,WSS_y] = sp_proj('1802','forward',WSS_broad(:,1),WSS_broad(:,2),'m');
[EGOM_x,EGOM_y] = sp_proj('1802','forward',EGOM_broad(:,1),EGOM_broad(:,2),'m');
[EGOMb_x,EGOMb_y] = sp_proj('1802','forward',EGOM(:,1),EGOM(:,2),'m');
[WGOM_x,WGOM_y] = sp_proj('1802','forward',WGOM(:,1),WGOM(:,2),'m');
[GB_x,GB_y] = sp_proj('1802','forward',GB(:,1),GB(:,2),'m');


shape(1)=polyshape(WSS_x,WSS_y);
shape(2)=polyshape(EGOM_x,EGOM_y);
shape(3)=polyshape(JB_x,JB_y);
shape(4)=polyshape(Browns_x,Browns_y);
shape(5)=polyshape(Halifax_x,Halifax_y);
shape(6)=polyshape(GeorgesNEC_deep_sp(:,1),GeorgesNEC_deep_sp(:,2));
shape(7)=polyshape(GMB_150_sp(:,1),GMB_150_sp(:,2));
shape(8)=polyshape(BOF_x,BOF_y);
shape(9)=polyshape(GB_x,GB_y);
shape(10)=polyshape(WGOM_x,WGOM_y);
shape(11)=polyshape(EGOMb_x,EGOMb_y);

% Order of preference (higher index gets subtracted from lower index)
order = [7, 3, 6, 8, 1, 2, 4, 5,9,10,11]; % GMB 150 -> JB -> Georges NEC -> BOF -> WSS -> EGOM -> Browns -> Halifax

% Initialize new shapes with first polygon
adjusted_shapes(1) = shape(order(1));

% Iteratively subtract higher-priority polygons from lower-priority ones
for i = 2:length(order)
    new_poly = shape(order(i));
    for j = 1:i-1
        new_poly = subtract(new_poly, adjusted_shapes(j));
    end
    adjusted_shapes(i) = new_poly;
end


load 'GOM3_coast.mat'

%Create a logical index where rows meet your criteria
rowsToRemove = GOM3_coast(:, 2) < 40 | GOM3_coast(:, 2) > 47;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

rowsToRemove = GOM3_coast(:, 1) < -71 | GOM3_coast(:, 1) > -60;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

[GOM3_coast_x,GOM3_coast_y] = sp_proj('1802','forward',GOM3_coast(:,1),GOM3_coast(:,2),'m');




% Plot results
figure;


hold on;


colors = lines(length(order));
for i = 1:length(order)
    plot(adjusted_shapes(i), 'FaceColor', colors(i,:), 'FaceAlpha', 0.5, 'EdgeColor', 'k');
end
legend({'GMB 150', 'JB', 'Georges NEC', 'BOF', 'WSS', 'EGOM', 'Browns', 'Halifax'}, 'Location', 'best');
axis equal;

% Plot coastlines

%plot(adjusted_shapes)
hold on
plot(GOM3_coast_x, GOM3_coast_y, '-', 'color', [0.2, 0.2, 0.2], 'linewidth', 1.5);


movegui('center');
hold off;
