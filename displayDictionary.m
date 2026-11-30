function picture = displayDictionary(D, patchSize, numAtoms)
% DISPLAYDICTIONARY  Put some dictionary patches side by side in one image.
%
%   picture = displayDictionary(D, patchSize, numAtoms)
%
%   Picks 'numAtoms' random patches (e.g. 400), sorts them from dark to
%   bright and places them in a square grid. Show it with imshow(picture)
%   or save it with imwrite.

scale = 6;   % every patch pixel becomes 6 x 6 pixels
gap = 2;     % white border between patches

% Pick random patches (same ones every time)
numAtoms = min(numAtoms, size(D, 2));
rng(0);
chosen = randperm(size(D, 2), numAtoms);

% Sort them from dark to bright
[~, order] = sort(mean(D(:, chosen)));
chosen = chosen(order);

% Grid size
gridCols = ceil(sqrt(numAtoms));
gridRows = ceil(numAtoms / gridCols);
step = patchSize * scale + gap;
picture = ones(gridRows * step + gap, gridCols * step + gap, 3);

for k = 1:numAtoms
    patch = reshape(double(D(:, chosen(k))), patchSize, patchSize, 3);
    patch = repelem(patch, scale, scale);   % make it bigger

    % Where this patch goes in the grid
    gridRow = floor((k - 1) / gridCols);
    gridCol = mod(k - 1, gridCols);
    top  = gap + gridRow * step + 1;
    left = gap + gridCol * step + 1;

    picture(top : top + patchSize * scale - 1, ...
            left : left + patchSize * scale - 1, :) = patch;
end
end
