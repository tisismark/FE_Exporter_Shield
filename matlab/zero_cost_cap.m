function C = zero_cost_cap(p, M, seed)
%ZERO_COST_CAP Cap C that makes the Shield worth zero (common random numbers).
if nargin < 3, seed = 1; end
set_seed(seed);
F  = simulate_fixings(p, M, true);
df = exp(-p.rd*p.T);
A   = mean(F, 2); hit = any(F >= p.L, 2);
Kst = p.K0 + (p.K1 - p.K0)*hit;
fl  = mean(max(Kst - A, 0));
f   = @(C) df*(fl - p.part*mean(max(A - C, 0)));
C   = fzero(f, [p.S0*0.9, p.S0*1.3]);
end
