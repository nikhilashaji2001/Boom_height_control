function s = boom_settings()
% All numbers of the model in one place.
s.Ts = 0.05;          % time step in s (20 measurements per second)
s.target = 0.50;      % wanted height of the spray boom above the crop in m
s.max_speed = 0.40;   % fastest movement of the hydraulic cylinder in m/s
s.lag = 0.25;         % share of a new speed command reached in one step
s.a = 0.20;           % filter: share of the new measurement (1 = no filter)
s.Kp = 5.0;           % controller gain in 1/s, chosen with tune_boom.m
end
