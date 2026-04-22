function sigma_eqv = effective_block_amplitude(history, m)
% EFFECTIVE_BLOCK_AMPLITUDE  Scalar equivalent stress amplitude for one
% loading block, used as the vertical axis in the Woehler-like plot.
%
% Definition used here:
%   1) compute the component-wise mean stress tensor over the block
%   2) subtract it from the block history
%   3) evaluate the Tveit/Ottosen effective stress on the fluctuation tensor
%   4) take the maximum value over the block

    sigma_hist = history_to_tensor(history);
    mean_tensor = mean(sigma_hist, 3);
    n = size(sigma_hist,3);
    se = zeros(n,1);
    for i = 1:n
        fluct = sigma_hist(:,:,i) - mean_tensor;
        s = fluct - trace(fluct)/3 * eye(3);
        se(i) = sigma_e_from_tensor_local(s, m);
    end
    sigma_eqv = max(se);
end
