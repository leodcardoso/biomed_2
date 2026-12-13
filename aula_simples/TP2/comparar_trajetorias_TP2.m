
%% COMPARACAO DAS TRAJETORIAS ANGULARES - TP2
% C1 = elevacao dos bracos sem carga
% C2 = elevacao dos bracos com mochila
%
% Angulo entre o tronco (quadril-ombro) e o braco (ombro-cotovelo).
% Tempo normalizado de 0 a 100%.

clear;
clc;
close all;

%% 1. Carregar dados

[arquivo, pasta] = uigetfile('*.mat', ...
    'Selecione dados_processados_com_marcadores_unicos.mat');

if isequal(arquivo, 0)
    error('Nenhum arquivo selecionado.');
end

S = load(fullfile(pasta, arquivo));
dados = S.dados;
tempoNormalizado = linspace(0, 100, 101);

trajetorias = zeros(6, length(tempoNormalizado));

arquivos = strings(6, 1);
condicoes = strings(6, 1);
repeticoes = zeros(6, 1);

contador = 0;

%% 2. Processar as seis repeticoes

for k = 1:length(dados)

    nome = string(dados(k).arquivo);

    if ~contains(nome, "TP2")
        continue;
    end

    contador = contador + 1;

    if contador > 6
        break;
    end

    % Identificar condicao
    if contains(nome, "_C1_")
        condicao = "C1";
    elseif contains(nome, "_C2_")
        condicao = "C2";
    else
        continue;
    end

    % Identificar numero da repeticao
    token = regexp(char(nome), 'R(\d+)', 'tokens', 'once');
    repeticao = str2double(token{1});

    % Obter marcadores
    marcadores = dados(k).marcadoresUnicos;

    quadril = marcadores.quadril_E_0_0;
    ombro = marcadores.ombro_E_0_0;
    cotovelo = marcadores.cotovelo_E_0_0;

    % Coordenadas filtradas
    xQ = quadril.xFiltrado(:);
    yQ = quadril.yFiltrado(:);

    xO = ombro.xFiltrado(:);
    yO = ombro.yFiltrado(:);

    xC = cotovelo.xFiltrado(:);
    yC = cotovelo.yFiltrado(:);

    % Vetores do tronco e do braco
    troncoX = xQ - xO;
    troncoY = yQ - yO;

    bracoX = xC - xO;
    bracoY = yC - yO;

    % Calcular angulo entre os vetores
    produtoEscalar = troncoX .* bracoX + troncoY .* bracoY;

    normaTronco = hypot(troncoX, troncoY);
    normaBraco = hypot(bracoX, bracoY);

    cosAngulo = produtoEscalar ./ (normaTronco .* normaBraco);

    % Evitar erros numericos
    cosAngulo = max(-1, min(1, cosAngulo));

    angulo = acosd(cosAngulo);

    % Tempo
    t = dados(k).tempo(:);

    if length(angulo) ~= length(t)
        error('Angulo e tempo possuem tamanhos diferentes em %s', nome);
    end

    tempoPercentual = ...
        100 * (t - t(1)) / (t(end) - t(1));

    % Interpolacao para tempo normalizado
    anguloNormalizado = interp1( ...
        tempoPercentual, angulo, tempoNormalizado, 'linear');

    trajetorias(contador, :) = anguloNormalizado;

    arquivos(contador) = nome;
    condicoes(contador) = condicao;
    repeticoes(contador) = repeticao;

end

%% 3. Verificar quantidade de arquivos

if contador ~= 6
    error('Esperadas 6 repeticoes TP2, mas foram encontradas %d.', contador);
end

%% 4. Ordenar as repeticoes

[~, ordem] = sortrows([ ...
    double(condicoes == "C2"), repeticoes]);

trajetorias = trajetorias(ordem, :);
arquivos = arquivos(ordem);
condicoes = condicoes(ordem);
repeticoes = repeticoes(ordem);

%% 5. Grafico sobreposto

figure('Name', 'TP2 - Comparacao das trajetorias angulares');

hold on;
grid on;

for i = 1:6

    if condicoes(i) == "C1"
        estilo = '-';
        nomeCondicao = 'C1 - Sem carga';
    else
        estilo = '--';
        nomeCondicao = 'C2 - Com mochila';
    end

    plot(tempoNormalizado, trajetorias(i, :), ...
        estilo, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('%s - R%d', ...
        nomeCondicao, repeticoes(i)));

end

xlabel('Tempo normalizado (%)');
ylabel('Angulo entre tronco e braco (graus)');
title('Trajetorias angulares - TP2');

legend('Location', 'best');
xlim([0 100]);

%% 6. Salvar resultados

save('trajetorias_angulares_TP2.mat', ...
    'tempoNormalizado', 'trajetorias', ...
    'arquivos', 'condicoes', 'repeticoes');

disp('Trajetorias angulares do TP2 calculadas e salvas.');
