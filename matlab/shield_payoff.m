function [pay, A, Kst, hit] = shield_payoff(F, p)
%SHIELD_PAYOFF Exporter's payoff per USD at maturity (THB per USD).
%   A   = average of the fixings
%   Kst = K1 if any fixing >= L (lock-in), else K0
%   pay = max(Kst - A, 0) - part*max(A - C, 0)
A   = mean(F, 2);
hit = any(F >= p.L, 2);
Kst = p.K0 + (p.K1 - p.K0)*hit;
pay = max(Kst - A, 0) - p.part*max(A - p.C, 0);
end
