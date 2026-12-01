function values = generateRhythm(isHighAttention)
%GENERATERHYTHM One random 4/4 bar of rhythmic figures.
%   Values are fractions of a whole note; negative values are rests.
%   High attention uses quarters, eighths and sixteenths; low attention
%   uses whole, half and quarter notes.
if isHighAttention
    figures = [1/4, 1/8, 1/16];
else
    figures = [1, 1/2, 1/4];
end
values = [];
remaining = 1;
while remaining > 0
    fitting = figures(figures <= remaining);
    d = fitting(randi(numel(fitting)));
    remaining = remaining - d;
    if rand < 0.5, d = -d; end
    values(end + 1) = d; %#ok<AGROW>
end
end
