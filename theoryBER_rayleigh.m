function P = theoryBER_rayleigh(modType, EbNo_dB)
% THEORYBER_RAYLEIGH  Theoretical BER over Rayleigh flat fading (average Eb/No = EbNo_dB).
%   Averaging the AWGN expression erfc(sqrt(a*g)) over g ~ exponential(mean EbNo) gives
%       1 - sqrt(a*EbNo / (1 + a*EbNo))
%   BPSK  : exact, 0.5*erfc(sqrt(g)) averaged
%   QPSK  : exact (Gray, independent I/Q branches), same curve as BPSK per bit
%   16QAM : exact for the Gray mapping. The AWGN bit error rate is
%             3/8*erfc(x) + 1/4*erfc(3x) - 1/8*erfc(5x),   x = sqrt(0.4*g)
%           (the nearest-neighbour term alone underestimates it under fading, because
%            errors happen in deep fades, i.e. at low instantaneous SNR).
    EbNo = 10.^(EbNo_dB/10);
    avg  = @(a) 1 - sqrt(a*EbNo ./ (1 + a*EbNo));     % average of erfc(sqrt(a*g))
    switch upper(modType)
        case {'BPSK', 'QPSK'}, P = 0.5 * avg(1);
        case '16QAM',          P = 3/8 * avg(0.4) + 1/4 * avg(3.6) - 1/8 * avg(10);
        otherwise, error('Unknown modulation: %s', modType);
    end
end
