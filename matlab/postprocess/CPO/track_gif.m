% Get a list of all PNG files in the current directory
png_files = dir('*.png');

filename = 'SBNMS_track.gif';

for idx = 1:length(png_files)
    % Read the current image
    current_image = imread(png_files(idx).name);
    [A, map] = rgb2ind(current_image, 256);
    
    % Write to GIF
    if idx == 1
        imwrite(A, map, filename, 'gif', 'LoopCount', Inf, 'DelayTime', 0.2);
    else
        imwrite(A, map, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.2);
    end
end
