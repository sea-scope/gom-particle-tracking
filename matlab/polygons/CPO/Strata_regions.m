%% NES Strata
% Isabel Honda
% Strata coordinates provided by Harvey Walsh from the NOAA Northeast
% Fisheries Science Center

%% Initialization
clc; clear; close all

load EMstrata_v4.mat

%% Plotting Strata and Regions
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))


CMTS_box = [-69.3755, 43.7680;  % First corner
            -69.3755, 43.6602;  % Second corner
            -69.5249, 43.6602;  % Third corner
            -69.5249, 43.7680;  % Fourth corner
            -69.3755, 43.7680]; % Repeat the first corner to close the loop

WBTS_box = [-69.7864, 42.9139;  % First corner
            -69.7864, 42.8061;  % Second corner
            -69.9336, 42.8061;  % Third corner
            -69.9336, 42.9139;  % Fourth corner
            -69.7864, 42.9139]; % Repeat the first corner to close the loop

figure
set(gcf,'color','w');
hold on
for j=14:47
    x= EMstrata_v4(j).x;
    y= EMstrata_v4(j).y;  
    cx= EMstrata_v4(j).cx;
    cy= EMstrata_v4(j).cy;  
   
    if j>13 && j<=25 %SNE
        
        L(1) = plot(x,y,'b-');
        text(cx,cy,num2str(j));
    elseif j>25 && j<=32 %GB
      
        L(2) = plot(x,y,'-','color',[0 .5 0]);
        text(cx,cy,num2str(j));
    elseif j>32 %GOM
        
        L(3) = plot(x,y,'m-');
        text(cx,cy,num2str(j));
    end
    
end


hold on

load 'SBNMS_40m_latlon.csv'
[x,y] = sp_proj('1802','forward',SBNMS_40m_latlon(:,1),SBNMS_40m_latlon(:,2),'m');
L(4) = plot(x,y,'r-');
shape(48) = polyshape(x,y);

[x,y] = sp_proj('1802','forward',CMTS_box(:,1),CMTS_box(:,2),'m');
L(4) = plot(x,y,'r-');
%shape(49) = polyshape(x,y);

[x,y] = sp_proj('1802','forward',WBTS_box(:,1),WBTS_box(:,2),'m');
L(4) = plot(x,y,'r-');
%shape(50) = polyshape(x,y);




Strata_shapes =shape;

a = -10000; % Lower bound of the range
b = 10000; % Upper bound of the range

pts(:,2) = a + (b - a) * rand(1000, 1);

a = 900000; % Lower bound of the range
b = 1200000; % Upper bound of the range

pts(:,1) = a + (b - a) * rand(1000, 1);



% Assume polyShapes is an array of polyshape objects representing your polygons
% pts is an Nx2 matrix of points to check, where each row is [x y]

% Assume Strata_shapes is an array of polyshape objects
% pts is an Nx2 matrix of points to check, where each row is [x y]

polygonIndex = zeros(size(pts, 1), 1); % Initialize array to store polygon indices

for i = 1:size(pts, 1)
    pt = pts(i, :);
    for j = 1:length(Strata_shapes)
        if isinterior(Strata_shapes(j), pt(1), pt(2))
            polygonIndex(i) = j; % Store the index of the polygon
            break; % Exit the loop once the polygon is found
        end
    end
    % If no polygon is found, polygonIndex(i) remains 0
end

hist(polygonIndex)


title('Strata and Regions')
hleg = legend(L, {'SNE','GB','GoM','Stellwagen Bank'},'Location','Southeast');

xlabel('Longitude, state projection')
ylabel('Latitude, state projection')




