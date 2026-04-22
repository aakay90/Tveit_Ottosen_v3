function G = gradient_sigma_e_local(s_hat, m)
    h = 1e-6;
    G = zeros(3,3);
    for i = 1:3
        sp = s_hat; sp(i,i) = sp(i,i) + h;
        sm = s_hat; sm(i,i) = sm(i,i) - h;
        G(i,i) = (sigma_e_from_tensor_local(sp, m) - sigma_e_from_tensor_local(sm, m)) / (2*h);
    end
    pairs = [1 2; 2 3; 1 3];
    for k = 1:3
        i = pairs(k,1); j = pairs(k,2);
        sp = s_hat; sp(i,j) = sp(i,j)+h; sp(j,i) = sp(j,i)+h;
        sm = s_hat; sm(i,j) = sm(i,j)-h; sm(j,i) = sm(j,i)-h;
        val = (sigma_e_from_tensor_local(sp, m) - sigma_e_from_tensor_local(sm, m)) / (4*h);
        G(i,j) = val; G(j,i) = val;
    end
end
