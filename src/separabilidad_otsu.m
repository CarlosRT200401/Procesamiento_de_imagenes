function eta = separabilidad_otsu(im_gris)
%SEPARABILIDAD_OTSU Medida eta del método de Otsu (entre 0 y 1).
%   eta = varianza entre clases máxima / varianza total del histograma.
%   Cerca de 1 el histograma es claramente bimodal y el umbral es fiable;
%   cerca de 0 el histograma es casi plano y el umbral sale medio al azar.
%   graythresh también la devuelve como segunda salida, pero aquí se
%   calcula a mano para que se vea de dónde sale.

    counts = imhist(im_gris);
    prob = double(counts) / sum(counts);
    niveles = (0:255)';

    mu_t   = sum(prob .* niveles);
    omega  = cumsum(prob);
    mu_acc = cumsum(prob .* niveles);

    % evita la división por cero en los extremos del histograma
    w = omega;
    w(w == 0) = eps;
    w(w == 1) = 1 - eps;

    sigma_b = ((mu_t .* omega - mu_acc) .^ 2) ./ (w .* (1 - w));
    sigma_t = sum(prob .* (niveles - mu_t) .^ 2);

    if sigma_t == 0
        eta = 0;
    else
        eta = max(sigma_b) / sigma_t;
    end
end
