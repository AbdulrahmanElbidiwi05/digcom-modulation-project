function bits = ofdm_demap(z, modName)
%OFDM_DEMAP  Hard-decision demapper (inverse of OFDM_MAP).
%
%   BITS = OFDM_DEMAP(Z, MODNAME) decides, for every received complex symbol, which
%   bits were most likely sent (nearest constellation point = minimum distance).
%
%   Inputs
%     z        complex symbols with the same scaling as the OFDM_MAP output (Eb = 1),
%              normally after equalization. Row, column or matrix; a matrix is read
%              column by column.
%     modName  'bpsk' | 'qpsk' | '16qam'   (case-insensitive)
%   Output
%     bits     1 x (k*numel(z)) row vector of 0/1, in the bit order OFDM_MAP consumed.
%
%   Decision rules (thresholds are half-way between neighbouring points)
%     BPSK  : bit = real(z) > 0
%     QPSK  : b0 = real(z) > 0,  b1 = imag(z) > 0
%     16QAM : multiply by sqrt(2.5) so the levels are -3 -1 +1 +3 on each axis, then
%             first bit = (level > 0), second bit = (|level| < 2)

    z       = z(:).';
    modName = lower(modName);
 
    switch modName
        case 'bpsk'
            bits = double(real(z) > 0);
 
        case 'qpsk'
            b = zeros(2, numel(z));
            b(1,:) = real(z) > 0;
            b(2,:) = imag(z) > 0;
            bits = b(:).';
 
        case '16qam'
            zs = z * sqrt(2.5);
            b  = zeros(4, numel(z));
            b(1,:) = real(zs) > 0;
            b(2,:) = abs(real(zs)) < 2;
            b(3,:) = imag(zs) > 0;
            b(4,:) = abs(imag(zs)) < 2;
            bits = b(:).';
 
        otherwise
            error('ofdm_demap:badModulation', ...
                  'Unknown modulation "%s" (use bpsk, qpsk or 16qam).', modName);
    end
end
