function [BER, nErr] = calcBER(txBits, rxBits)
% CALCBER  Bit error rate = (number of wrong bits) / (number of bits sent).
%   txBits : the bits that were sent
%   rxBits : the bits decided by the demapper 
%   nErr   : number of bit errors

    txBits = txBits(:).';
    rxBits = rxBits(:).';
    if numel(txBits) ~= numel(rxBits)
        error('txBits and rxBits must have the same length.');
    end

    nErr = sum(txBits ~= rxBits);
    BER  = nErr / numel(txBits);
end
