function material = resolve_damage_material_local(material, options)
    if ~isfield(material, 'S0') || isempty(material.S0)
        error('material.S0 is required.');
    end
    req = {'A','C','K','L'};
    for k = 1:numel(req)
        if ~isfield(material, req{k}) || isempty(material.(req{k}))
            error('material.%s is required.', req{k});
        end
    end
    model = 'modified';
    if isfield(options, 'model') && ~isempty(options.model)
        model = lower(string(options.model));
    end
    if strcmpi(model, 'original')
        material.m = 2.0;
    else
        if isfield(material, 'm') && ~isempty(material.m)
            % use provided m
        elseif isfield(material, 'kappa') && ~isempty(material.kappa)
            material.m = solve_m_local(material.kappa);
        else
            error('For the modified model, provide material.m or material.kappa.');
        end
    end
end
