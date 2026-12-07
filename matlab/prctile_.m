function q = prctile_(x, pc)
%PRCTILE_ Percentiles without the Statistics Toolbox.
x = sort(x(:)); n = numel(x);
q = interp1((0.5:n)/n*100, x, pc, 'linear', 'extrap');
end
