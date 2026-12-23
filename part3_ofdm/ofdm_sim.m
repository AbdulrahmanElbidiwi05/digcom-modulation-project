function ber = ofdm_sim(modName, chType, useCoding, EbN0_dB, nSym, useInterleaver)
%OFDM_SIM  BER of the OFDM system for one configuration, at every Eb/N0 in EbN0_dB.
%
%   BER = OFDM_SIM(MODNAME, CHTYPE, USECODING, EBN0_DB, NSYM [, USEINTERLEAVER])
%     modName        'bpsk' | 'qpsk' | '16qam'
%     chType         'awgn' | 'flat' | 'freqsel'
%     useCoding      0 = no coding, 1 = rate-1/5 repetition code
%     EbN0_dB        vector of Eb/N0 values in dB (Eb = energy per INFORMATION bit)
%     nSym           number of OFDM symbols per Eb/N0 point
%     useInterleaver 1 (default) = block interleaver in use, 0 = bypass (ablation experiment)
%   Output
%     ber            same size as EbN0_dB, measured on the information bits only
%
%   Transmitter : info bits -> [repetition encoder -> interleaver] -> mapper -> IFFT + prefix
%   Receiver    : remove prefix + FFT -> equalizer -> demapper -> [deinterleaver -> decoder]
%   Energy      : the mapper gives Ec = 1 per coded bit, so Eb = rep*Ec when coding, Eb = Ec otherwise.
 
    if nargin < 6, useInterleaver = 1; end
    c = ofdm_config();
    p = ofdm_params(modName);
 
    if useCoding
        Ninfo = p.Ninfo_coded;                % information bits per OFDM symbol
        Eb    = c.rep;                        % one info bit = rep coded bits of energy Ec = 1
    else
        Ninfo = p.Ncoded;
        Eb    = 1;
    end
 
    % ---------------- transmitter (once) ----------------
    info = randi([0 1], nSym, Ninfo);                                  % one row per OFDM symbol
 
    if useCoding
        tx_bits = zeros(nSym, p.Ncoded);
        for j = 1:nSym
            coded = rep_encode(info(j, :), c.rep, p.Ncoded);
            if useInterleaver
                tx_bits(j,:) = block_interleave(coded, p.il(1), p.il(2));
            else
                tx_bits(j,:) = coded;
            end
        end
    else
        tx_bits = info;
    end
 
    s = ofdm_map(reshape(tx_bits.', 1, []), modName);                  % row after row -> symbols
    X = reshape(s, c.N, nSym);                                         % one column per OFDM symbol
    x = ofdm_tx(X, c);                                                 % IFFT + cyclic prefix
 
    % ---------------- channel and receiver (per Eb/N0) ----------------
    ber = zeros(size(EbN0_dB));
    for i = 1:numel(EbN0_dB)
        N0      = Eb / 10^(EbN0_dB(i)/10);                             % noise level
        [r, H]  = ofdm_channel(x, c, chType, N0);                      % fading + noise
        Z       = ofdm_equalize(ofdm_rx(r, c), H);                     % FFT, then divide by H
        rx_bits = reshape(ofdm_demap(Z, modName), p.Ncoded, nSym).';   % one row per OFDM symbol
 
        if useCoding
            info_hat = zeros(nSym, Ninfo);
            for j = 1:nSym
                if useInterleaver
                    deint = block_deinterleave(rx_bits(j, :), p.il(1), p.il(2));
                else
                    deint = rx_bits(j, :);
                end
                info_hat(j,:) = rep_decode(deint, c.rep, Ninfo);
            end
        else
            info_hat = rx_bits;
        end
 
        ber(i) = mean(info_hat(:) ~= info(:));                         % information bits only
    end
end
