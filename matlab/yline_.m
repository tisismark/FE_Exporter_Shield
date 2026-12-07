function yline_(y, lab)
%YLINE_ Horizontal reference line with a label (works in old MATLAB and Octave).
xl = xlim; plot(xl, [y y], '--'); text(xl(1), y, [' ' lab], 'VerticalAlignment', 'bottom');
end
