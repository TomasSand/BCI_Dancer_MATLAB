function scales = allScales(nNotes)
%ALLSCALES Every scale of NNOTES notes within an octave, starting on C.
%   Each row holds semitone offsets from the root.
validateattributes(nNotes, {'numeric'}, {'scalar', 'integer', '>=', 3, '<=', 11});
steps = nchoosek(1:11, nNotes - 1);
scales = [zeros(size(steps, 1), 1), steps];
end
