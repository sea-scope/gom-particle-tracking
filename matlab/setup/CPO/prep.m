
% Generate fiscm nml file for ensemble runs
%
%
clear all
clc
close all

cw=pwd;

path2mydata='/vortexfs1/share/jilab/ji_files/mydata';
path2mytool='/vortexfs1/share/jilab/ji_files/mytoolbox';


path2mydata='/vortexfs1/home/cameron.thompson/mydata';
path2mytool='/vortexfs1/home/cameron.thompson/mytoolbox';



addpath(genpath(path2mytool));

%addpath(genpath('H:\mytoolbox'));
%addpath(genpath('H:\mydata'));

cd(path2mydata);
%load FVCOM_gom3_mesh.mat

load GOM3_grid.mat

x_gom3 = mGRID.x;
y_gom3 = mGRID.y;
h_gom3 = mGRID.h;

lon_gom3 = mGRID.lon;
lat_gom3 = mGRID.lat;

load GOM3_coast.mat
load xy_coastline.mat

cd(cw)

%cd('Z:\cthompson')

load release_zone.dat % domain bry   % polygon that you choose for particle release

% # sp_proj  requires the mapping toolbox it converts between geographic (latitude and longitude) and US state plane coordinates.
% # it should be under \mytoolbox



[StandardStaX,StandardStaY] = sp_proj('1802','forward',release_zone(:,1),release_zone(:,2),'m');
% find the water depth in your subdomain %

% ## THIS IS EMPTY
ind4Depth = isPointInPolygon([x_gom3,x_gom3],[StandardStaX,StandardStaY]);
h_subdomain=h_gom3(ind4Depth);
h_subdomain_mean=mean(h_subdomain);
%

Xmin = ceil(min(StandardStaX)/1000)*1000;
Xmax = floor(max(StandardStaX)/1000)*1000;
Ymin = ceil(min(StandardStaY)/1000)*1000-100;
Ymax = floor(max(StandardStaY)/1000)*1000;

xp = Xmin : 1e3: Xmax;
yp = Ymin : 1e3: Ymax;

[XP,YP] = meshgrid(xp,yp);

isInSW = isPointInPolygon([XP(:),YP(:)],[StandardStaX,StandardStaY]);
IndSW = find(isInSW == 1);

figure
scatter(x_gom3,y_gom3,5,h_gom3,'.')
caxis([0 1000])
colormap jet(22)
colorbar
hold on
plot(x_coastline,y_coastline,'k-','LineWidth',1)
plot(StandardStaX,StandardStaY,'c-','linewidth',2)

%% creat a box domain containing  triangle domain
box_min_x = ceil(min(StandardStaX)/1000)*1000;
box_max_x = floor(max(StandardStaX)/1000)*1000;
box_min_y  = ceil(min(StandardStaY)/1000)*1000-100;
box_max_y  = floor(max(StandardStaY)/1000)*1000;

XY_incr = 2000; % 2000 m spacing for individuals
box_x = box_min_x : XY_incr : box_max_x;
box_y = box_min_y : XY_incr : box_max_y;

n_box_x = length(box_x);
n_box_y = length(box_y);

[BOX_X, BOX_Y] = meshgrid(box_x,box_y);
X_box = reshape(BOX_X,[n_box_x*n_box_y,1]);
Y_box = reshape(BOX_Y,[n_box_x*n_box_y,1]);

% determine if points are within WB triangle domain
isInJB = isPointInPolygon([X_box,Y_box],[StandardStaX,StandardStaY]);

% x-y locations for WB individuals
X_indv = X_box(isInJB == 1);
Y_indv = Y_box(isInJB == 1);

% Use local coordinate
figure
plot(x_gom3,y_gom3,'b.','Markersize',1)
hold on
plot(x_coastline,y_coastline,'k-','LineWidth',1)
plot(StandardStaX,StandardStaY,'c-','linewidth',2)
plot(X_indv,Y_indv,'r.','Markersize',0.5)
axis equal
%%
NP = length(X_indv);

layer=[0 10 20]; %depth layer, e.g. [0 10 20]

% define variables
%Year       = 2016;
total_days = -30;   % total simulation days
deltaT     = -600; % physical time step in seconds
ireport    = 144;  % report every day 
ngroups    = 1;
year_cycle = 0;
nfiles_in  = 5;

spherical  = 0;
sz_cor     = 1;
Dtop       = 0.0;
Dbot       = 100.0;
fix_dep    = 1; % passive = 0; fix_depth = 1.
dvm_bio    = 0; %# diel vertical migration
wind_type  = 0;
bio_fd     = 1; % food-dependency
n_extfile  = 0; % external satellite chlorophyll-a input file
%extfile_name =
dvmh_up    = 15.0;
dvmh_dn     = 1.0;
bcond_type = 1;

