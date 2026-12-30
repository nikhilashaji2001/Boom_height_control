% Choose the filter and the gain on one field. run_boom.m tests on the other.
% Rule: smallest height error, but the command may change by at most
% 2 cm/s per step on average, so that the cylinder does not shake.
s = boom_settings();
[ground, noise] = load_field('field_tune');
gains = 1:10;
filters = [0.2 0.4 0.7 1];
max_jitter = 2;
best = inf;
fprintf('RMS height error in cm (* = cylinder shakes too much)\n');
fprintf('gain  filter:'); fprintf('%7.1f ', filters); fprintf('\n');
for gain = gains
    fprintf('%4.1f         ', gain);
    for a = filters
        s.Kp = gain;  s.a = a;
        out = simulate_boom(ground, noise, s);
        mark = ' ';
        if out.jitter > max_jitter
            mark = '*';
        elseif out.rms_cm < best
            best = out.rms_cm;  best_gain = gain;  best_filter = a;
        end
        fprintf('%7.2f%s', out.rms_cm, mark);
    end
    fprintf('\n');
end
fprintf('Best: gain %.1f, filter %.1f, error %.2f cm\n', best_gain, best_filter, best);
