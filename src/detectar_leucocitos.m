function wbc = detectar_leucocitos(im_rgb, mascara_celulas, p)
%DETECTAR_LEUCOCITOS Máscara de glóbulos blancos usando el canal H (HSV).
%   Los núcleos teñidos salen morados, así que en el matiz se separan bien
%   del resto. El umbral se calcula con Otsu, pero solo sobre los píxeles
%   que ya sabemos que son células; con el fondo incluido el histograma
%   queda dominado por el blanco y el umbral no sirve.
%
%   Campos de salida:
%     plano_H   canal H completo en uint8
%     pix_H     valores de H dentro de las células (para el histograma)
%     umbral    umbral de Otsu sobre pix_H, escala 0-255
%     mascara   (H > umbral*factor) AND máscara de células

    hsv = rgb2hsv(im_rgb);
    wbc.plano_H = uint8(hsv(:,:,1) * 255);

    % Se pone a cero todo lo que no es célula y se vuelve a pasar a HSV
    im_aislada = im_rgb;
    im_aislada(~repmat(mascara_celulas, [1 1 3])) = 0;
    hsv_aislada = rgb2hsv(im_aislada);
    H_aislada = uint8(hsv_aislada(:,:,1) * 255);

    wbc.pix_H = H_aislada(mascara_celulas);

    wbc.umbral = 128;   % por si no hay células
    if ~isempty(wbc.pix_H)
        wbc.umbral = graythresh(wbc.pix_H) * 255;
    end

    wbc.mascara = (wbc.plano_H > wbc.umbral * p.factor_H) & mascara_celulas;
end
