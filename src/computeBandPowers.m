function features = computeBandPowers(eegData, fs)
%COMPUTEBANDPOWERS log10 mean spectral amplitude per band.
%   EEGDATA is samples x channels. The output is a row vector ordered
%   [delta(all channels), theta, alpha, beta].
n = size(eegData, 1);
window = 0.54 - 0.46 * cos(2 * pi * (0:n - 1).' / (n - 1));   % Hamming
x = (eegData - mean(eegData, 1)) .* window;

nfft = 2 ^ nextpow2(n);
Y = fft(x, nfft, 1) / n;
psd = 2 * abs(Y(1:nfft / 2, :));
f = fs / 2 * linspace(0, 1, nfft / 2);

features = log10([mean(psd(f < 4, :), 1), ...
                  mean(psd(f >= 4 & f <= 8, :), 1), ...
                  mean(psd(f >= 8 & f <= 12, :), 1), ...
                  mean(psd(f >= 12 & f < 30, :), 1)]);
end
