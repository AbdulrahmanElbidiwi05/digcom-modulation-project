function plotBER_coded(runs, EbNo_dB, ttl)
% PLOTBER_CODED  BER vs Eb/No (per information bit): coded simulation (markers), coded
%   theory (dashed) and uncoded theory (black, for reference).
%   runs : struct array with fields  name, mod, code, nBlocks
%   plotBER_coded(runs, 0:1:10, 'BPSK with Hamming (7,4)')
    colors  = lines(numel(runs));
    markers = {'o', 's', 'd', '^', 'v', 'p'};
    names   = {};

    figure; hold on;
    for i = 1:numel(runs)
        r   = runs(i);
        sim = simBER_coded(r.mod, r.code, EbNo_dB, r.nBlocks);
        sim(sim == 0) = NaN;                    % zero errors cannot be drawn on a log axis
        semilogy(EbNo_dB, sim, markers{i}, 'Color', colors(i,:), 'LineWidth', 1.3);
        semilogy(EbNo_dB, theoryBER_coded(r.code, r.mod, EbNo_dB), '--', ...
                 'Color', colors(i,:), 'LineWidth', 1.2);
        names = [names, {[r.name ' simulation'], [r.name ' theory']}];
    end

    mods   = unique({runs.mod}, 'stable');
    styles = {':', '-.', '--'};
    for i = 1:numel(mods)
        semilogy(EbNo_dB, theoryBER(mods{i}, EbNo_dB), styles{i}, 'Color', [0.2 0.2 0.2], 'LineWidth', 1.3);
        names = [names, {['uncoded ' mods{i} ' theory']}];
    end

    set(gca, 'YScale', 'log');
    grid on; ylim([1e-6 1]);
    xlabel('E_b/N_o per information bit (dB)'); ylabel('BER');
    title(ttl);
    legend(names, 'Location', 'southwest');
end
