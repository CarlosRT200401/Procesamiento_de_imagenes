function p = config_pipeline()
%CONFIG_PIPELINE Parámetros del procesamiento, todos en un solo lugar.
%   Los valores se ajustaron a mano con las imágenes de data/. Si se cambia
%   la resolución o la tinción de las imágenes, lo primero que hay que
%   revisar son las áreas mínima y máxima.

    % Preprocesamiento
    p.gauss_tam    = [7 7];
    p.gauss_sigma  = 2;
    p.mediana_tam  = [10 10];

    % Morfología y watershed
    p.radio_cierre = 3;      % disco para imclose
    p.h_maximos    = 1;      % altura para imextendedmax sobre la distancia

    % Filtros por área (en píxeles)
    p.area_minima  = 1400;   % por debajo se considera ruido
    p.area_maxima  = 18000;  % por encima se marca como cúmulo

    % Leucocitos (canal H)
    p.factor_H     = 1;      % escala el umbral de Otsu sobre H
    p.frac_blanco  = 0.8;    % fracción de la célula que debe caer en la máscara

    % Colores de cada clase: eritrocito, leucocito, equinocito, cúmulo
    p.colores = [1 0 0; 0.5 0 0.5; 0 1 0; 1 0.7 0];
    p.clases  = {'Eritrocitos', 'Leucocitos', 'Equinocitos', 'Cúmulos'};

    p.kernel_gauss = fspecial('gaussian', p.gauss_tam, p.gauss_sigma);
end
