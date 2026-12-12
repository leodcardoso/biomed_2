clear; clc; close all;

% Carregar dados processados
[arquivo, pasta] = uigetfile('dados_processados.mat', ...
    'Selecione dados_processados.mat');

if isequal(arquivo, 0)
    error('Arquivo nao selecionado.');
end

load(fullfile(pasta, arquivo), 'dados');
tolerancia = 1e-9; % metros

for k = 1:length(dados)

    nomes = fieldnames(dados(k).marcadores);
    n = length(nomes);

    fprintf('\n====================================\n');
    fprintf('ARQUIVO: %s\n', dados(k).arquivo);
    fprintf('Total de marcadores: %d\n', n);

    encontrouDuplicado = false;

    for i = 1:n-1
        for j = i+1:n

            m1 = dados(k).marcadores.(nomes{i});
            m2 = dados(k).marcadores.(nomes{j});

            dx = m1.xFiltrado - m2.xFiltrado;
            dy = m1.yFiltrado - m2.yFiltrado;

            distancia = hypot(dx, dy);
            distancia = distancia(isfinite(distancia));

            if ~isempty(distancia)
                distanciaMaxima = max(distancia);

                if distanciaMaxima <= tolerancia
                    encontrouDuplicado = true;

                    fprintf('\nPOSSIVEL DUPLICATA:\n');
                    fprintf('%s\n', m1.nomeOriginal);
                    fprintf('%s\n', m2.nomeOriginal);
                    fprintf('Distancia maxima: %.12g m\n', ...
                        distanciaMaxima);
                end
            end
        end
    end

    if ~encontrouDuplicado
        fprintf('Nenhuma duplicata encontrada.\n');
    end
end
