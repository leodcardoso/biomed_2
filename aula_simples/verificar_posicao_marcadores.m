
%% VERIFICAR POSICAO DOS MARCADORES EM UM INSTANTE

clear; clc; close all;

% Selecionar arquivo MAT
[arquivoMat, pastaMat] = uigetfile('*.mat', ...
    'Selecione o arquivo dados_processados.mat');

if isequal(arquivoMat, 0)
    disp('Selecao cancelada.');
    return;
end

% Carregar dados
caminhoMat = fullfile(pastaMat, arquivoMat);
conteudo = load(caminhoMat);

% Verificar se a variavel dados existe
if ~isfield(conteudo, 'dados')
    error('A variavel "dados" nao foi encontrada no arquivo MAT.');
end

dados = conteudo.dados;

% Selecionar arquivo processado
k = 1; % 1 = T6_C1_R1, 2 = T6_C1_R2

% Escolher instante
tempoDesejado = 2; % segundos

tempo = dados(k).tempo;
campos = fieldnames(dados(k).marcadores);

% Encontrar amostra mais proxima
[~, indice] = min(abs(tempo - tempoDesejado));

figure;
hold on;
grid on;
axis equal;

for i = 1:length(campos)

    marcador = dados(k).marcadores.(campos{i});

    x = marcador.xFiltrado(indice);
    y = marcador.yFiltrado(indice);

    plot(x, y, 'o', 'MarkerSize', 7, ...
        'LineWidth', 1.5);

    text(x + 0.01, y + 0.01, ...
        marcador.nomeOriginal, ...
        'FontSize', 8);

end

xlabel('X (m)');
ylabel('Y (m)');

title(sprintf('Posicao dos marcadores - %s - %.2f s', ...
    dados(k).arquivo, tempo(indice)));

hold off;
