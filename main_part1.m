%% Project Part 1 : single-carrier modulation over an AWGN channel
%  System:   mapper -> channel -> demapper -> calcBER
%'BPSK' | 'QPSK' | '8PSK' | '16QAM' | 'BFSK'

clear; clc; close all;

chosen  = 'BFSK';                 % scheme used  for the constellation + PSD figures
EbNo_dB = 0:1:12;

%% 1) BER of BPSK, QPSK, 8PSK, 16QAM with theory
plotBER({'BPSK','QPSK','8PSK','16QAM'}, EbNo_dB, 1.2e6);
saveFig('ber_all.png');

%% 2) QPSK: Figure 2 (Gray) vs Figure 3 (non-Gray) labeling
plotQPSKcompare(0:1:10, 2e6);
saveFig('ber_qpsk_compare.png');

%% 3) BFSK: BER with theory
plotBER('BFSK', EbNo_dB, 2e6);
saveFig('ber_bfsk.png');

%% 4) BFSK: PSD of the baseband equivalent signal
plotPSD('BFSK');
saveFig('psd_bfsk.png');

%% 5) Chosen scheme: constellation (at 8 dB) and PSD
plotConstellation(chosen, 8);
saveFig(['const_' chosen '.png']);
plotPSD(chosen);
saveFig(['psd_' chosen '.png']);


%% ======================================================================
%  Local functions
%  ======================================================================
function kb = kbOf(modType)
    [~, ~, kb] = mapper(zeros(1, 12), modType);
end

function BER = simBER(modType, EbNo_dB, N)
%   N : approximate number of bits (rounded up to a multiple of 12)
    N    = 12*ceil(N/12);                         % divisible by 1, 2, 3 and 4
    bits = randi([0 1], 1, N);
    [s, Eb] = mapper(bits, modType);

    BER = zeros(size(EbNo_dB));
    for k = 1:numel(EbNo_dB)
        No = Eb / 10^(EbNo_dB(k)/10);
        r  = channel(s, No);
        BER(k) = calcBER(bits, demapper(r, modType));
    end
end

function P = theoryBER(modType, EbNo_dB)
% Theoretical BER (exact, or tight approximation for Gray-coded 8PSK / 16QAM).
    EbNo = 10.^(EbNo_dB/10);
    switch upper(modType)
        case {'BPSK', 'QPSK'}, P = 0.5*erfc(sqrt(EbNo));
        case '8PSK',           P = (1/3)*erfc(sqrt(3*EbNo)*sin(pi/8));
        case '16QAM',          P = (3/8)*erfc(sqrt(0.4*EbNo));
        case 'BFSK',           P = 0.5*erfc(sqrt(EbNo/2));
        otherwise, error('Unknown modulation: %s', modType);
    end
end

function plotBER(modList, EbNo_dB, N)
% BER vs Eb/No: simulation (markers) and theory (dashed) for a list of schemes.
%   plotBER({'BPSK','QPSK','8PSK','16QAM'}, 0:12, 1.2e6)
    if ischar(modList), modList = {modList}; end
    colors  = lines(numel(modList));
    markers = {'o', 's', '^', 'd', 'v', 'p'};
    names   = {};

    figure; hold on;
    for i = 1:numel(modList)
        m   = modList{i};
        sim = simBER(m, EbNo_dB, N);
        sim(sim == 0) = NaN;                      % zero errors cannot be drawn on a log axis
        semilogy(EbNo_dB, sim, markers{i}, 'Color', colors(i,:), 'LineWidth', 1.3);
        semilogy(EbNo_dB, theoryBER(m, EbNo_dB), '--', 'Color', colors(i,:), 'LineWidth', 1.2);
        names = [names, {[m ' simulation'], [m ' theory']}];
    end
    set(gca, 'YScale', 'log');
    grid on; ylim([1e-5 1]);
    xlabel('E_b/N_o (dB)'); ylabel('BER');
    title('BER vs E_b/N_o (AWGN channel)');
    legend(names, 'Location', 'southwest');
end

