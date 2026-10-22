restoredefaultpath;                      % Reset to default paths
rehash toolboxcache;                     % Refresh toolbox cache
cd('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/experiments');  % Change directory

% Generate fiscm nml file for ensemble runs
%
% changed by John from prep
%

clear all
clc
close all

addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

fname='C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/gom3_gridinfo.nc';

x_gom3 = ncread(fname,'x');
y_gom3 = ncread(fname,'y');
h_gom3 = ncread(fname,'h');

lon_gom3 = ncread(fname,'lon');
lat_gom3 = ncread(fname,'lat');

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/xy_coastline.mat'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_150_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_sp.csv'

GMB_x = GMB_200_sp(:,1);
GMB_y = GMB_200_sp(:,2);

GMB150_x = GMB_150_sp(:,1);
GMB150_y = GMB_150_sp(:,2);

StandardStaX = GMB_x;
StandardStaY = GMB_y;

% find the water depth in your subdomain
ind4Depth = isPointInPolygon([x_gom3,y_gom3],[StandardStaX,StandardStaY]);
h_subdomain = h_gom3(ind4Depth);
h_subdomain_mean = mean(h_subdomain);

%199.8334
%hist(h_subdomain)

%% create a box domain containing triangle domain

box_min_x = floor(min(StandardStaX)/1000)*1000;
box_max_x = ceil(max(StandardStaX)/1000)*1000;
box_min_y = floor(min(StandardStaY)/1000)*1000;
box_max_y = ceil(max(StandardStaY)/1000)*1000;

% #CT if I increase the spacing I reduce the number of particles
XY_incr = 300; % 300 m spacing for individuals

box_x = box_min_x : XY_incr : box_max_x;
box_y = box_min_y : XY_incr : box_max_y;

n_box_x = length(box_x);
n_box_y = length(box_y);

[BOX_X, BOX_Y] = meshgrid(box_x,box_y);

X_box = reshape(BOX_X,[n_box_x*n_box_y,1]);
Y_box = reshape(BOX_Y,[n_box_x*n_box_y,1]);

% determine if points are within domain
isInJB = isPointInPolygon([X_box,Y_box],[StandardStaX,StandardStaY]);
sum(isInJB)

% x-y locations for individuals
X_indv = X_box(isInJB == 1);
Y_indv = Y_box(isInJB == 1);

%% Plot

figure

plot(x_gom3,y_gom3,'b.','Markersize',1)
hold on

plot(x_coastline,y_coastline,'k-','LineWidth',1)

% GMB_150 polygon shaded green
patch(GMB150_x,...
      GMB150_y,...
      [0 0.8 0],...
      'FaceAlpha',0.25,...
      'EdgeColor',[0 0.5 0],...
      'LineWidth',2)

% GMB_200 outline
plot(StandardStaX,StandardStaY,'c-','LineWidth',2)

% Particle release locations
plot(X_indv,Y_indv,'r.','Markersize',0.5)

axis equal

% Zoom limits
xlim([890000 1400000])
ylim([-150000 370000])
%xlim([1120200 1488170])
%ylim([42270.2 376110])





xlabel('X (m)')
ylabel('Y (m)')
title('GMB 200 Domain with GMB 150 Shaded Polygon')

movegui('center');