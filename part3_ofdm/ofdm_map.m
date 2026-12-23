function s = ofdm_map(bits, modName)
%OFDM_MAP  Map a bit stream to complex constellation symbols (Gray mapping).
%
%   S = OFDM_MAP(BITS, MODNAME) converts a row vector of bits into complex symbols
%   using the same constellations as the single-carrier project (Figure 2).
%
%   Inputs
%     bits     1 x M vector of 0/1. M must be a multiple of the bits per symbol k.
%     modName  'bpsk' | 'qpsk' | '16qam'   (case-insensitive)
%   Output
%     s        1 x (M/k) complex row vector (one symbol per group of k bits).
%
%   Constellations (b0 is the first bit of every group)
%     BPSK  : 0 -> -1,  1 -> +1
%     QPSK  : b0 -> I, b1 -> Q, each bit 0 -> -1, 1 -> +1
%     16QAM : (b0 b1) -> I and (b2 b3) -> Q, each pair 00 -> -3, 01 -> -1, 11 -> +1, 10 -> +3
%
%   Normalization: Eb = 1 per coded bit, i.e. mean(abs(s).^2) = k (BPSK 1, QPSK 2, 16QAM 4).
 
    bits    = bits(:).';
    modName = lower(modName);
 
    if any(bits ~= 0 & bits ~= 1)
        error('ofdm_map:badBits', 'bits must contain only 0 and 1.');
    end
 
    switch modName
        case 'bpsk',  k = 1;
        case 'qpsk',  k = 2;
        case '16qam', k = 4;
        otherwise
            error('ofdm_map:badModulation', ...
                  'Unknown modulation "%s" (use bpsk, qpsk or 16qam).', modName);
    end
 
    if mod(numel(bits), k) ~= 0
        error('ofdm_map:badLength', ...
              'Number of bits (%d) must be a multiple of %d for %s.', ...
              numel(bits), k, upper(modName));
    end
 
    switch modName
        case 'bpsk'
            s = 2*bits - 1;
 
        case 'qpsk'
            b = reshape(bits, 2, []);
            I = 2*b(1,:) - 1;
            Q = 2*b(2,:) - 1;
            s = I + 1j*Q;
 
        case '16qam'
            b = reshape(bits, 4, []);
            I = pam4(b(1,:), b(2,:));
            Q = pam4(b(3,:), b(4,:));
            s = (I + 1j*Q) / sqrt(2.5);
    end
end
 
function a = pam4(x, y)
%PAM4  Gray mapping of two bits to one 4-level amplitude: 00 -> -3, 01 -> -1, 11 -> +1, 10 -> +3.
    a = (2*x - 1) .* (3 - 2*y);
end
