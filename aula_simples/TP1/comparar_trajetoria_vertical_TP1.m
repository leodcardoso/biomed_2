
%% COMPARACAO DA TRAJETORIA VERTICAL DO JOELHO - TP1
% Compara as seis repeticoes:
% C1 = afundo sem carga
% C2 = afundo com mochila
%
% O tempo de cada repeticao e normalizado de 0 a 100%.

clear;
clc;
close all;

%% 1. Carregar dados

caminhoDados = getenv('BIOMECH_DATA_FILE');

if isempty(caminhoDados)
    [arquivo, pasta] = uigetfile('*.mat', ...
        'Selecione dados_processados_com_marcadores_unicos.mat');

    if isequal(arquivo, 0)
        error('Nenhum arquivo selecionado.');
    end

    caminhoDados = fullfile(pasta, arquivo);
end

S = load(caminhoDados);
dados = S.dados;
% Vetor de tempo normalizado
tempoNormalizado = linspace(0, 100, 101);

% Armazenamento das trajetorias
trajetoriasY = zeros(6, length(tempoNormalizado));
trajetoriasRelativas = zeros(6, length(tempoNormalizado));

arquivos = strings(6, 1);
condicoes = strings(6, 1);
repeticoes = zeros(6, 1);

%% 2. Processar cada repeticao

contador = 0;

for k = 1:length(dados)

    nome = string(dados(k).arquivo);

    % Selecionar somente arquivos TP1
    if ~contains(nome, "TP1")
        continue;
    end

    contador = contador + 1;

    if contador > 6
        break;
    end

    % Identificar condicao e repeticao pelo nome do arquivo
    if contains(nome, "_C1_")
        condicao = "C1";
    elseif contains(nome, "_C2_")
        condicao = "C2";
    else
        continue;
    end

    token = regexp(char(nome), 'R(\d+)', 'tokens', 'once');
    repeticao = str2double(token{1});

    % Localizar marcador do joelho
    marcadores = dados(k).marcadoresUnicos;
    nomesMarcadores = fieldnames(marcadores);

    indiceJoelho = find(contains(lower(nomesMarcadores), 'joelho'), 1);

    if isempty(indiceJoelho)
        error('Marcador do joelho nao encontrado em %s', nome);
    end

    marcador = marcadores.(nomesMarcadores{indiceJoelho});

    % Coordenada vertical filtrada
    y = marcador.yFiltrado(:);
    t = dados(k).tempo(:);

    % Garantir mesmo comprimento
    if length(y) ~= length(t)
        error('Tempo e coordenada possuem tamanhos diferentes em %s', nome);
    end

    % Normalizar tempo para 0 a 100%
    tempoPercentual = ...
        100 * (t - t(1)) / (t(end) - t(1));

    % Interpolar a trajetoria em 101 pontos
    yNormalizado = interp1( ...
        tempoPercentual, y, tempoNormalizado, 'linear');

    % Armazenar coordenada absoluta
    trajetoriasY(contador, :) = yNormalizado;

    % Subtrair a posicao inicial de cada repeticao
    trajetoriasRelativas(contador, :) = ...
        yNormalizado - yNormalizado(1);

    arquivos(contador) = nome;
    condicoes(contador) = condicao;
    repeticoes(contador) = repeticao;

end

%% 3. Verificar quantidade de arquivos

if contador ~= 6
    error('Esperadas 6 repeticoes TP1, mas foram encontradas %d.', contador);
end

%% 4. Ordenar repeticoes: C1_R1, C1_R2, C1_R3, C2_R1...

[~, ordem] = sortrows([ ...
    double(condicoes == "C2"), repeticoes]);

trajetoriasY = trajetoriasY(ordem, :);
trajetoriasRelativas = trajetoriasRelativas(ordem, :);
arquivos = arquivos(ordem);
condicoes = condicoes(ordem);
repeticoes = repeticoes(ordem);

%% 5. Grafico da coordenada vertical absoluta

figuraAbsoluta = figure('Name', 'TP1 - Trajetoria vertical absoluta', ...
    'Color', 'w');

hold on;
grid on;
ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';

for i = 1:6

    if condicoes(i) == "C1"
        estilo = '-';
        nomeCondicao = 'C1 - Sem carga';
    else
        estilo = '--';
        nomeCondicao = 'C2 - Com mochila';
    end

    plot(tempoNormalizado, trajetoriasY(i, :), ...
        estilo, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('%s - R%d', ...
        nomeCondicao, repeticoes(i)));

end

xlabel('Tempo normalizado (%)', 'Color', 'k');
ylabel('Coordenada vertical do joelho (m)', 'Color', 'k');
title('Trajetoria vertical do joelho - TP1', 'Color', 'k');
legenda = legend('Location', 'best');
legenda.Color = 'w';
legenda.TextColor = 'k';
xlim([0 100]);

%% 6. Grafico do deslocamento vertical relativo ao inicio

figuraRelativa = figure('Name', 'TP1 - Deslocamento vertical relativo', ...
    'Color', 'w');

hold on;
grid on;
ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';

for i = 1:6

    if condicoes(i) == "C1"
        estilo = '-';
        nomeCondicao = 'C1 - Sem carga';
    else
        estilo = '--';
        nomeCondicao = 'C2 - Com mochila';
    end

    plot(tempoNormalizado, trajetoriasRelativas(i, :), ...
        estilo, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('%s - R%d', ...
        nomeCondicao, repeticoes(i)));

end

yline(0, ':k', 'Posicao inicial', 'HandleVisibility', 'off');

xlabel('Tempo normalizado (%)', 'Color', 'k');
ylabel('Deslocamento vertical em relacao ao inicio (m)', 'Color', 'k');
title('Deslocamento vertical do joelho - TP1', 'Color', 'k');
legenda = legend('Location', 'best');
legenda.Color = 'w';
legenda.TextColor = 'k';
xlim([0 100]);

%% 7. Salvar resultados

pastaProjeto = fileparts(fileparts(fileparts(mfilename('fullpath'))));
pastaResultados = fullfile(pastaProjeto, 'resultados', 'analise_TP1');

if ~exist(pastaResultados, 'dir')
    mkdir(pastaResultados);
end

save(fullfile(pastaResultados, 'trajetorias_verticais_TP1.mat'), ...
    'tempoNormalizado', ...
    'trajetoriasY', ...
    'trajetoriasRelativas', ...
    'arquivos', ...
    'condicoes', ...
    'repeticoes');

exportgraphics(figuraAbsoluta, fullfile(pastaResultados, ...
    'trajetoria_joelho.png'), 'Resolution', 300, ...
    'BackgroundColor', 'white');
exportgraphics(figuraRelativa, fullfile(pastaResultados, ...
    'TP1_deslocamento_vertical_joelho_C1_C2.png'), ...
    'Resolution', 300, 'BackgroundColor', 'white');

disp('Trajetorias verticais do TP1 calculadas e salvas.');
