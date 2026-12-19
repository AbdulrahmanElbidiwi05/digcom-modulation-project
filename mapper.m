function [s, Eb, kb] = mapper(bits, modType)
%   [s, Eb, kb] = mapper(bits, modType)
%   modType : 'BPSK' | 'QPSK' | '8PSK' | '16QAM' | 'BFSK'
%   Eb      : average energy per bit of the constellation
%   kb      : number of bits per symbol

    bits = bits(:).';

    % ---- bits per symbol ----
    switch upper(modType)
        case {'BPSK', 'BFSK'},  kb = 1;
        case 'QPSK',            kb = 2;
        case '8PSK',            kb = 3;
        case '16QAM',           kb = 4;
        otherwise, error('Unknown modulation: %s', modType);
    end
    if mod(numel(bits), kb) ~= 0
        error('For %s the number of bits must be a multiple of %d.', modType, kb);
    end

    % ---- symbols ----
    switch upper(modType)
        case 'BPSK'                                   % 0 -> -1, 1 -> +1
            s  = 2*bits - 1;
            Eb = 1;

        case 'QPSK'                                   % b0 -> I, b1 -> Q
            B  = reshape(bits, 2, []);
            s  = (2*B(1,:) - 1) + 1j*(2*B(2,:) - 1);
            Eb = 1;

        case '8PSK'                                   % Gray code on the unit circle
            pos   = [0 1 3 2 7 6 4 5];                % position (x 45 deg) of label 0..7
            const = exp(1j*(pi/4)*pos);
            B  = reshape(bits, 3, []);
            s  = const(4*B(1,:) + 2*B(2,:) + B(3,:) + 1);
            Eb = 1/3;

        case '16QAM'                                  % (b0 b1) -> I, (b2 b3) -> Q
            lev = [-3 -1 3 1];                        % labels 00 01 10 11 (Gray)
            B  = reshape(bits, 4, []);
            s  = lev(2*B(1,:) + B(2,:) + 1) + 1j*lev(2*B(3,:) + B(4,:) + 1);
            Eb = 2.5;

        case 'BFSK'                                   % bit 0 -> (1,0), bit 1 -> (0,1)
            s  = (1 - bits) + 1j*bits;
            Eb = 1;
    end
end
