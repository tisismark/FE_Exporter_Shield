function est = estimate_params(file)
%ESTIMATE_PARAMS GBM volatility and return diagnostics from daily USD/THB.
[d, S] = load_usdthb(file);
r  = diff(log(S)); n = numel(r);
est.dates = d; est.S = S; est.r = r;
est.sigma   = std(r)*sqrt(252);                        % GBM volatility (5y)
est.sigma1y = std(r(end-251:end))*sqrt(252);           % last 252 days
lam = 0.94; v = var(r(1:30));                          % RiskMetrics EWMA
for i = 1:n, v = lam*v + (1-lam)*r(i)^2; end
est.sigmaEWMA = sqrt(252*v);
est.mu = mean(r)*252;                                  % historical drift (not used in pricing)
m3 = mean((r-mean(r)).^3); m4 = mean((r-mean(r)).^4); s2 = mean((r-mean(r)).^2);
est.skew = m3/s2^1.5; est.exkurt = m4/s2^2 - 3;
est.JB = n/6*(est.skew^2 + est.exkurt^2/4);            % Jarque-Bera, ~ chi2(2)
end
