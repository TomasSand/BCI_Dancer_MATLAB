function audio = synthesizePolyphony(voices, bpm, fsAudio)
%SYNTHESIZEPOLYPHONY Render one bar of VOICES with sine tones.
wholeNote = 4 * 60 / bpm;
audio = zeros(round(wholeNote * fsAudio), 1);
for k = 1:numel(voices)
    edges = round([0, cumsum(voices(k).duration)] * wholeNote * fsAudio);
    for n = 1:numel(voices(k).midi)
        if isnan(voices(k).midi(n)), continue, end
        idx = (edges(n) + 1:edges(n + 1)).';
        t = (0:numel(idx) - 1).' / fsAudio;
        fade = min(1, min(t, flipud(t)) / 0.01);
        freq = 440 * 2 ^ ((voices(k).midi(n) - 69) / 12);
        audio(idx) = audio(idx) + fade .* sin(2 * pi * freq * t) / numel(voices);
    end
end
end
