%% this code is designed to plot particle tracking results (density; Fig.4 in Ji et al. 2017)
clc;clear
%%addpath('/Users/zhengchenzang/Desktop/Gbank/plot_script/map_station/data_files')
%%addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GOM3_coast.mat'
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))

tstart=datenum(2016,01,01); tend=datenum(2016,06,01);

load 'ensemble_20160101_20160601.mat'; % see create_ensemble_data.m

[Lon_surface, Lat_surface] = sp_proj('1802','inverse',x_surface_20160101_20160601,y_surface_20160101_20160601,'m'); % convert to lonlat

%NP    = 18224;  % number of particles

% Open the file for reading
fid = fopen('test_ini.txt', 'r');
% Check if the file was opened successfully
if fid == -1
    error('Failed to open the file.');
end
% Read the first line
firstLine = fgets(fid);
% Close the file
fclose(fid);
% Convert the first line to a number and assign to NP
NP = str2double(firstLine);


N = NP/4*(tend-tstart+1);% /4 because only 1/4 are released at the surface
NumThrd = 0;

dx = 1/20;
dy = 1/20; % 1/20 deg

Lon_axis = -74: dx :-63;
Lat_axis =  40: dy : 46;

[X_AXIS,Y_AXIS, XY_result] = density_xy(Lon_surface,Lat_surface,Lon_axis,Lat_axis);

XY_result(XY_result <= NumThrd) = nan;
  
  
  
load 'SBNMS_40m_latlon.csv'

SBNMS = SBNMS_40m_latlon;

[StandardStaX,StandardStaY] = sp_proj('1802','forward',SBNMS(:,1),SBNMS(:,2),'m');


plot(StandardStaX,StandardStaY,'c-','linewidth',2)



figure(1)
pcolor(X_AXIS,Y_AXIS,log10(XY_result/N));shading flat; hold on % 
plot(GOM3_coast(:,1),GOM3_coast(:,2),'-','color',[0.2 0.2 0.2]);hold on
scatter(-70.9445,41.147,30,'filled','MarkerFaceColor','k');hold on
plot(SBNMS(:,1),SBNMS(:,2),'k:','linewidth',1.5)
colormap jet
bar=colorbar
set(get(bar,'title'),'string','log_1_0(density)');
caxis([-5 -2])


