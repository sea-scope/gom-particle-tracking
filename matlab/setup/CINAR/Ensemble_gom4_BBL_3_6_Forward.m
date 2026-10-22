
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

%load '/Users/zhengchenzang/Desktop/Gbank/plot_script/map_station/data_files/gom4_grid.mat'
fname='C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/gom4_gridinfo.nc';


x_gom4 = ncread(fname,'x');
y_gom4 = ncread(fname,'y');
h_gom4 = ncread(fname,'h');

lon_gom4 = ncread(fname,'lon');
lat_gom4 = ncread(fname,'lat');

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/xy_coastline.mat'

load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/GeorgesNEC_deep_sp.csv'


BBL = [
    -65.48   43.25;
    -65.48   43.00;
    -65.4833 42.76;
    -65.4833 42.45;
    -65.5    42.1333;
    -65.51   42.00;
    -65.35   41.8667
];

[BBL_x,BBL_y] = sp_proj('1802','forward',BBL(:,1),BBL(:,2),'m');

StandardStaX = BBL_x(3:6);
StandardStaY = BBL_y(3:6);


% Set spacing in meters
spacing_m = 50;

% Compute cumulative Euclidean distance along the projected line
d = [0];
for i = 2:length(StandardStaX)
    dx = StandardStaX(i) - StandardStaX(i-1);
    dy = StandardStaY(i) - StandardStaY(i-1);
    d(end+1) = d(end) + sqrt(dx^2 + dy^2);
end

% Interpolate new points along the line at regular spacing
d_interp = 0:spacing_m:d(end);
x_interp = interp1(d, StandardStaX, d_interp);
y_interp = interp1(d, StandardStaY, d_interp);

% Particle positions
X_indv = x_interp(:);
Y_indv = y_interp(:);
n_particles = length(X_indv);


% Output results
fprintf('Number of particles: %d\n', n_particles);

% Plot everything
figure
plot(x_gom4, y_gom4, 'b.', 'Markersize', 1); hold on
plot(x_coastline, y_coastline, 'k-', 'LineWidth', 1)
plot(StandardStaX, StandardStaY, 'c-', 'linewidth', 2)
plot(X_indv, Y_indv, 'r.', 'Markersize', 4)
axis equal
title('Particle release points along standard line')
xlabel('X (m)'); ylabel('Y (m)');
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
Dtop       = 1.0;  % 2/27/25 fiscm sink, this part only works when fix dep =1
Dbot       = 5.0;
fix_dep    = 1; % passive = 0; fix_depth = 1.
dvm_bio    = 0;
wind_type  = 0;
bio_fd     = 0; % food-dependency
n_extfile  = 0; % external satellite chlorophyll-a input file
%extfile_name =
dvmh_up    = 20.0; % boundary to surface and bottom
dvmh_dn     = 15.0; %diapause depth % desired depth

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
for Month = 4 : 1 : 5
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
         directory = ['C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/experiments/no_bio_depth_keeping',num2str(year),'/standardsta_fit_',DateStr];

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
	forcname1=['forcing_file   =  ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'03.nc'','];
        forcname2=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'04.nc'','];
        forcname3=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'05.nc'','];
         forcname4=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'06.nc'','];
         forcname5=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'07.nc'','];
         forcname6=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'08.nc'','];
         forcname7=[' ''/vortexfs1/share/jilab/gom4_hourly/gom4_',num2str(year),'09.nc'','];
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
        init_dat(m*NP+n,4) = dvmh_up;  %  Surface depth of 1 m, 15 m, or 50m  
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
