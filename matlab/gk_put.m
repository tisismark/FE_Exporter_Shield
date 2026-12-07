function v = gk_put(S, K, T, rd, rf, sig)
%GK_PUT Garman-Kohlhagen European FX put (THB per USD).
d1 = (log(S./K) + (rd - rf + 0.5*sig.^2).*T) ./ (sig.*sqrt(T));
d2 = d1 - sig.*sqrt(T);
v  = K.*exp(-rd.*T).*ncdf(-d2) - S.*exp(-rf.*T).*ncdf(-d1);
end
