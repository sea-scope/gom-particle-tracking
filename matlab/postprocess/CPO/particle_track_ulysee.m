

%% this script is designed to create emsemble x and y of particle tracking simulation
clc;clear


%% need to modify the script so that it can extract the appropriate date and time from the files
% seemingly can't insert a year line into the .nc files to extract later,
% must updat year manually

addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))


addpath(genpath('/vortexfs1/home/cameron.thompson/mydata'))
addpath(genpath('/vortexfs1/home/cameron.thompson/mytoolbox'))


load('ensemble.mat')

load 'midcoast.csv'
load 'WB_Polygon.txt'

% converting latitude and longitude to state projection 
[wbx,wby] = sp_proj('1802','forward',WB_Polygon(:,1),WB_Polygon(:,2),'m');
WB = [wbx,wby];

[mcx,mcy] = sp_proj('1802','forward',midcoast(:,1),midcoast(:,2),'m');
MC = [mcx,mcy] ;



load 'SBNMS_40m_latlon.csv'
load 'WB_Polygon.txt'
load 'midcoast.csv'
load 'GOM3_coast.mat'

[StandardStaX,StandardStaY] = sp_proj('1802','forward',SBNMS_40m_latlon(:,1),SBNMS_40m_latlon(:,2),'m');


dateNum = SBNMS_track(3);


formattedDate = datestr(dateNum, 'dd mmm, yyyy');

titlename = ['SBNMS track ' formattedDate];

figure(1)
plot(GOM3_coast(:,1),GOM3_coast(:,2),'-','color',[0.2 0.2 0.2],'linewidth',2);hold on
scatter(-69.86333,42.861666,100,'filled','MarkerFaceColor','#77AC30');hold on
scatter(-69.50,43.75,100,'filled','MarkerFaceColor','#77AC30');hold on

plot(WB_Polygon(:,1),WB_Polygon(:,2),'b:','linewidth',2)
plot(midcoast(1:2,1),midcoast(1:2,2),'b--','linewidth',2)
axis equal
xlim([-71.5, -68])
ylim([41, 44.5])
title(titlename)

prt = 1:300:18000;

[numParticles, numTimeSteps] = size(Lat);

% Create a colormap from blue to red
colormapVals = autumn(numTimeSteps);

for t = 1:numTimeSteps-1
    for i = 1:60
        % Draw a line segment for each particle from time t to time t+1
        line(Lon(prt(i), t:t+1), Lat(prt(i), t:t+1), 'Color', colormapVals(t, :), 'LineWidth', .2);
    end
end

plot(SBNMS_40m_latlon(:,1),SBNMS_40m_latlon(:,2),'c:','linewidth',2)

xlim([-71.5, -68])
ylim([41, 44.5])

title(titlename)


