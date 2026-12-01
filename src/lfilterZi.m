function zi = lfilterZi(b, a)
%LFILTERZI Steady-state filter state, equivalent to scipy.signal.lfilter_zi.
n = numel(a) - 1;
A = [-a(2:end).', [eye(n - 1); zeros(1, n - 1)]];
zi = (eye(n) - A) \ (b(2:end).' - a(2:end).' * b(1));
end
