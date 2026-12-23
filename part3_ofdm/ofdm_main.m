%% OFDM_MAIN  Part 3: BER vs Eb/N0 for BPSK, QPSK and 16QAM, 4 cases each
%  Cases: (flat, frequency-selective) x (no coding, repetition code 1/5).
%  Run test_ofdm first; every stage should pass before running this script.
clear; clc; close all;
scriptDir = fileparts(mfilename('fullpath'));
addpath(genpath(scriptDir));
c = ofdm_config();  rng(c.seed);

resDir = fullfile(scriptDir, 'results');
if ~isfolder(resDir), mkdir(resDir); end

nBatch = 25 ;                         % total OFDM symbols per point = nBatch * c.nSym (use 1 for a quick look)
E      = c.EbN0_dB;                 % Eb/N0 grid (dB)
g      = 10.^(E/10);                % linear

mods  = {'bpsk', 'qpsk', '16qam'};
cases = { 'flat',    0, 'Flat, no coding',               '-o';
          'flat',    1, 'Flat, repetition 1/5',          '--o';
          'freqsel', 0, 'Freq-selective, no coding',     '-s';
          'freqsel', 1, 'Freq-selective, repetition 1/5', '--s' };

allBER = zeros(numel(mods), size(cases, 1), numel(E));

for m = 1:numel(mods)
    figure(m); clf;
    for k = 1:size(cases, 1)
        tic;
        ber = zeros(size(E));
        for b = 1:nBatch
            ber = ber + ofdm_sim(mods{m}, cases{k,1}, cases{k,2}, E, c.nSym) / nBatch;
        end
        allBER(m, k, :) = ber;
        fprintf('%-6s | %-30s | done in %.0f s\n', upper(mods{m}), cases{k,3}, toc);

        ber(ber == 0) = NaN;                       % zero errors cannot be drawn on a log axis
        semilogy(E, ber, cases{k,4}, 'LineWidth', 1.5, 'DisplayName', cases{k,3}); hold on;
    end

    % Reference for the uncoded curves (Rayleigh, average over the fading)
    if strcmp(mods{m}, '16qam')
        th = (3/8) * (1 - sqrt(0.4*g ./ (1 + 0.4*g)));    % nearest-neighbour approximation
        semilogy(E, th, 'k:', 'LineWidth', 1.5, 'DisplayName', 'Rayleigh approx. theory (uncoded)');
    else
        th = 0.5 * (1 - sqrt(g ./ (1 + g)));              % exact for BPSK and Gray QPSK
        semilogy(E, th, 'k:', 'LineWidth', 1.5, 'DisplayName', 'Rayleigh theory (uncoded)');
    end

    grid on; xlabel('E_b/N_0 (dB)'); ylabel('BER'); ylim([1e-6 1]);
    title(['OFDM - ' upper(mods{m})]); legend('Location', 'southwest');
   saveas(gcf, fullfile(resDir, ['ofdm_' mods{m} '.png']));
end

save(fullfile(resDir, 'ofdm_results.mat'), 'E', 'allBER', 'mods', 'cases', 'nBatch');