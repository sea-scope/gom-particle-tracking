





addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

addpath(genpath('/vortexfs1/home/cameron.thompson/mydata'))
addpath(genpath('/vortexfs1/home/cameron.thompson/mytoolbox'))

addpath(genpath('/srv/jilab/cthompson/mydata'))
addpath(genpath('/srv/jilab/cthompson/mytoolbox'))

%load 'SBNMS.csv'
% load 'SBNMS_40m_latlon.csv'
% load 'midcoast.csv'
% load 'WB_Polygon.txt'
% load 'CB_latlon.csv'
% load 'MB_latlon.csv'
% load 'NH_latlon.csv'
% load 'NYB_latlon.csv'

load WB_deep_latlon.csv
load NJB.csv
load NYB.csv
load GSC.csv
load GSC_ct.csv
load GB.csv
load WGOM.csv
load EGOM.csv
load 'WB_Polygon.txt'

load 'GOM3_coast.mat'

load 'SBNMS_40m_latlon.csv'
load 'midcoast.csv'
load 'WB_Polygon.txt'
load 'CB_latlon.csv'
load 'MB_latlon.csv'
load 'NH_latlon.csv'
load 'NYB_latlon.csv'
load WB_deep_latlon.csv
load WB_deep_sp.csv


% 
% 
% EGOM
% WGOM
% NYB
% NJB
% GB
% GSC
% WB_polygon
% 

plot(GOM3_coast(:,1), GOM3_coast(:,2), '-', 'color', [0.2 0.2 0.2], 'linewidth', 2); hold on
plot(WB_deep_latlon(:,1), WB_deep_latlon(:,2), 'c:', 'linewidth', 2);
plot(NYB(:,1), NYB(:,2), 'b:', 'linewidth', 2);
plot(NJB(:,1), NJB(:,2), 'b:', 'linewidth', 2);
plot(GSC_ct(:,1), GSC_ct(:,2), 'b:', 'linewidth', 2);
plot(WGOM(:,1), WGOM(:,2), 'b:', 'linewidth', 2);
plot(EGOM(:,1), EGOM(:,2), 'b:', 'linewidth', 2);
plot(GB(:,1), GB(:,2), 'b:', 'linewidth', 2);
plot(WB_Polygon(:,1), WB_Polygon(:,2), 'b:', 'linewidth', 2);


