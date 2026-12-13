
%% VELOCIDADE ANGULAR - TP2
% C1 = elevacao dos bracos sem carga
% C2 = elevacao dos bracos com mochila
%
% Velocidade angular em graus por segundo.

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

tempoNormalizado = linspace(0, 100, 101);
margemBorda_s = 0.15;

velocidades = zeros(6, length(tempoNormalizado));

arquivos = strings(6, 1);
condicoes = strings(6, 1);
repeticoes = zeros(6, 1);

velMaxElevacao = zeros(6, 1);
velMaxRetorno = zeros(6, 1);
picoVelocidade = zeros(6, 1);
velocidadeMediaAbsoluta = zeros(6, 1);
amplitudeAngular = zeros(6, 1);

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
    angulosValidos = angulo(isfinite(angulo));

    if isempty(angulosValidos)
        error('Angulo invalido em %s.', nome);
    end

    amplitudeAngular(contador) = ...
        max(angulosValidos) - min(angulosValidos);

    % Tempo real
    t = dados(k).tempo(:);

    if length(angulo) ~= length(t)
        error('Angulo e tempo possuem tamanhos diferentes em %s', nome);
    end

    % Velocidade angular pela derivada numerica
    velocidade = gradient(angulo, t);

    % Excluir as bordas em segundos ao identificar picos
    duracao = t(end) - t(1);
    indicesInterior = t > t(1) + margemBorda_s & ...
                      t < t(end) - margemBorda_s;

    if duracao <= 2 * margemBorda_s || sum(indicesInterior) < 2
        error('Intervalo insuficiente apos excluir as bordas em %s.', nome);
    end

    velocidadeInterior = velocidade(indicesInterior);

    if any(~isfinite(velocidadeInterior))
        error('Velocidade angular invalida no intervalo analisado em %s.', ...
            nome);
    end

    % Tempo normalizado
    tempoPercentual = ...
        100 * (t - t(1)) / duracao;

    % Interpolar velocidade
    velocidadeNormalizada = interp1( ...
        tempoPercentual, velocidade, ...
        tempoNormalizado, 'linear');

    % Tambem omitir as bordas do grafico, respeitando a duracao de cada ensaio
    percentualInicio = 100 * margemBorda_s / duracao;
    percentualFim = 100 - percentualInicio;
    foraIntervalo = tempoNormalizado <= percentualInicio | ...
                    tempoNormalizado >= percentualFim;
    velocidadeNormalizada(foraIntervalo) = NaN;

    velocidades(contador, :) = velocidadeNormalizada;

    % Metricas individuais
    velMaxElevacao(contador) = max(velocidadeInterior);
    velMaxRetorno(contador) = min(velocidadeInterior);
    picoVelocidade(contador) = max(abs(velocidadeInterior));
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
amplitudeAngular = amplitudeAngular(ordem);

%% 5. Grafico da velocidade angular

fig = figure('Name', 'Velocidade angular - TP2', 'Color', 'w');

hold on;
grid on;
hCurvas = gobjects(6, 1);
ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';
ax.Toolbar.Visible = 'off';

for i = 1:6

    if condicoes(i) == "C1"
        estilo = '-';
        nomeCondicao = 'C1 - Sem carga';
    else
        estilo = '--';
        nomeCondicao = 'C2 - Com mochila';
    end

    hCurvas(i) = plot(tempoNormalizado, velocidades(i, :), ...
        estilo, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('%s - R%d', ...
        nomeCondicao, repeticoes(i)));

end

yline(0, ':k', 'HandleVisibility', 'off');

xlabel('Tempo normalizado (%)', 'Color', 'k');
ylabel('Velocidade angular (graus/s)', 'Color', 'k');
title(sprintf(['Velocidade angular do braco - TP2 ', ...
    '(bordas de %.2f s omitidas)'], margemBorda_s), 'Color', 'k');

legenda = legend(hCurvas, 'Location', 'best');
legenda.TextColor = 'k';
legenda.Color = 'w';
xlim([0 100]);

%% 6. Tabela individual

resultados = table( ...
    arquivos, condicoes, repeticoes, ...
    amplitudeAngular, ...
    velMaxElevacao, velMaxRetorno, ...
    picoVelocidade, velocidadeMediaAbsoluta, ...
    'VariableNames', { ...
    'Arquivo', 'Condicao', 'Repeticao', ...
    'AmplitudeAngular_graus', ...
    'VelMaxElevacao_graus_s', ...
    'VelMaxRetorno_graus_s', ...
    'PicoVelocidade_graus_s', ...
    'VelMediaAbsoluta_graus_s'});

disp('===== VELOCIDADE ANGULAR - TP2 =====');
disp(resultados);

%% 7. Resumo por condicao

fprintf('\n===== RESUMO POR CONDICAO =====\n');