function plotQPSKcompare(EbNo_dB, N)
% QPSK Figure 2 (Gray) vs Figure 3 (non-Gray), both fed with the SAME noise.
    EbNo = 10.^(EbNo_dB/10);
    N    = 2*ceil(N/2);
    bits = randi([0 1], 1, N);
    B    = reshape(bits, 2, []);
    d    = 2*B(1,:) + B(2,:);                     % labels 00,01,10,11 -> 0..3

    tbl2 = [-1-1j, -1+1j,  1-1j,  1+1j];          % Figure 2 (Gray)
    tbl3 = [-1-1j, -1+1j,  1+1j,  1-1j];          % Figure 3 (non-Gray)
    s2 = tbl2(d+1);   s3 = tbl3(d+1);

    BER2 = zeros(size(EbNo));   BER3 = BER2;
    for k = 1:numel(EbNo)
        [r2, n] = channel(s2, 1/EbNo(k));         % Eb = 1  ->  No = 1/EbNo
        r3 = s3 + n;                              
        BER2(k) = calcBER(bits, decideBits(r2, tbl2));
        BER3(k) = calcBER(bits, decideBits(r3, tbl3));
    end

    p   = 0.5*erfc(sqrt(EbNo));                   % error probability per axis
    Th2 = p;                                      % Gray
    Th3 = 1.5*p - p.^2;                           % non-Gray
    BER2(BER2 == 0) = NaN;   BER3(BER3 == 0) = NaN;

    figure;
    semilogy(EbNo_dB, BER2, 'bo', 'LineWidth', 1.3); hold on;
    semilogy(EbNo_dB, BER3, 'rs', 'LineWidth', 1.3);
    semilogy(EbNo_dB, Th2, 'b--', 'LineWidth', 1.2);
    semilogy(EbNo_dB, Th3, 'r--', 'LineWidth', 1.2);
    grid on; ylim([1e-6 1]);
    xlabel('E_b/N_o (dB)'); ylabel('BER');
    title('QPSK: Gray (Fig. 2) vs non-Gray (Fig. 3) labeling');
    legend('Fig. 2 sim', 'Fig. 3 sim', 'Fig. 2 theory', 'Fig. 3 theory', 'Location', 'southwest');
end

