% Create the two simulated fields. You do not need to run this again:
% the files in data/ are fixed so that every program uses the same input.
s = boom_settings();
t = (0:s.Ts:60)';
names = {'field_tune', 'field_test'};
for i = 1:2
    randn('state', i);                                       %#ok<RAND>
    if i == 1
        ground = 0.08*sin(2*pi*t/9) + 0.03*sin(2*pi*t/3.5);
        bump = 25;
    else
        ground = 0.07*sin(2*pi*t/7 + 1) + 0.04*sin(2*pi*t/4);
        bump = 38;
    end
    ground = ground + 0.15 * exp(-((t - bump) / 0.8) .^ 2);  % one ridge
    ground = ground - ground(1);
    noise = 0.02 * randn(size(t));                           % 2 cm noise
    file = fopen(fullfile('..', 'data', [names{i} '.csv']), 'w');
    fprintf(file, 'time_s,ground_m,noise_m\n');
    fprintf(file, '%.2f,%.5f,%.5f\n', [t ground noise]');
    fclose(file);
end