Tnind      = NP*length(layer);
space_dim  = 3;
group_name = 'C. finmarchicus';
hdiff_type = 0;
hdiff_const_val  = 10.0;
vdiff_type       = 0;
vdiff_const_val  = 0.0;
vdiff_substeps   = 5;
intvl_bio        = 6;
biology          = 'F';
intvl_out        = 144;
start_out        = 0.0;
nstate_ud        = 1;
ini_file         = 'test_ini.txt';

%
tic





for Year = 1978 : 1980

Year


for Month = 4 : -1 : 2    % just three month
	if Month==11 | Month==9 | Month==6 | Month==4
		dend=30;
	else if Month==1 | Month==3 | Month==5 | Month==7 | Month==8 | Month==10 Month==12
                dend=31;
	else if Month==2 & mod(Year,4)==0
                dend=29;
	else
		dend=28;
	end
	end
	end
    for Day = dend : -1 : 1   % daily
        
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
         directory = ['~/Year',num2str(Year),'/nes_bit_',DateStr];

         % for passive runs
      %   directory = ['/Users/fengzhixuan/Documents/GoM_Project_Postdoc/Initialization/Ensemble_files/JordanBasinFIT/passive/JB_fit_',DateStr];

        
         mkdir(directory)
        
         
   %copyfile('/Users/fengzhixuan/Documents/GoM_Project_Postdoc/Initialization/Ensemble_files/sbatch_gom3.sh',directory);
copyfile('sbatch_fiscm_gom3.sh',directory);
         cd(directory)     
         % write nml file  
         nml_file = 'nes_bit.nml';
         nml_file_ID = fopen(nml_file,'w');
         
         %fprintf(nml_file_ID,' %s %d\n',   '       =',);
         %fprintf(nml_file_ID,' %s %8.2f\n', '      =',);
         %fprintf(nml_file_ID,' %s \n',);
         fprintf(nml_file_ID,'%s\n','&NML_FISCM');
         fprintf(nml_file_ID,' %s %6.2f %s\n','beg_time_days = ',beg_day,',');
         fprintf(nml_file_ID,' %s %6.2f %s\n','end_time_days = ',end_day,',');
         fprintf(nml_file_ID,' %s %d %s\n'   ,'mjd_offset    = ',mjd_offset,',');
         fprintf(nml_file_ID,' %s %6.2f %s\n','deltaT        =',deltaT,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'ireport       =',ireport,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'ngroups       =',ngroups,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'year_cycle    =',year_cycle,',');
         fprintf(nml_file_ID,' %s %d %s\n',   'nfiles_in     =',nfiles_in,',');
	forcname1=['forcing_file   =  ''/vortexfs1/share/jilab/gom3_hourly/gom3_',num2str(Year),'01.nc'','];
        forcname2=[' ''/vortexfs1/share/jilab/gom3_hourly/gom3_',num2str(Year),'02.nc'','];
        forcname3=[' ''/vortexfs1/share/jilab/gom3_hourly/gom3_',num2str(Year),'03.nc'','];
        forcname4=[' ''/vortexfs1/share/jilab/gom3_hourly/gom3_',num2str(Year),'04.nc'','];
        forcname5=[' ''/vortexfs1/share/jilab/gom3_hourly/gom3_',num2str(Year),'05.nc'''];


% 	forcname1=['forcing_file   =  ''Z:\gom3_hourly\gom3_',num2str(Year),'01.nc'','];
%         forcname2=[' ''Z:\gom3_hourly\gom3_',num2str(Year),'02.nc'','];
%         forcname3=[' ''Z:\gom3_hourly\gom3_',num2str(Year),'03.nc'','];
%         forcname4=[' ''Z:\gom3_hourly\gom3_',num2str(Year),'04.nc'','];
%         forcname5=[' ''Z:\gom3_hourly\gom3_',num2str(Year),'05.nc'''];





         fprintf(nml_file_ID,' %s',    forcname1);
         fprintf(nml_file_ID,' %s',    forcname2);
         fprintf(nml_file_ID,' %s',    forcname3);
         fprintf(nml_file_ID,' %s',    forcname4);
         fprintf(nml_file_ID,' %s\n',    forcname5);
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
         fprintf(nml_file_ID,' %s \n',      'biology       = F,');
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

  m=0;
  for ddd=layer
         
    
      for n = 1 : NP
    
        init_dat(m*NP+n,1) = m*NP+n; % particle #
        init_dat(m*NP+n,2) = X_indv(n);
        init_dat(m*NP+n,3) = Y_indv(n);
        init_dat(m*NP+n,4) = ddd;  %  depths of 0, 50, 100, 150 m
%        init_dat(m*NP+n,4) = m*10;  %  depths of 0, 10, 20, 30 m because h_subdomain_mean is about 32 m
        init_dat(m*NP+n,5) = beg_day*24; % release time in hours
   
        fprintf(fileID,'%6u %10.2f %10.2f %10.2f %10.2f\n',init_dat(m*NP+n,:));
      end

  m=m+1

  end
  
  fclose(fileID);
  fclose(nml_file_ID);

    cd(cw);


    end
end
end
toc

cd(cw);
%%

