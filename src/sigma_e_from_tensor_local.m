function sigma_e = sigma_e_from_tensor_local(s_hat, m)
    ev = sort(eig(s_hat), 'descend');
    sigma_e = ((abs(ev(1)-ev(2))^m + abs(ev(2)-ev(3))^m + abs(ev(3)-ev(1))^m) / 2)^(1/m);
end
