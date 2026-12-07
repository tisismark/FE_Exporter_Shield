%RUN_ALL  Exporter's Shield: full analysis for the report.
%   Runs in MATLAB (no toolboxes) or GNU Octave. Writes result tables to
%   ../results and, when MAKE_PLOTS is true, figures to ../figures.
%   Sections: 1 data & estimation, 2 pricing & convergence, 3 zero-cost cap,
%   4 value vs spot, 5 sensitivity, 6 exporter outcome distribution,
%   7 bank hedging & VaR/ES, 8 historical backtest.
clear; clc;
MAKE_PLOTS = ~exist('OCTAVE_VERSION', 'builtin');   % plots on in MATLAB
here = fileparts(mfilename('fullpath')); if isempty(here), here = pwd; end
resDir = fullfile(here, '..', 'results'); figDir = fullfile(here, '..', 'figures');
if ~exist(resDir, 'dir'), mkdir(resDir); end
if MAKE_PLOTS && ~exist(figDir, 'dir'), mkdir(figDir); end
p = shield_params();
M = 200000;                                   % paths for pricing

%% 1. Data and parameter estimation
est = estimate_params(fullfile(here, '..', 'data', 'USDTHB_daily.csv'));
fprintf('\n== 1. Estimation (%d returns) ==\n', numel(est.r));
fprintf('sigma %.4f | 1y %.4f | EWMA %.4f | skew %.3f | exkurt %.3f | JB %.1f\n', ...
    est.sigma, est.sigma1y, est.sigmaEWMA, est.skew, est.exkurt, est.JB);
fid = fopen(fullfile(resDir, 'estimation.csv'), 'w');
fprintf(fid, 'stat,value\nsigma,%.6f\nsigma1y,%.6f\nsigmaEWMA,%.6f\nmu_hist,%.6f\nskew,%.6f\nexkurt,%.6f\nJB,%.3f\n', ...
    est.sigma, est.sigma1y, est.sigmaEWMA, est.mu, est.skew, est.exkurt, est.JB);
fclose(fid);
if MAKE_PLOTS
    figure; plot(est.dates, est.S, 'b-'); hold on;
    yline_(p.K0, 'Floor K0'); yline_(p.K1, 'Locked floor K1'); yline_(p.C, 'Cap C'); yline_(p.L, 'Trigger L');
    datetick('x', 'yyyy'); ylabel('THB per USD'); title('USD/THB with Shield levels');
    print(gcf, fullfile(figDir, 'fig1_history.png'), '-dpng', '-r150');
end

%% 2. Pricing (GBM, risk-neutral): benchmarks, plain vs control variate
fprintf('\n== 2. Pricing (THB per USD, value to exporter) ==\n');
vanilla = gk_put(p.S0, p.K0, p.T, p.rd, p.rf, p.sigma);
q = p; q.K1 = p.K0; q.part = 0; q.C = 1e9;                      % plain Asian put K0
asianPut = price_shield(q, M, 11, true);
q = p; q.part = 0; q.C = 1e9;                                   % lock-in put only
lockPut  = price_shield(q, M, 11, true);
q = p; q.K1 = p.K0;                                             % plain collar, no lock-in
plainCollar = price_shield(q, M, 11, true);
g0 = price_shield(p, M, 11, false);  g1 = price_shield(p, M, 11, true);
fprintf('Vanilla GK put K0       %.4f\n', vanilla);
fprintf('Plain Asian put K0      %.4f (se %.4f)\n', asianPut.price, asianPut.se);
fprintf('Lock-in Asian put       %.4f (se %.4f)\n', lockPut.price, lockPut.se);
fprintf('Shield plain MC %.4f (se %.5f) | CV %.4f (se %.5f) | VR factor %.1f\n', g0.price, g0.se, g1.price, g1.se, (g0.se/g1.se)^2);
fprintf('P(lock-in) %.3f\n', g1.pLock);
fid = fopen(fullfile(resDir, 'pricing.csv'), 'w');
fprintf(fid, 'item,value,se\nvanilla_put_K0,%.6f,0\nasian_put_K0,%.6f,%.6f\nlock_put,%.6f,%.6f\nplain_collar_C,%.6f,%.6f\n', vanilla, asianPut.price, asianPut.se, lockPut.price, lockPut.se, plainCollar.price, plainCollar.se);
fprintf(fid, 'shield_plain,%.6f,%.6f\nshield_cv,%.6f,%.6f\npLock,%.6f,0\n', g0.price, g0.se, g1.price, g1.se, g1.pLock);
fclose(fid);

