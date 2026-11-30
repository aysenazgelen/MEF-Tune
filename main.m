% MAIN  Build a dictionary of unsaturated 7x7 patches for every scene.
%
%   For each scene:
%     1. find the saturation mask of the overexposed image O
%     2. dilate the mask
%     3. collect every 7x7 patch of O that has no saturated pixel
%     4. save the dictionary and a picture of it
%
%   Folder layout (everything next to this file):
%     data/<scene name>/   the exposures of each scene (U, N, O)
%     results/<scene name>/  written by this script

clear; clc;

patchSize = 7;
dilationRadius = 2;
numAtomsToShow = 400;

projectFolder = fileparts(mfilename('fullpath'));
dataFolder = fullfile(projectFolder, 'data');
resultsFolder = fullfile(projectFolder, 'results');

scenes = dir(dataFolder);
for s = 1:length(scenes)
    name = scenes(s).name;

    % Skip files and hidden folders like '.' and '..'
    if ~scenes(s).isdir || name(1) == '.'
        continue
    end

    % 1. Saturation mask
    [mask, O] = extractSaturationMask(fullfile(dataFolder, name));

    % 2. Dilate it
    dilatedMask = dilateSaturationMask(mask, dilationRadius);

    % 3. Dictionary
    [D, positions] = extractPatchDictionary(O, dilatedMask, patchSize);

    % 4. Save
    outFolder = fullfile(resultsFolder, name);
    if ~exist(outFolder, 'dir')
        mkdir(outFolder);
    end
    save(fullfile(outFolder, 'dictionary.mat'), 'D', 'positions', 'mask', 'dilatedMask');

    picture = displayDictionary(D, patchSize, numAtomsToShow);
    imwrite(picture, fullfile(outFolder, 'dictionary.png'));

    fprintf('%-35s %6d patches\n', name, size(D, 2));
end

% Show the dictionary of the last scene
figure;
imshow(picture);
title([name ': ' num2str(numAtomsToShow) ' random patches'], 'Interpreter', 'none');
