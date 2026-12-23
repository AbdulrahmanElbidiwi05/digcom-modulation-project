function test_ofdm(which)
% TEST_OFDM  Staged self-checks for Part 3.
%   test_ofdm        runs every stage        test_ofdm(3)  runs stage 3 only        test_ofdm(1:4)  stages 1 to 4
%   TODO = function not written yet, PASS/FAIL = the check result, ERROR = your code crashed (read the message).
addpath(genpath(fileparts(mfilename('fullpath'))));
if nargin < 1, which = 1:9; end
rng(1);
names = {'parameters', 'interleaver', 'repetition code', 'mapper / demapper', 'tx / rx (IFFT + cyclic prefix)', ...
         'channel + equalizer (no noise)', 'AWGN sanity (Eb/N0 scaling)', 'uncoded flat / freq-selective vs theory', ...
         'coded behaviour'};
fns = {@t1, @t2, @t3, @t4, @t5, @t6, @t7, @t8, @t9};
for s = which
    fprintf('\n--- Stage %d: %s ---\n', s, names{s});
    try
        fns{s}();
    catch err
        if strcmp(err.identifier, 'ofdm:todo')
            fprintf('  TODO   %s\n', err.message);
        else
            fprintf('  ERROR  %s\n', err.message);
        end
    end
end
end

function check(name, cond)
if cond, fprintf('  PASS   %s\n', name); else, fprintf('  FAIL   %s\n', name); end
end

function t1()
p = ofdm_params('bpsk');
check('BPSK: 51 info bits + 1 zero (this is the example in the handout)', p.Ninfo_coded == 51 && p.Npad == 1);
p = ofdm_params('qpsk');
check('QPSK: 512 coded bits, 102 info + 2 zeros, interleaver 32x16', ...
      p.Ncoded == 512 && p.Ninfo_coded == 102 && p.Npad == 2 && isequal(p.il, [32 16]));
check('QPSK: interleaver size = bits per OFDM symbol', prod(p.il) == p.Ncoded);
p = ofdm_params('16qam');
check('16QAM: 1024 coded bits, 204 info + 4 zeros, interleaver 32x32', ...
      p.Ncoded == 1024 && p.Ninfo_coded == 204 && p.Npad == 4 && isequal(p.il, [32 32]));
check('16QAM: interleaver size = bits per OFDM symbol', prod(p.il) == p.Ncoded);
end

function t2()
b = 1:512;
y = block_interleave(b, 32, 16);
check('output is a permutation of the input', isequal(sort(y), b));
check('first entries are 1 17 33 (read column by column)', isequal(y(1:3), [1 17 33]));
check('33rd entry is 2 (second column starts)', y(33) == 2);
check('deinterleave(interleave(x)) = x', isequal(block_deinterleave(y, 32, 16), b));
pos = zeros(1, 5);
for q = 1:5, pos(q) = find(y == q); end
check('5 copies of one repeated bit end up 32 positions apart (= 16 subcarriers for QPSK)', ...
      isequal(diff(pos), [32 32 32 32]));
end

function t3()
c = ofdm_config();  p = ofdm_params('qpsk');
info  = randi([0 1], 1, p.Ninfo_coded);
coded = rep_encode(info, c.rep, p.Ncoded);
check('encoded length = 512', numel(coded) == p.Ncoded);
check('each info bit is repeated 5 times consecutively', ...
      isequal(coded(1:5), info(1)*ones(1,5)) && isequal(coded(6:10), info(2)*ones(1,5)));
check('padding zeros at the end', all(coded(c.rep*p.Ninfo_coded+1:end) == 0));
check('noiseless decode returns the info bits', isequal(rep_decode(coded, c.rep, p.Ninfo_coded), info));
bad = coded;  bad(1:2) = 1 - coded(1:2);
check('2 wrong copies out of 5 are corrected', isequal(rep_decode(bad, c.rep, p.Ninfo_coded), info));
bad = coded;  bad(1:3) = 1 - coded(1:3);
dec = rep_decode(bad, c.rep, p.Ninfo_coded);
check('3 wrong copies out of 5 give a wrong bit', dec(1) ~= info(1));
end

function t4()
mods = {'bpsk', 'qpsk', '16qam'};
for m = 1:3
    p = ofdm_params(mods{m});
    b = randi([0 1], 1, p.k * 4000);
    s = ofdm_map(b, mods{m});
    check([mods{m} ': mean |s|^2 = bits per symbol (Eb = 1)'], abs(mean(abs(s).^2) - p.k) < 0.05 * p.k);
    check([mods{m} ': demap(map(b)) = b'], isequal(ofdm_demap(s, mods{m}), b));
end
s = ofdm_map([0 1], 'bpsk');
check('BPSK: 0 -> -1, 1 -> +1', isequal(s, [-1 1]));
s = ofdm_map([1 1  0 1  0 0  1 0], 'qpsk');
check('QPSK (Fig. 2): 11 -> 1+1j, 01 -> -1+1j, 00 -> -1-1j, 10 -> 1-1j', ...
      max(abs(s - [1+1j, -1+1j, -1-1j, 1-1j])) < 1e-12);
