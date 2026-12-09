%% Fuzzy expert system to predict student stress (PAR Assignment 3)
% Builds the Mamdani FIS, exports stress_fuzzy_model.fis, and plots/saves
% the 3x2 membership function figure to ../report/figures/.

clear; clc; close all;

fis = mamfis('Name', 'StudentStress', ...
    'AndMethod', 'min', 'OrMethod', 'max', ...
    'ImplicationMethod', 'min', 'AggregationMethod', 'max', ...
    'DefuzzificationMethod', 'centroid');

%% Input 1: sleep duration (hours/night) — scale [3, 10]
% Breakpoints from the NSF recommendations for 18-25 year olds
% (Hirshkowitz et al., 2015): 7-9 h recommended, 6 h "may be appropriate",
% < 6 h not recommended.
fis = addInput(fis, [3 10], 'Name', 'sleep_hours');
fis = addMF(fis, 'sleep_hours', 'trapmf', [3 3 5 6],   'Name', 'Short');
fis = addMF(fis, 'sleep_hours', 'trimf',  [5 6 7],     'Name', 'Fair');
fis = addMF(fis, 'sleep_hours', 'trapmf', [6 7 10 10], 'Name', 'Adequate');

%% Input 2: recreational screen time (hours/day) — scale [0, 16]
% Twenge & Campbell (2018): ~4 h/day already associated with lower
% wellbeing; >= 7 h/day roughly doubles anxiety/depression diagnoses.
% Universe capped at 16 h (approximate waking day).
fis = addInput(fis, [0 16], 'Name', 'screen_time_hours');
fis = addMF(fis, 'screen_time_hours', 'trapmf', [0 0 3 5],   'Name', 'Low');
fis = addMF(fis, 'screen_time_hours', 'trimf',  [3 5 7],     'Name', 'Moderate');
fis = addMF(fis, 'screen_time_hours', 'trapmf', [5 7 16 16], 'Name', 'High');

%% Input 3: physical activity (minutes/week of MVPA) — scale [0, 300]
% The dataset only records Yes/No; we model it on a minutes/week scale
% anchored at the WHO guideline of 150 min/week (Bull et al., 2020;
% VanKim & Nelson, 2013: meeting guidelines -> ~25% lower odds of high stress).
% Dataset mapping: No -> 0, Yes -> 150.
fis = addInput(fis, [0 300], 'Name', 'physical_activity');
fis = addMF(fis, 'physical_activity', 'trapmf', [0 0 60 150],     'Name', 'Inactive');
fis = addMF(fis, 'physical_activity', 'trapmf', [60 150 300 300], 'Name', 'Active');

%% Input 4: perceived academic pressure (0-10 self-rated score) — scale [0, 10]
% Dataset mapping: Low -> 2, Medium -> 5, High -> 8 (each maps to full
% membership of its own label).
fis = addInput(fis, [0 10], 'Name', 'academic_pressure');
fis = addMF(fis, 'academic_pressure', 'trapmf', [0 0 2 4],   'Name', 'Low');
fis = addMF(fis, 'academic_pressure', 'trapmf', [2 4 6 8],   'Name', 'Medium');
fis = addMF(fis, 'academic_pressure', 'trapmf', [6 8 10 10], 'Name', 'High');

%% Input 5: independent study time (hours/week) — scale [0, 84]
% Expressed in hours/week (dataset mapping: study_hours_day * 7) so all 5
% input variables use strictly distinct reference scales and units.
% Galloway et al. (2013): benefits plateau around ~2 h/day (14 h/week),
% heavier loads linked to stress and sleep loss. Moderate plateau (28-35 h/wk)
% reflects a typical full-time ECTS autonomous study workload; >= 49 h/wk is Heavy.
fis = addInput(fis, [0 84], 'Name', 'study_hours');
fis = addMF(fis, 'study_hours', 'trapmf', [0 0 14 28],   'Name', 'Light');
fis = addMF(fis, 'study_hours', 'trapmf', [14 28 35 49], 'Name', 'Moderate');
fis = addMF(fis, 'study_hours', 'trapmf', [35 49 84 84], 'Name', 'Heavy');

%% Output: stress level (0-10 index)
fis = addOutput(fis, [0 10], 'Name', 'stress');
fis = addMF(fis, 'stress', 'trapmf', [0 0 2 4],   'Name', 'Low');
fis = addMF(fis, 'stress', 'trapmf', [2 4 6 8],   'Name', 'Medium');
fis = addMF(fis, 'stress', 'trapmf', [6 8 10 10], 'Name', 'High');

