


CMTS = [-69.50, 43.75]
WBTS = [-69.86, 42.86]	


% Define the starting point
lat1 = CMTS(2); % latitude of the starting point in degrees
lon1 = CMTS(1); % longitude of the starting point in degrees

% Define the distance
d = 10000; % distance in meters

% Earth's radius
R = 6371000; % meters

% Convert latitude to radians
lat_rad = deg2rad(lat1);

% Assuming we are moving east or west, the latitude remains constant.
% Calculate the change in longitude in radians
deltaLon = d / (R * cos(lat_rad));

% Convert the change in longitude back to degrees
deltaLon = rad2deg(deltaLon);

% Calculate the new longitude
lon2 = lon1 + deltaLon; % for eastward movement



% Define the distance
d = 2000; % distance in meters

% Assuming we are moving east or west, the latitude remains constant.
% Calculate the change in longitude in radians
deltaLon = d / (R * cos(lat_rad));

% Convert the change in longitude back to degrees
deltaLon = rad2deg(deltaLon);

% Calculate the new longitude
lon3 = lon1 - deltaLon; % for westward movement


% Define the starting point

% Define the distance
d = 2000; % distance in meters, north or south

% Earth's radius and average length of a degree of latitude
R = 6371000; % meters
meters_per_degree = 111320; % average meters per degree of latitude

% Calculate the change in latitude in degrees
deltaLat = d / meters_per_degree;

% Calculate the new latitude
lat2 = lat1 + deltaLat; % for northward movement


% Define the distance
d = 10000; % distance in meters, north or south

% Earth's radius and average length of a degree of latitude

% Calculate the change in latitude in degrees
deltaLat = d / meters_per_degree;

% Calculate the new latitude

lat3 = lat1 - deltaLat; % for southward movement

% Output the new latitude
lon2
lon3
lat2
lat3



% Directly defining the coordinates in the matrix
CMTS_box = [-69.4253, 43.8039;  % First corner
            -69.4253, 43.6961;  % Second corner
            -69.5747, 43.6961;  % Third corner
            -69.5747, 43.8039;  % Fourth corner
            -69.4253, 43.8039]; % Repeat the first corner to close the loop





%%%%%%%%%%%%%%%







% Define the starting point
lat1 = WBTS(2); % latitude of the starting point in degrees
lon1 = WBTS(1); % longitude of the starting point in degrees

% Define the distance
d = 6000; % distance in meters

% Earth's radius
R = 6371000; % meters

% Convert latitude to radians
lat_rad = deg2rad(lat1);

% Assuming we are moving east or west, the latitude remains constant.
% Calculate the change in longitude in radians
deltaLon = d / (R * cos(lat_rad));

% Convert the change in longitude back to degrees
deltaLon = rad2deg(deltaLon);

% Calculate the new longitude
lon2 = lon1 + deltaLon; % for eastward movement
lon3 = lon1 - deltaLon; % for westward movement


% Define the starting point

% Define the distance
d = 6000; % distance in meters, north or south

% Earth's radius and average length of a degree of latitude
R = 6371000; % meters
meters_per_degree = 111320; % average meters per degree of latitude

% Calculate the change in latitude in degrees
deltaLat = d / meters_per_degree;

% Calculate the new latitude
lat2 = lat1 + deltaLat; % for northward movement
lat3 = lat1 - deltaLat; % for southward movement

% Output the new latitude
lon2
lon3
lat2
lat3


% Directly defining the coordinates in the matrix
WBTS_box = [-69.7864, 42.9139;  % First corner
            -69.7864, 42.8061;  % Second corner
            -69.9336, 42.8061;  % Third corner
            -69.9336, 42.9139;  % Fourth corner
            -69.7864, 42.9139]; % Repeat the first corner to close the loop

