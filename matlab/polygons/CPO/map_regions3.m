
% Generate fiscm nml file for ensemble runs
%
% changed by John from prep 
%


clear all
clc
close all

% from Isabel honda
% I uploaded the strata polygons and a MATALB script to plot them to the Dropbox in a folder called NES_Strata (link). 
% These files were provided to me by Ji but were originally from Harvey Walsh at NOAA NEFSC.




addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))
%load '/Users/zhengchenzang/Desktop/Gbank/plot_script/map_station/data_files/GOM3_grid.mat'
fname='C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/gom3_gridinfo.nc';


x_gom3 = ncread(fname,'x');
y_gom3 = ncread(fname,'y');
h_gom3 = ncread(fname,'h');

lon_gom3 = ncread(fname,'lon');
lat_gom3 = ncread(fname,'lat');

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/xy_coastline.mat'

%load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/StandardStaDomain.dat' % domain bry



WB_north = [
    931570, 27480;
    929360, 20589.2;
    925540, 14560.5;
    920540, 10481;
    916260, 7420.07;
    910304, 7391.62
];


 [wbn(:,1),wbn(:,2)] = sp_proj('1802','inverse',WB_north(:,1),WB_north(:,2),'m')


%load 'SBNMS.csv'
load 'SBNMS_40m_latlon.csv'
load 'midcoast.csv'
load 'WB_Polygon.txt'
load 'CB_latlon.csv'
load 'MB_latlon.csv' %  ?
load 'NH_latlon.csv'

load WB_deep_latlon.csv
load WB_deep_sp.csv

load GSC.txt % great south channel - poorly defined
load MAB.txt % mid atlantic bight - poorly defined
load NES.txt % Northeast shelf - cape cod to nyc - poorly defined

load GOM_Polygon.txt


load NJB.csv
load NYB.csv
load GSC.csv
load GB.csv
load WGOM.csv



SBNMS = SBNMS_40m_latlon;

%[StandardStaX,StandardStaY] = sp_proj('1802','forward',SBNMS(:,1),SBNMS(:,2),'m');
[dmcx,dmcy] = sp_proj('1802','forward',-69.50,43.75,'m');
[midx,midy] = sp_proj('1802','forward',midcoast(:,1),midcoast(:,2),'m');
[wbx,wby] = sp_proj('1802','forward',WB_Polygon(:,1),WB_Polygon(:,2),'m');
[cbx,cby] = sp_proj('1802','forward',CB_latlon(:,1),CB_latlon(:,2),'m'); % 
[mbx,mby] = sp_proj('1802','forward',MB_latlon(:,1),MB_latlon(:,2),'m');
[nhx,nhy] = sp_proj('1802','forward',NH_latlon(:,1),NH_latlon(:,2),'m');
[nybx,nyby] = sp_proj('1802','forward',NYB_latlon(:,1),NYB_latlon(:,2),'m');
[sbx,sby] = sp_proj('1802','forward',SBNMS_40m_latlon(:,1),SBNMS_40m_latlon(:,2),'m');
[gomx,gomy] = sp_proj('1802','forward',GOM_Polygon(:,1),GOM_Polygon(:,2),'m');



[gscx,gscy] = sp_proj('1802','forward',GSC(:,1),GSC(:,2),'m');
[ngbx,ngby] = sp_proj('1802','forward',NGB(:,1),NGB(:,2),'m');
[sgbx,sgby] = sp_proj('1802','forward',SGB(:,1),SGB(:,2),'m');
[nesx,nesy] = sp_proj('1802','forward',NES(:,1),NES(:,2),'m');
[mabx,maby] = sp_proj('1802','forward',MAB(:,1),MAB(:,2),'m');




figure
scatter(x_gom3,y_gom3,5,h_gom3,'.')
caxis([0 1000])
colormap jet(22)
colorbar
hold on
plot(x_coastline,y_coastline,'k-','LineWidth',1)
plot(gscx,gscy,'r:','linewidth',2)
plot(ngbx,ngby,'c:','linewidth',2)
plot(sgbx,sgby,'c:','linewidth',2)
plot(nesx,nesy,'g:','linewidth',2)
plot(mabx,maby,'g:','linewidth',2)
plot(wbx,wby,'y:','linewidth',2)
plot(sbx,sby,'r:','linewidth',2)
plot(WB_north(:,1),WB_north(:,2),'r:','linewidth',2)
%plot(gomx,gomy,'y:','linewidth',2)


