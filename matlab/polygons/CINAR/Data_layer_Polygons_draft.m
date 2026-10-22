%% matlab code for coordinate location tracking


clc;clear; close all;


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
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_250_sp.csv'
load 'C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data/JB_250_latlon.csv'
% 
% load '/srv/jilab-rw/cthompson/mydata/Browns_line.txt'
% load '/srv/jilab-rw/cthompson/mydata/Halifax_line.txt'
% load '/srv/jilab-rw/cthompson/mydata/JB_deep_latlon.csv'
% %load '/srv/jilab-rw/cthompson/mydata/BoF_ellipse.csv'
% load '/srv/jilab-rw/cthompson/mydata/GeorgesNEC_deep_latlon.csv'
% load '/srv/jilab-rw/cthompson/mydata/GeorgesNEC_deep_sp.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_200_latlon.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_200_sp.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_150_latlon.csv'
% load '/srv/jilab-rw/cthompson/mydata/GMB_150_sp.csv'
% load '/srv/jilab-rw/cthompson/mydata/BOF_latlon.csv'

%% prepare shape objects
load EMstrata_v4.mat

%% Shape file with polygons

for j=14:47
    x = EMstrata_v4(j).x;
    y = EMstrata_v4(j).y;
    EcoMonshape(j) = polyshape(x,y); % polygons now saved in a polyshape object - easier to plot (see next section)
end

load 'SBNMS_40m_latlon.csv'
% 
% x = SBNMS_40m_latlon(:,1);
% y = SBNMS_40m_latlon(:,2);
% EcoMonshape(48) = polyshape(x,y);

subshape1 = union(EcoMonshape(14:25)); % Contains polygons with indexes 14 to 25
subshape2 = union(EcoMonshape(26:32)); % Contains polygons with indexes 26 to 32
subshape3 = union(EcoMonshape([33:37,40, 41, 48])); % 
% subshape3 = union(EcoMonshape([33:37,40, 41, 48])); % 
subshape4 = union(EcoMonshape([38,39,42:47])); % 

plot(EcoMonshape)
%% prepare shape object


JB_x = JB_deep_latlon(:,1);
JB_y = JB_deep_latlon(:,2);
Browns_x = Browns_line(:,1);
Browns_y = Browns_line(:,2);
Halifax_x = Halifax_line(:,1);
Halifax_y = Halifax_line(:,2);
BOF_x = BOF_latlon(:,1);
BOF_y = BOF_latlon(:,2);
WSS_x = WSS_broad(:,1);
WSS_y = WSS_broad(:,2);
EGOM_x = EGOM_broad(:,1);
EGOM_y = EGOM_broad(:,2);

[GMB150_x, GMB150_y] = sp_proj('1802','inverse',GMB_150_sp(:,1),GMB_150_sp(:,2),'m'); % convert to lonlat
[GeorgesNEC_deep_x, GeorgesNEC_deep_y] = sp_proj('1802','inverse',GeorgesNEC_deep_sp(:,1),GeorgesNEC_deep_sp(:,2),'m'); % convert to lonlat



shape(1)=polyshape(WSS_x,WSS_y);
shape(2)=polyshape(EGOM_x,EGOM_y);
shape(3)=polyshape(JB_x,JB_y);
shape(4)=polyshape(Browns_x,Browns_y);
shape(5)=polyshape(Halifax_x,Halifax_y);

shape(6)=polyshape(GeorgesNEC_deep_x,GeorgesNEC_deep_y);
shape(7)=polyshape(GMB150_x,GMB150_y);

shape(8)=polyshape(BOF_x,BOF_y);




clear unnecessary variables

% instead of years directory we are going to list all the bioenergy .csv
% files and loop through each of them 
for q =1:length(yeardirs)

% open the first file
% temporary name

% REGION, column 8
% select only CCB, Fundy, GB, SNE, SS
% remove the rest

%instead of pt 
for each row of dataframe, see if coordinates X Y are in a polygon


% gmb 150 - 7
% jb-3
% georges NEC-6
% bof-8
% wss broad- 1
% egom broad - 2
% browns bank - 4
% Halifax - 5

    for i = 1:%end of dataframe
        pt(1) = dataframe.X(i); % Extract the current particle’s position
        pt(2) = dataframe.Y(i)
        % Check each shape in order and exit once assigned
        if isinterior(shape(7), pt(1), pt(2))  % GMB 150
            dataframe(i, CINAR_poly) = 7;
        elseif isinterior(shape(3), pt(1), pt(2))  % JB
            dataframe(i, CINAR_poly) = 3;
        elseif isinterior(shape(6), pt(1), pt(2))  % Georges NEC
            dataframe(i, CINAR_poly) = 6;
        elseif isinterior(shape(8), pt(1), pt(2))  % BOF
            dataframe(i, CINAR_poly) = 8;
        elseif isinterior(shape(1), pt(1), pt(2))  % WSS
            dataframe(i, CINAR_poly) = 1;
        elseif isinterior(shape(2), pt(1), pt(2))  % EGOM
            dataframe(i, CINAR_poly) = 2;            
        elseif isinterior(shape(4), pt(1), pt(2))  % Browns
            dataframe(i, CINAR_poly) = 4;
        elseif isinterior(shape(5), pt(1), pt(2))  % Halifax
            dataframe(i, CINAR_poly) = 5;
        else
            dataframe(i, CINAR_poly) = 0; % No polygon match
        end
    end

   end


end loop



another loop following the previous format
this time checkin which 'EcoMonshape' polygon it is in, record in new column EcoMon_poly

end loop

% Save the modified file
% append the name _polygons


end loop go to top and start again on the next bioenergy file



