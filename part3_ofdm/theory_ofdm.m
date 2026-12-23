function Pb = theory_ofdm(modName, chType, decoder, EbN0_dB)
%THEORY_OFDM Theoretical BER of the OFDM system (information bits), versus Eb/N0 in dB.
%
% PB = THEORY_OFDM(MODNAME, CHTYPE, DECODER, EBN0_DB)
%   modName  'bpsk' | 'qpsk' | '16qam'
%   chType   'awgn' | 'flat' | 'freqsel'
%   decoder  'none' (uncoded) | 'hard' (repetition 1/5, majority vote) | 'soft' (repetition 1/5, MRC)
%   Eb/N0 is per INFORMATION bit. The code has rate 1/rep, so every coded bit has Eb/N0/rep.
%
% Uncoded (exact for the Gray constellations used):
%   AWGN  BPSK, QPSK : Q(sqrt(2g))        16QAM : (1/4)[3Q(a) + 2Q(3a) - Q(5a)], a = sqrt(0.8g)
%   Rayleigh: every Q(m*sqrt(0.8g*x)) averages to f(0.4*m^2*g), f(c) = (1/2)(1 - sqrt(c/(1+c)))
%             BPSK, QPSK : f(g)             16QAM : (1/4)[3f(0.4g) + 2f(3.6g) - f(10g)]
% Coded, hard vote (majority of 5 independent copies):
%   freqsel : copies fade independently -> vote over the copy error probabilities at g/rep
%   flat    : copies share the fade      -> same vote, averaged over the fade (numerical integral)
%   awgn    : same vote with the AWGN copy error probability
%   16QAM   : the two bit types have different error probabilities, and the copies of an
%             information bit have the same bit value, so the formula conditions on that value.
%             It neglects the weak correlation between copies that share partner bits, so for
%             16QAM it is APPROXIMATE (within about 10 percent). BPSK and QPSK are exact.
% Coded, soft (BPSK, QPSK only; 16QAM returns NaN):
%   freqsel : 5-branch maximum-ratio combining, branch SNR g/rep (closed form)
%   flat    : the 5 copies share one fade, so they add coherently: same as the uncoded Rayleigh curve
%   awgn    : same as the uncoded AWGN curve (the repetition code costs nothing with soft combining)
% See also OFDM_SIM.

modName = lower(modName); chType = lower(chType); decoder = lower(decoder);
c = ofdm_config(); rep = c.rep;
g = 10 .^ (EbN0_dB / 10);
Pb = zeros(size(g));

switch decoder
    case 'none'
        Pb = uncoded(modName, chType, g);

    case 'hard'
        frac = copy_types(modName, rep);
        switch chType
            case 'awgn'
                Pb = coded_hard(modName, 'awgn', g / rep, frac, rep);
            case 'freqsel'
                Pb = coded_hard(modName, 'ray', g / rep, frac, rep);
            case 'flat'
                for i = 1:numel(g)
                    f = @(t) exp(-t) .* coded_hard(modName, 'awgn', g(i) * t / rep, frac, rep);
                    Pb(i) = integral(f, 0, Inf, 'AbsTol', 1e-15, 'RelTol', 1e-8);
                end
            otherwise
                error('theory_ofdm:badChannel', 'Unknown channel "%s".', chType);
        end

    case 'soft'
        if strcmp(modName, '16qam'), Pb(:) = NaN; return; end
        switch chType
            case 'awgn',    Pb = uncoded(modName, 'awgn', g);
            case 'flat',    Pb = uncoded(modName, 'flat', g);
            case 'freqsel'
                gb = g / rep;                          % SNR of one branch (one copy)
                mu = sqrt(gb ./ (1 + gb));
                acc = zeros(size(g));
                for l = 0:rep-1
                    acc = acc + nchoosek(rep - 1 + l, l) * ((1 + mu) / 2) .^ l;
                end
                Pb = ((1 - mu) / 2) .^ rep .* acc;
            otherwise
                error('theory_ofdm:badChannel', 'Unknown channel "%s".', chType);
        end

    otherwise
        error('theory_ofdm:badDecoder', 'decoder must be none, hard or soft.');
end
end

% ------------------------------------------------------------------------------------------
function Pb = uncoded(modName, chType, g)
kind = 'ray'; if strcmp(chType, 'awgn'), kind = 'awgn'; end
[pA, pB1, pB0] = type_pe(modName, kind, g);
Pb = (pA + 0.5 * (pB1 + pB0)) / 2;     % average over the two bit types (equal for BPSK, QPSK)
end

function [pA, pB1, pB0] = type_pe(modName, kind, g)
% Error probability of one coded bit at Eb/N0 = g (linear), per bit type.
%   pA  : first or third bit of a 16QAM symbol (sign bit), averaged over the other bit
%   pB1 : second or fourth bit, when its value is 1 (inner levels +-1)
%   pB0 : second or fourth bit, when its value is 0 (outer levels +-3)
% For BPSK and QPSK all three are the same.
Q = @(x) 0.5 * erfc(x / sqrt(2));
f = @(cc) 0.5 * (1 - sqrt(cc ./ (1 + cc)));
if ~strcmp(modName, '16qam')
    if strcmp(kind, 'awgn'), pA = Q(sqrt(2 * g)); else, pA = f(g); end
    pB1 = pA; pB0 = pA;
    return
end
if strcmp(kind, 'awgn')
    a = sqrt(0.8 * g);
    q1 = Q(a); q3 = Q(3 * a); q5 = Q(5 * a);
else
    q1 = f(0.4 * g); q3 = f(0.4 * 9 * g); q5 = f(0.4 * 25 * g);
end
pA  = 0.5 * (q1 + q3);
pB1 = q1 + q3;
pB0 = q1 - q5;
end

function Pb = coded_hard(modName, kind, g, frac, rep)
% Information BER after the majority vote. g = Eb/N0 of one CODED bit (linear), any size.
[pA, pB1, pB0] = type_pe(modName, kind, g);
need = (rep + 1) / 2;                  % copies in error needed to lose the vote
Pb = zeros(size(g));
for n1 = 0:rep                         % n1 copies of type A, rep-n1 of type B
    Pb = Pb + frac(n1+1) * 0.5 * (vote_fail(n1, pA, rep - n1, pB1, need) + ...
                                  vote_fail(n1, pA, rep - n1, pB0, need));
end
end

function s = vote_fail(n1, p1, n2, p2, need)
% P(at least NEED wrong copies), n1 copies with error prob p1 and n2 copies with p2, independent.
s = zeros(size(p1));
for a = 0:n1
    for b = 0:n2
        if a + b >= need
            s = s + (nchoosek(n1, a) * nchoosek(n2, b)) .* ...
                    (p1.^a .* (1 - p1).^(n1 - a) .* p2.^b .* (1 - p2).^(n2 - b));
        end
    end
end
end

function frac = copy_types(modName, rep)
% frac(n1+1) = fraction of information bits with n1 of their rep copies on a type-A bit position.
p = ofdm_params(modName);
[~, iperm] = ofdm_perm(p.il(1), p.il(2));
Ninfo = p.Ninfo_coded;
cnt = zeros(1, rep + 1);
for i = 1:Ninfo
    q = rep * (i - 1) + (1:rep);       % positions of the copies before the interleaver
    t = iperm(q);                      % positions after the interleaver (1-based)
    nA = sum(mod(mod(t - 1, p.k), 2) == 0);   % 1st or 3rd bit of a symbol
    cnt(nA + 1) = cnt(nA + 1) + 1;
end
frac = cnt / Ninfo;
end
