function F = simulate_fixings(p, M, antithetic, S0)
%SIMULATE_FIXINGS Risk-neutral USD/THB fixings (M x nFix) under GBM, exact sampling.
%   Drift r_d - r_f (THB domestic, USD foreign). Exact in distribution at the
%   fixing dates, so there is no time-step bias.
if nargin < 3, antithetic = false; end
if nargin < 4, S0 = p.S0; end
dt = diff([0, p.tFix]); n = numel(dt);
if antithetic, Mh = ceil(M/2); else, Mh = M; end
Z = randn(Mh, n);
if antithetic, Z = [Z; -Z]; Z = Z(1:M,:); end
inc = (p.rd - p.rf - 0.5*p.sigma^2)*dt + p.sigma*sqrt(dt).*Z;
F = S0 * exp(cumsum(inc, 2));
end
