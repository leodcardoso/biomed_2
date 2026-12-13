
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

[arquivo, pasta] = uigetfile('*.mat', ...
    'Selecione dados_processados_com_marcadores_unicos.mat');

if isequal(arquivo, 0)
    error('Nenhum arquivo selecionado.');
end

S = load(fullfile(pasta, arquivo));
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

figure('Name', 'TP1 - Trajetoria vertical absoluta');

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

    plot(tempoNormalizado, trajetoriasY(i, :), ...
        estilo, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('%s - R%d', ...
        nomeCondicao, repeticoes(i)));

end

xlabel('Tempo normalizado (%)');
ylabel('Coordenada vertical do joelho (m)');
title('Trajetoria vertical do joelho - TP1');
legend('Location', 'best');
xlim([0 100]);

%% 6. Grafico do deslocamento vertical relativo ao inicio

figure('Name', 'TP1 - Deslocamento vertical relativo');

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

    plot(tempoNormalizado, trajetoriasRelativas(i, :), ...
        estilo, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('%s - R%d', ...
        nomeCondicao, repeticoes(i)));

end

yline(0, ':k', 'Posicao inicial');

xlabel('Tempo normalizado (%)');
ylabel('Deslocamento vertical em relacao ao inicio (m)');
title('Deslocamento vertical do joelho - TP1');
legend('Location', 'best');
xlim([0 100]);

%% 7. Salvar resultados

save('trajetorias_verticais_TP1.mat', ...
    'tempoNormalizado', ...
    'trajetoriasY', ...
    'trajetoriasRelativas', ...
    'arquivos', ...
    'condicoes', ...
    'repeticoes');

disp('Trajetorias verticais do TP1 calculadas e salvas.');

%% PROFUNDIDADE DO AFUNDO - TP1

n = size(trajetoriasRelativas, 1);

profundidade = zeros(n, 1);
tempoMenorPosicao = zeros(n, 1);

for i = 1:n

    % Maior deslocamento para baixo em relacao a posicao inicial
    [valorMinimo, indice] = min(trajetoriasRelativas(i, :));

    profundidade(i) = abs(valorMinimo);
    tempoMenorPosicao(i) = tempoNormalizado(indice);

end

resultados = table( ...
    arquivos, condicoes, repeticoes, ...
    profundidade, tempoMenorPosicao, ...
    'VariableNames', { ...
    'Arquivo', 'Condicao', 'Repeticao', ...
    'Profundidade_m', 'TempoPontoMaisBaixo_pct'});

disp('===== PROFUNDIDADE INDIVIDUAL =====');
disp(resultados);

fprintf('\n===== RESUMO POR CONDICAO =====\n');

for c = ["C1", "C2"]

    idx = condicoes == c;

    fprintf('\n%s\n', c);
    fprintf('Profundidade media: %.4f m\n', mean(profundidade(idx)));
    fprintf('Desvio padrao: %.4f m\n', std(profundidade(idx)));
    fprintf('Tempo medio do ponto mais baixo: %.2f %%\n', ...
        mean(tempoMenorPosicao(idx)));

end


k = find(contains({dados.arquivo}, 'TP1_C2_R1'), 1);

marcadores = dados(k).marcadoresUnicos;
nomesMarcadores = fieldnames(marcadores);

disp('Marcadores de joelho encontrados:');

for i = 1:length(nomesMarcadores)
    if contains(lower(nomesMarcadores{i}), 'joelho')
        disp(nomesMarcadores{i});
    end
end
k = find(contains({dados.arquivo}, 'TP1_C2_R1'), 1);

t = dados(k).tempo(:);

percentual = [55 60 65 70];

fprintf('\nInstantes para visualizar C2_R1:\n');

for p = percentual

    tempoAlvo = t(1) + (p/100) * (t(end)-t(1));

    [~, indice] = min(abs(t - tempoAlvo));

    fprintf('%d%%: tempo = %.3f s | indice = %d\n', ...
        p, t(indice), indice);

end


%% COMPARACAO DOS JOELHOS - TP1_C2_R1

k = find(contains({dados.arquivo}, 'TP1_C2_R1'), 1);

marcadores = dados(k).marcadoresUnicos;
t = dados(k).tempo(:);

yE = marcadores.joelho_E_0_0.yFiltrado(:);
yD = marcadores.joelho_D_0.yFiltrado(:);

percentual = 100 * (t - t(1)) / (t(end) - t(1));

figure;
hold on;
grid on;

plot(percentual, yE, 'LineWidth', 1.5);
plot(percentual, yD, 'LineWidth', 1.5);

xlim([50 75]);

xlabel('Tempo normalizado (%)');
ylabel('Coordenada vertical (m)');
title('Comparacao dos joelhos - TP1 C2 R1');

legend('Joelho esquerdo', 'Joelho direito');


%%%%AAAAAAAA
%% TRAJETORIA 2D DO JOELHO ESQUERDO - C2_R1

k = find(contains({dados.arquivo}, 'TP1_C2_R1'), 1);

marcadores = dados(k).marcadoresUnicos;

x = marcadores.joelho_E_0_0.xFiltrado(:);
y = marcadores.joelho_E_0_0.yFiltrado(:);
t = dados(k).tempo(:);

percentual = 100 * (t - t(1)) / (t(end) - t(1));

idx = percentual >= 50 & percentual <= 75;

figure;

plot(x(idx), y(idx), '-o', 'LineWidth', 1.5, ...
    'MarkerSize', 3);

grid on;
axis equal;

xlabel('Coordenada X (m)');
ylabel('Coordenada Y (m)');
title('Trajetoria 2D do joelho esquerdo - TP1 C2 R1');
