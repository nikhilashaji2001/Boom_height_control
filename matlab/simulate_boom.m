function out = simulate_boom(ground, noise, s)
% Simulate the boom over one field. ground and noise are columns in m.
% All heights are differences from the wanted height, so 0 is perfect.
n = numel(ground);
out.error = zeros(n, 1);    % true height error
out.command = zeros(n, 1);  % speed command to the cylinder
position = 0;  speed = 0;  filtered = 0;
for k = 1:n
    out.error(k) = position - ground(k);                     % real height
    measured = out.error(k) + noise(k);                      % sensor
    filtered = filtered + s.a * (measured - filtered);       % low-pass filter
    command = -s.Kp * filtered;                              % controller
    command = max(min(command, s.max_speed), -s.max_speed);  % limit
    out.command(k) = command;
    speed = speed + s.lag * (command - speed);               % slow cylinder
    position = position + s.Ts * speed;                      % new position
end
out.rms_cm = 100 * sqrt(mean(out.error .^ 2));
out.worst_cm = 100 * max(abs(out.error));
out.jitter = 100 * mean(abs(diff(out.command)));  % command change per step, cm/s
end
