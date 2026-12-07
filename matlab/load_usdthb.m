function [d, S] = load_usdthb(file)
%LOAD_USDTHB Read Date,Close CSV (base MATLAB / Octave, no toolbox).
fid = fopen(file, 'r'); fgetl(fid);
c = textscan(fid, '%s %f', 'Delimiter', ',');
fclose(fid);
d = datenum(c{1}, 'yyyy-mm-dd'); S = c{2};
end
