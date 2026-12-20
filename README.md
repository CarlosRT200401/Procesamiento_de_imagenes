# Segmentación y conteo de células sanguíneas en frotis

Proyecto final del curso de Procesamiento de Imágenes Digitales (PID). A partir de una foto de un frotis de sangre periférica, el programa separa cada célula, la clasifica y cuenta cuántas hay de cada tipo:

- eritrocitos (glóbulos rojos normales)
- leucocitos (glóbulos blancos)
- equinocitos (glóbulos rojos con espículas)
- cúmulos: regiones demasiado grandes para ser una sola célula, que se dejan para revisión manual

Todo está hecho en MATLAB con técnicas clásicas de procesamiento de imágenes. No se usa ningún modelo entrenado.

![Resultado sobre ima4](docs/img/ejemplo_ima4.png)

## Cómo correrlo

Requisitos:

- MATLAB R2020b o posterior (lo probamos en R2026a)
- Image Processing Toolbox
- Signal Processing Toolbox (solo para `findpeaks`)

Abrir la carpeta del repositorio en MATLAB y ejecutar:

```matlab
main
```

El script procesa todas las imágenes `.png` y `.jpg` de `data/`, imprime una tabla con los conteos y abre las figuras de cada etapa. Para guardarlas como PNG en `resultados/`, poner `guardar_figuras = true` al inicio de `main.m`.

Para probar con otras imágenes basta con copiarlas a `data/`. Si cambian mucho la resolución o la tinción, probablemente haya que ajustar los parámetros de `src/config_pipeline.m`, empezando por `area_minima` y `area_maxima`.

## Estructura

```
├── main.m                       script principal
├── src/
│   ├── config_pipeline.m        todos los parámetros
│   ├── procesar_imagen.m        corre el pipeline completo sobre una imagen
│   ├── preprocesar_imagen.m     grises + gaussiano + mediana
│   ├── segmentar_celulas.m      Otsu, morfología y watershed
│   ├── detectar_leucocitos.m    umbral en el canal H (HSV)
│   ├── clasificar_celulas.m     asigna la clase a cada región
│   ├── analizar_puas.m          detecta espículas en el contorno
│   ├── separabilidad_otsu.m     medida eta de Otsu
│   ├── indice_robustez.m        cálculo del IRP
│   └── visualizacion/           mosaicos y panel de robustez
├── data/                        imágenes de prueba (ima1 … ima6)
└── docs/
    ├── informe_pid.pdf          informe del proyecto
    └── img/                     figuras usadas en este README
```

## Cómo funciona

### 1. Preprocesamiento

La imagen RGB se pasa a escala de grises y se suaviza con un filtro gaussiano de 7×7 (σ = 2). Después se aplica una mediana de 10×10, que limpia el ruido impulsivo sin borrar los bordes de las células.

Los dos filtros replican el borde de la imagen en lugar de rellenarlo con ceros. Con el relleno por defecto, el marco de la imagen queda oscuro, pasa el umbral y une las células que tocan el borde en una sola región falsa.

### 2. Segmentación con Otsu

Las células son más oscuras que el fondo, así que el histograma en grises tiene dos picos y Otsu encuentra bien el umbral entre ellos (entre 137 y 171 según la imagen).

![Histogramas y umbral de Otsu](docs/img/2_hist_gris.png)

La máscara binaria pasa por un cierre morfológico con un disco de radio 3 y luego por un relleno de huecos. El relleno hace falta porque el centro de los eritrocitos es claro (el pálor central) y sin él muchos quedarían como anillos.

### 3. Separación de células pegadas (watershed)

Sobre la máscara se calcula la transformada de distancia, se buscan sus máximos con `imextendedmax` y se aplica watershed sobre la distancia invertida. Así se cortan las células que se tocan. Después se eliminan las regiones de menos de 1400 píxeles, que suelen ser plaquetas, restos de tinción o ruido.

![Regiones del watershed](docs/img/3_watershed.png)

### 4. Leucocitos por color

Con la tinción, el núcleo de los leucocitos queda morado, y en el canal de matiz (H) del espacio HSV eso se separa bien de los eritrocitos. El umbral de Otsu se calcula solo con los píxeles que están dentro de células; si se incluye el fondo, el histograma queda dominado por el blanco y el umbral no sirve. Una región se marca como leucocito si más del 80 % de sus píxeles superan ese umbral.

