function celulas = clasificar_celulas(seg, wbc, p)
%CLASIFICAR_CELULAS Asigna una clase a cada región segmentada.
%   Clases: 1 eritrocito, 2 leucocito, 3 equinocito, 4 cúmulo.
%
%   El orden de las preguntas importa:
%     1) si es demasiado grande, es un cúmulo y no se clasifica más
%     2) si la mayor parte cae en la máscara de H, es leucocito
%     3) si no, se mira el contorno para separar equinocito de eritrocito
%
%   Devuelve un arreglo de estructuras con contorno, clase, area y solidez.

    stats = regionprops(seg.etiquetas, wbc.plano_H, ...
        'Solidity', 'Area', 'PixelValues', 'PixelIdxList');

    plantilla = struct('contorno', [], 'clase', 0, 'area', 0, 'solidez', 0);
    celulas = repmat(plantilla, 0, 1);

    for k = 1:seg.n
        if isempty(stats(k).PixelValues), continue; end

        area = stats(k).Area;
        frac = sum(wbc.mascara(stats(k).PixelIdxList)) / area;

        b = bwboundaries(seg.etiquetas == k, 'noholes');
        if isempty(b), continue; end
        contorno = b{1};

        if area > p.area_maxima
            clase = 4;
        elseif frac > p.frac_blanco
            clase = 2;
        elseif analizar_puas(contorno, area).es_equinocito
            clase = 3;
        else
            clase = 1;
        end

        c = plantilla;
        c.contorno = contorno;
        c.clase = clase;
        c.area = area;
        c.solidez = stats(k).Solidity;
        celulas(end+1, 1) = c; %#ok<AGROW>
    end
end
