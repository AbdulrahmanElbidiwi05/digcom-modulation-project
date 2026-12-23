function x = ofdm_tx(X, c)
%OFDM_TX  OFDM transmitter back end: IFFT followed by cyclic extension.
%
%   X = N x nSym matrix, one OFDM symbol (N subcarrier values) per column.
%   c = configuration struct from OFDM_CONFIG (fields N and Ncp).
%   x = (N+Ncp) x nSym time-domain signal, prefix first.
%
%   Convention of the course slides: x(n) = (1/N) * sum_k X(k) exp(j*2*pi*k*n/N),
%   which is exactly MATLAB's ifft. Consequence: mean|x|^2 = mean|X|^2 / N.
 
    N = c.N;  Ncp = c.Ncp;
    if size(X, 1) ~= N
        error('ofdm_tx:badSize', 'X must have N = %d rows (one per subcarrier).', N);
    end
 
    x0 = ifft(X, N);                      % IFFT of every column, with the 1/N factor
    x  = [x0(end-Ncp+1:end, :); x0];      % prefix = last Ncp rows, placed in front
end
