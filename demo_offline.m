%DEMO_OFFLINE Run the whole chain on simulated EEG, with no hardware.
addpath(fullfile(fileparts(mfilename('fullpath')), 'src'));
rng(1)

fs = 256;
t = (0:20 * fs - 1).' / fs;
betaGain = 5 + 25 * (t > 10);     % more beta activity in the second half
eeg = 20 * sin(2 * pi * 2 * t) + 10 * sin(2 * pi * 6 * t) + ...
      10 * sin(2 * pi * 10 * t) + betaGain .* sin(2 * pi * 20 * t) + ...
      5 * randn(size(t));

p = initPipeline(fs);
nSteps = floor(numel(eeg) / p.shiftSamples);
alphaDelta = zeros(nSteps, 1);
betaTheta = zeros(nSteps, 1);
for k = 1:nSteps
    idx = (k - 1) * p.shiftSamples + (1:p.shiftSamples);
    [p, m] = processChunk(p, eeg(idx));
    alphaDelta(k) = m.alphaDelta;
    betaTheta(k) = m.betaTheta;
end

scales = allScales(7);
scale = scales(randi(size(scales, 1)), :);
isHigh = betaTheta(end) > median(betaTheta);
voices = generatePolyphony(isHigh, scale);

figure
subplot(2, 1, 1)
plot((1:nSteps) * p.shiftSamples / fs, [alphaDelta, betaTheta])
legend('Alpha/Delta', 'Beta/Theta')
xlabel('Time (s)')
subplot(2, 1, 2)
plotPolyphony(voices)

fprintf('Scale (semitones from C): %s\n', mat2str(scale));
fprintf('Last Beta/Theta: %.3f, attention high: %d\n', betaTheta(end), isHigh);
if usejava('desktop')
    sound(synthesizePolyphony(voices, 90, 44100), 44100)
end
