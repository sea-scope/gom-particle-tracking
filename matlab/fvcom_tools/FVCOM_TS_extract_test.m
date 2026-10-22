try
    clc; clear;

    %% === USER SETTINGS === %%
    CMTS_lonlat = [-69.5117, 43.7448];
    polygon_csv = '/srv/jilab-rw/cthompson/mydata/GoM80.csv';
    gridfile     = '/srv/jilab-rw/gom3_hourly/gom3_gridinfo.nc';
    datafile     = '/srv/jilab-rw/gom3_hourly/gom3_201606.nc';
    outpath      = './test_extract_CMTS_WGoM_201606.mat';
    logpath      = 'extract_test_201606_progress.log';

    %% === LOG SETUP === %%
    logf = fopen(logpath, 'a');
    fprintf(logf, 'Started: %s\n', datestr(now));

    %% === DEPENDENCIES === %%
    addpath(genpath('/srv/jilab-rw/cthompson/mytoolbox'))
    addpath(genpath('/srv/jilab-rw/cthompson/mydata'))

    if ~isfile(datafile), error('Missing FVCOM file: %s', datafile); end
    if ~isfile(gridfile), error('Missing grid file: %s', gridfile); end
    if ~isfile(polygon_csv), error('Missing polygon CSV: %s', polygon_csv); end

    %% === SETUP === %%
    poly = readmatrix(polygon_csv);
    [polyX, polyY] = sp_proj('1802','forward', poly(:,1), poly(:,2), 'm');
    [x_cmts, y_cmts] = sp_proj('1802','forward', CMTS_lonlat(1), CMTS_lonlat(2), 'm');

    x = ncread(gridfile, 'x');
    y = ncread(gridfile, 'y');
    h = ncread(gridfile, 'h');
    siglay = ncread(gridfile, 'siglay'); % node x layer

    [~, cmts_idx] = min(sqrt((x - x_cmts).^2 + (y - y_cmts).^2));
    in_wgom = inpolygon(x, y, polyX, polyY);
    z = siglay .* h'; % depth

    time = ncread(datafile, 'time');
    t_idx = find(mod(time,1)==0);
    n_days = length(t_idx);

    vars = {'temp', 'salinity', 'u', 'v'};
    layers = {'full', 'surface', 'upper'};

    for v = 1:numel(vars)
        for l = 1:numel(layers)
            cmts.(vars{v}).(layers{l}) = nan(n_days,1);
            wgom.(vars{v}).(layers{l}) = nan(n_days,1);
        end
    end

    fprintf(logf, 'Beginning daily loop (%d days)\n', n_days);

    %% === MAIN LOOP === %%
    for t = 1:n_days
        tidx = t_idx(t);
        fprintf(logf, '  Day %d (time index %d)\n', t, tidx);

        for v = 1:length(vars)
            var = vars{v};
            V = ncread(datafile, var, [1 1 tidx], [Inf Inf 1]); % node x siglay
            if size(V,1) ~= size(siglay,1), V = V'; end

            profile = V(cmts_idx, :);
            zc = z(cmts_idx, :);
            cmts.(var).full(t)    = mean(profile, 'omitnan');
            cmts.(var).surface(t) = mean(profile(zc >= -2), 'omitnan');
            cmts.(var).upper(t)   = mean(profile(zc >= -50), 'omitnan');

            V_reg = V(in_wgom, :);
            z_reg = z(in_wgom, :);
            wgom.(var).full(t)    = mean(V_reg(:), 'omitnan');
            wgom.(var).surface(t) = mean(V_reg(z_reg >= -2), 'omitnan');
            wgom.(var).upper(t)   = mean(V_reg(z_reg >= -50), 'omitnan');
        end
    end

    save(outpath, 'cmts', 'wgom', 'CMTS_lonlat', 'poly', '-v7.3');
    fprintf(logf, 'Completed successfully. Output saved to: %s\n', outpath);

    fclose(logf);

catch ME
    errfile = 'extract_test_201606_error.log';
    fid = fopen(errfile, 'w');
    fprintf(fid, 'Error occurred at %s\n\n', datestr(now));
    fprintf(fid, 'Message: %s\n', ME.message);
    for k = 1:length(ME.stack)
        fprintf(fid, 'In: %s (line %d)\n', ME.stack(k).name, ME.stack(k).line);
    end
    fclose(fid);
    if exist('logf', 'var'), fclose(logf); end
end
