function dilated = dilateSaturationMask(mask, radius)
% DILATESATURATIONMASK  Grow the saturated areas by a few pixels.
%
%   dilated = dilateSaturationMask(mask, radius)
%
%   Every pixel within 'radius' pixels of a saturated pixel is also
%   marked as saturated. This keeps the patches away from the edges of
%   the saturated areas.

squareSize = 2 * radius + 1;
dilated = imdilate(mask, ones(squareSize));
end
