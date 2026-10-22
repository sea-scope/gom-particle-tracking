% Clear workspace
clear;

total = 3108;

% Set the working directory where the CSV files are stored
% cd('C:/Users/camer/NERACOOS Dropbox/Cameron Thompson/PT_results/PT_WB15_csv');
% run this in folder with csv files
% Create empty tables with specified columns
columns = ["Excel_Date", "Year", "Month", "Day", strcat("Strata_", string(14:48)), "SNE", "GB", "GOM", "WGOM", "EGOM", "SB", "Out"];
PT_record_15 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_30 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_45 = array2table(zeros(0, length(columns)), 'VariableNames', columns);
PT_record_60 = array2table(zeros(0, length(columns)), 'VariableNames', columns);

% Read all CSV files
file_list = dir('polygonIndex*.csv');
file_list = {file_list.name};

for i = 1:length(file_list)
    data = readtable(file_list{i}, 'ReadVariableNames', false);
    %data.Properties.VariableNames = {"Day_15", "Day_30", "Day_45", "Day_60"};

    file = file_list{i};
    % Extract date information
    date_string = regexp(file, '\d{8}', 'match');
    date = datetime(date_string, 'InputFormat', 'yyyyMMdd');
    excel_date = days(date - datetime('1899-12-30'));
    year = year(date);
    month = month(date);
    day = day(date);

    % Initialize strata vectors
    strata15 = zeros(1, 48);
    strata30 = zeros(1, 48);
    strata45 = zeros(1, 48);
    strata60 = zeros(1, 48);

    for t = 14:48
        strata15(t) = sum(data.Var1 == t);
        strata30(t) = sum(data.Var2 == t);
        strata45(t) = sum(data.Var3 == t);
        strata60(t) = sum(data.Var4 == t);
    end

    % Calculate the number of particles in the sub-regions for each strata
    SNE_15 = sum(strata15(14:25));
    GB_15 = sum(strata15(26:32));
    GOM_15 = sum(strata15(33:48));
    WGOM_15 = sum(strata15([33:37, 40, 41, 48]));
    EGOM_15 = sum(strata15([38, 39, 42:47]));
    SB_15 = strata15(48);
    Out_15 = total - sum(strata15(14:48));

    SNE_30 = sum(strata30(14:25));
    GB_30 = sum(strata30(26:32));
    GOM_30 = sum(strata30(33:48));
    WGOM_30 = sum(strata30([33:37, 40, 41, 48]));
    EGOM_30 = sum(strata30([38, 39, 42:47]));
    SB_30 = strata30(48);
    Out_30 = total - sum(strata30(14:48));

    SNE_45 = sum(strata45(14:25));
    GB_45 = sum(strata45(26:32));
    GOM_45 = sum(strata45(33:48));
    WGOM_45 = sum(strata45([33:37, 40, 41, 48]));
    EGOM_45 = sum(strata45([38, 39, 42:47]));
    SB_45 = strata45(48);
    Out_45 = total - sum(strata45(14:48));

    SNE_60 = sum(strata60(14:25));
    GB_60 = sum(strata60(26:32));
    GOM_60 = sum(strata60(33:48));
    WGOM_60 = sum(strata60([33:37, 40, 41, 48]));
    EGOM_60 = sum(strata60([38, 39, 42:47]));
    SB_60 = strata60(48);
    Out_60 = total - sum(strata60(14:48));

    strata15(36) = strata15(36) + strata15(48);
    strata30(36) = strata30(36) + strata30(48);
    strata45(36) = strata45(36) + strata45(48);
    strata60(36) = strata60(36) + strata60(48);

    % Create the vectors for each day
    PT_record_15_d = [excel_date, year, month, day, strata15(14:48), SNE_15, GB_15, GOM_15, WGOM_15, EGOM_15, SB_15, Out_15];
    PT_record_30_d = [excel_date, year, month, day, strata30(14:48), SNE_30, GB_30, GOM_30, WGOM_30, EGOM_30, SB_30, Out_30];
    PT_record_45_d = [excel_date, year, month, day, strata45(14:48), SNE_45, GB_45, GOM_45, WGOM_45, EGOM_45, SB_45, Out_45];
    PT_record_60_d = [excel_date, year, month, day, strata60(14:48), SNE_60, GB_60, GOM_60, WGOM_60, EGOM_60, SB_60, Out_60];

    % Append the data to the respective tables
    PT_record_15 = [PT_record_15; array2table(PT_record_15_d, 'VariableNames', columns)];
    PT_record_30 = [PT_record_30; array2table(PT_record_30_d, 'VariableNames', columns)];
    PT_record_45 = [PT_record_45; array2table(PT_record_45_d, 'VariableNames', columns)];
    PT_record_60 = [PT_record_60; array2table(PT_record_60_d, 'VariableNames', columns)];

clearvars -except PT_record_15 PT_record_30 PT_record_45 PT_record_60 i file_list total columns
disp(file);

end

% Write the tables to CSV files
writetable(PT_record_15, 'PT_record_15.csv');
writetable(PT_record_30, 'PT_record_30.csv');
writetable(PT_record_45, 'PT_record_45.csv');
writetable(PT_record_60, 'PT_record_60.csv');
