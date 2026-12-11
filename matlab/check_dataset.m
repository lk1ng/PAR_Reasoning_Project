%% Dataset analysis: check column ranges and Spearman correlations
% look at correlations with stress, and where High / Low stress occur.

clear; clc;
addpath('../data');
d = readtable(fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'student_stress_sleep_screen.csv'));

lvl = @(c) (double(categorical(c, {'Low','Medium','High'}, 'Ordinal', true)));
s = lvl(d.stress_level);
cols = struct('age', d.age, 'sleep_hours', d.sleep_hours, ...
    'screen_time_hours', d.screen_time_hours, 'study_hours', d.study_hours, ...
    'physical_activity', double(strcmp(d.physical_activity, 'Yes')), ...
    'caffeine_intake', d.caffeine_intake, 'academic_pressure', lvl(d.academic_pressure));

fprintf('%-18s %6s %6s %8s\n', 'column', 'min', 'max', 'rho');
for f = string(fieldnames(cols))'
    x = cols.(f);
    fprintf('%-18s %6.1f %6.1f %+8.3f\n', f, min(x), max(x), corr(x, s, 'Type', 'Spearman'));
end


% since we saw that sleep and screen_time are the only cols that show a
% reasonably-strong correlation with stress, we look at max and min of
% these for High and Low stress outcomes

hi = s == 3; lo = s == 1;
fprintf('\nHigh (n=%d): sleep max %.1f, screen min %.1f\n', sum(hi), max(d.sleep_hours(hi)), min(d.screen_time_hours(hi)));
fprintf('Low  (n=%d): sleep min %.1f, screen max %.1f\n', sum(lo), min(d.sleep_hours(lo)), max(d.screen_time_hours(lo)));
