function [irp, comp] = indice_robustez(resultados)
%INDICE_ROBUSTEZ Índice de Robustez del Pipeline (IRP) para cada imagen.
%   Junta cuatro señales en [0,1] y las pondera en un puntaje de 0 a 100:
%
%     C1 (0.30)  solidez media de las regiones
%     C2 (0.25)  separabilidad de Otsu (eta)
%     C3 (0.25)  estabilidad del watershed: 1 / (1 + |ratio - 1|)
%     C4 (0.20)  consistencia de área:      1 / (1 + coef. de variación)
%
%   Los pesos son una elección nuestra, no salen de ningún estándar. El
%   índice sirve para comparar imágenes del mismo lote y ver cuáles le
%   costaron más al algoritmo, no como medida clínica.
%
%   comp es una matriz N x 4 con C1..C4 por imagen.

    n = numel(resultados);
    comp = NaN(n, 4);

    for i = 1:n
        r = resultados(i);
        if ~r.ok, continue; end

        areas = [r.celulas.area];
        solidez = [r.celulas.solidez];

        if ~isempty(solidez)
            comp(i,1) = min(max(mean(solidez), 0), 1);
        end
        comp(i,2) = min(max(r.eta, 0), 1);
        comp(i,3) = 1 / (1 + abs(r.ratio_ws - 1));
        if ~isempty(areas) && mean(areas) > 0
            comp(i,4) = 1 / (1 + std(areas) / mean(areas));
        end
    end

    pesos = [0.30 0.25 0.25 0.20];
    irp = 100 * (comp * pesos');
end
