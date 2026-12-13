
%% CALCULO DO ANGULO DO OMBRO - TP2
clear; clc; close all;

%% 1. Carregar dados
[arquivo, pasta] = uigetfile( ...
    'dados_processados_com_marcadores_unicos.mat', ...
    'Selecione os dados processados');

if isequal(arquivo, 0)
    error('Nenhum arquivo selecionado.');
end

load(fullfile(pasta, arquivo), 'dados');

%% 2. Selecionar repeticao do TP2
nomesArquivos = {dados.arquivo};

[indice, confirmado] = listdlg( ...
    'PromptString', 'Selecione uma repeticao do TP2:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesArquivos);

if ~confirmado
    error('Nenhuma repeticao selecionada.');
end

ensaio = dados(indice);
marcadores = ensaio.marcadoresUnicos;

%% 3. Listar marcadores disponiveis
nomesCampos = fieldnames(marcadores);
nomesExibicao = cell(size(nomesCampos));

for i = 1:length(nomesCampos)
    nomesExibicao{i} = marcadores.(nomesCampos{i}).nomeOriginal;
end

%% 4. Selecionar os tres pontos anatomicos
[indiceQuadril, ok] = listdlg( ...
    'PromptString', 'Selecione o QUADRIL:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesExibicao);

if ~ok
    error('Selecao cancelada.');
end

[indiceOmbro, ok] = listdlg( ...
    'PromptString', 'Selecione o OMBRO:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesExibicao);

if ~ok
    error('Selecao cancelada.');
end

[indiceCotovelo, ok] = listdlg( ...
    'PromptString', 'Selecione o COTOVELO:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesExibicao);

if ~ok
    error('Selecao cancelada.');
end

quadril = marcadores.(nomesCampos{indiceQuadril});
ombro = marcadores.(nomesCampos{indiceOmbro});
cotovelo = marcadores.(nomesCampos{indiceCotovelo});

%% 5. Obter coordenadas filtradas
tempo = ensaio.tempo(:);

Qx = quadril.xFiltrado(:);
Qy = quadril.yFiltrado(:);

Ox = ombro.xFiltrado(:);
Oy = ombro.yFiltrado(:);

Cx = cotovelo.xFiltrado(:);
Cy = cotovelo.yFiltrado(:);

if any([length(Qx), length(Qy), length(Ox), ...
        length(Oy), length(Cx), length(Cy)] ~= length(tempo))
    error('As coordenadas possuem tamanhos diferentes.');
end

%% 6. Calcular angulo do ombro
% Vertice: ombro
% Vetor 1: ombro -> quadril (tronco)
% Vetor 2: ombro -> cotovelo (braco)

ux = Qx - Ox;
uy = Qy - Oy;

vx = Cx - Ox;
vy = Cy - Oy;

produtoEscalar = ux .* vx + uy .* vy;

normaU = sqrt(ux.^2 + uy.^2);
normaV = sqrt(vx.^2 + vy.^2);

denominador = normaU .* normaV;

cosAngulo = produtoEscalar ./ denominador;
cosAngulo(denominador < eps) = NaN;

cosAngulo = max(-1, min(1, cosAngulo));

% Angulo interno entre tronco e braco
anguloOmbro = acosd(cosAngulo);

%% 7. Apresentar resultados
fprintf('\n===== RESULTADO DO TP2 =====\n');
fprintf('Arquivo: %s\n', ensaio.arquivo);

fprintf('Quadril: %s\n', quadril.nomeOriginal);
fprintf('Ombro: %s\n', ombro.nomeOriginal);
fprintf('Cotovelo: %s\n', cotovelo.nomeOriginal);

fprintf('\nAngulo geometrico do ombro:\n');
fprintf('Minimo: %.2f graus\n', ...
    min(anguloOmbro, [], 'omitnan'));
fprintf('Maximo: %.2f graus\n', ...
    max(anguloOmbro, [], 'omitnan'));
fprintf('Amplitude: %.2f graus\n', ...
    max(anguloOmbro, [], 'omitnan') - ...
    min(anguloOmbro, [], 'omitnan'));

%% 8. Grafico
figure('Name', 'Angulo do Ombro - TP2');

plot(tempo, anguloOmbro, 'b', 'LineWidth', 1.5);

xlabel('Tempo (s)');
ylabel('Angulo entre tronco e braco (graus)');
title(['Angulo do Ombro - ', ensaio.arquivo]);

grid on;
xlim([tempo(1), tempo(end)]);
