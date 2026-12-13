
%% VELOCIDADE ANGULAR - TP2
% C1 = elevacao dos bracos sem carga
% C2 = elevacao dos bracos com mochila
%
% Velocidade angular em graus por segundo.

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
%% 1. Carregar dados

tempoNormalizado = linspace(0, 100, 101);

velocidades = zeros(6, length(tempoNormalizado));

arquivos = strings(6, 1);
condicoes = strings(6, 1);
repeticoes = zeros(6, 1);

velMaxElevacao = zeros(6, 1);
velMaxRetorno = zeros(6, 1);
picoVelocidade = zeros(6, 1);
velocidadeMediaAbsoluta = zeros(6, 1);

contador = 0;

%% 2. Processar repeticoes

for k = 1:length(dados)

    nome = string(dados(k).arquivo);

    if ~contains(nome, "TP2")
        continue;
    end

    if contains(nome, "_C1_")
        condicao = "C1";
    elseif contains(nome, "_C2_")
        condicao = "C2";
    else
        continue;
    end

    contador = contador + 1;

    if contador > 6
        break;
    end

    token = regexp(char(nome), 'R(\d+)', 'tokens', 'once');
    repeticao = str2double(token{1});

    % Marcadores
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

    % Vetores tronco e braco
    troncoX = xQ - xO;
    troncoY = yQ - yO;

    bracoX = xC - xO;
    bracoY = yC - yO;

    % Angulo entre tronco e braco
    produtoEscalar = troncoX .* bracoX + troncoY .* bracoY;

    normaTronco = hypot(troncoX, troncoY);
    normaBraco = hypot(bracoX, bracoY);

    cosAngulo = produtoEscalar ./ (normaTronco .* normaBraco);
    cosAngulo = max(-1, min(1, cosAngulo));

    angulo = acosd(cosAngulo);

    % Tempo real
    t = dados(k).tempo(:);

    if length(angulo) ~= length(t)
        error('Angulo e tempo possuem tamanhos diferentes em %s', nome);
    end

    % Velocidade angular pela derivada numerica
    velocidade = gradient(angulo, t);

    % Tempo normalizado
    tempoPercentual = ...
        100 * (t - t(1)) / (t(end) - t(1));

    % Interpolar velocidade
    velocidadeNormalizada = interp1( ...
        tempoPercentual, velocidade, ...
        tempoNormalizado, 'linear');

    velocidades(contador, :) = velocidadeNormalizada;

    % Metricas individuais
    velMaxElevacao(contador) = max(velocidade);
    velMaxRetorno(contador) = min(velocidade);
    picoVelocidade(contador) = max(abs(velocidade));
    velocidadeMediaAbsoluta(contador) = mean(abs(velocidade));

    arquivos(contador) = nome;
    condicoes(contador) = condicao;
    repeticoes(contador) = repeticao;

end

%% 3. Verificar quantidade de arquivos

if contador ~= 6
    error('Esperadas 6 repeticoes TP2, mas foram encontradas %d.', contador);
end

%% 4. Ordenar repeticoes

[~, ordem] = sortrows([ ...
    double(condicoes == "C2"), repeticoes]);

velocidades = velocidades(ordem, :);
arquivos = arquivos(ordem);
condicoes = condicoes(ordem);
repeticoes = repeticoes(ordem);

velMaxElevacao = velMaxElevacao(ordem);
velMaxRetorno = velMaxRetorno(ordem);
picoVelocidade = picoVelocidade(ordem);
velocidadeMediaAbsoluta = velocidadeMediaAbsoluta(ordem);

%% 5. Grafico da velocidade angular

figure('Name', 'Velocidade angular - TP2');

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

    plot(tempoNormalizado, velocidades(i, :), ...
        estilo, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('%s - R%d', ...
        nomeCondicao, repeticoes(i)));

end

yline(0, ':k', 'Velocidade zero');

xlabel('Tempo normalizado (%)');
ylabel('Velocidade angular (graus/s)');
title('Velocidade angular do braco - TP2');

legend('Location', 'best');
xlim([0 100]);

%% 6. Tabela individual

resultados = table( ...
    arquivos, condicoes, repeticoes, ...
    velMaxElevacao, velMaxRetorno, ...
    picoVelocidade, velocidadeMediaAbsoluta, ...
    'VariableNames', { ...
    'Arquivo', 'Condicao', 'Repeticao', ...
    'VelMaxElevacao_graus_s', ...
    'VelMaxRetorno_graus_s', ...
    'PicoVelocidade_graus_s', ...
    'VelMediaAbsoluta_graus_s'});

disp('===== VELOCIDADE ANGULAR - TP2 =====');
disp(resultados);

%% 7. Resumo por condicao

fprintf('\n===== RESUMO POR CONDICAO =====\n');

for c = ["C1", "C2"]

    idx = condicoes == c;

    fprintf('\n%s\n', c);

    fprintf('Velocidade maxima de elevacao: %.2f +/- %.2f graus/s\n', ...
        mean(velMaxElevacao(idx)), std(velMaxElevacao(idx)));

    fprintf('Velocidade maxima de retorno: %.2f +/- %.2f graus/s\n', ...
        mean(velMaxRetorno(idx)), std(velMaxRetorno(idx)));

    fprintf('Pico de velocidade em modulo: %.2f +/- %.2f graus/s\n', ...
        mean(picoVelocidade(idx)), std(picoVelocidade(idx)));

    fprintf('Velocidade media absoluta: %.2f +/- %.2f graus/s\n', ...
        mean(velocidadeMediaAbsoluta(idx)), ...
        std(velocidadeMediaAbsoluta(idx)));

end

%% 8. Salvar resultados

save('velocidades_angulares_TP2.mat', ...
    'tempoNormalizado', 'velocidades', ...
    'resultados', 'condicoes', 'repeticoes');

writetable(resultados, 'resultados_velocidade_TP2.csv');

disp('Resultados de velocidade angular salvos.');
