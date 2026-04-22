function history_scaled = scale_loading_block(history, scale_factor, scale_mode)
% SCALE_LOADING_BLOCK  Scale a repeatable loading block.
% scale_mode:
%   'alternating_only' : keep component-wise mean fixed, scale fluctuations
%   'total'            : scale the entire block

    arguments
        history struct
        scale_factor (1,1) double
        scale_mode char {mustBeMember(scale_mode, {'alternating','total'})}
    end

    fields = {'sxx','syy','szz','sxy','syz','szx'};
    history_scaled = history;

    switch lower(scale_mode)
        case 'alternating'
            for k = 1:numel(fields)
                x = history.(fields{k})(:);
                xm = mean(x);
                history_scaled.(fields{k}) = xm + scale_factor * (x - xm);
            end
        case 'total'
            for k = 1:numel(fields)
                history_scaled.(fields{k}) = scale_factor * history.(fields{k})(:);
            end
    end
end
