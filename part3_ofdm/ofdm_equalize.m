function Z = ofdm_equalize(Y, H)
%OFDM_EQUALIZE  One-tap zero-forcing equalizer per subcarrier (channel known at the receiver).
%   Z = Y ./ H, element by element. For the AWGN channel H = 1, so Z = Y.
    Z = Y ./ H;
end
