function plot_loading_block(history, ttl)
    figure('Color','w','Name','Loading block');
    hold on;
    fields = {'sxx','syy','szz','sxy','syz','szx'};
    labels = {'\sigma_{xx}','\sigma_{yy}','\sigma_{zz}','\sigma_{xy}','\sigma_{yz}','\sigma_{zx}'};
    has_any = false;
    for k = 1:numel(fields)
        x = history.(fields{k})(:);
        if any(abs(x) > 0)
            plot(history.t, x, 'LineWidth', 1.5, 'DisplayName', labels{k});
            has_any = true;
        end
    end
    grid on; box on;
    xlabel('Time in one block');
    ylabel('Stress [MPa]');
    title(ttl);
    if has_any
        legend('Location','best');
    end
end
