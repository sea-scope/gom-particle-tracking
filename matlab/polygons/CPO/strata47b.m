%% NES Strata
% Isabel Honda
% Strata coordinates provided by Harvey Walsh from the NOAA Northeast
% Fisheries Science Center

%% Initialization
clc; clear; close all
load EMstrata_v4.mat
%data = % read in data 



%% Plotting Strata and Regions


figure(2)
set(gcf,'color','w');

for j=1:47
    x=EMstrata_v4(j).x;
    y=EMstrata_v4(j).y;
    cx=EMstrata_v4(j).cx;
    cy=EMstrata_v4(j).cy;
    
    if j<=13 %MAB
        
        L(1) = plot(x,y,'r-');
        text(cx,cy,num2str(j));
        hold on
    elseif j>13 && j<=25 %SNE
        
        L(2) = plot(x,y,'b-');
        text(cx,cy,num2str(j));
    elseif j>25 && j<=32 %GB
        
        L(3) = plot(x,y,'-','color',[0 .5 0]);
        text(cx,cy,num2str(j));
    elseif j>32 %GOM
       
        L(4) = plot(x,y,'m-');
        text(cx,cy,num2str(j));
    end
    shape(j) = polyshape(EMstrata_v4(j).x,EMstrata_v4(j).y); % polygons now saved in a polyshape object - easier to plot (see next section)
end
title('Strata and Regions')
hleg = legend(L, {'MAB','SNE','GB','GoM'},'Location','Southeast');
xlabel('Longitude (º)')
ylabel('Latitude (º)')


