function bits = block_deinterleave(y, rows, cols)
%BLOCK_DEINTERLEAVE  Inverse of BLOCK_INTERLEAVE (same ROWS and COLS).
%
%   BITS = BLOCK_DEINTERLEAVE(Y, ROWS, COLS) writes Y into a ROWS x COLS matrix column by
%   column and reads it row by row, restoring the original order.
%
%   Example (4 x 3):  block_deinterleave([1 4 7 10  2 5 8 11  3 6 9 12], 4, 3)  ->  1:12

 
    y = y(:).';
    if numel(y) ~= rows * cols
        error('block_deinterleave:badSize', ...
              'Expected %d values (%d x %d), got %d.', rows * cols, rows, cols, numel(y));
    end
 
    A    = reshape(y, rows, cols);       % fill column by column (undoes the reading)
    bits = reshape(A.', 1, []);          % read row by row (undoes the writing)
end
