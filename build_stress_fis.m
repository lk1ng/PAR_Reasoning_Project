%% Fuzzy expert system to predict student stress (PAR Assignment 3)

clear; clc; close all;

fis = mamfis('Name', 'StudentStress', ...
    'AndMethod', 'min', 'OrMethod', 'max', ...
    'ImplicationMethod', 'min', 'AggregationMethod', 'max', ...
    'DefuzzificationMethod', 'centroid');

%% Input 1: sleep duration (hours/night)
% Breakpoints from the NSF recommendations for 18-25 year olds
% (Hirshkowitz et al., 2015): 7-9 h recommended, 6 h "may be appropriate",
% < 6 h not recommended.
fis = addInput(fis, [3 10], 'Name', 'sleep_hours');
fis = addMF(fis, 'sleep_hours', 'trapmf', [3 3 5 6],   'Name', 'Short');
fis = addMF(fis, 'sleep_hours', 'trimf',  [5 6 7],     'Name', 'Fair');
fis = addMF(fis, 'sleep_hours', 'trapmf', [6 7 10 10], 'Name', 'Adequate');

%% Input 2: recreational screen time (hours/day)
% Twenge & Campbell (2018): ~4 h/day already associated with lower
% wellbeing; >= 7 h/day roughly doubles anxiety/depression diagnoses.
% Universe capped at 16 h (approximate waking day).
fis = addInput(fis, [0 16], 'Name', 'screen_time_hours');
fis = addMF(fis, 'screen_time_hours', 'trapmf', [0 0 3 5],   'Name', 'Low');
fis = addMF(fis, 'screen_time_hours', 'trimf',  [3 5 7],     'Name', 'Moderate');
fis = addMF(fis, 'screen_time_hours', 'trapmf', [5 7 16 16], 'Name', 'High');

%% Input 3: physical activity (minutes/week of moderate-to-vigorous activity)
% The dataset only records Yes/No; we model it on a minutes/week scale
% anchored at the WHO guideline of 150 min/week (VanKim & Nelson, 2013:
% meeting activity guidelines -> ~25% lower odds of high stress).
% Dataset mapping: No -> 0, Yes -> 150.
fis = addInput(fis, [0 300], 'Name', 'physical_activity');
fis = addMF(fis, 'physical_activity', 'trapmf', [0 0 60 150],     'Name', 'Inactive');
fis = addMF(fis, 'physical_activity', 'trapmf', [60 150 300 300], 'Name', 'Active');

%% Input 4: perceived academic pressure (0-10 self-rated score)
% Dataset mapping: Low -> 2, Medium -> 5, High -> 8 (each maps to full
% membership of its own label).
fis = addInput(fis, [0 10], 'Name', 'academic_pressure');
fis = addMF(fis, 'academic_pressure', 'trapmf', [0 0 2 4],   'Name', 'Low');
fis = addMF(fis, 'academic_pressure', 'trapmf', [2 4 6 8],   'Name', 'Medium');
fis = addMF(fis, 'academic_pressure', 'trapmf', [6 8 10 10], 'Name', 'High');

%% Input 5: independent study time (hours/day)
% Galloway et al. (2013): benefits plateau around 2 h/night, heavier loads
% linked to stress and sleep loss. Moderate plateau (4-5 h) reflects a
% typical full-time university workload outside class.
fis = addInput(fis, [0 12], 'Name', 'study_hours');
fis = addMF(fis, 'study_hours', 'trapmf', [0 0 2 4],   'Name', 'Light');
fis = addMF(fis, 'study_hours', 'trapmf', [2 4 5 7],   'Name', 'Moderate');
fis = addMF(fis, 'study_hours', 'trapmf', [5 7 12 12], 'Name', 'Heavy');

%% Output: stress level (0-10 index)
fis = addOutput(fis, [0 10], 'Name', 'stress');
fis = addMF(fis, 'stress', 'trapmf', [0 0 2 4],   'Name', 'Low');
fis = addMF(fis, 'stress', 'trapmf', [2 4 6 8],   'Name', 'Medium');
fis = addMF(fis, 'stress', 'trapmf', [6 8 10 10], 'Name', 'High');

