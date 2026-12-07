function v = geo_collar_cf(p, K)
%GEO_COLLAR_CF Closed-form value under GBM of the GEOMETRIC-average collar
%   E[ max(K - G,0) - part*max(G - C,0) ] discounted, with fixed floor K.
%   ln G is normal (Kemna-Vorst, discrete fixings). Used as a control variate.
t  = p.tFix(:); n = numel(t);
m  = log(p.S0) + (p.rd - p.rf - 0.5*p.sigma^2) * mean(t);
v2 = p.sigma^2 * sum(sum(min(t, t'))) / n^2;
s  = sqrt(v2); F = exp(m + 0.5*v2);            % E[G]
df = exp(-p.rd*p.T);
d1 = @(X) (m - log(X) + v2)/s;  d2 = @(X) d1(X) - s;
put  = df*( K*ncdf(-d2(K)) - F*ncdf(-d1(K)) );
call = df*( F*ncdf(d1(p.C)) - p.C*ncdf(d2(p.C)) );
v = put - p.part*call;
end