% convergence: price and 95% CI vs number of paths
Ms = [1e3 2e3 5e3 1e4 2e4 5e4 1e5 2e5];
conv = zeros(numel(Ms), 5);
for i = 1:numel(Ms)
    a = price_shield(p, Ms(i), 21, false); b = price_shield(p, Ms(i), 21, true);
    conv(i,:) = [Ms(i), a.price, a.se, b.price, b.se];
end
csvwrite(fullfile(resDir, 'convergence.csv'), conv);
if MAKE_PLOTS
    figure; semilogx(Ms, conv(:,2), 'b-o', Ms, conv(:,4), 'r-s'); hold on;
    semilogx(Ms, conv(:,2) + 1.96*conv(:,3), 'b:', Ms, conv(:,2) - 1.96*conv(:,3), 'b:');
    semilogx(Ms, conv(:,4) + 1.96*conv(:,5), 'r:', Ms, conv(:,4) - 1.96*conv(:,5), 'r:');
    legend('Plain MC', 'Antithetic + control variates'); xlabel('Paths'); ylabel('Price (THB per USD)');
    title('Monte Carlo convergence'); print(gcf, fullfile(figDir, 'fig3_convergence.png'), '-dpng', '-r150');
end

%% 3. Zero-cost cap
Cg = zero_cost_cap(p, M, 31);
q = p; q.K1 = p.K0; Cplain = zero_cost_cap(q, M, 31);
fprintf('\n== 3. Fair zero-cost cap %.3f (plain collar, no lock-in: %.3f) | quoted %.2f\n', Cg, Cplain, p.C);
fprintf('Bank margin at quoted cap: %.4f THB/USD = THB %.0f per USD 1m\n', -g1.price, -g1.price*p.N);
fid = fopen(fullfile(resDir, 'caps.csv'), 'w');
fprintf(fid, 'item,value\nfair_cap,%.6f\nfair_cap_no_lockin,%.6f\nquoted_cap,%.6f\nbank_margin,%.6f\n', Cg, Cplain, p.C, -g1.price);
fclose(fid);

%% 4. Value to the exporter across spot (levels fixed in THB)
fprintf('\n== 4. Value vs spot ==\n');
spots = 31:0.25:36.5; vs = zeros(numel(spots), 2);
for i = 1:numel(spots)
    q = p; q.S0 = spots(i);
    vs(i,:) = [spots(i), price_shield(q, 50000, 51, true).price];
end
csvwrite(fullfile(resDir, 'value_vs_spot.csv'), vs);

%% 5. Sensitivity analysis
fprintf('\n== 5. Sensitivity ==\n');
sig = 0.04:0.01:0.14; sv = zeros(numel(sig), 3);
for i = 1:numel(sig)
    q = p; q.sigma = sig(i);
    sv(i,:) = [sig(i), price_shield(q, 50000, 61, true).price, zero_cost_cap(q, 50000, 61)];
end
csvwrite(fullfile(resDir, 'sens_sigma.csv'), sv);
Ls = 33.75:0.25:36.5; sl = zeros(numel(Ls), 3);
for i = 1:numel(Ls)
    q = p; q.L = Ls(i); a = price_shield(q, 50000, 62, true);
    sl(i,:) = [Ls(i), a.price, a.pLock];
end
csvwrite(fullfile(resDir, 'sens_trigger.csv'), sl);
K0s = 31.5:0.25:33.5; sk = zeros(numel(K0s), 2);
for i = 1:numel(K0s)
    q = p; q.K0 = K0s(i); sk(i,:) = [K0s(i), zero_cost_cap(q, 50000, 63)];
