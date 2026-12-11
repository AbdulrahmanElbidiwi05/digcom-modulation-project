function BER = simBER_coded(modType, code, EbNo_dB, nBlocks)
% SIMBER_CODED  Monte-Carlo BER over AWGN with a block code (hard-decision decoding).
%   code    : struct with fields type ('hamming' | 'bch'), n, k, t
%   EbNo_dB : Eb/No per INFORMATION bit (README convention 5)
%   nBlocks : number of codewords (rounded up to a multiple of the bits per symbol,
%             so the coded bit stream fills whole symbols; n is odd for all our codes)
%
%   chain: info bits -> encode -> mapper -> + noise -> demapper -> decode -> BER
%   Energy: the mapper gives the energy per CODED bit (Eb_m). The energy per information
%   bit is Eb_m/R, so  No = Eb_m / (R * EbNo)  with R = k/n.
    kb      = bitsPerSymbol(modType);
    nBlocks = kb * ceil(nBlocks / kb);
    R       = code.k / code.n;

    bits = randi([0 1], 1, code.k * nBlocks);
    cw   = encodeBlocks(bits, code);
    [s, Eb] = mapper(cw, modType);

    BER = zeros(size(EbNo_dB));
    for i = 1:numel(EbNo_dB)
        No   = Eb / (R * 10^(EbNo_dB(i)/10));
        r    = s + genNoise(size(s), No);
        cwRx = demapper(r, modType);
        BER(i) = mean(decodeBlocks(cwRx, code) ~= bits);
    end
end

function cw = encodeBlocks(bits, code)
% Each row of M is one message word (k columns); each row of C is one codeword (n columns).
    M = reshape(bits, code.k, []).';
    switch code.type
        case 'hamming'
            C = encode(M, code.n, code.k, 'hamming/binary');
        case 'bch'
            g = bchenc(gf(M), code.n, code.k);
            C = double(g.x);
        otherwise
            error('Unknown code type: %s', code.type);
    end
    cw = reshape(C.', 1, []);
end

function bits = decodeBlocks(cwRx, code)
    Rm = reshape(cwRx, code.n, []).';
    switch code.type
        case 'hamming'
            D = decode(Rm, code.n, code.k, 'hamming/binary');
        case 'bch'
            d = bchdec(gf(Rm), code.n, code.k);
            D = double(d.x);
        otherwise
            error('Unknown code type: %s', code.type);
    end
    bits = reshape(D.', 1, []);
end
