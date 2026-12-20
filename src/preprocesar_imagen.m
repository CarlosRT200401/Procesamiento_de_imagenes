function im_filt = preprocesar_imagen(im_rgb, p)
%PREPROCESAR_IMAGEN Escala de grises + gaussiano + mediana.
%   El gaussiano baja el ruido fino y la mediana termina de limpiar sin
%   borrar los bordes de las células.
%
%   Ojo con el relleno: por defecto los dos filtros completan el borde con
%   ceros, el marco de la imagen queda oscuro, pasa el umbral de Otsu y
%   termina uniendo las células que tocan el borde en una región falsa.
%   Por eso se replica el borde en vez de rellenar con negro.

    im_gris = rgb2gray(im_rgb);
    im_gaus = imfilter(im_gris, p.kernel_gauss, 'replicate');
    im_filt = medfilt2(im_gaus, p.mediana_tam, 'symmetric');
end
