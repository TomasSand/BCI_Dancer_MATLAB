function voices = generatePolyphony(isHighAttention, scale)
%GENERATEPOLYPHONY One bar for each of four voices on the chosen scale.
%   VOICES(k).duration is in whole notes (all positive) and VOICES(k).midi is
%   the MIDI note of each figure, NaN for rests.
roots = [72, 60, 48, 36];   % C in four registers
for k = 1:numel(roots)
    values = generateRhythm(isHighAttention);
    midi = roots(k) + scale(randi(numel(scale), size(values)));
    midi(values < 0) = NaN;
    voices(k).duration = abs(values); %#ok<AGROW>
    voices(k).midi = midi; %#ok<AGROW>
end
end
