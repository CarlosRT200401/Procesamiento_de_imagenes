function dibujar_clasificacion(ax, r, p)
%DIBUJAR_CLASIFICACION Contornos de colores sobre la imagen original.
%   Dibuja en los ejes ax el resultado r de procesar_imagen. El título
%   lleva los conteos: R eritrocitos, B leucocitos, E equinocitos, C cúmulos.

    imshow(r.original, 'Parent', ax); hold(ax, 'on');

    for k = 1:numel(r.celulas)
        c = r.celulas(k);
        plot(ax, c.contorno(:,2), c.contorno(:,1), ...
            'Color', p.colores(c.clase, :), 'LineWidth', 1.5);
    end

    title(ax, sprintf('%s  |  R:%d  B:%d  E:%d  C:%d', r.nombre, r.conteos), ...
        'Interpreter', 'none', 'FontSize', 10, 'FontWeight', 'bold');
    hold(ax, 'off');
end
