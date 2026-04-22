function result = tveit_estimate_block_life(material, history, options, life_opts)
% TVEIT_ESTIMATE_BLOCK_LIFE  Estimate fatigue life for a repeatable loading
% block. The routine simulates repeated blocks until either:
%   1) failure (D >= 1) is reached explicitly, or
%   2) stabilization is reached and the remaining life is extrapolated.

    material = resolve_damage_material_local(material, options);
    sigma_hist = history_to_tensor(history);
    t = history.t(:);
    n = size(sigma_hist,3);

    alpha = zeros(3,3);
    D = 0;
    prev_alpha_end = [];
    prev_block_damage = NaN;

    total_damage_hist = [];
    total_time_hist = [];
    block_damage = zeros(life_opts.max_blocks,1);
    alpha_rel = nan(life_opts.max_blocks,1);
    stable_block = NaN;
    failed = false;
    fail_block = NaN;
    fail_time_in_block = NaN;
    fail_fraction = NaN;

    block_duration = t(end) - t(1);

    for blk = 1:life_opts.max_blocks
        D_start = D;
        [alpha, D, D_block_hist, failed_here, fail_frac, fail_time_local] = ...
            integrate_one_block(material, sigma_hist, t, alpha, D);

        block_damage(blk) = D - D_start;
        if ~isempty(prev_alpha_end)
            alpha_rel(blk) = norm(alpha - prev_alpha_end, 'fro') / max(norm(alpha, 'fro'), 1e-12);
        end
        prev_alpha_end = alpha;

        total_damage_hist = [total_damage_hist; D_block_hist(:)]; %#ok<AGROW>
        total_time_hist = [total_time_hist; t(:) + (blk-1)*block_duration]; %#ok<AGROW>

        if failed_here
            failed = true;
            fail_block = blk;
            fail_time_in_block = fail_time_local;
            fail_fraction = fail_frac;
            break;
        end

        if blk >= max(2, life_opts.min_blocks)
            damage_rel = abs(block_damage(blk) - block_damage(blk-1)) / max(abs(block_damage(blk)), 1e-14);
            if ~isnan(alpha_rel(blk)) && alpha_rel(blk) < life_opts.tol_alpha && damage_rel < life_opts.tol_damage
                stable_block = blk;
                break;
            end
        end
    end

    result = struct();
    result.failed = failed;
    result.fail_block = fail_block;
    result.fail_time_in_block = fail_time_in_block;
    result.fail_fraction_in_block = fail_fraction;
    result.damage_history = total_damage_hist;
    result.time_history = total_time_hist;
    result.block_damage = block_damage(1:max(1,blk));
    result.block_alpha_rel = alpha_rel(1:max(1,blk));
    result.damage = D;
    result.blocks_simulated = blk;

    if failed
        result.stable_block = NaN;
        result.damage_per_block = NaN;
        result.Nf = (fail_block - 1) + fail_fraction;
        result.termination = 'explicit_failure';
        return;
    end

    if isnan(stable_block)
        stable_block = blk;
        termination = 'max_block_extrapolation';
    else
        termination = 'stabilized_extrapolation';
    end

    damage_per_block = block_damage(stable_block);
    if damage_per_block <= 0
        Nf = Inf;
    else
        Nf = stable_block + max(0, (1 - D) / damage_per_block);
    end

    result.stable_block = stable_block;
    result.damage_per_block = damage_per_block;
    result.Nf = Nf;
    result.termination = termination;
end

function [alpha, D, D_block_hist, failed_here, fail_frac, fail_time_local] = integrate_one_block(material, sigma_hist, t, alpha, D)
    n = size(sigma_hist,3);
    prev_sigma = [];
    prev_s = [];
    D_block_hist = zeros(n,1);
    failed_here = false;
    fail_frac = NaN;
    fail_time_local = NaN;

    for i = 1:n
        sigma = sigma_hist(:,:,i);
        I1 = trace(sigma);
        s = sigma - (I1/3)*eye(3);
        s_hat = s - alpha;
        se = sigma_e_from_tensor_local(s_hat, material.m);
        beta = (se + material.A * I1 - material.S0) / material.S0;

        D_prev = D;
        if ~isempty(prev_sigma) && beta >= 0 && se > 1e-14
            dI1 = I1 - trace(prev_sigma);
            ds = s - prev_s;
            G = gradient_sigma_e_local(s_hat, material.m);
            denom = material.S0 + material.C * sum(sum(G .* s_hat));
            numer = sum(sum(G .* ds)) + material.A * dI1;
            if abs(denom) > 1e-14
                dbeta = numer / denom;
                if dbeta > 0
                    alpha = alpha + dbeta * material.C * s_hat;
                    D = D + dbeta * material.K * exp(material.L * beta);
                end
            end
        end

        D_block_hist(i) = D;

        if D_prev < 1 && D >= 1
            failed_here = true;
            if D > D_prev
                fail_frac = (1 - D_prev) / (D - D_prev);
            else
                fail_frac = 1;
            end
            if i == 1
                fail_time_local = t(1);
                fail_frac = 0;
            else
                fail_time_local = t(i-1) + fail_frac * (t(i) - t(i-1));
                fail_frac = (i-1 + fail_frac) / (n-1); % fraction of one block
            end
            D_block_hist(i:end) = D;
            break;
        end

        prev_sigma = sigma;
        prev_s = s;
    end
end
