%% this script is designed to create emsemble x and y of particle tracking simulation
clc;clear



% Open the file
filename = 'standard_sta_fit.nml';


fname=['./fiscm_group_001.nc'];

% Get the dimensions of the variable 'x' from the netCDF file

ncdisp(fname)

ncinfo(fname)

x = ncread(fname, 'x');
y = ncread(fname, 'y');
s = ncread(fname, 's');
z = ncread(fname, 'z');
PASD = ncread(fname, 'PASD');



figure;

i = 1;

% Plot 1: x vs y
subplot(2, 2, 1); % 2x2 grid, 1st plot
plot(x(i,:), y(i,:));
title('particle 1');

% Plot 2: s
subplot(2, 2, 2); % 2x2 grid, 2nd plot
plot(s(i,:));
title('s');

% Plot 3: z
subplot(2, 2, 3); % 2x2 grid, 3rd plot
plot(z(i,:));
title('z');

% Plot 4: Multiple x vs y plots with different colors
subplot(2, 2, 4); % 2x2 grid, 4th plot
plot(x(:,15), y(:,15), 'or'); hold on;
plot(x(:,30), y(:,30), 'ob');
title('particle at 15 and 30');
hold off;




