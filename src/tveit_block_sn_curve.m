function results = tveit_block_sn_curve(material, base_history, options, curve_opts)
% TVEIT_BLOCK_SN_CURVE  Generate a Woehler-like curve from a repeatable
% loading block by scaling the block amplitude and estimating fatigue life.

    arguments
        material struct
        base_history struct
        options struct
        curve_opts struct
    end

    if ~isfield(curve_opts, 'scale_factors') || isempty(curve_opts.scale_factors)
        error('curve_opts.scale_factors must be provided.');
    end
    if ~isfield(curve_opts, 'min_blocks') || isempty(curve_opts.min_blocks)
        curve_opts.min_blocks = 8;
    end
    if ~isfield(curve_opts, 'max_blocks') || isempty(curve_opts.max_blocks)
        curve_opts.max_blocks = 200;
    end
    if ~isfield(curve_opts, 'tol_alpha') || isempty(curve_opts.tol_alpha)
        curve_opts.tol_alpha = 1e-6;
    end
    if ~isfield(curve_opts, 'tol_damage') || isempty(curve_opts.tol_damage)
        curve_opts.tol_damage = 1e-5;
    end
    if ~isfield(curve_opts, 'verbose') || isempty(curve_opts.verbose)
        curve_opts.verbose = false;
    end

    m = resolve_model_exponent(material, options);
    sigma_eqv_ref = effective_block_amplitude(base_history, m);

    ncase = numel(curve_opts.scale_factors);
    results.scale_factor = curve_opts.scale_factors(:);
    results.sigma_eqv = nan(ncase,1);
    results.Nf = nan(ncase,1);
    results.damage_per_block = nan(ncase,1);
    results.stable_block = nan(ncase,1);
    results.termination = cell(ncase,1);
    results.detail = cell(ncase,1);
    results.sigma_eqv_ref = sigma_eqv_ref;

    for i = 1:ncase
        sf = curve_opts.scale_factors(i);
        hist_i = scale_loading_block(base_history, sf, options.scale_mode);

        res_i = tveit_estimate_block_life(material, hist_i, options, curve_opts);

        results.sigma_eqv(i) = sf * sigma_eqv_ref;
        results.Nf(i) = res_i.Nf;
        results.damage_per_block(i) = res_i.damage_per_block;
        results.stable_block(i) = res_i.stable_block;
        results.termination{i} = res_i.termination;
        results.detail{i} = res_i;

        if curve_opts.verbose
            fprintf('scale = %.3f | sigma_eqv = %.3f MPa | Nf = %.6e | %s\n', ...
                sf, results.sigma_eqv(i), results.Nf(i), res_i.termination);
        end
    end
end
