function fig = nueva_figura(nombre)
%NUEVA_FIGURA Figura a pantalla completa con fondo blanco.
    fig = figure('Name', nombre, 'NumberTitle', 'off', 'Color', 'w', ...
        'Units', 'normalized', 'OuterPosition', [0 0 1 1]);
end
