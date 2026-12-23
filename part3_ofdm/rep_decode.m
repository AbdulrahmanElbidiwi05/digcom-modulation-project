function bits = rep_decode(coded, rep, Ninfo)
%REP_DECODE  Hard-decision decoder of the repetition code (majority vote).
%
%   BITS = REP_DECODE(CODED, REP, NINFO) decides every information bit from its group of
%   REP received bits. Only the first REP*NINFO bits are used: the padding is ignored.
%
%   Inputs
%     coded  row vector of hard-decided 0/1 bits (at least rep*Ninfo long)
%     rep    repetition factor; use an odd number so that a vote can never tie
%     Ninfo  number of information bits
%   Output
%     bits   1 x Ninfo row vector
%
%   Example:  rep_decode([1 0 1 1 1  0 0 1 0 0  1 1 0 0 1  0 0], 5, 3)  ->  [1 0 1]
 
    coded = coded(:).';
 
    if numel(coded) < rep * Ninfo
        error('rep_decode:tooShort', ...
              'coded must have at least rep*Ninfo = %d bits.', rep * Ninfo);
    end
 
    groups = reshape(coded(1:rep * Ninfo), rep, Ninfo);   % one column per information bit
    bits   = double(sum(groups, 1) > rep / 2);            % majority: more than half are ones
end
