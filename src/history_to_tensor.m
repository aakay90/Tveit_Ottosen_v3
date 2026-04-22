function sigma_hist = history_to_tensor(history)
    req = {'sxx','syy','szz','sxy','syz','szx'};
    for k = 1:numel(req)
        if ~isfield(history, req{k})
            error('history must contain %s.', req{k});
        end
    end
    sxx = history.sxx(:); syy = history.syy(:); szz = history.szz(:);
    sxy = history.sxy(:); syz = history.syz(:); szx = history.szx(:);
    n = numel(sxx);
    if any([numel(syy), numel(szz), numel(sxy), numel(syz), numel(szx)] ~= n)
        error('All stress component arrays must have equal length.');
    end
    sigma_hist = zeros(3,3,n);
    for i = 1:n
        sigma_hist(:,:,i) = [sxx(i), sxy(i), szx(i); ...
                             sxy(i), syy(i), syz(i); ...
                             szx(i), syz(i), szz(i)];
    end
end
