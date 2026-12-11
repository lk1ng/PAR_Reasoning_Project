%% Directional behaviour check
% sweep each input across its universe with the other four held at representative values, and report
% the largest move against the expected direction and whether it ever lowers the predicted label.

clear; clc;
fis = readfis(fullfile(fileparts(mfilename('fullpath')), 'stress_fuzzy_model.fis'));
scan(fis, 'Current rule base');

% check behaviour with some unconditional Medium rules to contrast and show inconsistencies
old = addRule(fis, ["If academic_pressure is High then stress is Medium (0.8)"
                    "If academic_pressure is Low and study_hours is Heavy then stress is Medium (0.5)"]);
scan(old, 'With the two unconditional Medium rules added');

function scan(fis, name)
    dir = [-1 1 -1 1 1];  % expected sign of d(stress)/d(input)
    ref = {[4 5 5.5 6 6.5 7 8.5], [1.5 3 4 5 6 7 11], [0 60 105 150 225], ...
           [1 2 3 5 7 8 9], [7 14 21 31.5 42 49 66]};
    fprintf('\n%s\n%-18s %8s %14s\n', name, 'input', 'max dip', 'label lowered');
    for v = 1:5
        g = ref; g{v} = linspace(fis.Inputs(v).Range(1), fis.Inputs(v).Range(2), 201);
        G = cell(1, 5); [G{:}] = ndgrid(g{:});
        y = evalfis(fis, cell2mat(cellfun(@(a) a(:), G, 'UniformOutput', false)));
        [~, lab] = max(cell2mat(arrayfun(@(m) evalmf(m, y), fis.Outputs.MembershipFunctions, 'UniformOutput', false)), [], 2);
        Y = dir(v) * line(y, g, v); L = dir(v) * line(lab, g, v);
        fprintf('%-18s %8.3f %14d\n', fis.Inputs(v).Name, max(cummax(Y) - Y, [], 'all'), any(cummax(L) > L, 'all'));
    end
end

function M = line(x, g, v)
% Reshape grid values so each column is one sweep along input v
    M = permute(reshape(x, cellfun(@numel, g)), [v setdiff(1:5, v)]);
    M = reshape(M, numel(g{v}), []);
end
