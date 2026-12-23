function y = block_interleave(bits, rows, cols)
%BLOCK_INTERLEAVE  Block interleaver: write row by row, read column by column.
%
%   Y = BLOCK_INTERLEAVE(BITS, ROWS, COLS) writes the bits into a ROWS x COLS matrix
%   one row after the other and reads the matrix one column after the other.
%
%   Inputs
%     bits        vector with exactly rows*cols elements
%     rows, cols  interleaver size (QPSK: 32 x 16, 16QAM: 32 x 32)
%   Output
%     y           1 x (rows*cols) row vector
%
%   Example (4 x 3):  block_interleave(1:12, 4, 3)  ->  [1 4 7 10  2 5 8 11  3 6 9 12]

 
    bits = bits(:).';
    if numel(bits) ~= rows * cols
        error('block_interleave:badSize', ...
              'Expected %d bits (%d x %d), got %d.', rows * cols, rows, cols, numel(bits));
    end
 
    A = reshape(bits, cols, rows).';     % rows x cols matrix, filled row by row
    y = reshape(A, 1, []);               % read column by column
end
