%% Task 4: evaluate the test students in ../data/test_students.csv
% Dataset mappings:
%   physical_activity: No -> 0, Yes -> 150 (minutes/week)
%   academic_pressure: Low -> 2, Medium -> 5, High -> 8 (0-10 score)
%   study_hours:       study_hours_day * 7 (hours/week)
% Prints, per student: membership of each input label, the rules that fire,
% and the defuzzified output. Plots and saves the aggregated output with centroid.

clear; clc; close all;

scriptDir = fileparts(mfilename('fullpath'));
fis = readfis(fullfile(scriptDir, 'stress_fuzzy_model.fis'));
T = readtable(fullfile(scriptDir, '..', 'data', 'test_students.csv'), 'TextType', 'string');
X = T{:, [fis.Inputs.Name]};   % columns in FIS input order
outLabels = [fis.Outputs(1).MembershipFunctions.Name];
zRange = fis.Outputs(1).Range;

fig = figure('Name', 'Aggregated output per student', 'Position', [100 100 1000 640]);
for s = 1:height(T)
    x = X(s, :);
    [y, ~, ~, aggOut, ruleFiring] = evalfis(fis, x);

    fprintf('\n==================== %s  (%s) ====================\n', T.id(s), T.source(s));

    % Input fuzzification: membership of every label of every input
    for k = 1:numel(fis.Inputs)
        mfs = fis.Inputs(k).MembershipFunctions;
        parts = strings(0);
        for j = 1:numel(mfs)
            mu = evalmf(mfs(j), x(k));
            if mu > 0
                parts(end+1) = sprintf('%s %.2f', mfs(j).Name, mu); %#ok<SAGROW>
            end
        end
        fprintf('  %-18s = %6.1f  ->  %s\n', fis.Inputs(k).Name, x(k), strjoin(parts, ', '));
    end

    % Rules that fire, strongest first. evalfis returns min(premises) * weight;
    % the rule's output set is clipped at that level
    fired = find(ruleFiring > 0);
    [~, order] = sort(ruleFiring(fired), 'descend');
    fprintf('  Rules fired (%d):\n', numel(fired));
    for i = fired(order)'
        r = fis.Rules(i);
        fprintf('    R%-2d min(premises) %.2f x w %.1f = %.2f   %s\n', i, ruleFiring(i) / r.Weight, r.Weight, ...
            ruleFiring(i), r.Description);
    end

    % Defuzzified output and its membership in each output label
    muOut = arrayfun(@(m) evalmf(m, y), fis.Outputs(1).MembershipFunctions);
    [~, best] = max(muOut);
    fprintf('  Output stress = %.2f  (%s)  ->  %s', y, ...
        strjoin(compose('%s %.2f', outLabels', muOut'), ', '), outLabels(best));
    if strlength(T.expected(s)) > 0
        fprintf('   [dataset label: %s]', T.expected(s));
    end
    fprintf('\n');

    % Aggregated output set with centroid
    subplot(2, 2, s);
    z = linspace(zRange(1), zRange(2), numel(aggOut));
    area(z, aggOut, 'FaceAlpha', 0.35, 'LineWidth', 1.2); hold on;
    xline(y, 'r-', sprintf('centroid = %.2f', y), ...
        'LineWidth', 2.0, 'FontSize', 13, 'FontWeight', 'bold');
    ylim([0 1.05]);
    ax = gca;
    ax.FontSize = 13;
    xlabel('stress', 'FontSize', 14);
    ylabel('\mu', 'FontSize', 14);
    title(sprintf('%s: %s (y^* = %.2f)', T.id(s), outLabels(best), y), ...
        'FontSize', 15, 'FontWeight', 'bold');
end

figDir = fullfile(scriptDir, '..', 'report', 'figures');
if ~exist(figDir, 'dir')
    mkdir(figDir);
end
exportgraphics(fig, fullfile(figDir, 'aggregated_outputs_4students.png'), 'Resolution', 300);
fprintf('\nSaved aggregated output figure to %s\n', fullfile(figDir, 'aggregated_outputs_4students.png'));
