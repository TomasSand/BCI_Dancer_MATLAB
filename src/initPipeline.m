function p = initPipeline(fs)
%INITPIPELINE Buffers and parameters of the neurofeedback loop.
if fs ~= 256
    error('initPipeline:fs', 'The notch filter is designed for 256 Hz, got %g Hz.', fs);
end
bufferLength = 5;      % seconds of EEG kept
epochLength  = 1;      % seconds per FFT window
overlap      = 0.8;    % seconds shared by consecutive windows
shift        = epochLength - overlap;

p.fs           = fs;
p.epochSamples = epochLength * fs;
p.shiftSamples = floor(shift * fs);
p.eegBuffer    = zeros(bufferLength * fs, 1);
p.filterState  = [];
nWindows       = floor((bufferLength - epochLength) / shift + 1);
p.bandBuffer   = zeros(nWindows, 4);
end
