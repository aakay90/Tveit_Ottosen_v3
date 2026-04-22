function history = make_history_section8(sxx_m, sxx_a, sxy_m, sxy_a, phi_deg, npts)
% MAKE_HISTORY_SECTION8  Smooth periodic block inspired by Ottosen Section 8.
    if nargin < 6
        npts = 1001;
    end
    t = linspace(0,1,npts).';
    phi = deg2rad(phi_deg);
    history.t   = t;
    history.sxx = sxx_m + sxx_a * sin(2*pi*t);
    history.syy = zeros(size(t));
    history.szz = zeros(size(t));
    history.sxy = sxy_m + sxy_a * sin(2*pi*t - phi);
    history.syz = zeros(size(t));
    history.szx = zeros(size(t));
end
