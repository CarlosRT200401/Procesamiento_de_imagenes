function r = procesar_imagen(ruta, nombre, p)
%PROCESAR_IMAGEN Corre todo el pipeline sobre una imagen.
%   Guarda los resultados intermedios porque después se usan para armar
%   los mosaicos. Si la imagen no se puede leer, r.ok queda en false y el
%   resto de campos vacíos.

    r = resultado_vacio(nombre);
    t0 = tic;

    try
        im = imread(ruta);
    catch
        warning('No se pudo leer %s, se salta.', ruta);
        return
    end
    if size(im, 3) == 4          % algunos PNG traen canal alfa
        im = im(:,:,1:3);
    end

    r.original = im;
    r.filtrada = preprocesar_imagen(im, p);
    r.eta = separabilidad_otsu(r.filtrada);

    seg = segmentar_celulas(r.filtrada, p);
    r.umbral_gris = seg.umbral;
    r.ratio_ws = seg.ratio_ws;
    r.watershed_rgb = label2rgb(seg.L_ws, 'jet', 'w', 'shuffle');

    wbc = detectar_leucocitos(im, seg.mascara, p);
    r.mascara_wbc = wbc.mascara;
    r.pix_H = wbc.pix_H;
    r.umbral_H = wbc.umbral;

    r.celulas = clasificar_celulas(seg, wbc, p);
    clases = [r.celulas.clase];
    r.conteos = [sum(clases == 1), sum(clases == 2), sum(clases == 3), sum(clases == 4)];

    r.ok = true;
    r.tiempo = toc(t0);
end


function r = resultado_vacio(nombre)
    r = struct('nombre', nombre, 'ok', false, 'original', [], 'filtrada', [], 'eta', NaN, ...
        'umbral_gris', NaN, 'ratio_ws', NaN, 'watershed_rgb', [], ...
        'mascara_wbc', [], 'pix_H', [], 'umbral_H', NaN, ...
        'celulas', struct('contorno', {}, 'clase', {}, 'area', {}, 'solidez', {}), ...
        'conteos', NaN(1, 4), 'tiempo', NaN);
end
