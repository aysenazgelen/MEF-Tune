function [mask, O] = extractSaturationMask(sceneDir)
% EXTRACTSATURATIONMASK  Find the saturated pixels of the brightest image.
%
%   [mask, O] = extractSaturationMask(sceneDir)
%
%   sceneDir : folder with the exposures of one scene (U, N, O)
%   mask     : true where O is saturated
%   O        : the overexposed (brightest) image, values in [0, 1]
%
%   U = darkest image, N = middle image, O = brightest image.

% ---------- Settings ----------
brightestShare = 0.005;   % use the brightest 0.5% of N to find the clip level
minClipLevel   = 231;     % a clip level lower than this is not accepted
minAgreement   = 0.8;     % 80% of those pixels must agree on the clip level

% ---------- Read the images ----------
files = [dir(fullfile(sceneDir, '*.png')); dir(fullfile(sceneDir, '*.jpg'))];
numImages = length(files);

images = cell(1, numImages);
brightness = zeros(1, numImages);
for k = 1:numImages
    img = im2double(imread(fullfile(sceneDir, files(k).name)));
    images{k} = img;
    brightness(k) = mean(mean(rgb2gray(img)));
end

% Sort from darkest to brightest
[~, order] = sort(brightness);
U = images{order(1)};
N = images{order(end - 1)};
O = images{order(end)};

% Work with 8-bit values (0 ... 255)
U8 = round(U * 255);
N8 = round(N * 255);
O8 = round(O * 255);

% ---------- Step 1: clip level of each channel ----------
clipLevel = [Inf Inf Inf];
for c = 1:3
    n = N(:, :, c);
    o = O8(:, :, c);

    % O values at the brightest points of N
    limit = quantile(n(:), 1 - brightestShare);
    brightest = o(n >= limit);

    level = mode(brightest);
    if level >= minClipLevel && mean(brightest >= level) >= minAgreement
        clipLevel(c) = level;
    end
end

% ---------- Step 2: candidates ----------
atClip = false(size(O8));
for c = 1:3
    atClip(:, :, c) = O8(:, :, c) >= clipLevel(c);
end

% ---------- Step 3: plateau start for N and for U ----------
plateauN = findPlateau(N8, O8, clipLevel);
plateauU = findPlateau(U8, O8, clipLevel);

% ---------- Step 4: confirm candidates with N (or U as backup) ----------
confirmed = false(size(O8));
for c = 1:3
    if plateauN(c) < Inf
        confirmed(:, :, c) = atClip(:, :, c) & N8(:, :, c) >= plateauN(c);
    elseif plateauU(c) < Inf
        confirmed(:, :, c) = atClip(:, :, c) & U8(:, :, c) >= plateauU(c);
    end
end

% ---------- Step 5: final mask ----------
mask = confirmed(:, :, 1) | confirmed(:, :, 2) | confirmed(:, :, 3);
end


function plateau = findPlateau(ref8, O8, clipLevel)
% For each channel: the reference value from which O always sits at the
% clip level. Inf if there is no such value.

minCount = 10;   % ignore reference values with fewer pixels than this

plateau = [Inf Inf Inf];
for c = 1:3
    if clipLevel(c) == Inf
        continue
    end
    r = ref8(:, :, c);
    o = O8(:, :, c);

    % Median O value for every reference value 0 ... 255
    medianO = nan(1, 256);
    for v = 0:255
        values = o(r == v);
        if length(values) >= minCount
            medianO(v + 1) = median(values);
        end
    end

    % The curve must reach the clip level somewhere
    if ~any(medianO >= clipLevel(c))
        continue
    end

    % Plateau starts right after the last value still below the clip level
    lastBelow = find(medianO < clipLevel(c), 1, 'last') - 1;   % 0 ... 255
    if isempty(lastBelow)
        plateau(c) = 0;
    elseif lastBelow < 255
        plateau(c) = lastBelow + 1;
    end
end
end
