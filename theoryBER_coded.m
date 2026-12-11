function P = theoryBER_coded(code, modType, EbNo_dB)
% THEORYBER_CODED  Approximate post-decoding BER of a hard-decision block code over AWGN.
%   EbNo_dB is per information bit. The channel sees energy per coded bit = R*Eb, so the raw
%   channel bit error probability is p = theoryBER(modType, EbNo_dB + 10*log10(R)).
%   A word with j channel errors is wrong when j > t, giving about
%       Pb ~= (1/n) * sum_{j=t+1}^{n} (j + extra) * C(n,j) * p^j * (1-p)^(n-j)
%   extra = 1 for Hamming codes: they are perfect, so the decoder always "corrects" one bit
%           and miscorrects to a wrong codeword, adding one more bit error.
%   extra = 0 for BCH: with t = 18 most failures are left uncorrected (j bit errors).
%   Bit errors are treated as independent (an approximation, especially for 16QAM).
    R     = code.k / code.n;
    p     = theoryBER(modType, EbNo_dB + 10*log10(R));
    extra = strcmp(code.type, 'hamming');
    n     = code.n;
    j     = (code.t + 1):n;
    logC  = gammaln(n+1) - gammaln(j+1) - gammaln(n-j+1);

    P = zeros(size(p));
    for i = 1:numel(p)
        P(i) = sum((j + extra) .* exp(logC + j*log(p(i)) + (n-j)*log1p(-p(i)))) / n;
    end
end