%% Rules
% Degree of support: 1.0 = backed by a paper and the dataset, 0.7-0.8 =
% backed by a paper or strong personal experience, 0.5-0.6 = weaker or
% contested evidence. See references.md for full citations.
rules = [
        "If screen_time_hours is High and physical_activity is Inactive and academic_pressure is High then stress is High (1)" % from personal experience
        "If sleep_hours is Short and screen_time_hours is High then stress is High (1)" % Chandler 2024; dataset: all High-stress rows have sleep < 6 h and screen > 7 h

        % Core sleep x screen grid, moderated by physical activity (Chandler 2024)
        "If sleep_hours is Adequate and screen_time_hours is Low then stress is Low (1)" % Hirshkowitz 2015 + Twenge 2018; dataset: all Low-stress rows
        "If sleep_hours is Adequate and screen_time_hours is Moderate and physical_activity is Active then stress is Low (0.8)" % Chandler 2024, VanKim 2013: activity buffers screen time
        "If sleep_hours is Adequate and screen_time_hours is Moderate and physical_activity is Inactive then stress is Medium (0.7)" % Chandler 2024
        "If sleep_hours is Adequate and screen_time_hours is High then stress is Medium (1)" % Chandler 2024: good sleep buffers screen time; dataset
        "If sleep_hours is Fair and screen_time_hours is Low and physical_activity is Active and academic_pressure is not High then stress is Low (0.7)" % VanKim 2013
        "If sleep_hours is Fair and screen_time_hours is Low and physical_activity is Inactive then stress is Medium (0.6)"
        "If sleep_hours is Fair and screen_time_hours is Moderate then stress is Medium (1)" % dataset
        "If sleep_hours is Fair and screen_time_hours is High and physical_activity is Active then stress is Medium (1)" % Chandler 2024
        "If sleep_hours is Fair and screen_time_hours is High and physical_activity is Inactive then stress is High (0.8)" % Chandler 2024: screen-stress link strongest when sleep and activity are both low
        "If sleep_hours is Short and screen_time_hours is Low then stress is Medium (1)" % Hirshkowitz 2015; dataset
        "If sleep_hours is Short and screen_time_hours is Moderate and physical_activity is Active then stress is Medium (1)" % Chandler 2024
        "If sleep_hours is Short and screen_time_hours is Moderate and physical_activity is Inactive then stress is High (0.6)" % Chandler 2024 (dataset says Medium, hence low weight)
        "If sleep_hours is Short and screen_time_hours is High and physical_activity is Active and academic_pressure is Low then stress is Medium (0.6)" % Chandler 2024, VanKim 2013

        % General tendencies (short rules)
        "If academic_pressure is High then stress is Medium (0.8)" % Pascoe 2020
        "If screen_time_hours is High then stress is High (0.5)" % Twenge 2018: >= 7 h/day doubles anxiety/depression; effect size disputed by Orben 2019, hence low weight
        "If physical_activity is Active and academic_pressure is Low and screen_time_hours is not High then stress is Low (0.5)" % personal experience, but not strong generalisation: activity lowers stress when nothing else is pushing it up

        % Academic pressure x study hours (example from the assignment brief)
        "If academic_pressure is High and study_hours is Heavy and sleep_hours is Adequate then stress is Medium (0.8)" % Pascoe 2020: good sleep softens academic stress
        "If academic_pressure is High and study_hours is Heavy and sleep_hours is Fair then stress is High (0.8)" % Pascoe 2020, Galloway 2013
        "If academic_pressure is High and study_hours is Heavy and sleep_hours is Short then stress is High (1)" % Pascoe 2020, Galloway 2013: heavy load + sleep loss
        "If academic_pressure is Medium and study_hours is Heavy and sleep_hours is Short then stress is High (0.7)" % Galloway 2013
        "If academic_pressure is Low and study_hours is Heavy then stress is Medium (0.5)"
        "If academic_pressure is Low and study_hours is Light and sleep_hours is Adequate and screen_time_hours is not High then stress is Low (0.8)"
        "If academic_pressure is High and study_hours is Light and screen_time_hours is High then stress is High (0.7)"
        "If study_hours is Heavy and physical_activity is Inactive and screen_time_hours is High then stress is High (0.7)" % Galloway 2013: heavy load crowds out other activities
        "If sleep_hours is Fair and academic_pressure is High and physical_activity is Inactive then stress is High (0.7)" % Pascoe 2020

        % Protective combinations
        "If sleep_hours is Adequate and physical_activity is Active and academic_pressure is Low and screen_time_hours is not High then stress is Low (0.8)" % Hirshkowitz 2015, VanKim 2013
        "If sleep_hours is Adequate and physical_activity is Active and academic_pressure is Medium and study_hours is Moderate and screen_time_hours is not High then stress is Low (0.8)" % VanKim 2013
        "If sleep_hours is Fair and screen_time_hours is Moderate and physical_activity is Active and academic_pressure is Low and study_hours is Moderate then stress is Low (0.7)"
    ];
fis = addRule(fis, rules);

%% Save to .fis (open with fuzzyLogicDesigner('stress_fuzzy_model.fis'))
writeFIS(fis, 'stress_fuzzy_model');

%% Plot membership functions (screenshots for the report)
% figure('Name', 'Membership functions', 'Position', [100 100 1100 700]);
% for k = 1:numel(fis.Inputs)
%     subplot(3, 2, k);
%     plotmf(fis, 'input', k);
%     title(strrep(fis.Inputs(k).Name, '_', ' '));
% end
% subplot(3, 2, 6);
% plotmf(fis, 'output', 1);
% title('stress (output)');


