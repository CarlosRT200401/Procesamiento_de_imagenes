function seg = segmentar_celulas(im_filt, p)
%SEGMENTAR_CELULAS Separa las células del fondo y las individualiza.
%   seg = SEGMENTAR_CELULAS(im_filt, p) devuelve una estructura con:
%     umbral      umbral de Otsu en escala 0-255
%     L_ws        etiquetas del watershed (para el mosaico de colores)
%     mascara     máscara final, ya sin objetos pequeños
%     etiquetas   imagen etiquetada de la máscara final
%     n           número de regiones encontradas
%     ratio_ws    regiones después / regiones antes del watershed

    % Las células son más oscuras que el fondo, por eso el "<"
    nivel = graythresh(im_filt);
    seg.umbral = nivel * 255;
    bw = im_filt < seg.umbral;

    % El cierre une bordes cortados y el relleno tapa el centro claro
    % de los eritrocitos, que si no quedan como anillos
    bw = imclose(bw, strel('disk', p.radio_cierre));
    bw = imfill(bw, 'holes');

    [~, n_antes] = bwlabel(bw);

    % Watershed sobre la transformada de distancia para cortar células pegadas
    D  = bwdist(~bw);
    marcadores = imextendedmax(D, p.h_maximos);
    D2 = imimposemin(-D, marcadores);
    seg.L_ws = watershed(D2);

    bw(seg.L_ws == 0) = 0;

    seg.mascara = bwareaopen(bw, p.area_minima);
    [seg.etiquetas, seg.n] = bwlabel(seg.mascara);

    % Si el watershed parte mucho o casi nada, este valor se aleja de 1
    seg.ratio_ws = seg.n / max(n_antes, 1);
end
