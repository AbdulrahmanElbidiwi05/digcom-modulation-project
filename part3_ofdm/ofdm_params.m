function p = ofdm_params(modName)
% OFDM_PARAMS  Per-modulation numbers.
%   p.k            bits per subcarrier
%   p.il           interleaver size [rows cols]
%   p.Ncoded       bits at the mapper input per OFDM symbol (= N * k, all subcarriers used)
%   p.Ninfo_coded  information bits per OFDM symbol with the rate-1/5 repetition code
%   p.Npad         zeros appended after repetition so that the mapper gets exactly Ncoded bits
c = ofdm_config();
switch lower(modName)
    case 'bpsk',  p.k = 1; p.il = [16 16];
    case 'qpsk',  p.k = 2; p.il = [32 16];
    case '16qam', p.k = 4; p.il = [32 32];
    otherwise, error('Unknown modulation: %s', modName);
end
p.Ncoded      = c.N * p.k;
p.Ninfo_coded = floor(p.Ncoded / c.rep);
p.Npad        = p.Ncoded - c.rep * p.Ninfo_coded;
end
