%% Task 3: Generate and export representative 3D rule surfaces
% Validates smoothness, coverage, monotonicity, and conditional moderation
% across key pairs of inputs, saving PNG figures directly into ../report/figures/.

clear; clc; close all;

scriptDir = fileparts(mfilename('fullpath'));
fis = readfis(fullfile(scriptDir, 'stress_fuzzy_model.fis'));

figDir = fullfile(scriptDir, '..', 'report', 'figures');
if ~exist(figDir, 'dir')
    mkdir(figDir);
end

% Input index reference:
%   1: sleep_hours       [3, 10]   hours/night
%   2: screen_time_hours [0, 16]   hours/day
%   3: physical_activity [0, 300]  minutes/week
%   4: academic_pressure [0, 10]   score (0-10)
%   5: study_hours       [0, 84]   hours/week

configs = {
    % {inPair, refInputs [sleep, screen, PA, pressure, study], filename, plotTitle}
    [1 2], [6.0, 5.0,   0, 5.0, 31.5], 'surf_sleep_screen_inactive.png', ...
        'Stress vs Sleep & Screen Time (Inactive: PA = 0 min/wk)';
    [1 2], [6.0, 5.0, 150, 5.0, 31.5], 'surf_sleep_screen_active.png', ...
        'Stress vs Sleep & Screen Time (Active: PA = 150 min/wk)';
    [4 5], [6.0, 5.0, 100, 5.0, 31.5], 'surf_pressure_study.png', ...
        'Stress vs Academic Pressure & Weekly Study Hours';
    [2 3], [6.0, 5.0, 100, 5.0, 31.5], 'surf_screen_pa.png', ...
        'Stress vs Screen Time & Physical Activity'
};

for c = 1:size(configs, 1)
    pair = configs{c, 1};
    ref  = configs{c, 2};
    fname = configs{c, 3};
    ttl   = configs{c, 4};

    fig = figure('Name', ttl, 'Position', [120 + 40*c, 120 + 30*c, 680, 520]);
    opt = gensurfOptions;
    opt.InputIndex = pair;
    opt.OutputIndex = 1;
    opt.ReferenceInputs = ref;
    opt.NumGridPoints = 41;
    gensurf(fis, opt);

    ax = gca;
    ax.FontSize = 15;
    ax.XLabel.FontSize = 16;
    ax.YLabel.FontSize = 16;
    ax.ZLabel.FontSize = 16;
    zlim([0 10]);
    clim([0 10]);
    cb = colorbar;
    cb.FontSize = 15;
    title(ttl, 'FontSize', 15, 'FontWeight', 'bold');
    view([-35 28]);

    outPath = fullfile(figDir, fname);
    exportgraphics(fig, outPath, 'Resolution', 300);
    fprintf('Saved 3D surface: %s\n', outPath);
end
