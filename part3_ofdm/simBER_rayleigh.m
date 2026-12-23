function BER = simBER_rayleigh(modType, EbNo_dB, N)
% SIMBER_RAYLEIGH  Monte-Carlo BER over a Rayleigh flat-fading channel + AWGN.
%   Channel is known at the receiver (channel inversion: r = y ./ h).
%   N : approximate number of bits (rounded up to a multiple of 12)
%
%   Model per symbol k:  y_k = h_k * s_k + n_k
%     h_k = hr + j*hi, hr, hi ~ N(0, 1/2)  ->  |h| is Rayleigh, E|h|^2 = 1
%     n_k : complex AWGN, variance No/2 per dimension (genNoise)
%   Fading is flat and independent from symbol to symbol (one h per symbol).
    N    = 12*ceil(N/12);                       % divisible by 1, 2, 3 and 4
    bits = randi([0 1], 1, N);
    [s, Eb] = mapper(bits, modType);

    BER = zeros(size(EbNo_dB));
    for k = 1:numel(EbNo_dB)
        No = Eb / 10^(EbNo_dB(k)/10);
        h  = (randn(size(s)) + 1j*randn(size(s))) / sqrt(2);   % fresh fading each Eb/No
        y  = h .* s + genNoise(size(s), No);
        r  = y ./ h;                                           % channel inversion
        BER(k) = mean(demapper(r, modType) ~= bits);
    end
end
