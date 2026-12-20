function fig = mosaico_clasificacion(resultados, titulo, p)
%MOSAICO_CLASIFICACION Resultado final de todas las imágenes con una leyenda común.

    fig = nueva_figura(titulo);
    t = grilla(numel(resultados));
    title(t, titulo, 'FontSize', 15, 'FontWeight', 'bold');

    for i = 1:numel(resultados)
        ax = nexttile(t, i);
        if ~resultados(i).ok
            sin_datos(); continue;
        end
        dibujar_clasificacion(ax, resultados(i), p);
    end

    % Líneas vacías solo para armar la leyenda
    hold(ax, 'on');
    h = gobjects(1, 4);
    for c = 1:4
        h(c) = plot(ax, NaN, NaN, '-', 'Color', p.colores(c,:), 'LineWidth', 3);
    end
    hold(ax, 'off');
    lg = legend(h, p.clases, 'Orientation', 'horizontal', 'FontSize', 10);
    lg.Layout.Tile = 'south';
end
