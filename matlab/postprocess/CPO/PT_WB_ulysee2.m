%% this script is designed to create emsemble x and y of particle tracking simulation
clc;clear
year = 1978;

%% need to modify the script so that it can extract the appropriate date and time from the files
% seemingly can't insert a year line into the .nc files to extract later,
% must updat year manually

% addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/matlab/toolbox'))
% addpath(genpath('C:/Users/camer/Desktop/Particle_Tracking/PT_workflow/data'))
% 

addpath(genpath('/vortexfs1/home/cameron.thompson/mydata'))
addpath(genpath('/vortexfs1/home/cameron.thompson/mytoolbox'))

addpath(genpath('/srv/jilab/cthompson/mydata'))
addpath(genpath('/srv/jilab/cthompson/mytoolbox'))

%load 'SBNMS.csv'
% load 'SBNMS_40m_latlon.csv'
% load 'midcoast.csv'
% load 'WB_Polygon.txt'
% load 'CB_latlon.csv'
% load 'MB_latlon.csv'
% load 'NH_latlon.csv'
% load 'NYB_latlon.csv'

load WB_deep_latlon.csv
load NJB.csv
load NYB.csv
load GSC.csv
load GB.csv
load WGOM.csv

% 
% 
% SBNMS = SBNMS_40m_latlon;

%[StandardStaX,StandardStaY] = sp_proj('1802','forward',SBNMS(:,1),SBNMS(:,2),'m');

[wbx,wby] = sp_proj('1802','forward',WB_deep_latlon(:,1),WB_deep_latlon(:,2),'m');
[njbx,njby] = sp_proj('1802','forward',NJB(:,1),NJB(:,2),'m');
[nybx,nyby] = sp_proj('1802','forward',NYB(:,1),NYB(:,2),'m');
[gscx,gscy] = sp_proj('1802','forward',GSC(:,1),GSC(:,2),'m');
[gbx,gby] = sp_proj('1802','forward',GB(:,1),GB(:,2),'m');
[wgx,wgy] = sp_proj('1802','forward',WGOM(:,1),WGOM(:,2),'m');

load 'GOM3_coast.mat'

%Create a logical index where rows meet your criteria
rowsToRemove = GOM3_coast(:, 2) < 38 | GOM3_coast(:, 2) > 44.5;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];

rowsToRemove = GOM3_coast(:, 1) < -74 | GOM3_coast(:, 1) > -65;

%Remove those rows from GOM3_coast
GOM3_coast(rowsToRemove, :) = [];



%clear rowsToRemove


% must run this code within the directory containing year directories
% Get the list of all files and folders in current directory
all_year_dirs = dir;

% Filter out just the directories
yeardirs = all_year_dirs([all_year_dirs.isdir] & ...
                                ~strcmp({all_year_dirs.name}, '.') & ...
                                ~strcmp({all_year_dirs.name}, '..'));


for q =1:length(yeardirs)


cd(yeardirs(q).name)


% Get the list of all files and folders in current directory
all_files_and_folders = dir;

% Filter out just the directories
subdirs = all_files_and_folders([all_files_and_folders.isdir] & ...
                                ~strcmp({all_files_and_folders.name}, '.') & ...
                                ~strcmp({all_files_and_folders.name}, '..'));



PT_record = nan(length(subdirs), 3);




% Now iterate through each subdirectory
for k = 1:length(subdirs)
    % Change directory to the subdirectory
    cd(subdirs(k).name)
    

[~, current_directory_name, ~] = fileparts(pwd);

current_directory_name

year_str = current_directory_name(end-7:end-4);
year = str2double(year_str);



% Open the file
filename = 'standard_sta_fit.nml';
fid = fopen(filename, 'r');

% Ensure the file is opened successfully
if fid == -1
    errorMsg = ['Failed to open file in directory: ', current_directory_name];
    error(errorMsg);
end


% Read the second line to get the beg_time_days value
fgetl(fid); % Skip the first line
line2 = fgetl(fid);
tokens = regexp(line2, 'beg_time_days\s*=\s*([\d.]+)', 'tokens');
if ~isempty(tokens)
    beg_time_days = str2double(tokens{1}{1});
else
    error('Failed to extract beg_time_days from the second line.');
end

% Read the third line to get the end_time_days value
line3 = fgetl(fid);
tokens = regexp(line3, 'end_time_days\s*=\s*([\d.]+)', 'tokens');
if ~isempty(tokens)
    end_time_days = str2double(tokens{1}{1});
else
    error('Failed to extract end_time_days from the third line.');
end

% Close the file
fclose(fid);

% Convert year and DOY to serial date number
dateNum = datenum(year, 1, 0) + beg_time_days;

% Convert serial date number to date string
dateString = datestr(dateNum, 'mm/dd/yyyy');

tstart = datenum(year, 1, 0) + beg_time_days;
tend = datenum(year, 1, 0) + end_time_days;
backtrack_day=90;% the total model running date

enddatestring = datestr(tend, 'mm/dd/yyyy');

fname=['./fiscm_group_001.nc'];

% Get the dimensions of the variable 'x' from the netCDF file
info = ncinfo(fname, 'x');
totalLength = info.Size(1);  % The size of 'x' in the first dimension

x=ncread(fname,'x');
y=ncread(fname,'y');


%% record if particle entered zones




num_particles = size(x, 1);
% Number of time intervals
num_time_intervals = size(x, 2);

% Indicator for each particle if it entered the polygon regions
entered_NYB = false(num_particles, 1);