%% Rules (30 conjunctive rules of varying lengths 1..5)
% Degree of support: 1.0 = backed by literature and dataset, 0.7-0.9 =
% backed by literature moderating effects or strong domain experience,
% 0.5-0.6 = standalone tendency or contested effect size.
rules = [
    "If screen_time_hours is High and physical_activity is Inactive and academic_pressure is High then stress is High (1)" % domain knowledge + Chandler 2024
    "If sleep_hours is Short and screen_time_hours is High then stress is High (1)" % Chandler 2024; dataset: High-stress rows have sleep < 6 h and screen > 7 h

    % Core sleep x screen grid, moderated by physical activity & academic pressure (Chandler 2024, Pascoe 2020)
    "If sleep_hours is Adequate and screen_time_hours is Low and academic_pressure is not High and study_hours is not Heavy then stress is Low (1)" % Hirshkowitz 2015 + Twenge 2018; dataset
    "If sleep_hours is Adequate and screen_time_hours is not High and academic_pressure is High then stress is Medium (0.8)" % Pascoe 2020: high pressure elevates otherwise well-rested student to Medium
    "If sleep_hours is Adequate and screen_time_hours is Moderate and physical_activity is Active and academic_pressure is not High and study_hours is not Heavy then stress is Low (0.8)" % Chandler 2024, VanKim 2013
    "If sleep_hours is Adequate and screen_time_hours is Moderate and physical_activity is Inactive then stress is Medium (0.7)" % Chandler 2024
    "If sleep_hours is Adequate and screen_time_hours is High then stress is Medium (1)" % Chandler 2024: good sleep buffers screen time; dataset
    "If sleep_hours is Fair and screen_time_hours is Low and physical_activity is Active and academic_pressure is not High and study_hours is not Heavy then stress is Low (0.7)" % VanKim 2013
    "If sleep_hours is Fair and screen_time_hours is Low and physical_activity is Active and academic_pressure is High then stress is Medium (0.8)" % Pascoe 2020 + VanKim 2013
    "If sleep_hours is Fair and screen_time_hours is Low and physical_activity is Inactive then stress is Medium (1)" % Chandler 2024
    "If sleep_hours is Fair and screen_time_hours is Moderate then stress is Medium (1)" % dataset
    "If sleep_hours is Fair and screen_time_hours is High and physical_activity is Active then stress is Medium (1)" % Chandler 2024: activity buffers screen time
    "If sleep_hours is Fair and screen_time_hours is High and physical_activity is Inactive then stress is High (0.8)" % Chandler 2024: screen-stress link strongest when sleep and activity are low
    "If sleep_hours is Short and screen_time_hours is Low then stress is Medium (1)" % Hirshkowitz 2015; dataset
    "If sleep_hours is Short and screen_time_hours is Moderate and physical_activity is Active then stress is Medium (1)" % Chandler 2024
    "If sleep_hours is Short and screen_time_hours is Moderate and physical_activity is Inactive then stress is High (0.7)" % Chandler 2024
    "If sleep_hours is Short and screen_time_hours is High and physical_activity is Active and academic_pressure is Low then stress is Medium (0.6)" % Chandler 2024, VanKim 2013

    % General tendencies (short 1-premise rules)
    "If screen_time_hours is High then stress is High (0.5)" % Twenge 2018 vs Orben 2019 (contested standalone effect size -> 0.5)
    "If sleep_hours is Short then stress is High (0.5)" % Hirshkowitz 2015: < 6 h standalone risk tendency

    % Academic pressure x study hours conditional interactions (Pascoe 2020, Galloway 2013)
    "If sleep_hours is Adequate and academic_pressure is High and study_hours is Heavy then stress is Medium (0.8)" % Pascoe 2020: good sleep softens heavy academic strain
    "If sleep_hours is Fair and academic_pressure is High and study_hours is Heavy then stress is High (0.8)" % Pascoe 2020, Galloway 2013
    "If sleep_hours is Short and academic_pressure is High and study_hours is Heavy then stress is High (1)" % Pascoe 2020, Galloway 2013: heavy load + sleep loss
    "If sleep_hours is not Adequate and academic_pressure is Medium and study_hours is Heavy then stress is High (0.7)" % Galloway 2013
    "If sleep_hours is not Short and screen_time_hours is not High and academic_pressure is not High and study_hours is Heavy then stress is Medium (0.8)" % assignment brief example: heavy study under low/medium pressure is only moderately stressful
    "If screen_time_hours is High and academic_pressure is High then stress is High (0.7)" % Pascoe 2020 + Twenge 2018
    "If screen_time_hours is High and physical_activity is Inactive and study_hours is Heavy then stress is High (0.8)" % Galloway 2013: heavy load + sedentary screen exposure
    "If sleep_hours is Fair and physical_activity is Inactive and academic_pressure is High then stress is High (0.7)" % Pascoe 2020
    "If sleep_hours is Short and physical_activity is Inactive and academic_pressure is High then stress is High (0.9)" % Pascoe 2020 + Hirshkowitz 2015

    % Protective combinations
    "If sleep_hours is Adequate and screen_time_hours is not High and physical_activity is Active and academic_pressure is Low and study_hours is Light then stress is Low (0.9)" % Hirshkowitz 2015, VanKim 2013
    "If sleep_hours is Fair and screen_time_hours is Moderate and physical_activity is Active and academic_pressure is Low and study_hours is not Heavy then stress is Low (0.7)" % Chandler 2024, VanKim 2013
];
fis = addRule(fis, rules);

%% Save to .fis (open with fuzzyLogicDesigner('matlab/stress_fuzzy_model.fis'))
scriptDir = fileparts(mfilename('fullpath'));
writeFIS(fis, fullfile(scriptDir, 'stress_fuzzy_model'));

%% Plot and export membership functions (for Task 1 in the report)
figDir = fullfile(scriptDir, '..', 'report', 'figures');
if ~exist(figDir, 'dir')
    mkdir(figDir);
end

fig = figure('Name', 'Membership functions', 'Position', [100 100 1100 720]);
units = {'hours/night', 'hours/day', 'minutes/week', 'score (0-10)', 'hours/week'};
for k = 1:numel(fis.Inputs)
    subplot(3, 2, k);
    plotmf(fis, 'input', k);
    title(sprintf('%s (%s)', strrep(fis.Inputs(k).Name, '_', ' '), units{k}));
end
subplot(3, 2, 6);
plotmf(fis, 'output', 1);
title('stress (0-10 output index)');

exportgraphics(fig, fullfile(figDir, 'membership_functions.png'), 'Resolution', 200);
fprintf('Saved membership function figure to %s\n', fullfile(figDir, 'membership_functions.png'));
