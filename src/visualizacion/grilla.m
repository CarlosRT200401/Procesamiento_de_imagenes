function t = grilla(n)
%GRILLA tiledlayout casi cuadrado para n imágenes (2x3 cuando n = 6).
    cols = ceil(sqrt(n * 1.5));
    filas = ceil(n / cols);
    t = tiledlayout(filas, cols, 'TileSpacing', 'compact', 'Padding', 'compact');
end
