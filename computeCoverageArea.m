function A = computeCoverageArea(Re, h)
    % Compute the surface area covered by a single satellite (spherical cap)
    theta_max = acos(Re / (Re + h));  % max Earth central angle in radians
    A = 2 * pi * Re^2 * (1 - cos(theta_max));  % spherical cap area
end