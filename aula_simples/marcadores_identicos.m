
%% COMPARAR POSSIVEIS MARCADORES CORRESPONDENTES

clear; clc; close all;

[arquivoMat, pastaMat] = uigetfile('*.mat', ...
    'Selecione dados_processados.mat');

if isequal(arquivoMat, 0)
    return;
end

conteudo = load(fullfile(pastaMat, arquivoMat));
dados = conteudo.dados;

% T6_C1_R2
k = 2;

marcadores = dados(k).marcadores;
campos = fieldnames(marcadores);

% Pares de nomes originais
pares = {
    'cabeca_E.0/0',       'cabeca_E/0';
    'tornozelo_E/0',      'tornozelo_E.0/0';
    'joelho_E/0',         'joelho_E.0/0';
    'pulso_E/0',          'pulso_E.0/0';
    'quadril_E/0',        'quadril_E.0/0';
    'cotovelo_E/0',       'cotovelo_E.0/0';
    'ombro_E/0',          'ombro_E.0/0';
    'ponta_do_pe_E.0/0',  'ponta_do_pe_E/0';
    'calcanhar_E.0/0',    'calcanhar_E/0'
};

fprintf('\n===== DISTANCIA ENTRE POSSIVEIS PARES =====\n');

for p = 1:size(pares,1)

    nome1 = pares{p,1};
    nome2 = pares{p,2};

    idx1 = find(arrayfun(@(i) ...
        strcmp(marcadores.(campos{i}).nomeOriginal, nome1), ...
        1:length(campos)), 1);

    idx2 = find(arrayfun(@(i) ...
        strcmp(marcadores.(campos{i}).nomeOriginal, nome2), ...
        1:length(campos)), 1);

    if isempty(idx1) || isempty(idx2)
        fprintf('%s x %s: marcador nao encontrado\n', nome1, nome2);
        continue;
    end

    m1 = marcadores.(campos{idx1});
    m2 = marcadores.(campos{idx2});

    distancia = hypot(m1.xFiltrado - m2.xFiltrado, ...
                      m1.yFiltrado - m2.yFiltrado);

    fprintf('\n%s x %s\n', nome1, nome2);
    fprintf('Distancia media: %.6f m\n', mean(distancia));
    fprintf('Distancia maxima: %.6f m\n', max(distancia));

end
