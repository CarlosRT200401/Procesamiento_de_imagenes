function fig = mostrar_filtro_gauss(p)
%MOSTRAR_FILTRO_GAUSS Muestra los pesos del kernel gaussiano usado.

    fig = figure('Name', 'Filtro gaussiano', 'NumberTitle', 'off', 'Color', 'w');
    imagesc(p.kernel_gauss); colormap('jet'); colorbar; axis image;
    title(sprintf('Filtro gaussiano 2D (%dx%d, sigma = %g)', ...
        p.gauss_tam(1), p.gauss_tam(2), p.gauss_sigma));
    xlabel('Columna'); ylabel('Fila');
end