steps = length(30:30:num_time_intervals);

GB_pt = false(num_particles, steps);
WGOM_pt= false(num_particles, steps);
GSC_pt= false(num_particles, steps);
NYB_pt= false(num_particles, steps);
NJB_pt= false(num_particles, steps);

intervals = 30:30:num_time_intervals;

for t = 1:steps

    ti=intervals(t);

     for i = 1:num_particles

            GB_pt(i,t)=inpolygon(x(i, ti), y(i, ti), gbx, gby);
            WGOM_pt(i,t)=inpolygon(x(i, ti), y(i, ti), wgx, wgy);
            GSC_pt(i,t)=inpolygon(x(i, ti), y(i, ti), gscx, gscy);
            NYB_pt(i,t)=inpolygon(x(i, ti), y(i, ti), nybx, nyby);
            NJB_pt(i,t)=inpolygon(x(i, ti), y(i, ti), njbx, njby);
                     
     end

end


clear particles_entered_NYB 

N = length(x);

c =0;
for s = 15:15:num_time_intervals
c=c+1;
%convert state projection to latitude and longitude
[Lon(:,c), Lat(:,c)] = sp_proj('1802','inverse',x(:,s),y(:,s),'m'); % convert to lonlat

end

NumThrd = 0;

clear x y


formattedDate = datestr(dateNum, 'dd mmm, yyyy');

% Set the renderer to 'painters' to handle off-screen rendering
set(0, 'DefaultFigureRenderer', 'painters');

titlename = ['Particles Released ' formattedDate];

myColormap= flipud(colormap(autumn(c+1)));
myColormap = myColormap(2:end, :);

figure('visible', 'off'); % Create figure that's not displayed

figure(1)

for t = 1:c
h(t) = scatter(Lon(:,t),Lat(:,t),1.5,"filled","o","MarkerEdgeColor","none","MarkerFaceColor",myColormap(t,:));
h(t);
hold on
end

plot(GOM3_coast(:,1), GOM3_coast(:,2), '-', 'color', [0.2 0.2 0.2], 'linewidth', 2); hold on
plot(WB_deep_latlon(:,1), WB_deep_latlon(:,2), 'c:', 'linewidth', 2);
plot(NYB(:,1), NYB(:,2), 'b:', 'linewidth', 2);
plot(NJB(:,1), NJB(:,2), 'b:', 'linewidth', 2);
plot(GSC(:,1), GSC(:,2), 'b:', 'linewidth', 2);
plot(WGOM(:,1), WGOM(:,2), 'b:', 'linewidth', 2);
plot(GB(:,1), GB(:,2), 'b:', 'linewidth', 2);



axis equal;
xlim([-74, -65]);
ylim([38, 44.5]);

s = 15:15:num_time_intervals;
ss = strcat(cellstr(num2str(s(:))),' Days');

legend(h(1:end), ss(1:end),'Location', 'northwest');
lg = legend;
lgd.Title.String = 'Particle on Day';

title(titlename);
figureHandle = gcf;
figureHandle.Units = 'inches';
figureHandle.Position = [1 1 8 6]; % Adjust the position and size as necessary



filename = ['Forward_track_' datestr(dateNum, 'yyyymmdd') '.png'];
saveas(figureHandle, filename, 'png');
close(figureHandle);

%print(figureHandle, '-dpng', '-r600', filename);


GB_ptp=(sum(GB_pt)/num_particles)*100;
WGOM_ptp=(sum(WGOM_pt)/num_particles)*100;
GSC_ptp=(sum(GSC_pt)/num_particles)*100;
NYB_ptp=(sum(NYB_pt)/num_particles)*100;
NJB_ptp=(sum(NJB_pt)/num_particles)*100;



PT_record_30(k,1)= dateNum;
PT_record_30(k,2)= GB_ptp(1);
PT_record_30(k,3)= WGOM_ptp(1);
PT_record_30(k,4)= GSC_ptp(1);
PT_record_30(k,5)= NYB_ptp(1);
PT_record_30(k,5)= NJB_ptp(1);

PT_record_60(k,1)= dateNum;
PT_record_60(k,2)= GB_ptp(2);
PT_record_60(k,3)= WGOM_ptp(2);
PT_record_60(k,4)= GSC_ptp(2);
PT_record_60(k,5)= NYB_ptp(2);
PT_record_60(k,5)= NJB_ptp(2);

PT_record_90(k,1)= dateNum;
PT_record_90(k,2)= GB_ptp(3);
PT_record_90(k,3)= WGOM_ptp(3);
PT_record_90(k,4)= GSC_ptp(3);
PT_record_90(k,5)= NYB_ptp(3);
PT_record_90(k,5)= NJB_ptp(3);



clear figureHandle gcf X_AXIS Y_AXIS XY_result XY_density GB_pt WGOM_pt GSC_pt NYB_pt NJB_pt


    % Return to the parent directory
    cd ..




clearvars -except year midcoast WB_Polygon SBNMS_40m_latlon GOM3_coast StandardStaX StandardStaY WB MC all_files_and_folders subdirs PT_record all_year_dirs yeardirs q k



end




filename = ['PT_record_30_', num2str(year), '.csv'];
writematrix(PT_record_30, filename);

filename = ['PT_record_60_', num2str(year), '.csv'];
writematrix(PT_record_60, filename);

filename = ['PT_record_90_', num2str(year), '.csv'];
writematrix(PT_record_90, filename);

clear all_files_and_folders subdirs PT_record

cd ..

end 
