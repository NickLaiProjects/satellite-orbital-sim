clear; clc; close all;

% USER INPUT
N = input('Enter the number of satellites: ');   % Number of satellites
altitude = 500;                                  % Satellite altitude [km]
inclination = 53;                                % Inclination angle [deg]
timeStep = 60;                                   % Time step [s]
duration = 2*5400;                             % Simulation duration [s]

% Earth constants
Re = 6371;       % Earth radius [km]
mu = 398600;     % Earth's gravitational constant [km^3/s^2]
a = Re + altitude;   % Semi-major axis (orbital radius) [km]
T = 2 * pi * sqrt(a^3 / mu);  % Orbital period [s]
t = 0:timeStep:T;  % Time vector for one orbit (duration = T)

% Create a figure
figure('Position', [100, 100, 1400, 800]);

% Create map axes with Robinson projection
ax = axesm('robinson', 'MapLatLimit', [-90 90], 'MapLonLimit', [-180 180], ...
           'Frame', 'on', 'Grid', 'on', 'MeridianLabel', 'on', 'ParallelLabel', 'on');
axis off;  % Let axesm handle layout

% Load and plot coastlines
load coastlines

setm(ax, 'FFaceColor', [0.6 0.8 1]);  % Light blue ocean

land = shaperead('landareas.shp', 'UseGeoCoords', true);
geoshow(ax, land, 'FaceColor', [0.5, 0.8, 0.3]);  % RGB color for continents (light green)

plotm(coastlat, coastlon, 'k');

% Adjust map to fill the figure
tightmap;

% Title and labels
title('Satellite Ground Tracks and Coverage');
% Initialize coverage
total_coverage_area = 0;

% Loop through satellites
for s = 1:N
    RAAN = 360 * (s - 1) / N;  % Evenly spaced RAANs
    [lat, lon] = propagateSatellite(altitude, inclination, RAAN, t);
    plotGroundTrack(lat, lon, Re, altitude);  % Includes coverage circles

    % Compute coverage area per satellite (same for each in circular orbit)
    if s == 1
        coverage_area = computeCoverageArea(Re, altitude);
    end
end

% Total surface area of the Earth
A_Earth = 4 * pi * Re^2;

% Total coverage area (naïve addition, assuming no overlap)
total_coverage_area = N * coverage_area;

% Coverage percentage
coverage_percent = (total_coverage_area / A_Earth) * 100;

% Display result
fprintf('Estimated Earth surface coverage: %.2f%%\n', coverage_percent);