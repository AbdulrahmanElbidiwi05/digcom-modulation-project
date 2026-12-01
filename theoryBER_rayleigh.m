function P = theoryBER_rayleigh(modType, EbNo_dB)
% THEORYBER_RAYLEIGH  Theoretical BER over Rayleigh flat fading (average Eb/No = EbNo_dB).
%   Averaging the AWGN expression 0.5*erfc(sqrt(a*g)) over g ~ exponential(mean EbNo) gives
%       0.5*(1 - sqrt(a*EbNo / (1 + a*EbNo)))
%   BPSK  : exact,  a = 1
%   QPSK  : exact (Gray, independent I/Q branches), same curve as BPSK per bit
%   16QAM : tight Gray-coded approximation, a = 0.4, scaled by 3/4 (same form as Part 1)
    EbNo = 10.^(EbNo_dB/10);
    avg  = @(a) 1 - sqrt(a*EbNo ./ (1 + a*EbNo));     % average of erfc(sqrt(a*g))
    switch upper(modType)
        case {'BPSK', 'QPSK'}, P = 0.5   * avg(1);
        case '16QAM',          P = 3/8   * avg(0.4);
        otherwise, error('Unknown modulation: %s', modType);
    end
end
