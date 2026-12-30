function [ground, noise] = load_field(name)
% Read a simulated field: ground height and sensor noise in m.
folder = fileparts(mfilename('fullpath'));
table = dlmread(fullfile(folder, '..', 'data', [name '.csv']), ',', 1, 0);
ground = table(:, 2);
noise = table(:, 3);
end
