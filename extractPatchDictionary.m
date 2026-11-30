function [D, positions] = extractPatchDictionary(O, mask, patchSize)
% EXTRACTPATCHDICTIONARY  Collect all patches of O with no saturated pixel.
%
%   [D, positions] = extractPatchDictionary(O, mask, patchSize)
%
%   O         : overexposed image (H x W x 3)
%   mask      : true = saturated (use the dilated mask)
%   patchSize : side of a square patch, e.g. 7
%
%   D         : one patch per column (patchSize * patchSize * 3 rows)
%   positions : [row col] of the top-left pixel of each patch
%
%   To get patch k back as an image:
%       patch = reshape(D(:, k), patchSize, patchSize, 3);

[H, W, ~] = size(O);
numRows = H - patchSize + 1;   % possible top-left rows
numCols = W - patchSize + 1;   % possible top-left columns

% Make room for the largest possible number of patches
D = zeros(patchSize * patchSize * 3, numRows * numCols, 'single');
positions = zeros(numRows * numCols, 2);
count = 0;

for col = 1:numCols
    for row = 1:numRows
        rows = row : row + patchSize - 1;
        cols = col : col + patchSize - 1;

        % Skip the patch if any of its pixels is saturated
        if any(any(mask(rows, cols)))
            continue
        end

        patch = O(rows, cols, :);
        count = count + 1;
        D(:, count) = patch(:);
        positions(count, :) = [row col];
    end
end

% Remove the unused space
D = D(:, 1:count);
positions = positions(1:count, :);
end
