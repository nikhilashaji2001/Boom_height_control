% Build the same system as a Simulink model, run it and compare the result
% with simulate_boom.m. Run this as a script, not inside a function.
s = boom_settings();
[ground, noise] = load_field('field_test');
t = (0:numel(ground)-1)' * s.Ts;
ground_in = [t ground];
noise_in = [t noise];

model = 'boom_model';
if bdIsLoaded(model), close_system(model, 0); end
new_system(model);
open_system(model);

% 1. Inputs
add_block('simulink/Sources/From Workspace', [model '/Ground'], ...
    'VariableName', 'ground_in', 'SampleTime', 's.Ts', 'Interpolate', 'on', ...
    'OutputAfterFinalValue', 'Holding final value');
add_block('simulink/Sources/From Workspace', [model '/Sensor noise'], ...
    'VariableName', 'noise_in', 'SampleTime', 's.Ts', 'Interpolate', 'on', ...
    'OutputAfterFinalValue', 'Holding final value');
% 2. Sensor
add_block('simulink/Math Operations/Sum', [model '/Height error'], 'Inputs', '+-');
add_block('simulink/Math Operations/Sum', [model '/Sensor'], 'Inputs', '++');
% 3. Controller
add_block('simulink/Discrete/Discrete Transfer Fcn', [model '/Filter'], ...
    'Numerator', '[s.a 0]', 'Denominator', '[1 s.a-1]', 'SampleTime', 's.Ts');
add_block('simulink/Math Operations/Gain', [model '/Controller'], 'Gain', '-s.Kp');
add_block('simulink/Discontinuities/Saturation', [model '/Speed limit'], ...
    'UpperLimit', 's.max_speed', 'LowerLimit', '-s.max_speed');
% 4. Hydraulic cylinder: slow reaction, then speed becomes position
add_block('simulink/Discrete/Discrete Transfer Fcn', [model '/Cylinder'], ...
    'Numerator', '[s.lag 0]', 'Denominator', '[1 s.lag-1]', 'SampleTime', 's.Ts');
add_block('simulink/Discrete/Discrete-Time Integrator', [model '/Position'], ...
    'SampleTime', 's.Ts');
% 5. Outputs
add_block('simulink/Sinks/Scope', [model '/Scope']);
add_block('simulink/Sinks/To Workspace', [model '/Save error'], ...
    'VariableName', 'boom_error', 'SaveFormat', 'Array');

lines = {'Position/1', 'Height error/1'; 'Ground/1', 'Height error/2'; ...
         'Height error/1', 'Sensor/1'; 'Sensor noise/1', 'Sensor/2'; ...
         'Sensor/1', 'Filter/1'; 'Filter/1', 'Controller/1'; ...
         'Controller/1', 'Speed limit/1'; 'Speed limit/1', 'Cylinder/1'; ...
         'Cylinder/1', 'Position/1'; 'Height error/1', 'Scope/1'; ...
         'Height error/1', 'Save error/1'};
for i = 1:size(lines, 1)
    add_line(model, lines{i, 1}, lines{i, 2}, 'autorouting', 'on');
end
set_param(model, 'SolverType', 'Fixed-step', 'Solver', 'FixedStepDiscrete', ...
    'FixedStep', 's.Ts', 'StopTime', num2str(t(end)), 'ReturnWorkspaceOutputs', 'on');
Simulink.BlockDiagram.arrangeSystem(model);
save_system(model);

result = sim(model);
script = simulate_boom(ground, noise, s);
difference = max(abs(result.boom_error - script.error));
fprintf('RMS error in Simulink: %.2f cm\n', 100 * sqrt(mean(result.boom_error .^ 2)));
fprintf('RMS error in script:   %.2f cm\n', script.rms_cm);
fprintf('Largest difference between them: %.6f cm\n', 100 * difference);
