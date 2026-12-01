%RUN_TESTS Compare with the Python reference and check the generators.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'src'));
rng(0)

signal = readmatrix(fullfile(here, 'input.csv'));
reference = readmatrix(fullfile(here, 'reference.csv'));
p = initPipeline(256);
result = zeros(size(reference));
for k = 1:size(reference, 1)
    [p, m] = processChunk(p, signal((k - 1) * p.shiftSamples + (1:p.shiftSamples)));
    result(k, :) = [m.alphaDelta, m.betaTheta, m.thetaAlpha];
end
relativeError = max(abs(result(:) - reference(:)) ./ max(1, abs(reference(:))));
fprintf('Max relative difference from Python: %.3g\n', relativeError);
assert(relativeError < 1e-8)

assert(p.shiftSamples == 51 && size(p.bandBuffer, 1) == 21)
assert(size(allScales(7), 1) == 462)
assert(isequal(oscMessage('/pred', 1), ...
       uint8([47 112 114 101 100 0 0 0 44 102 0 0 63 128 0 0])))

for isHigh = [true false]
    for trial = 1:500
        voices = generatePolyphony(isHigh, [0 2 4 5 7 9 11]);
        assert(numel(voices) == 4)
        for k = 1:4
            assert(abs(sum(voices(k).duration) - 1) < 1e-12)
            if isHigh
                assert(all(ismember(voices(k).duration, [1/4 1/8 1/16])))
            else
                assert(all(ismember(voices(k).duration, [1 1/2 1/4])))
            end
        end
    end
end
audio = synthesizePolyphony(voices, 90, 8000);
assert(max(abs(audio)) <= 1)
disp('All tests passed.')

% OSC delivery over the local network interface
receiver = java.net.DatagramSocket(0);
receiver.setSoTimeout(2000);
sendOsc('/pred', 0.5, '127.0.0.1', receiver.getLocalPort());
packet = java.net.DatagramPacket(zeros(1, 64, 'int8'), 64);
receiver.receive(packet);
data = typecast(packet.getData(), 'uint8');
assert(isequal(data(1:packet.getLength()).', oscMessage('/pred', 0.5)))
receiver.close();
disp('OSC loopback passed.')
