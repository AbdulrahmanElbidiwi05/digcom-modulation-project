function [r, H] = ofdm_channel(x, c, chType, N0)
%OFDM_CHANNEL  Channel plus noise for the OFDM signal.
%
%   [R, H] = OFDM_CHANNEL(X, C, CHTYPE, N0)
%     x       (N+Ncp) x nSym transmitted signal (prefix included)
%     c       configuration struct (OFDM_CONFIG)
%     chType  'awgn'    : no fading (H = 1), used to validate the Eb/N0 scaling
%             'flat'    : one gain h ~ CN(0,1) per OFDM symbol, same on all subcarriers
%             'freqsel' : independent gain H_k ~ CN(0,1) per subcarrier and per OFDM symbol,
%                         applied in the frequency domain (as required by the handout)
%     N0      noise level per subcarrier after the FFT (N0 = 0 gives no noise)
%   Outputs
%     r       received signal, same size as x
%     H       N x nSym gain of each subcarrier, known to the receiver (perfect CSI)
%
%   CN(0,1): complex Gaussian, real and imaginary parts N(0,1/2), so E|h|^2 = 1.
%   Noise: complex white Gaussian with variance N0/N per time sample (unscaled FFT).
 
    N    = c.N;
    Ncp  = c.Ncp;
    nSym = size(x, 2);
 
    switch lower(chType)
        case 'awgn'
            H = ones(N, nSym);
            y = x;
 
        case 'flat'
            h = sqrt(1/2) * (randn(1, nSym) + 1j*randn(1, nSym));    % one gain per OFDM symbol
            H = repmat(h, N, 1);                                     % same gain on every subcarrier
            y = x .* h;                                              % column j is multiplied by h(j)
 
        case 'freqsel'
            H = sqrt(1/2) * (randn(N, nSym) + 1j*randn(N, nSym));    % a different gain per subcarrier
            y = x;                                                   % the prefix rows are left alone
            y(Ncp+1:end, :) = ifft(H .* fft(x(Ncp+1:end, :), N), N); % H applied to the N useful samples
 
        otherwise
            error('ofdm_channel:badType', 'Unknown channel "%s" (use awgn, flat or freqsel).', chType);
    end
 
    sigma = sqrt(N0 / N / 2);                                        % std per real dimension
    n = sigma * (randn(size(y)) + 1j*randn(size(y)));
    r = y + n;
end
