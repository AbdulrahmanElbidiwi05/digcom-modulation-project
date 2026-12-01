%% Project Part 2 : BPSK, QPSK and 16QAM over a Rayleigh flat-fading channel
% All project files live in one folder, so no addpath is needed.
% Uses mapper, demapper, genNoise and theoryBER (AWGN reference curve) from Part 1.
clear; clc; close all;

EbNo_dB = 0:2:30;
N       = 2e6;          % lower (e.g. 2e5) for a quick test

%% 1) BPSK alone (handout steps a-h)
plotBER_rayleigh('BPSK', EbNo_dB, N);
saveas(gcf, 'ber_rayleigh_bpsk.png');

%% 2) BPSK, QPSK and 16QAM on the same graph
plotBER_rayleigh({'BPSK','QPSK','16QAM'}, EbNo_dB, N);
saveas(gcf, 'ber_rayleigh_all.png');
