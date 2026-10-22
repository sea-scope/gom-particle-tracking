
restoredefaultpath;                      % Reset to default paths
rehash toolboxcache;                     % Refresh toolbox cache
cd('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/experiments');  % Change directory


% Generate fiscm nml file for ensemble runs
%
% changed by John from prep
%
% Experiment GMB_gom4_superD_Forward_Jul (Oct 2026): the GoM4 twin of GMB_superD_Forward_Jul.
% Copied from Ensemble_gom4_GMB_D_Forward.m (the 2025 GoM4 Aug-Sep script, left unchanged).
% Settings are identical to the GoM3 Jul run (Ensemble_GMB_D_Forward.m as of 2026-09-30) apart
% from the FVCOM grid/forcing and the years. Two edits from the 2025 GoM4 script:
%   1. releases Jul 1 - Sep 30 (Month = 7:9; was 8:9)            -> 7 yr x 92 = 644 releases
%   2. inputs written straight into the experiment folder (Matlab_code/<EXP>/<EXP>/...), so
%      they can't overwrite or be overwritten by another ensemble script's no_bio_depth_keeping2016
%


clear all
clc
close all




addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))

%load '/Users/zhengchenzang/Desktop/Gbank/plot_script/map_station/data_files/gom4_grid.mat'
fname='C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/gom4_gridinfo.nc';


x_gom4 = ncread(fname,'x');
y_gom4 = ncread(fname,'y');
h_gom4 = ncread(fname,'h');

lon_gom4 = ncread(fname,'lon');
lat_gom4 = ncread(fname,'lat');

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/xy_coastline.mat'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GMB_200_latlon.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_sp.csv'


GMB_x = GMB_200_sp(:,1)
GMB_y = GMB_200_sp(:,2)

StandardStaX = GMB_x;
StandardStaY = GMB_y;

% find the water depth in your subdomain %
ind4Depth = isPointInPolygon([x_gom4,y_gom4],[StandardStaX,StandardStaY]);
h_subdomain=h_gom4(ind4Depth);
h_subdomain_mean=mean(h_subdomain);
%199.8334
%hist(h_subdomain)



%% creat a box domain containing  triangle domain

box_min_x = floor(min(StandardStaX)/1000)*1000;
box_max_x = ceil(max(StandardStaX)/1000)*1000;
box_min_y  = floor(min(StandardStaY)/1000)*1000;
box_max_y  = ceil(max(StandardStaY)/1000)*1000;


% #CT if I increase the spacing i reduce the number of particles
XY_incr = 300; % 200 m spacing for individuals
box_x = box_min_x : XY_incr : box_max_x;
box_y = box_min_y : XY_incr : box_max_y;

n_box_x = length(box_x);
n_box_y = length(box_y);

[BOX_X, BOX_Y] = meshgrid(box_x,box_y);
X_box = reshape(BOX_X,[n_box_x*n_box_y,1]);
Y_box = reshape(BOX_Y,[n_box_x*n_box_y,1]);

% determine if points are within  domain
isInJB = isPointInPolygon([X_box,Y_box],[StandardStaX,StandardStaY]);
sum(isInJB)




% x-y locations for WB individuals
X_indv = X_box(isInJB == 1);
Y_indv = Y_box(isInJB == 1);
% 
% % Use local coordinate
figure
plot(x_gom4,y_gom4,'b.','Markersize',1)
hold on
plot(x_coastline,y_coastline,'k-','LineWidth',1)
plot(StandardStaX,StandardStaY,'c-','linewidth',2)
plot(X_indv,Y_indv,'r.','Markersize',0.5)
axis equal
%%

movegui('center');








for year = 2016 : 2022
    

    yearstr=num2str(year);


NP = length(X_indv);

% define variables
Year       = year;
total_days = 60;   % total simulation days
deltaT     = 600; % physical time step in seconds
ireport    = 144;  %  interval (in time steps) for printing progress and status; e.g. 144 at a DT of 600 reports every day 
ngroups    = 1;
year_cycle = 0;
nfiles_in  = 7; % how many months

spherical  = 0;
sz_cor     = 1;
Dtop       = 10.0;  % 2/27/25 fiscm sink, this part only works when fix dep =1
Dbot       = 1.0;
fix_dep    = 1; % passive = 0; fix_depth = 1.
dvm_bio    = 0;
wind_type  = 0;
bio_fd     = 0; % food-dependency
n_extfile  = 0; % external satellite chlorophyll-a input file
%extfile_name =
dvmh_up    = 20.0; % boundary to surface and bottom
dvmh_dn     = 400.0; %diapause depth
bcond_type = 1; % 0 is absorbing and 1 non-absorbing 

