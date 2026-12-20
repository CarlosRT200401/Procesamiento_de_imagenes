% Segmentación, clasificación y conteo de células sanguíneas en frotis.
%
% Procesa todas las imágenes de data/ y muestra:
%   - el kernel gaussiano usado
%   - un mosaico por cada etapa del pipeline
%   - el panel de robustez (IRP)
%
% Para usar otras imágenes basta con copiarlas a data/ o cambiar
% carpeta_datos. Los parámetros están en src/config_pipeline.m.

close all; clc;

raiz = fileparts(mfilename('fullpath'));
addpath(fullfile(raiz, 'src'), fullfile(raiz, 'src', 'visualizacion'));

carpeta_datos = fullfile(raiz, 'data');
guardar_figuras = false;                  % true para exportar a resultados/
carpeta_salida = fullfile(raiz, 'resultados');

set(groot, 'DefaultAxesFontName', 'Arial', 'DefaultTextFontName', 'Arial');

p = config_pipeline();

archivos = [dir(fullfile(carpeta_datos, '*.png')); dir(fullfile(carpeta_datos, '*.jpg'))];
if isempty(archivos)
    error('No hay imágenes en %s', carpeta_datos);
end
% sort_nat no viene con MATLAB, así que se ordena por número a mano
% para que ima10 no quede antes que ima2
num = cellfun(@(s) str2double(regexp(s, '\d+', 'match', 'once')), {archivos.name});
[~, orden] = sort(num);
archivos = archivos(orden);

%% Procesamiento
fprintf('Procesando %d imágenes...\n', numel(archivos));
res = cell(1, numel(archivos));
for i = 1:numel(archivos)
    [~, nombre] = fileparts(archivos(i).name);
    ruta = fullfile(archivos(i).folder, archivos(i).name);
    res{i} = procesar_imagen(ruta, nombre, p);
end
resultados = [res{:}];

[irp, comp] = indice_robustez(resultados);

%% Resumen en consola
fprintf('\n%-8s %5s %5s %5s %5s %7s %7s\n', 'Imagen', 'R', 'B', 'E', 'C', 'IRP', 't (s)');
for i = 1:numel(resultados)
    r = resultados(i);
    fprintf('%-8s %5d %5d %5d %5d %6.1f%% %7.2f\n', r.nombre, r.conteos, irp(i), r.tiempo);
end

%% Figuras
figs = gobjects(0);
figs(end+1) = mostrar_filtro_gauss(p);
figs(end+1) = mosaico_imagenes(resultados, 'filtrada', '1. Imagen filtrada (gaussiano + mediana)');
figs(end+1) = mosaico_histogramas(resultados, 'gris', '2. Histograma en grises y umbral de Otsu');
figs(end+1) = mosaico_imagenes(resultados, 'watershed_rgb', '3. Regiones del watershed');
figs(end+1) = mosaico_imagenes(resultados, 'mascara_wbc', '4. Máscara de leucocitos (H AND células)');
figs(end+1) = mosaico_histogramas(resultados, 'matiz', '5. Histograma del canal H dentro de las células');
figs(end+1) = mosaico_clasificacion(resultados, '6. Clasificación final', p);
figs(end+1) = panel_robustez(resultados, irp, comp, p);

if guardar_figuras
    if ~isfolder(carpeta_salida), mkdir(carpeta_salida); end
    nombres_png = {'0_filtro_gauss', '1_filtrada', '2_hist_gris', '3_watershed', ...
                   '4_mascara_leucocitos', '5_hist_matiz', '6_clasificacion', '7_robustez'};
    for k = 1:numel(figs)
        exportgraphics(figs(k), fullfile(carpeta_salida, [nombres_png{k} '.png']), 'Resolution', 110);
    end
    fprintf('\nFiguras guardadas en %s\n', carpeta_salida);
end