s = ofdm_map([0 0 1 0], '16qam');
check('16QAM (Fig. 2): 0010 -> (-3+3j)/sqrt(2.5)', abs(s - (-3+3j)/sqrt(2.5)) < 1e-12);
s = ofdm_map([1 1 0 0], '16qam');
check('16QAM (Fig. 2): 1100 -> (1-3j)/sqrt(2.5)', abs(s - (1-3j)/sqrt(2.5)) < 1e-12);
end

function t5()
c = ofdm_config();
X = reshape(ofdm_map(randi([0 1], 1, c.N*2*3), 'qpsk'), c.N, 3);
x = ofdm_tx(X, c);
check('tx output size is (N+Ncp) x nSym', isequal(size(x), [c.N + c.Ncp, 3]));
check('cyclic prefix = last Ncp samples of the symbol', max(max(abs(x(1:c.Ncp,:) - x(end-c.Ncp+1:end,:)))) < 1e-12);
check('time-domain power = subcarrier power / N (slides: 1/N IFFT)', ...
      abs(mean(mean(abs(x(c.Ncp+1:end,:)).^2)) - mean(mean(abs(X).^2))/c.N) < 1e-12);
Y = ofdm_rx(x, c);
check('rx(tx(X)) = X (back-to-back)', max(max(abs(Y - X))) < 1e-10);
end

function t6()
c = ofdm_config();  nS = 4;
X = reshape(ofdm_map(randi([0 1], 1, c.N*2*nS), 'qpsk'), c.N, nS);
x = ofdm_tx(X, c);
types = {'awgn', 'flat', 'freqsel'};
for q = 1:3
    [r, H] = ofdm_channel(x, c, types{q}, 0);
    Z = ofdm_equalize(ofdm_rx(r, c), H);
    check([types{q} ': H has size N x nSym'], isequal(size(H), [c.N nS]));
    check([types{q} ': noiseless chain recovers X'], max(max(abs(Z - X))) < 1e-8);
end
[~, H] = ofdm_channel(x, c, 'flat', 0);
check('flat: the same H on all subcarriers of an OFDM symbol', max(max(abs(H - repmat(H(1,:), c.N, 1)))) < 1e-12);
[~, H] = ofdm_channel(x, c, 'freqsel', 0);
check('freqsel: different H on different subcarriers', std(H(:,1)) > 0.1);
end

function t7()
Q = @(x) 0.5 * erfc(x / sqrt(2));
for db = [2 6]
    ber = ofdm_sim('qpsk', 'awgn', 0, db, 500);
    th  = Q(sqrt(2 * 10^(db/10)));
    check(sprintf('QPSK AWGN @%d dB: sim %.2e vs theory %.2e (within 20%%)', db, ber, th), abs(ber - th) < 0.2 * th);
end
ber = ofdm_sim('16qam', 'awgn', 0, 10, 300);
th  = 0.75 * Q(sqrt(0.8 * 10));
check(sprintf('16QAM AWGN @10 dB: sim %.2e vs approx. theory %.2e (within 30%%)', ber, th), abs(ber - th) < 0.3 * th);
end

function t8()
g  = @(db) 10^(db/10);
th = @(db) 0.5 * (1 - sqrt(g(db) / (1 + g(db))));
% flat: only nSym independent fades, so we test at 10 dB
ber = ofdm_sim('qpsk', 'flat', 0, 10, 2000);
check(sprintf('QPSK uncoded flat @10 dB: sim %.2e vs Rayleigh theory %.2e (within 30%%)', ber, th(10)), ...
      abs(ber - th(10)) < 0.3 * th(10));
% freqsel: 256 independent fades per OFDM symbol
for db = [10 20]
    ber = ofdm_sim('qpsk', 'freqsel', 0, db, 2000);
    check(sprintf('QPSK uncoded freqsel @%d dB: sim %.2e vs Rayleigh theory %.2e (within 30%%)', ...
          db, ber, th(db)), abs(ber - th(db)) < 0.3 * th(db));
end
end

function t9()
% QPSK, 2000 OFDM symbols. Flat is checked at 10 dB (higher SNR gives too few, too rare fades).
u_f = ofdm_sim('qpsk', 'flat',    0, 10, 2000);   c_f = ofdm_sim('qpsk', 'flat',    1, 10, 2000);
u_s = ofdm_sim('qpsk', 'freqsel', 0, 15, 2000);   c_s = ofdm_sim('qpsk', 'freqsel', 1, 15, 2000);
u_a = ofdm_sim('qpsk', 'awgn',    0,  6,  300);   c_a = ofdm_sim('qpsk', 'awgn',    1,  6,  300);
fprintf('  flat @10 dB: uncoded %.2e coded %.2e | freqsel @15 dB: uncoded %.2e coded %.2e | AWGN @6 dB: uncoded %.2e coded %.2e\n', ...
        u_f, c_f, u_s, c_s, u_a, c_a);
check('freq-selective: repetition + interleaver lowers the BER by more than 5x', c_s < 0.2 * u_s);
check('flat: coding does not help (all subcarriers fade together)', c_f > 0.9 * u_f);
check('AWGN: repetition + majority vote is worse than uncoded (energy split over 5 bits)', c_a > 2 * u_a);
end
