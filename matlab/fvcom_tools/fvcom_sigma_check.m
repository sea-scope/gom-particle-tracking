clc; clear;

% Local copy of the file (assumed in current working directory)
fname = 'gom4_gridinfo.nc';

% Get info
info = ncinfo(fname);
dims = info.Dimensions;
vars = {info.Variables.Name};

% Print dimensions related to sigma
fprintf('--- Sigma Layer Info ---\n');
for i = 1:length(dims)
    if contains(dims(i).Name, 'sig', 'IgnoreCase', true)
        fprintf('Dimension: %s = %d\n', dims(i).Name, dims(i).Length);
    end
end

% Also print variable size if siglay exists
if ismember('siglay', vars)
    siglay = ncread(fname, 'siglay');
    num_layers = size(siglay, 1);
    fprintf('Number of sigma layers from siglay: %d\n', num_layers);
elseif ismember('siglev', vars)
    siglev = ncread(fname, 'siglev');
    num_layers = size(siglev, 1) - 1;
    fprintf('Number of sigma layers (from siglev): %d\n', num_layers);
else
    fprintf('No sigma layer variable (siglay or siglev) found.\n');
end
