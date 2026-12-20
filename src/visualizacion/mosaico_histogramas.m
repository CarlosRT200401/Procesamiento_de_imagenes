function fig = mosaico_histogramas(resultados, tipo, titulo)
%MOSAICO_HISTOGRAMAS Histogramas con la línea del umbral de Otsu.
%   tipo = 'gris'  histograma de la imagen filtrada (umbral rojo)
%   tipo = 'matiz' histograma del canal H dentro de las células (umbral azul)

    fig = nueva_figura(titulo);
    t = grilla(numel(resultados));
    title(t, titulo, 'FontSize', 15, 'FontWeight', 'bold');

    for i = 1:numel(resultados)
        r = resultados(i);
        nexttile(t, i);

        switch tipo
            case 'gris'
                datos = r.filtrada; u = r.umbral_gris;
            case 'matiz'
                datos = r.pix_H;    u = r.umbral_H;
            otherwise
                error('Tipo de histograma desconocido: %s', tipo);
        end

        if isempty(datos)
            sin_datos(); continue;
        end

        if strcmp(tipo, 'gris')
            % imhist dibuja su propia barra de grises y choca con
            % tiledlayout, así que se grafica el conteo con bar
            [cuentas, x] = imhist(datos);
            bar(x, cuentas, 1, 'FaceColor', [0.3 0.45 0.7], 'EdgeColor', 'none');
            hold on; xlim([0 255]);
            xline(u, '--r', 'LineWidth', 1.5);
            title(sprintf('%s\nUmbral: %.1f', r.nombre, u), 'Interpreter', 'none', 'FontSize', 9);
        else
            histogram(datos, 0:5:255, 'FaceColor', [0.5 0.5 0.5], 'EdgeColor', 'none');
            hold on;
            xline(u, '-b', 'LineWidth', 1.5);
            xlim([0 255]);
            title(sprintf('%s\nUmbral: %.1f', r.nombre, u), 'Interpreter', 'none', 'FontSize', 9);
        end
        hold off; grid on;
    end
end
