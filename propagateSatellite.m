function [lat, lon] = propagateSatellite(h, inc_deg, RAAN_deg, t)
    mu = 398600; % Earth's gravitational constant [km^3/s^2]
    Re = 6371;   % Earth radius [km]

    % Semi-major axis (orbital radius) and orbital period
    a = Re + h;   % Orbital radius [km]
    T = 2 * pi * sqrt(a^3 / mu);  % Orbital period [seconds]

    % Orbital parameters
    inc = deg2rad(inc_deg);  % Inclination [radians]
    RAAN = deg2rad(RAAN_deg); % RAAN [radians]
    omegaEarth = 7.2921159e-5; % Earth's rotation rate [rad/s]

    % Initialize latitude and longitude vectors
    lat = zeros(size(t));
    lon = zeros(size(t));

    % Loop through each time step
    for i = 1:length(t)
        % Calculate the mean anomaly for the given time step
        M = 2 * pi * mod(t(i), T) / T;  % Mean anomaly [radians]
        nu = M;  % Approximate with mean anomaly (circular orbit)
        r = a;   % Distance to satellite in orbit

        % Satellite position in orbital plane (in ECI coordinates)
        r_pf = [r * cos(nu); r * sin(nu); 0];

        % Rotation matrix for RAAN and inclination
        Rz_RAAN = [cos(RAAN), -sin(RAAN), 0;
                   sin(RAAN),  cos(RAAN), 0;
                   0, 0, 1];
        Rx_inc  = [1, 0, 0;
                   0, cos(inc), -sin(inc);
                   0, sin(inc),  cos(inc)];

        % Combined rotation matrix (RAAN + inclination)
        R = Rz_RAAN * Rx_inc;

        % Rotate position vector to ECI coordinates
        r_eci = R * r_pf;

        % Rotate to ECEF (Earth-Centered Earth-Fixed) coordinates
        theta = omegaEarth * t(i);  % Earth's rotation angle
        Rz_E = [cos(theta), sin(theta), 0;
               -sin(theta), cos(theta), 0;
                0, 0, 1];

        % Convert ECI coordinates to ECEF
        r_ecef = Rz_E * r_eci;

        % Convert ECEF to latitude and longitude
        x = r_ecef(1); y = r_ecef(2); z = r_ecef(3);
        lon(i) = atan2(y, x);  % Longitude [radians]
        lat(i) = atan2(z, sqrt(x^2 + y^2));  % Latitude [radians]
    end

    % Wrap longitude to range [-180, 180] for continuous plot
    lon = mod(lon + 180, 360) - 180;

    % Convert latitude and longitude to degrees
    lat = rad2deg(lat);
    lon = rad2deg(lon);
end