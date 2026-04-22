function m = solve_m_local(kappa)
    if kappa > 0.5852
        m = 2.7670;
        return;
    end
    f = @(m) (1 + 2^(m-1))^(-1/m) - kappa;
    m = fzero(f, [1.001, 2.766]);
end
