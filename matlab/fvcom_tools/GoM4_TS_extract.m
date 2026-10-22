try
    clc; clear;

    %% === USER SETTINGS === %%
    CMTS_lonlat = [-69.5117, 43.7448];
    WB7_lonlat  = [-69.8633, 42.8617];
    polygon_csv = '/srv/jilab-rw/cthompson/mydata/GoM80.csv';
    gridfile     = '/srv/jilab-rw/gom4_hourly/gom4_gridinfo.nc';
    datadir      = '/srv/jilab-rw/gom4_hourly';
    out_csv_cmts = './gom4_CMTS_timeseries.csv';
    out_csv_wb7  = './gom4_WB7_timeseries.csv';
    out_csv_gom  = './GoM4_timeseries.csv';
    logpath      = 'extract_FVCOM_timeseries.log';

    %% === LOG SETUP === %%
    logf = fopen(logpath, 'a');
    fprintf(logf, 'Started: %s\n', datestr(now));

    %% === DEPENDENCIES === %%
    addpath(genpath('/srv/jilab-rw/cthompson/mytoolbox'))
    addpath(genpath('/srv/jilab-rw/cthompson/mydata'))

    %% === LOAD STATIC GRID === %%
    x = ncread(gridfile, 'x');
    y = ncread(gridfile, 'y');
    h = ncread(gridfile, 'h'); h = h(:);
    siglay = ncread(gridfile, 'siglay');
    nv = ncread(gridfile, 'nv');
    z = siglay .* h;

    %% === STATION SETUP === %%
    [x_cmts, y_cmts] = sp_proj('1802','forward', CMTS_lonlat(1), CMTS_lonlat(2), 'm');
    [~, cmts_idx] = min((x - x_cmts).^2 + (y - y_cmts).^2);
    cmts_elem = find(any(nv == cmts_idx, 1));

    [x_wb7, y_wb7] = sp_proj('1802','forward', WB7_lonlat(1), WB7_lonlat(2), 'm');
    [~, wb7_idx] = min((x - x_wb7).^2 + (y - y_wb7).^2);
    wb7_elem = find(any(nv == wb7_idx, 1));

    %% === REGION SETUP === %%
    poly = readmatrix(polygon_csv);
    [polyX, polyY] = sp_proj('1802','forward', poly(:,1), poly(:,2), 'm');
    in_wgom = inpolygon(x, y, polyX, polyY);
    wgomelem = find(any(in_wgom(nv), 1));

    %% === INIT CSV FILES === %%
    header = 'date,year,month,day,depth_strata,layer_depth,station_depth,temp,salinity,u,v';
    fid1 = fopen(out_csv_cmts, 'w'); fprintf(fid1, '%s\n', header);
    fid2 = fopen(out_csv_wb7,  'w'); fprintf(fid2, '%s\n', header);
    fid3 = fopen(out_csv_gom,  'w'); fprintf(fid3, '%s\n', header);

    %% === MAIN LOOP === %%
    for year = 2016:2022
        for month = 1:12
            fname = sprintf('%s/gom4_%d%02d.nc', datadir, year, month);
            if ~isfile(fname)
                fprintf(logf, 'Missing: %s\n', fname);
                continue
            end
            fprintf(logf, 'Processing %s\n', fname);

            time = ncread(fname, 'time');
            t_idx = find(mod(time,1)==0);
            n_days = length(t_idx);

            for t = 1:n_days
                tidx = t_idx(t);
                try
                    day = datestr(datenum(1858,11,17) + double(time(tidx)), 'yyyy-mm-dd');
                    dt = datetime(day);

                    T = ncread(fname, 'temp',    [1 1 tidx], [Inf Inf 1]);
                    S = ncread(fname, 'salinity',[1 1 tidx], [Inf Inf 1]);
                    U = ncread(fname, 'u',       [1 1 tidx], [Inf Inf 1]);
                    V = ncread(fname, 'v',       [1 1 tidx], [Inf Inf 1]);

                    if size(T,1) ~= size(siglay,1), T = T'; S = S'; U = U'; V = V'; end

                    strata = {'full','surface_2','upper_50'};
                    layers = [size(siglay,2), 1, max(find(siglay(cmts_idx,:) .* h(cmts_idx) <= 50))];

                    for i = 1:3
                        li = layers(i);

                        % CMTS
                        temp = mean(T(cmts_idx,1:li),2);
                        salt = mean(S(cmts_idx,1:li),2);
                        u = mean(U(cmts_elem,1:li), 'all');
                        v = mean(V(cmts_elem,1:li), 'all');
                        zmax = max(z(cmts_idx,1:li));
                        fprintf(fid1,'%s,%d,%d,%d,%s,%.2f,%.2f,%.3f,%.3f,%.3f,%.3f\n', day, year, month, dt.Day, strata{i}, zmax, h(cmts_idx), temp, salt, u, v);

                        % WB7
                        temp = mean(T(wb7_idx,1:li),2);
                        salt = mean(S(wb7_idx,1:li),2);
                        u = mean(U(wb7_elem,1:li), 'all');
                        v = mean(V(wb7_elem,1:li), 'all');
                        zmax = max(z(wb7_idx,1:li));
                        fprintf(fid2,'%s,%d,%d,%d,%s,%.2f,%.2f,%.3f,%.3f,%.3f,%.3f\n', day, year, month, dt.Day, strata{i}, zmax, h(wb7_idx), temp, salt, u, v);

                        % GoM
                        region_idx = find(in_wgom);
                        temp = mean(T(region_idx,1:li), 'all');
                        salt = mean(S(region_idx,1:li), 'all');
                        u = mean(U(wgomelem,1:li), 'all');
                        v = mean(V(wgomelem,1:li), 'all');
                        zmax = max(max(z(region_idx,1:li)));
                        fprintf(fid3,'%s,%d,%d,%d,%s,%.2f,%.2f,%.3f,%.3f,%.3f,%.3f\n', day, year, month, dt.Day, strata{i}, zmax, mean(h(region_idx)), temp, salt, u, v);
                    end

                catch ME_inner
                    fprintf(logf, 'Error on %d-%02d day %d: %s\n', year, month, t, ME_inner.message);
                end
            end
        end
    end

    fclose(fid1); fclose(fid2); fclose(fid3);
    fprintf(logf, 'Extraction complete: %s\n', datestr(now));
    fclose(logf);

catch ME
    errfile = 'extract_fvcom_timeseries_error.log';
    fid = fopen(errfile, 'w');
    fprintf(fid, 'Error occurred at %s\n\n', datestr(now));
    fprintf(fid, 'Message: %s\n', ME.message);
    for k = 1:length(ME.stack)
        fprintf(fid, 'In: %s (line %d)\n', ME.stack(k).name, ME.stack(k).line);
    end
    fclose(fid);
    if exist('logf', 'var'), fclose(logf); end
end
