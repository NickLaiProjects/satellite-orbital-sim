function plotGroundTrack(lat, lon, Re, alt)
    plotm(lat, lon, 'b');  % Ground track

    % Coverage radius (spherical cap approximation)
    radius = acos(Re / (Re + alt)) * 180 / pi;  % in degrees

    for i = 1:round(length(lat)/10):length(lat)
        drawCoverageCircle(lat(i), lon(i), radius);
    end
end

function drawCoverageCircle(latC, lonC, radius)
    theta = linspace(0, 2*pi, 100);
    latC = deg2rad(latC);
    lonC = deg2rad(lonC);
    r = deg2rad(radius);

    lat = asin(sin(latC)*cos(r) + cos(latC)*sin(r).*cos(theta));
    lon = lonC + atan2(sin(theta).*sin(r).*cos(latC), cos(r)-sin(latC).*sin(lat));

    plotm(rad2deg(lat), rad2deg(lon), 'r--');
end