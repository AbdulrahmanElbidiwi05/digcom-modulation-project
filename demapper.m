function bits = demapper(r, modType)
%   modType : 'BPSK' | 'QPSK' | '8PSK' | '16QAM' | 'BFSK'

    r = r(:).';

    switch upper(modType)
        case 'BPSK'                                   % sign of the real part
            bits = real(r) > 0;

        case 'QPSK'                                   % I and Q are independent BPSK
            bits = reshape([real(r) > 0; imag(r) > 0], 1, []);

        case '8PSK'                                   % closest of the 8 points
            pos   = [0 1 3 2 7 6 4 5];
            const = exp(1j*(pi/4)*pos);
            [~, idx] = min(abs(r - const.'), [], 1);  % 8 x N distances -> closest point
            dh   = idx - 1;                           % decided label (0..7)
            bits = reshape([bitget(dh,3); bitget(dh,2); bitget(dh,1)], 1, []);

        case '16QAM'                                  % nearest level on each axis
            levSorted = [-3 -1 1 3];
            grayDec   = [ 0  1 3 2];                  % 2-bit label of each level
            [~, iI] = min(abs(real(r) - levSorted.'), [], 1);
            [~, iQ] = min(abs(imag(r) - levSorted.'), [], 1);
            dI = grayDec(iI);   dQ = grayDec(iQ);
            bits = reshape([bitget(dI,2); bitget(dI,1); bitget(dQ,2); bitget(dQ,1)], 1, []);

        case 'BFSK'                                   % decide 1 if r2 > r1
            bits = imag(r) > real(r);

        otherwise
            error('Unknown modulation: %s', modType);
    end

    bits = double(bits);
end