condicoesResumo = ["C1"; "C2"];
nResumo = zeros(2, 1);
mediaVelMaxElevacao = zeros(2, 1);
dpVelMaxElevacao = zeros(2, 1);
mediaVelMaxRetorno = zeros(2, 1);
dpVelMaxRetorno = zeros(2, 1);
mediaPicoVelocidade = zeros(2, 1);
dpPicoVelocidade = zeros(2, 1);
mediaVelocidadeAbsoluta = zeros(2, 1);
dpVelocidadeAbsoluta = zeros(2, 1);
mediaAmplitudeAngular = zeros(2, 1);
dpAmplitudeAngular = zeros(2, 1);

for i = 1:numel(condicoesResumo)

    idx = condicoes == condicoesResumo(i);

    nResumo(i) = sum(idx);
    mediaVelMaxElevacao(i) = mean(velMaxElevacao(idx));
    dpVelMaxElevacao(i) = std(velMaxElevacao(idx));
    mediaVelMaxRetorno(i) = mean(velMaxRetorno(idx));
    dpVelMaxRetorno(i) = std(velMaxRetorno(idx));
    mediaPicoVelocidade(i) = mean(picoVelocidade(idx));
    dpPicoVelocidade(i) = std(picoVelocidade(idx));
    mediaVelocidadeAbsoluta(i) = mean(velocidadeMediaAbsoluta(idx));
    dpVelocidadeAbsoluta(i) = std(velocidadeMediaAbsoluta(idx));
    mediaAmplitudeAngular(i) = mean(amplitudeAngular(idx));
    dpAmplitudeAngular(i) = std(amplitudeAngular(idx));

    fprintf('\n%s\n', condicoesResumo(i));
    fprintf('Amplitude angular: %.2f +/- %.2f graus\n', ...
        mediaAmplitudeAngular(i), dpAmplitudeAngular(i));
    fprintf('Velocidade maxima de elevacao: %.2f +/- %.2f graus/s\n', ...
        mediaVelMaxElevacao(i), dpVelMaxElevacao(i));

    fprintf('Velocidade maxima de retorno: %.2f +/- %.2f graus/s\n', ...
        mediaVelMaxRetorno(i), dpVelMaxRetorno(i));

    fprintf('Pico de velocidade em modulo: %.2f +/- %.2f graus/s\n', ...
        mediaPicoVelocidade(i), dpPicoVelocidade(i));

    fprintf('Velocidade media absoluta: %.2f +/- %.2f graus/s\n', ...
        mediaVelocidadeAbsoluta(i), dpVelocidadeAbsoluta(i));

end

resumo = table( ...
    condicoesResumo, nResumo, ...
    mediaAmplitudeAngular, dpAmplitudeAngular, ...
    mediaVelMaxElevacao, dpVelMaxElevacao, ...
    mediaVelMaxRetorno, dpVelMaxRetorno, ...
    mediaPicoVelocidade, dpPicoVelocidade, ...
    mediaVelocidadeAbsoluta, dpVelocidadeAbsoluta, ...
    'VariableNames', { ...
    'Condicao', 'N', ...
    'Media_AmplitudeAngular_graus', 'DP_AmplitudeAngular_graus', ...
    'Media_VelMaxElevacao_graus_s', 'DP_VelMaxElevacao_graus_s', ...
    'Media_VelMaxRetorno_graus_s', 'DP_VelMaxRetorno_graus_s', ...
    'Media_PicoVelocidade_graus_s', 'DP_PicoVelocidade_graus_s', ...
    'Media_VelMediaAbsoluta_graus_s', 'DP_VelMediaAbsoluta_graus_s'});

disp('===== RESUMO POR CONDICAO =====');
disp(resumo);

%% 8. Salvar resultados

pastaProjeto = fileparts(fileparts(fileparts(mfilename('fullpath'))));
pastaResultados = fullfile(pastaProjeto, 'resultados', 'analise_TP2');

if ~exist(pastaResultados, 'dir')
    mkdir(pastaResultados);
end

save(fullfile(pastaResultados, 'velocidades_angulares_TP2.mat'), ...
    'tempoNormalizado', 'velocidades', ...
    'resultados', 'resumo', 'condicoes', 'repeticoes', ...
    'margemBorda_s');

writetable(resultados, fullfile(pastaResultados, ...
    'resultados_velocidade_TP2.csv'));
writetable(resumo, fullfile(pastaResultados, ...
    'resumo_velocidade_TP2.csv'));

exportgraphics(fig, fullfile(pastaResultados, ...
    'TP2_velocidade_angular_C1_C2.png'), ...
    'Resolution', 300, 'BackgroundColor', 'white');

disp('Resultados de velocidade angular e figura salvos em resultados/analise_TP2.');
