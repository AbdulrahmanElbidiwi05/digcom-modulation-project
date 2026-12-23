function coded = rep_encode(bits, rep, Ncoded)
%REP_ENCODE  Rate-1/REP repetition encoder with zero padding.
%
%   CODED = REP_ENCODE(BITS, REP, NCODED) repeats every information bit REP times
%   consecutively, then appends zeros until the output has NCODED bits.
%
%   Inputs
%     bits    1 x Ninfo row vector of 0/1 information bits
%     rep     repetition factor (5 for the rate-1/5 code of the project)
%     Ncoded  output length, must be >= rep*Ninfo. The extra bits are zeros: the mapper
%             needs exactly N*k bits per OFDM symbol (see OFDM_PARAMS, field Npad).
%   Output
%     coded   1 x Ncoded row vector
%
%   Example:  rep_encode([1 0 1], 3, 11)  ->  [1 1 1  0 0 0  1 1 1  0 0]
 
    bits  = bits(:).';
    Ninfo = numel(bits);
 
    if Ncoded < rep * Ninfo
        error('rep_encode:tooShort', ...
              'Ncoded (%d) must be at least rep*Ninfo = %d.', Ncoded, rep * Ninfo);
    end
 
    M     = repmat(bits, rep, 1);                       % rep x Ninfo: each column = one bit repeated
    coded = reshape(M, 1, []);                          % read column by column
    coded = [coded, zeros(1, Ncoded - rep * Ninfo)];    % pad with known zeros
end