![Máscara de leucocitos](docs/img/4_mascara_leucocitos.png)

### 5. Equinocitos por la forma del contorno

Para separar equinocitos de eritrocitos normales se recorre el borde de cada célula y se mide la distancia al centro. En un eritrocito normal esa curva es casi plana; en un equinocito aparecen muchos picos pequeños. Se clasifica como equinocito si hay más de 5 picos y todos son cortos en relación con el radio de la célula. Si los picos son grandes, lo más probable es que sea una célula deformada o dos células pegadas.

En el informe se describe también un criterio con circularidad y solidez. El código final usa el análisis de picos en su lugar.

### 6. Clasificación final

Cada región se revisa en este orden:

1. Si mide más de 18 000 píxeles, es un cúmulo y no se clasifica más.
2. Si cae mayormente en la máscara de H, es un leucocito.
3. Si no, se mira el contorno para decidir entre equinocito y eritrocito.

![Clasificación de las seis imágenes](docs/img/6_clasificacion.png)

## Índice de robustez (IRP)

Para tener una idea de qué tan bien le fue al algoritmo en cada imagen, armamos un índice que combina cuatro valores entre 0 y 1:

| Componente | Peso | Qué mide |
|---|---|---|
| Solidez media | 0.30 | si las regiones tienen formas limpias o irregulares |
| Separabilidad de Otsu (η) | 0.25 | qué tan bimodal es el histograma, es decir, qué tan fiable es el umbral |
| Estabilidad del watershed | 0.25 | si el número de regiones cambia mucho al aplicar watershed |
| Consistencia de área | 0.20 | inverso del coeficiente de variación del área |

```
IRP = 100 · (0.30·C1 + 0.25·C2 + 0.25·C3 + 0.20·C4)
```

Los pesos los elegimos nosotros. El IRP sirve para comparar imágenes del mismo lote y encontrar las que le costaron más al algoritmo; no es una métrica clínica.

![Panel de robustez](docs/img/7_robustez.png)

## Resultados

Conteos sobre las seis imágenes de `data/`:

| Imagen | Eritrocitos | Leucocitos | Equinocitos | Cúmulos | IRP |
|---|---:|---:|---:|---:|---:|
| ima1 | 55 | 3 | 3 | 0 | 91.4 % |
| ima2 | 68 | 6 | 10 | 0 | 88.1 % |
| ima3 | 27 | 2 | 10 | 0 | 91.1 % |
| ima4 | 84 | 5 | 1 | 1 | 77.0 % |
| ima5 | 44 | 3 | 6 | 0 | 89.9 % |
| ima6 | 85 | 3 | 23 | 0 | 83.8 % |

Las seis quedaron por encima de 75 %. La solidez media (96–98 %) y la separabilidad de Otsu (89–94 %) se mantienen altas en todas. Las que más bajan son la estabilidad del watershed y la consistencia de área, sobre todo en ima4 (58 % y 55 %) e ima6 (71 % y 74 %), que tienen muchas células amontonadas.

Estos números no coinciden exactamente con los del informe. El informe se hizo antes de corregir el relleno de bordes de los filtros (ver Preprocesamiento): con aquella versión salían entre 1 y 3 eritrocitos más por imagen, que en realidad eran regiones falsas pegadas al borde.

## Limitaciones

- Cuando varias células se superponen mucho, el watershed a veces las parte mal o las deja juntas. Es la etapa más frágil del pipeline.
- Las células cortadas por el borde de la imagen se cuentan igual que las completas.
- Los parámetros (áreas, umbral de picos) se ajustaron con estas seis imágenes. Con otro microscopio o con otra tinción probablemente haya que recalibrarlos.

## Datos

`ima1` viene del [BCCD Dataset](https://github.com/Shenggan/BCCD_Dataset). Las demás son imágenes de frotis que usamos durante el curso.

## Autores

Rojas Tenorio, Suárez Ríos y Bolaños Aedo.

El detalle teórico, las ecuaciones y la discusión completa están en [docs/informe_pid.pdf](docs/informe_pid.pdf).
