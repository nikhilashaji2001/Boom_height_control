% Start here. Test the controller on a field that was not used for tuning.
s = boom_settings();
[ground, noise] = load_field('field_test');
out = simulate_boom(ground, noise, s);
off = s;  off.Kp = 0;
fixed = simulate_boom(ground, noise, off);
fprintf('Fixed boom:      RMS error %5.2f cm, worst %5.2f cm\n', fixed.rms_cm, fixed.worst_cm);
fprintf('With controller: RMS error %5.2f cm, worst %5.2f cm\n', out.rms_cm, out.worst_cm);
t = (0:numel(ground)-1)' * s.Ts;
plot(t, 100*(s.target + fixed.error), t, 100*(s.target + out.error), 'LineWidth', 1.5);
grid on;  xlabel('Time in s');  ylabel('Height above crop in cm');
legend('Fixed boom', 'With controller');  title('Spray boom height');
