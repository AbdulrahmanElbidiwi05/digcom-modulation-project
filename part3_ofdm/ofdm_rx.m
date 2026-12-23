function Y = ofdm_rx(r, c)
%OFDM_RX  OFDM receiver front end: remove the cyclic prefix, then FFT.
%
%   r = (N+Ncp) x nSym received signal.   Y = N x nSym subcarrier values.
%   Course convention: the FFT has no scaling factor, so Y = X when r = ofdm_tx(X).

 
    N = c.N;  Ncp = c.Ncp;
    if size(r, 1) ~= N + Ncp
        error('ofdm_rx:badSize', 'r must have N+Ncp = %d rows.', N + Ncp);
    end
 
    r0 = r(Ncp+1:end, :);                 % drop the prefix (first Ncp rows)
    Y  = fft(r0, N);                      % FFT of every column, no scaling
end