end
csvwrite(fullfile(resDir, 'sens_floor_cap.csv'), sk);
dfs = -0.05:0.01:0.01; sd = zeros(numel(dfs), 2);
for i = 1:numel(dfs)
    q = p; q.rf = p.rd - dfs(i); sd(i,:) = [dfs(i), price_shield(q, 50000, 64, true).price];
end
csvwrite(fullfile(resDir, 'sens_ratediff.csv'), sd);
q = p; q.part = 0.5; fprintf('Participating variant (50%%): zero-cost cap %.3f\n', zero_cost_cap(q, M, 31));
q = p; q.K0 = 32.0; fprintf('Lower floor 32.00: zero-cost cap %.3f\n', zero_cost_cap(q, M, 31));

%% 6. Exporter outcome distribution (risk-neutral simulation)
o = price_shield(p, M, 71, false);
eff = o.A + o.pay; fwd = p.S0*exp((p.rd - p.rf)*p.T);
pc = [5 25 50 75 95];
qa = prctile_(o.A, pc); qe = prctile_(eff, pc);
fprintf('\n== 6. Exporter rate percentiles (5/25/50/75/95) ==\nUnhedged %s\nShield   %s\nForward  %.3f\n', mat2str(qa, 4), mat2str(qe, 4), fwd);
csvwrite(fullfile(resDir, 'outcomes.csv'), [pc' qa' qe']);
fprintf('P(floor pays) %.3f | P(cap binds) %.3f\n', mean(o.pay > 0), mean(o.pay < 0));

%% 7. Bank risk management: delta hedging and VaR/ES
fprintf('\n== 7. Bank hedging (P&L per USD, THB) ==\n');
H1 = hedge_sim(p, 1000, 4000, 4, 81);              % weekly, world vol = pricing vol
H2 = hedge_sim(p, 1000, 4000, 4, 82, 0.12);        % weekly, realised vol 12% (vol risk)
H3 = hedge_sim(p, 300, 4000, 21, 83);              % daily
rows = {'unhedged', H1.unhedged; 'weekly', H1.pnl; 'weekly_vol12', H2.pnl; 'daily', H3.pnl};
fid = fopen(fullfile(resDir, 'hedging.csv'), 'w'); fprintf(fid, 'case,mean,sd,VaR95,ES95,VaR99\n');
for i = 1:size(rows,1)
    x = rows{i,2}; v95 = -prctile_(x, 5); es = -mean(x(x <= -v95)); v99 = -prctile_(x, 1);
    fprintf('%-14s mean %.4f sd %.4f VaR95 %.4f ES95 %.4f VaR99 %.4f\n', rows{i,1}, mean(x), std(x), v95, es, v99);
    fprintf(fid, '%s,%.6f,%.6f,%.6f,%.6f,%.6f\n', rows{i,1}, mean(x), std(x), v95, es, v99);
end
fclose(fid);
csvwrite(fullfile(resDir, 'hedge_pnl_weekly.csv'), H1.pnl);
csvwrite(fullfile(resDir, 'hedge_pnl_weekly_vol12.csv'), H2.pnl);
csvwrite(fullfile(resDir, 'hedge_unhedged.csv'), H1.unhedged);

%% 8. Historical backtest (rolling monthly starts, same moneyness)
bt = backtest_shield(p, est.dates, est.S);
fprintf('\n== 8. Backtest: %d start dates ==\n', numel(bt.S0));
fprintf('lock-in hit %.0f%% | floor paid %.0f%% | cap paid %.0f%% | mean (eff - A) %.3f THB/USD\n', ...
    100*mean(bt.hit), 100*mean(bt.floorPaid), 100*mean(bt.capPaid), mean(bt.eff - bt.A));
fid = fopen(fullfile(resDir, 'backtest.csv'), 'w'); fprintf(fid, 'start,S0,A,eff,hit\n');
for i = 1:numel(bt.S0), fprintf(fid, '%s,%.4f,%.4f,%.4f,%d\n', datestr(bt.date(i), 'yyyy-mm-dd'), bt.S0(i), bt.A(i), bt.eff(i), bt.hit(i)); end
fclose(fid);
fprintf('\nDone. Results in %s\n', resDir);

