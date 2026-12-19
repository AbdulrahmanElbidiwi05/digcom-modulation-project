function [r, n] = channel(s, No)
% CHANNEL  AWGN channel:  r = s + n
    n = sqrt(No/2) * (randn(size(s)) + 1j*randn(size(s)));
    r = s + n;
end
