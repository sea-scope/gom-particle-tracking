%% this script is designed to create emsemble x and y of particle tracking simulation
clc;clear
year=2016;

eval(['tstart=datenum(',num2str(year),',01,01);tend=datenum(',num2str(year),',06,01);']);
backtrack_day=30;% the total model running date

eval(['x_',num2str(year),'0101_',num2str(year),'0601=[];y_',num2str(year),'0101_',num2str(year),'0601=[];'])
eval(['x_surface_',num2str(year),'0101_',num2str(year),'0601=[];y_surface_',num2str(year),'0101_',num2str(year),'0601=[];'])

for t=1:tend-tstart+1
time=datestr((tstart+t-1),'yyyymmdd');
%fname=['/Users/zhengchenzang/Documents/Project_Scallop/particle_tracking/',num2str(year),'/nobio_depth_keeping/standardsta_fit_',time,'/fiscm_group_001.nc'];
fname=['./fiscm_group_001.nc'];

x=ncread(fname,'x',[1,backtrack_day+1],[Inf,1]);
y=ncread(fname,'y',[1,backtrack_day+1],[Inf,1]);

x_surface=ncread(fname,'x',[1,backtrack_day+1],[length(x)/4,1]);% only 1/4 are released at surface see initial
y_surface=ncread(fname,'y',[1,backtrack_day+1],[length(y)/4,1]);% only 1/4 are released at surface see initial

eval(['x_',num2str(year),'0101_',num2str(year),'0601=[x_',num2str(year),'0101_',num2str(year),'0601;x];'])
eval(['y_',num2str(year),'0101_',num2str(year),'0601=[y_',num2str(year),'0101_',num2str(year),'0601;y];'])

eval(['x_surface_',num2str(year),'0101_',num2str(year),'0601=[x_surface_',num2str(year),'0101_',num2str(year),'0601;x_surface];'])
eval(['y_surface_',num2str(year),'0101_',num2str(year),'0601=[y_surface_',num2str(year),'0101_',num2str(year),'0601;y_surface];'])

end

eval(['save ensemble_',num2str(year),'0101_',num2str(year),'0601 x_',num2str(year),'0101_',num2str(year),'0601 y_',num2str(year),'0101_',num2str(year),'0601 x_surface_',num2str(year),'0101_',num2str(year),'0601 y_surface_',num2str(year),'0101_',num2str(year),'0601'])
