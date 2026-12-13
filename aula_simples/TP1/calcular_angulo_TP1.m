
%% CALCULO DO ANGULO GEOMETRICO DO TORNOZELO - TP1
clear; clc; close all;

%% 1. Carregar dados
[arquivo, pasta] = uigetfile( ...
    'dados_processados_com_marcadores_unicos.mat', ...
    'Selecione os dados processados');

if isequal(arquivo, 0)
    error('Nenhum arquivo selecionado.');
end

load(fullfile(pasta, arquivo), 'dados');

%% 2. Selecionar repeticao do TP1
nomesArquivos = {dados.arquivo};

[indice, confirmado] = listdlg( ...
    'PromptString', 'Selecione uma repeticao do TP1:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesArquivos);

if ~confirmado
    error('Nenhuma repeticao selecionada.');
end

ensaio = dados(indice);
marcadores = ensaio.marcadoresUnicos;

%% 3. Listar marcadores
nomesCampos = fieldnames(marcadores);
nomesExibicao = cell(size(nomesCampos));

for i = 1:length(nomesCampos)
    nomesExibicao{i} = marcadores.(nomesCampos{i}).nomeOriginal;
end

%% 4. Selecionar os tres pontos
[indiceJoelho, ok] = listdlg( ...
    'PromptString', 'Selecione o JOELHO ESQUERDO:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesExibicao);

if ~ok
    error('Selecao cancelada.');
end

[indiceTornozelo, ok] = listdlg( ...
    'PromptString', 'Selecione o TORNOZELO ESQUERDO:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesExibicao);

if ~ok
    error('Selecao cancelada.');
end

[indicePe, ok] = listdlg( ...
    'PromptString', 'Selecione a PONTA DO PE ESQUERDO:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesExibicao);

if ~ok
    error('Selecao cancelada.');
end

joelho = marcadores.(nomesCampos{indiceJoelho});
tornozelo = marcadores.(nomesCampos{indiceTornozelo});
pe = marcadores.(nomesCampos{indicePe});

%% 5. Obter coordenadas filtradas
tempo = ensaio.tempo(:);

Jx = joelho.xFiltrado(:);
Jy = joelho.yFiltrado(:);

Tx = tornozelo.xFiltrado(:);
Ty = tornozelo.yFiltrado(:);

Px = pe.xFiltrado(:);
Py = pe.yFiltrado(:);

if any([length(Jx), length(Jy), length(Tx), ...
        length(Ty), length(Px), length(Py)] ~= length(tempo))
    error('As coordenadas possuem tamanhos diferentes.');
end

%% 6. Calcular angulo geometrico
% Vertice: tornozelo
% Vetor 1: tornozelo -> joelho
% Vetor 2: tornozelo -> ponta do pe

ux = Jx - Tx;
uy = Jy - Ty;

vx = Px - Tx;
vy = Py - Ty;

produtoEscalar = ux .* vx + uy .* vy;

normaU = sqrt(ux.^2 + uy.^2);
normaV = sqrt(vx.^2 + vy.^2);

denominador = normaU .* normaV;

cosAngulo = produtoEscalar ./ denominador;
cosAngulo(denominador < eps) = NaN;

cosAngulo = max(-1, min(1, cosAngulo));

anguloInterno = acosd(cosAngulo);

% Desvio em relacao ao alinhamento entre os segmentos
anguloTornozelo = 180 - anguloInterno;

%% 7. Resultados
fprintf('\n===== RESULTADO DO TP1 =====\n');
fprintf('Arquivo: %s\n', ensaio.arquivo);

fprintf('Joelho: %s\n', joelho.nomeOriginal);
fprintf('Tornozelo: %s\n', tornozelo.nomeOriginal);
fprintf('Pe: %s\n', pe.nomeOriginal);

fprintf('\nAngulo geometrico joelho-tornozelo-pe:\n');
fprintf('Minimo: %.2f graus\n', ...
    min(anguloTornozelo, [], 'omitnan'));
fprintf('Maximo: %.2f graus\n', ...
    max(anguloTornozelo, [], 'omitnan'));
fprintf('Amplitude: %.2f graus\n', ...
    max(anguloTornozelo, [], 'omitnan') - ...
    min(anguloTornozelo, [], 'omitnan'));

%% 8. Grafico
figure('Name', 'Angulo geometrico do tornozelo - TP1');

plot(tempo, anguloTornozelo, 'b', 'LineWidth', 1.5);

xlabel('Tempo (s)');
ylabel('Angulo geometrico (graus)');
title(['Angulo joelho-tornozelo-pe - ', ensaio.arquivo]);

grid on;
xlim([tempo(1), tempo(end)]);
