function [buffer, state] = updateBuffer(buffer, newData, useNotch, state)
%UPDATEBUFFER Append rows to a fixed-length buffer, dropping the oldest ones.
%   [BUFFER, STATE] = UPDATEBUFFER(BUFFER, NEWDATA, true, STATE) also applies
%   the 55-65 Hz notch filter, keeping the filter state between calls.
if nargin < 3, useNotch = false; end
if nargin < 4, state = []; end
if useNotch
    [b, a] = notchCoefficients();
    if isempty(state)
        state = repmat(lfilterZi(b, a), 1, size(buffer, 2));
    end
    [newData, state] = filter(b, a, newData, state, 1);
end
buffer = [buffer; newData];
buffer = buffer(size(newData, 1) + 1:end, :);
end
