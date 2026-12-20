function fig = panel_robustez(resultados, irp, comp, p)
%PANEL_ROBUSTEZ Cuatro gráficos para ver qué tan bien le fue a cada imagen.
%   1) IRP por imagen, con bandas en 75 % y 50 %
%   2) Los cuatro componentes del IRP
%   3) Área vs. solidez de todas las células, por clase
%   4) Tiempo de procesamiento

    titulo = 'Panel de robustez del pipeline';
    fig = nueva_figura(titulo);
    t = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(t, titulo, 'FontSize', 16, 'FontWeight', 'bold');

    n = numel(resultados);
    nombres = {resultados.nombre};

    % --- IRP ---
    nexttile(t, 1); hold on;
    for i = 1:n
        if isnan(irp(i)), continue; end
        if irp(i) >= 75
            col = [0.20 0.65 0.30];
        elseif irp(i) >= 50
            col = [0.90 0.70 0.10];
        else
            col = [0.85 0.20 0.20];
        end
        bar(i, irp(i), 'FaceColor', col, 'EdgeColor', 'k');
    end
    yline(75, '--', 'Color', [0.20 0.55 0.25], 'LineWidth', 1.2);
    yline(50, '--', 'Color', [0.75 0.55 0.05], 'LineWidth', 1.2);
    ylim([0 100]); xlim([0.5, n + 0.5]);
    xticks(1:n); xticklabels(nombres);
    ylabel('IRP (%)');
    title('IRP por imagen');
    grid on; box on; hold off;

    % --- Componentes ---
    nexttile(t, 2);
    bar(comp * 100, 'grouped');
    xticks(1:n); xticklabels(nombres);
    ylim([0 100]); ylabel('Puntaje (%)');
    legend({'Solidez media', 'Separabilidad Otsu (\eta)', ...
            'Estabilidad watershed', 'Consistencia de área'}, ...
        'Location', 'southoutside', 'Orientation', 'horizontal', 'FontSize', 8);
    title('Componentes del IRP');
    grid on;

    % --- Área vs. solidez ---
    nexttile(t, 3); hold on;
    todas = vertcat(resultados.celulas);
    if ~isempty(todas)
        areas = [todas.area]; sol = [todas.solidez]; cls = [todas.clase];
        for c = 1:4
            m = cls == c;
            if any(m)
                scatter(areas(m), sol(m), 45, p.colores(c,:), 'filled', ...
                    'MarkerEdgeColor', 'k', 'LineWidth', 0.3, 'DisplayName', p.clases{c});
            end
        end
        legend('Location', 'best', 'FontSize', 8);
    end
    xlabel('Área (px^2)'); ylabel('Solidez');
    title('Área vs. solidez por clase');
    grid on; box on; hold off;

    % --- Tiempo ---
    nexttile(t, 4);
    barh([resultados.tiempo], 'FaceColor', [0.30 0.50 0.80], 'EdgeColor', 'k');
    yticks(1:n); yticklabels(nombres);
    xlabel('Tiempo (s)');
    title('Tiempo de procesamiento por imagen');
    grid on; box on;
end
