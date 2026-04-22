function history = make_history_section7(nsub)
% MAKE_HISTORY_SECTION7  Digitized approximation of Ottosen Fig. 13.
    if nargin < 1
        nsub = 40;
    end
    tp = (0:32).';
    sp = [ ...
          0;   380;  -380;   510;   400;   600;  -200;   250; ...
       -500;     0;  -630;   260;   200;   600;   600;  -350; ...
       -590;   600;   280;   640;   530;   670;   620;   620; ...
       -620;  -280;  -620;  -620;   600;     0;  -690;   560; ...
          0];

    t = [];
    sxx = [];
    for i = 1:numel(tp)-1
        ti = linspace(tp(i), tp(i+1), nsub+1).';
        si = linspace(sp(i), sp(i+1), nsub+1).';
        if i > 1
            ti(1) = [];
            si(1) = [];
        end
        t = [t; ti]; %#ok<AGROW>
        sxx = [sxx; si]; %#ok<AGROW>
    end
    history.t   = t;
    history.sxx = sxx;
    history.syy = zeros(size(t));
    history.szz = zeros(size(t));
    history.sxy = zeros(size(t));
    history.syz = zeros(size(t));
    history.szx = zeros(size(t));
end
