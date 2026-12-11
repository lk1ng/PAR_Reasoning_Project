%% Coverage and consistency
clear; clc;
fis = readfis(fullfile(fileparts(mfilename('fullpath')), 'stress_fuzzy_model.fis'));

% 1) One point per label, inside the label's core (full membership, 0 elsewhere)
cores = {[4 6 8.5], [1.5 5 11], [0 225], [1 5 9], [7 31.5 66]};
[c1, c2, c3, c4, c5] = ndgrid(cores{:});
W = firing(fis, [c1(:) c2(:) c3(:) c4(:) c5(:)]);
cons = [fis.Rules.Consequent];
fprintf('Label combinations: %d, silent: %d, Low+High together: %d\n', size(W, 1), ...
    sum(max(W, [], 2) == 0), sum(any(W(:, cons == 1) > 0, 2) & any(W(:, cons == 3) > 0, 2)));

% 2) Dense grid; steps chosen so every breakpoint and 50/50 crossing is a grid point
% (processed one sleep value at a time to keep memory low)
[g2, g3, g4, g5] = ndgrid(0:0.5:16, 0:7.5:300, 0:0.5:10, 0:1.75:84);
best = Inf;
for sl = 3:0.25:10
    X = [repmat(sl, numel(g2), 1) g2(:) g3(:) g4(:) g5(:)];
    [m, at] = min(max(firing(fis, X), [], 2));
    if m < best, best = m; worst = X(at, :); end
end
fprintf('Grid points: %d, weakest strongest rule: %.2f at [%s]\n', 29 * numel(g2), best, num2str(worst));

function W = firing(fis, X)
% Firing strength of every rule at every row of X (min AND, NOT = 1 - mu, times weight)
    W = zeros(size(X, 1), numel(fis.Rules));
    for r = 1:numel(fis.Rules)
        w = ones(size(X, 1), 1);
        for i = find(fis.Rules(r).Antecedent)
            a = fis.Rules(r).Antecedent(i);
            mu = evalmf(fis.Inputs(i).MembershipFunctions(abs(a)), X(:, i));
            w = min(w, mu * (a > 0) + (1 - mu) * (a < 0));
        end
        W(:, r) = w * fis.Rules(r).Weight;
    end
end
