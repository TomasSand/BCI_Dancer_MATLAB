function [p, metrics] = processChunk(p, chunk)
%PROCESSCHUNK Update the pipeline with new samples of one EEG channel.
%   METRICS has the fields alphaDelta, betaTheta and thetaAlpha.
[p.eegBuffer, p.filterState] = updateBuffer(p.eegBuffer, chunk(:), true, p.filterState);
epoch = p.eegBuffer(end - p.epochSamples + 1:end, :);
p.bandBuffer = updateBuffer(p.bandBuffer, computeBandPowers(epoch, p.fs));
smooth = mean(p.bandBuffer, 1);                 % [delta theta alpha beta]

metrics.alphaDelta = smooth(3) / smooth(1);     % relaxation
metrics.betaTheta  = smooth(4) / smooth(2);     % concentration
metrics.thetaAlpha = smooth(2) / smooth(3);
end
