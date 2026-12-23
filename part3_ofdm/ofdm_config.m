function c = ofdm_config()
% OFDM_CONFIG  Shared settings for Part 3 (OFDM).
c.N       = 256;        % IFFT size = number of subcarriers
c.Ncp     = 64;         % cyclic prefix length (N/4, same ratio as IEEE 802.11a)
c.rep     = 5;          % repetition factor (rate 1/5 code)
c.nSym    = 2000;       % OFDM symbols simulated per call and Eb/N0 point
c.EbN0_dB = 0:2:30;     % Eb/N0 sweep (info-bit Eb/N0)
c.seed    = 2026;
end
