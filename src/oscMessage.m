function bytes = oscMessage(address, value)
%OSCMESSAGE Encode an OSC message with a single float32 argument.
bytes = [padded(address), padded(',f'), typecast(swapbytes(single(value)), 'uint8')];
end

function out = padded(text)
out = uint8(text);
out(end + (1:4 - mod(numel(out), 4))) = 0;
end
