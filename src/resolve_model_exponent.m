function m = resolve_model_exponent(material, options)
    model = 'modified';
    if isfield(options, 'model') && ~isempty(options.model)
        model = lower(string(options.model));
    end
    if strcmpi(model, 'original')
        m = 2.0;
    else
        if isfield(material, 'm') && ~isempty(material.m)
            m = material.m;
        elseif isfield(material, 'kappa') && ~isempty(material.kappa)
            m = solve_m_local(material.kappa);
        else
            error('For the modified model, provide material.m or material.kappa.');
        end
    end
end
