ncid = netcdf.open('fiscm_group_001.nc', 'NOWRITE');
[numdims, numvars, numglobalatts, unlimdimID] = netcdf.inq(ncid);


for idx = 1:numvars
    varname = netcdf.inqVar(ncid, idx-1);
    disp(varname);
end




netcdf.close(ncid);



% Open the NetCDF file
ncid = netcdf.open('fiscm_group_001.nc', 'NOWRITE');

% Get variable ID of the 'time' variable
time_varID = netcdf.inqVarID(ncid, 'time');

% Retrieve attributes and data of 'time'
[~, xtype, dimids, numatts] = netcdf.inqVar(ncid, time_varID);

% Display attributes
for att_idx = 0:numatts-1
    att_name = netcdf.inqAttName(ncid, time_varID, att_idx);
    att_value = netcdf.getAtt(ncid, time_varID, att_name);
    disp([att_name ': ' num2str(att_value)]);
end

% Read and display the data of 'time' variable
time_data = netcdf.getVar(ncid, time_varID);
disp('Data:');
disp(time_data);

% Close the NetCDF file
netcdf.close(ncid);











year = 2016;
doy = 141.00;

% Convert year and DOY to serial date number
dateNum = datenum(year, 1, 0) + doy;

% Convert serial date number to date string
dateString = datestr(dateNum, 'mm/dd/yyyy');
disp(dateString);








[p, tbl, stats] = anova1(dataMatrix);
data = M(:, 1);
groups = M(:, 2);

[p, tbl, stats] = anova1(WB3(:,1), WB3(:,2))


[p, tbl, stats] = anova1(WB2(:,1), WB2(:,2))