function bits = decideBits(r, tbl)
% Minimum-distance decision against a 4-point table whose position = label + 1.
    [~, idx] = min(abs(r - tbl.'), [], 1);
    dh   = idx - 1;
    bits = reshape([bitget(dh,2); bitget(dh,1)], 1, []);
end

function plotConstellation(modType, EbNo_dB, nSym)
%ideal points (red) + noisy received samples (grey) 
    if nargin < 3, nSym = 2000; end
    kb = kbOf(modType);

    % ---- ideal points, with the bit label of each ----
    d       = 0:2^kb-1;                               % every possible label as a number
    lblBits = dec2bin(d, kb) - '0';                   % 2^kb x kb matrix of 0/1
    pts     = mapper(reshape(lblBits.', 1, []), modType);
    labels  = cellstr(dec2bin(d, kb));

    % ---- noisy received samples ----
    bits    = randi([0 1], 1, kb*nSym);
    [s, Eb] = mapper(bits, modType);
    r       = channel(s, Eb/10^(EbNo_dB/10));

    span = max([abs(real(pts)), abs(imag(pts))]);

    figure; hold on;
    plot(real(r), imag(r), '.', 'Color', [0.65 0.65 0.65]);
    plot(real(pts), imag(pts), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 7);
    text(real(pts) + 0.05*span, imag(pts) + 0.08*span, labels);
    grid on; axis equal;
    xlim(1.6*span*[-1 1]);   ylim(1.6*span*[-1 1]);
    if strcmpi(modType, 'BFSK')
        centerAxes('\phi_1', '\phi_2');
    else
        centerAxes('I', 'Q');
    end
    title(sprintf('%s constellation, E_b/N_o = %g dB', modType, EbNo_dB));
end

function centerAxes(xName, yName)
% center the axis
    ax = gca;
    ax.XAxisLocation = 'origin';              % x-axis line crosses at y = 0
    ax.YAxisLocation = 'origin';              % y-axis line crosses at x = 0
    box off;                                  % remove the surrounding frame

    ax.XTick = setdiff(ax.XTick, 0);          % drop the duplicate "0" tick at the crossing
    ax.YTick = setdiff(ax.YTick, 0);

    xl = xlim;   yl = ylim;
    text(xl(2), 0, xName, 'FontWeight', 'bold', ...
         'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');   % end of x-axis
    text(0, yl(2), yName, 'FontWeight', 'bold', ...
         'HorizontalAlignment', 'left',  'VerticalAlignment', 'top');      % top of y-axis
end

function plotPSD(modType, Nseg)
% Simulated PSD of the baseband equivalent signal (+ theory), f in units of 1/Tb.
    if nargin < 2, Nseg = 500; end
    Tb = 1;   Ns = 16;   fs = Ns/Tb;                 % samples per bit
    kb   = kbOf(modType);
    Lseg = 64;                                       % symbols per segment
    Nsym = Lseg*Nseg;
    bits = randi([0 1], 1, kb*Nsym);
    isFSK = strcmpi(modType, 'BFSK');

    % ---- build the baseband waveform: one column = one symbol ----
    if isFSK
        Eb = 1;   spS = Ns;                          % samples per symbol
        t  = (0:Ns-1).'/fs;
        G  = sqrt(2*Eb/Tb) * [exp(-1j*pi*t/Tb), exp(+1j*pi*t/Tb)];
        X  = G(:, bits+1);
    else
        [s, Eb] = mapper(bits, modType);
        Ts  = kb*Tb;   spS = kb*Ns;
        p   = ones(spS, 1)/sqrt(Ts);                 % rectangular pulse
        X   = p * s;                                 % spS x Nsym
    end
    x = X(:).';                                      % samples in time order

    % ---- PSD estimate: average of periodograms ----
    L   = Lseg*spS;                                  % samples per segment
    Xs  = reshape(x, L, Nseg);
    P   = abs(fft(Xs)).^2 / (fs*L);
    Pxx = fftshift(mean(P, 2));
    df  = fs/L;
    f   = (-L/2 : L/2-1).' * df;
    fprintf('%s: signal power = %.3f, area under PSD = %.3f\n', ...
            modType, mean(abs(x).^2), sum(Pxx)*df);

    % ---- theory ----
    if isFSK
        Th = (Eb/2) * (mysinc(f*Tb + 0.5) + mysinc(f*Tb - 0.5)).^2;   % continuous part
        nn = [-4:-1, 1:4];
        Pn = (2*Eb/(pi^2*Tb)) * nn.^2 ./ (nn.^2 - 0.25).^2;           % spectral lines
        ytop = 20;
    else
        Th = (kb*Eb) * mysinc(f*Ts).^2;
        ytop = 10;
    end

    % ---- plot (normalized to Eb) ----
    figure;
    plot(f*Tb, 10*log10(Pxx/Eb), 'b', 'LineWidth', 1); hold on;
    plot(f*Tb, 10*log10(Th/Eb + 1e-12), 'r--', 'LineWidth', 1.5);
    if isFSK
        plot(nn, 10*log10(Pn/df/Eb), 'kv', 'MarkerFaceColor', 'k');
        legend('Simulation', 'Theory: continuous part', 'Theory: spectral lines');
    else
        legend('Simulation', 'Theory');
    end
    grid on; xlim([-4 4]); ylim([-40 ytop]);
    xlabel('f T_b'); ylabel('PSD / E_b  (dB)');
    title(sprintf('PSD of the baseband equivalent %s signal', modType));
end

function y = mysinc(x)
% sinc 
    y = sin(pi*x)./(pi*x + (x==0)) + (x==0);
end

function saveFig(name)
% Save the current figure 
    fig = gcf;
    drawnow;
    try
        exportgraphics(fig, name, 'Resolution', 200);
    catch
        imwrite(getframe(fig).cdata, name);
    end
end