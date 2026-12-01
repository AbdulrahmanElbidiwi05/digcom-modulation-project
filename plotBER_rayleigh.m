function plotBER_rayleigh(modList, EbNo_dB, N)
% PLOTBER_RAYLEIGH  BER vs Eb/No over Rayleigh fading: simulation (markers), Rayleigh theory
%   (dashed) and the AWGN theory (dotted grey/colour) as a reference.
%   plotBER_rayleigh({'BPSK','QPSK','16QAM'}, 0:2:30, 2e6)
    if ischar(modList), modList = {modList}; end
    colors  = lines(numel(modList));
    markers = {'o', 's', 'd', '^', 'v', 'p'};
    names   = {};

    figure; hold on;
    for i = 1:numel(modList)
        m   = modList{i};
        sim = simBER_rayleigh(m, EbNo_dB, N);
        sim(sim == 0) = NaN;                    % zero errors cannot be drawn on a log axis
        semilogy(EbNo_dB, sim, markers{i}, 'Color', colors(i,:), 'LineWidth', 1.3);
        semilogy(EbNo_dB, theoryBER_rayleigh(m, EbNo_dB), '--', 'Color', colors(i,:), 'LineWidth', 1.2);
        semilogy(EbNo_dB, theoryBER(m, EbNo_dB), ':', 'Color', colors(i,:), 'LineWidth', 1.0);
        names = [names, {[m ' Rayleigh sim'], [m ' Rayleigh theory'], [m ' AWGN theory']}];
    end
    set(gca, 'YScale', 'log');
    grid on; ylim([1e-5 1]);
    xlabel('E_b/N_o (dB)'); ylabel('BER');
    title('BER vs E_b/N_o (Rayleigh flat fading, known channel)');
    legend(names, 'Location', 'southwest');
end
