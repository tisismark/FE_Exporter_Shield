function y = ncdf(x)
%NCDF Standard normal CDF (base MATLAB, no toolbox needed).
y = 0.5 * erfc(-x ./ sqrt(2));
end
