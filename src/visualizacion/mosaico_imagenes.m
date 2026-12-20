function fig = mosaico_imagenes(resultados, campo, titulo)
%MOSAICO_IMAGENES Una imagen por resultado, en una grilla.
%   campo es el nombre del campo de la estructura que se quiere mostrar,
%   por ejemplo 'filtrada', 'watershed_rgb' o 'mascara_wbc'.

    fig = nueva_figura(titulo);
    t = grilla(numel(resultados));
    title(t, titulo, 'FontSize', 15, 'FontWeight', 'bold');

    for i = 1:numel(resultados)
        nexttile(t, i);
        img = resultados(i).(campo);
        if isempty(img)
            sin_datos(); continue;
        end
        if ismatrix(img) && ~islogical(img)
            imshow(img, []);
        else
            imshow(img);
        end
        title(resultados(i).nombre, 'Interpreter', 'none', 'FontSize', 10);
    end
end
