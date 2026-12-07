function out = price_shield(p, M, seed, useCV)
%PRICE_SHIELD Monte Carlo price of the Shield under GBM (THB per USD, to the exporter).
%   useCV = true adds antithetic variates and two control variates:
%     X1 = average rate A, with known mean sum(S0*exp((rd-rf)t_i))/n
%     X2 = geometric-average collar with floor K0 (closed form, geo_collar_cf)
if nargin < 3 || isempty(seed), seed = 1; end
if nargin < 4, useCV = false; end
set_seed(seed);
F  = simulate_fixings(p, M, useCV);
df = exp(-p.rd*p.T);
[pay, A, ~, hit] = shield_payoff(F, p);
Y = df*pay;
if useCV
    EA = mean(p.S0*exp((p.rd - p.rf)*p.tFix));
    G  = exp(mean(log(F), 2));
    X  = [df*A, df*(max(p.K0 - G, 0) - p.part*max(G - p.C, 0))];
    EX = [df*EA, geo_collar_cf(p, p.K0)];
    Xc = X - mean(X, 1);
    b  = (Xc'*Xc) \ (Xc'*(Y - mean(Y)));
    Y  = Y - (X - EX)*b;
end
out.price = mean(Y);
out.se    = std(Y)/sqrt(M);
out.pLock = mean(hit);
out.A     = A; out.pay = pay; out.F = F;
end
