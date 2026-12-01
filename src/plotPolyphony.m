function plotPolyphony(voices)
%PLOTPOLYPHONY Piano-roll view of one bar.
cla
hold on
colors = lines(numel(voices));
for k = 1:numel(voices)
    starts = [0, cumsum(voices(k).duration(1:end - 1))];
    for n = find(~isnan(voices(k).midi))
        plot(starts(n) + [0, voices(k).duration(n)], voices(k).midi(n) * [1 1], ...
             'Color', colors(k, :), 'LineWidth', 5);
    end
end
hold off
xlim([0 1])
ylim([34 86])
xlabel('Position in the bar (whole notes)')
ylabel('MIDI note')
end
