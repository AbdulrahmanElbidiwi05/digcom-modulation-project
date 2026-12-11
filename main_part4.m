%% Project Part 4 : block-coded BPSK / QPSK / 16QAM over AWGN
% All project files live in one folder, so no addpath is needed.
% Needs the Communications Toolbox (encode, decode, bchenc, bchdec, gf).
% Eb/No is the energy per INFORMATION bit.
clear; clc; close all;

hamming74   = struct('type', 'hamming', 'n', 7,   'k', 4,   't', 1);
hamming1511 = struct('type', 'hamming', 'n', 15,  'k', 11,  't', 1);
bch255131   = struct('type', 'bch',     'n', 255, 'k', 131, 't', 18);

nInfo    = 4e6;         % approx. information bits per point for the Hamming runs (lower for a quick test)
nBlocksB = 2000;        % codewords per point for BCH (slow decoder: start with 200 for a quick test)

%% 0) Minimum distance of the two Hamming codes (smallest weight of a non-zero codeword)
for c = [7 4; 15 11].'
    n = c(1);   k = c(2);
    msgs = dec2bin(1:2^k-1) - '0';                      % every non-zero message word
    cw   = encode(msgs, n, k, 'hamming/binary');
    fprintf('Hamming (%d,%d): dmin = %d\n', n, k, min(sum(cw, 2)));
end

%% 1) BPSK with the (7,4) Hamming code
runs = struct('name', 'BPSK + Hamming(7,4)', 'mod', 'BPSK', 'code', hamming74, ...
              'nBlocks', ceil(nInfo/4));
plotBER_coded(runs, 0:1:10, 'BPSK with a (7,4) Hamming code (AWGN)');
saveas(gcf, 'ber_hamming74.png');

%% 2) BPSK with the (15,11) Hamming code
runs = struct('name', 'BPSK + Hamming(15,11)', 'mod', 'BPSK', 'code', hamming1511, ...
              'nBlocks', ceil(nInfo/11));
plotBER_coded(runs, 0:1:10, 'BPSK with a (15,11) Hamming code (AWGN)');
saveas(gcf, 'ber_hamming1511.png');

%% 3) 16QAM with the (255,131) BCH code, compared with QPSK using the same code
runs = struct('name', {'16QAM + BCH(255,131)', 'QPSK + BCH(255,131)'}, ...
              'mod',   {'16QAM', 'QPSK'}, ...
              'code',  {bch255131, bch255131}, ...
              'nBlocks', {nBlocksB, nBlocksB});
plotBER_coded(runs, 0:0.5:9, '16QAM and QPSK with a (255,131) BCH code (AWGN)');
saveas(gcf, 'ber_bch255131.png');
