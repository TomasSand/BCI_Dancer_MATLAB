function sendOsc(address, value, host, port)
%SENDOSC Send one float32 OSC message over UDP.
%   Uses the Java socket shipped with MATLAB, so no toolbox is needed.
persistent socket
if isempty(socket)
    socket = java.net.DatagramSocket();
end
data = typecast(oscMessage(address, value), 'int8');
socket.send(java.net.DatagramPacket(data, numel(data), ...
            java.net.InetAddress.getByName(host), port));
end
