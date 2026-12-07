%MAKE_FIGURES  Draw the report figures from the CSV files written by run_all.m.
%   Run run_all.m first. Saves PNG files to ../figures. Base MATLAB only.
here = fileparts(mfilename('fullpath')); if isempty(here), here = pwd; end
R = fullfile(here, '..', 'results'); O = fullfile(here, '..', 'figures');
if ~exist(O, 'dir'), mkdir(O); end
p = shield_params();

% Figure 1: payoff diagram
A = linspace(30, 37, 500);
figure('Position', [100 100 1000 380]);
subplot(1,2,1);
plot(A, A, ':', A, min(max(A, p.K0), p.C), '-', A, min(max(A, p.K1), p.C), '--', 'LineWidth', 1.5);
legend('Unhedged', 'Shield, no lock-in', 'Shield, lock-in hit', 'Location', 'northwest');
xlabel('Average USD/THB (A)'); ylabel('Effective THB per USD'); title('Effective rate vs average');
subplot(1,2,2);
plot(A, max(p.K0 - A, 0) - max(A - p.C, 0), '-', A, max(p.K1 - A, 0) - max(A - p.C, 0), '--', 'LineWidth', 1.5);
xlabel('Average USD/THB (A)'); ylabel('THB per USD'); title('Payoff per USD at maturity');
legend('No lock-in', 'Lock-in hit');
print(gcf, fullfile(O, 'fig2_payoff.png'), '-dpng', '-r150');

% Figure 3: convergence
c = csvread(fullfile(R, 'convergence.csv'));
figure; semilogx(c(:,1), c(:,2), 'o-', c(:,1), c(:,4), 's-'); hold on;
semilogx(c(:,1), c(:,2) + 1.96*c(:,3), 'b:', c(:,1), c(:,2) - 1.96*c(:,3), 'b:');
semilogx(c(:,1), c(:,4) + 1.96*c(:,5), 'r:', c(:,1), c(:,4) - 1.96*c(:,5), 'r:');
legend('Plain MC', 'Antithetic + control variates'); xlabel('Paths'); ylabel('Value (THB per USD)');
title('Monte Carlo convergence (GBM)'); print(gcf, fullfile(O, 'fig3_convergence.png'), '-dpng', '-r150');

% Figure 4: value to the exporter vs spot
v = csvread(fullfile(R, 'value_vs_spot.csv'));
figure('Position', [100 100 600 380]);
plot(v(:,1), v(:,2), 'LineWidth', 1.5); grid on; xlabel('Spot'); ylabel('THB per USD'); title('Value to exporter vs spot');
print(gcf, fullfile(O, 'fig4_value_spot.png'), '-dpng', '-r150');

% Figure 5: sensitivities
s = csvread(fullfile(R, 'sens_sigma.csv')); t = csvread(fullfile(R, 'sens_trigger.csv'));
k = csvread(fullfile(R, 'sens_floor_cap.csv')); d = csvread(fullfile(R, 'sens_ratediff.csv'));
figure('Position', [100 100 1000 650]);
subplot(2,2,1); plot(100*s(:,1), s(:,3), 'LineWidth', 1.5); xlabel('Volatility (%)'); ylabel('Zero-cost cap'); title('Cap vs volatility');
subplot(2,2,2); plot(t(:,1), 100*t(:,3), 'LineWidth', 1.5); xlabel('Trigger L'); ylabel('P(lock-in) %'); title('Lock-in probability vs trigger');
subplot(2,2,3); plot(k(:,1), k(:,2), 'LineWidth', 1.5); xlabel('Initial floor K0'); ylabel('Zero-cost cap'); title('Floor vs cap');
subplot(2,2,4); plot(100*d(:,1), d(:,2), 'o-', 'LineWidth', 1.5); xlabel('r_{THB} - r_{USD} (%)'); ylabel('Value'); title('Value vs rate differential');
print(gcf, fullfile(O, 'fig5_sensitivity.png'), '-dpng', '-r150');

% Figure 6: hedging P&L
u = csvread(fullfile(R, 'hedge_unhedged.csv')); hg = csvread(fullfile(R, 'hedge_pnl_weekly.csv'));
hm = csvread(fullfile(R, 'hedge_pnl_weekly_vol12.csv'));
figure('Position', [100 100 1000 380]);
subplot(1,2,1); hist(u, 40); title('Bank P&L, unhedged'); xlabel('THB per USD');
subplot(1,2,2); edges = linspace(-0.5, 0.4, 50);
n1 = histc(hg, edges); n2 = histc(hm, edges); bar(edges, [n1(:) n2(:)], 'grouped');
legend('Weekly hedge, realised vol 8.56%', 'Weekly hedge, realised vol 12%'); title('Bank P&L, delta-hedged'); xlabel('THB per USD');
print(gcf, fullfile(O, 'fig6_hedging.png'), '-dpng', '-r150');

% Figure 7: backtest
fid = fopen(fullfile(R, 'backtest.csv')); fgetl(fid);
b = textscan(fid, '%s %f %f %f %f', 'Delimiter', ','); fclose(fid);
dd = b{4} - b{3}; dn = datenum(b{1}, 'yyyy-mm-dd');
figure('Position', [100 100 1000 380]); bar(dn, dd); datetick('x', 'yyyy');
ylabel('Shield rate - unhedged average (THB per USD)'); title('Historical backtest, rolling monthly starts');
print(gcf, fullfile(O, 'fig7_backtest.png'), '-dpng', '-r150');
disp('Figures saved.');