Tnind      = NP; %times the number of depth layers that I am creating the runs for
space_dim  = 3;
group_name = 'C. finmarchicus';
hdiff_type = 0;
hdiff_const_val  = 10.0;
vdiff_type       = 0; %FVCOM driver contains this subroutine. 
vdiff_const_val  = 0.0;
vdiff_substeps   = 5;
intvl_bio        = 6;
biology          = 'F';
intvl_out        = ireport;
start_out        = 0.0;
nstate_ud        = 1;
ini_file         = 'test_ini.txt';

%
tic
for Month = 7 : 1 : 9
	if Month==11 | Month==9 | Month==6 | Month==4
		dend=30;
	else if Month==1 | Month==3 | Month==5 | Month==7 | Month==8 | Month==10 | Month==12
                dend=31;
	else if Month==2 & mod(Year,4)==0
                dend=29;
	else
		dend=28;
	end
	end
	end
    %for Day = dend : -1 : 1   
    for Day = 1:1:dend   
        
        Day
        
         Release_date = datenum(Year,Month,Day);
         
         beg_day = datenum(Year,Month,Day) - datenum(Year,1,1) +1;
         end_day = datenum(Year,Month,Day) - datenum(Year,1,1) +1 + total_days;
         mjd_offset = datenum(Year,1,1)-datenum(1858,11,17);
         
         if Month < 10
             MonthStr = ['0',num2str(Month)];
         else
             MonthStr = num2str(Month);
         end
         
         if Day < 10 
             DayStr = ['0',num2str(Day)]; 
         else
             DayStr = num2str(Day);
         end
         
         DateStr = [num2str(Year),MonthStr,DayStr];                 
         
         % for depth_keeping runs
         directory = ['C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/experiments/GMB_gom4_superD_Forward_Jul/GMB_gom4_superD_Forward_Jul/no_bio_depth_keeping',num2str(year),'/standardsta_fit_',DateStr];

         % for passive runs
      %   directory = ['/Users/fengzhixuan/Documents/GoM_Project_Postdoc/Initialization/Ensemble_files/JordanBasinFIT/passive/JB_fit_',DateStr];

        
         mkdir(directory)
         cd(directory)
         
   %copyfile('/Users/fengzhixuan/Documents/GoM_Project_Postdoc/Initialization/Ensemble_files/sbatch_gom4.sh',directory);
    %copyfile('C:/Users/camer/Desktop/Particle_Tracking/sbatch_fiscm_gom4.sh',directory); % i don't think this gets used
          %% unsure if using the correct sbatch fiscm file, this was copied from johns output folder
         % write nml file  
         nml_file = 'standard_sta_fit.nml';
         nml_file_ID = fopen(nml_file,'w');
         
         %fprintf(nml_file_ID,' %s %d\n',   '       =',);
         %fprintf(nml_file_ID,' %s %8.2f\n', '      =',);
         %fprintf(nml_file_ID,' %s \n',);
         fprintf(nml_file_ID,'%s\n','&NML_FISCM');
         %fprintf(nml_file_ID,' %s %d %s\n','year          = ',year,',');
         fprintf(nml_file_ID,' %s %6.2f %s\n','beg_time_days = ',beg_day,',');
         fprintf(nml_file_ID,' %s %6.2f %s\n','end_time_days = ',end_day,',');
         fprintf(nml_file_ID,' %s %d %s\n'   ,'mjd_offset    = ',mjd_offset,',');
         fprintf(nml_file_ID,' %s %6.2f %s\n','deltaT        =',deltaT,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'ireport       =',ireport,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'ngroups       =',ngroups,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'year_cycle    =',year_cycle,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'nfiles_in     =',nfiles_in,',');
	forcname1=['forcing_file   =  ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'06.nc'','];
        forcname2=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'07.nc'','];
        forcname3=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'08.nc'','];
         forcname4=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'09.nc'','];
         forcname5=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'10.nc'','];
         forcname6=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'11.nc'','];
         forcname7=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'12.nc'','];
         fprintf(nml_file_ID,' %s',    forcname1);
         fprintf(nml_file_ID,' %s',    forcname2);
         fprintf(nml_file_ID,' %s',    forcname3);
         fprintf(nml_file_ID,' %s',    forcname4);
         fprintf(nml_file_ID,' %s',    forcname5);
         fprintf(nml_file_ID,' %s',    forcname6);
         fprintf(nml_file_ID,' %s\n',    forcname7);
         fprintf(nml_file_ID,' %s %d %s\n',   'spherical     =',spherical,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'sz_cor        =',sz_cor,',');
         fprintf(nml_file_ID,' %s %6.2f %s\n','Dtop          =',Dtop,',');
         fprintf(nml_file_ID,' %s %6.2f %s\n','Dbot          =',Dbot,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'fix_dep       =',fix_dep,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'dvm_bio       =',dvm_bio,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'wind_type     =',wind_type,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'bio_fd        =',bio_fd,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'n_extfile      =',n_extfile,',');
         fprintf(nml_file_ID,' %s \n',     'extfile_name  = '''', ');
                 
         fprintf(nml_file_ID,' %s %6.2f %s\n','dvmh_up       =',dvmh_up,',');
         fprintf(nml_file_ID,' %s %6.2f %s\n','dvmh_dn       =',dvmh_dn,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'bcond_type    =',bcond_type,',');
         fprintf(nml_file_ID,' %s \n\n',      '/');
         
         fprintf(nml_file_ID,'%s\n','&NML_GROUP');
         fprintf(nml_file_ID,' %s %d %s\n',    'Tnind        =',Tnind,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'space_dim    =',space_dim,',');
         fprintf(nml_file_ID,' %s\n',       'group_name   = ''C. finmarchicus'',');
         fprintf(nml_file_ID,' %s %d %s\n',    'hdiff_type   =',hdiff_type,',');
         fprintf(nml_file_ID,' %s %8.2f %s\n', 'hdiff_const_val=',hdiff_const_val,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'vdiff_type   =',vdiff_type,',');
         fprintf(nml_file_ID,' %s %8.2f %s\n', 'vdiff_const_val=',vdiff_const_val,',');
         fprintf(nml_file_ID,' %s %8.2f %s\n', 'vdiff_substeps=',vdiff_substeps,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'intvl_bio     =',intvl_bio,',');
         fprintf(nml_file_ID,' %s \n',      'biology       =',biology,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'intvl_out     =',intvl_out,',');
         fprintf(nml_file_ID,' %s %8.2f %s\n', 'start_out     =',start_out,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'nstate_ud     =',nstate_ud,',');
         fprintf(nml_file_ID,' %s\n',       ['ini_file     = ''',ini_file,''',']);
         fprintf(nml_file_ID,' %s \n\n',      '/');
      
         % define copepod initial age
         fprintf(nml_file_ID,'%s\n','&NML_STATEVAR');
         fprintf(nml_file_ID,' %s \n',      'state_varname     = ''PASD'', ');
         fprintf(nml_file_ID,' %s \n',      'state_longname    = ''Model Currency'', ');
         fprintf(nml_file_ID,' %s \n',      'state_units       = ''-'', ');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_netcdf_out  =',1,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_vartype     =',2,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_initval_int =',1,',');
         fprintf(nml_file_ID,' %s %8.2f %s\n', 'state_initval_flt =',1.0,',');
         fprintf(nml_file_ID,' %s \n',      'state_from_ext_var= ''NONE'', ');
         fprintf(nml_file_ID,' %s \n\n',      '/');
         
         % define copepod initial temperature
         fprintf(nml_file_ID,'%s\n','&NML_STATEVAR');
         fprintf(nml_file_ID,' %s \n',      'state_varname     = ''T'', ');
         fprintf(nml_file_ID,' %s \n',      'state_longname    = ''temperature'', ');
         fprintf(nml_file_ID,' %s \n',      'state_units       = ''C'', ');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_netcdf_out  =',1,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_vartype     =',2,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_initval_int =',0,',');
         fprintf(nml_file_ID,' %s %8.2f %s\n', 'state_initval_flt =',0.0,',');
         fprintf(nml_file_ID,' %s \n',      'state_from_ext_var= ''temp'', ');
         fprintf(nml_file_ID,' %s \n\n',      '/');
         
         % define copepod initial stage
         fprintf(nml_file_ID,'%s\n','&NML_STATEVAR');
         fprintf(nml_file_ID,' %s \n',      'state_varname = ''stage'', ');
         fprintf(nml_file_ID,' %s \n',      'state_longname= ''morphological stage'', ');
         fprintf(nml_file_ID,' %s \n',      'state_units   = ''-'', ');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_netcdf_out=',1,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_vartype    =',1,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_initval_int=',1,',');
         fprintf(nml_file_ID,' %s %8.2f %s\n', 'state_initval_flt=',1.0,',');
         fprintf(nml_file_ID,' %s \n',      'state_from_ext_var= ''NONE'', ');
         fprintf(nml_file_ID,' %s \n\n',      '/');
         
         % define copepod initial diapause status
         fprintf(nml_file_ID,'%s\n','&NML_STATEVAR');
         fprintf(nml_file_ID,' %s \n',      'state_varname     = ''diapause'', ');
         fprintf(nml_file_ID,' %s \n',      'state_longname    = ''diapause flag'', ');
         fprintf(nml_file_ID,' %s \n',      'state_units       = ''-'' ');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_netcdf_out  =',1,',');
         fprintf(nml_file_ID,' %s %d %s\n',    'state_vartype     =',1,',');
         fprintf(nml_file_ID,' %s %d %s\n', 'state_initval_int =',1,',');
         fprintf(nml_file_ID,' %s %8.2f %s\n', 'state_initval_flt =',1.0,',');
         fprintf(nml_file_ID,' %s \n',      'state_from_ext_var= ''NONE'', ');   
         fprintf(nml_file_ID,' %s \n\n',      '/');
         
         % define copepod initial chlorophylll food
         fprintf(nml_file_ID,'%s\n','&NML_STATEVAR');
         fprintf(nml_file_ID,' %s \n',      'state_varname     = ''CHL_2DIM'', ');
         fprintf(nml_file_ID,' %s \n',      'state_longname    = ''chlorophyll'', ');
         fprintf(nml_file_ID,' %s \n',      'state_units       = ''mg-chl m-3'', ');
         fprintf(nml_file_ID,' %s %d %s \n',    'state_netcdf_out  =',1,',');
         fprintf(nml_file_ID,' %s %d %s \n',    'state_vartype     =',2,',');
         fprintf(nml_file_ID,' %s %d %s \n', 'state_initval_int =',1,',');
         fprintf(nml_file_ID,' %s %8.2f %s\n', 'state_initval_flt =',1.0,',');
         fprintf(nml_file_ID,' %s \n',      'state_from_ext_var= ''chl_ext'', ');
         fprintf(nml_file_ID,' %s \n\n',      '/');
         
         % define life stage development parameters
         fprintf(nml_file_ID,'%s\n','&NML_COPEPOD');
         fprintf(nml_file_ID,' %s \n','BEL_ALPHA = 9.11,');
         fprintf(nml_file_ID,' %s \n','BEL_A = 595 388 581 1387 759 716 841 966 1137 1428 2166 4083,');
         fprintf(nml_file_ID,' %s \n','PC0 = 0.8,');
         fprintf(nml_file_ID,' %s \n\n',      '/');
       
        % write initialization file
         fileID   = fopen(ini_file,'w');
         init_dat = nan(Tnind,5);
         fprintf(fileID,'%6u\n',Tnind);

  %for m = 0 : 1: 3
  for m = 0     
      for n = 1 : NP
    
        init_dat(m*NP+n,1) = m*NP+n; % particle #
        init_dat(m*NP+n,2) = X_indv(n);
        init_dat(m*NP+n,3) = Y_indv(n);
%       init_dat(m*NP+n,4) = m*50;  %  depths of 0, 50, 100, 150 m
        init_dat(m*NP+n,4) = 400;  %  Surface depth of 1 m, 15 m, or 50m  
% Baumgartner and Mate 2003 , median dive depth 119.9
        init_dat(m*NP+n,5) = 0.0; % release time in hours
   
        fprintf(fileID,'%6u %10.2f %10.2f %10.2f %10.2f\n',init_dat(m*NP+n,:));
      end
  end


    end
end
toc



% Close all open files
openFids = fopen('all');
for k = 1:length(openFids)
    fclose(openFids(k));
end

cd 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/experiments'

end

%scp -r GMB_back cameron.thompson@poseidon.whoi.edu:/vortexfs1/scratch/cameron.thompson/
