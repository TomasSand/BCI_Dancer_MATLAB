%MAIN_DANCER Real-time loop: EEG from LSL, neurofeedback metrics, polyphony.
%   Requires liblsl-Matlab on the MATLAB path and a running EEG LSL stream
%   at 256 Hz. Stop with Ctrl-C.
addpath(fullfile(fileparts(mfilename('fullpath')), 'src'));

channel = 1;                      % 1 = left ear (TP9) on a Muse
scales  = allScales(7);
scale   = scales(randi(size(scales, 1)), :);
bpm     = 90;
fsAudio = 44100;

lib = lsl_loadlib();
streams = lsl_resolve_byprop(lib, 'type', 'EEG', 1, 2);
if isempty(streams), error('Can''t find EEG stream.'), end
inlet = lsl_inlet(streams{1});
info = inlet.info();
p = initPipeline(info.nominal_srate());

history = [];
pending = [];
nextBar = tic;
barSeconds = 4 * 60 / bpm;
disp('Acquiring data. Press Ctrl-C to stop.')

while true
    chunk = inlet.pull_chunk();   % channels x samples
    if ~isempty(chunk)
        pending = [pending; double(chunk(channel, :)).']; %#ok<AGROW>
    end
    if numel(pending) < p.shiftSamples
        pause(0.01)
        continue
    end

    [p, m] = processChunk(p, pending(1:p.shiftSamples));
    pending(1:p.shiftSamples) = [];
    sendOsc('/pred', m.alphaDelta, '127.0.0.1', 12345);
    history(end + 1) = m.betaTheta; %#ok<SAGROW>

    if toc(nextBar) >= barSeconds
        isHigh = m.betaTheta > median(history, 'omitnan');
        voices = generatePolyphony(isHigh, scale);
        plotPolyphony(voices)
        levels = ["low" "high"];
        title(sprintf('Beta/Theta %.2f - %s attention', m.betaTheta, levels(isHigh + 1)))
        drawnow
        sound(synthesizePolyphony(voices, bpm, fsAudio), fsAudio)
        nextBar = tic;
    end
end
