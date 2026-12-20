function r = analizar_puas(contorno, area)
%ANALIZAR_PUAS Decide si un contorno tiene las espículas de un equinocito.
%   Se mide la distancia de cada punto del borde al centro. En un eritrocito
%   normal esa curva es casi plana; en un equinocito aparecen muchos picos
%   cortos y regulares. Se cuentan los picos y se mide su altura relativa
%   al radio equivalente de la célula.
%
%   contorno es la salida de bwboundaries: [fila, columna].

    cx = mean(contorno(:,2));
    cy = mean(contorno(:,1));

    radio = sqrt((contorno(:,2) - cx).^2 + (contorno(:,1) - cy).^2);
    radio = movmean(radio, 5);          % quita el escalonado de los píxeles
    radio_ref = sqrt(area / pi);

    prom_min = 0.025 * radio_ref;
    sep_min  = 4;

    [~, picos]  = findpeaks(radio,  'MinPeakProminence', prom_min,       'MinPeakDistance', sep_min);
    [~, valles] = findpeaks(-radio, 'MinPeakProminence', prom_min * 0.5, 'MinPeakDistance', sep_min);

    r.num_picos = numel(picos);
    r.amp_mediana = 0;
    r.amp_max = 0;

    if numel(picos) >= 2 && numel(valles) >= 1
        amp = zeros(numel(picos), 1);
        for k = 1:numel(picos)
            % altura de cada pico respecto al valle más cercano
            [~, iv] = min(abs(valles - picos(k)));
            amp(k) = (radio(picos(k)) - radio(valles(iv))) / radio_ref;
        end
        r.amp_mediana = median(amp);
        r.amp_max = max(amp);
    end

    % Muchas puntas y todas pequeñas. Si las puntas son grandes suele ser
    % una célula deformada o dos pegadas, no un equinocito.
    muchas_puas = r.num_picos > 5;
    puas_cortas = r.amp_mediana < 0.9 && r.amp_max < 0.30;
    r.es_equinocito = muchas_puas && puas_cortas;
end
