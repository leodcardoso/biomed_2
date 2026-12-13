
%% COMPARACAO DA OSCILACAO HORIZONTAL - T6
% Marcador: Quadril
% C1: Sem perturbacao
% C2: Com perturbacao
% Trajetorias centralizadas pela media individual.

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

%% 2. Configuracoes

tempoNormalizado = linspace(0, 100, 101);

curvasC1 = NaN(3, numel(tempoNormalizado));
curvasC2 = NaN(3, numel(tempoNormalizado));

%% 3. Processar as seis repeticoes

for k = 1:numel(dados)

    arquivo = dados(k).arquivo;

    if ~startsWith(arquivo, 'T6', 'IgnoreCase', true)
        continue;
    end

    fprintf('Processando: %s\n', arquivo);

    % Identificar condicao e repeticao
    tokens = regexp(arquivo, ...
        'T6_C([12])_R([123])', 'tokens', 'once');

    if isempty(tokens)
        warning('Nome de arquivo invalido: %s', arquivo);
        continue;
    end

    condicao = str2double(tokens{1});
    repeticao = str2double(tokens{2});

    % Localizar marcador do quadril
    marcadores = dados(k).marcadoresUnicos;
    quadril = localizarMarcador(marcadores, {'quadril'});

    % Obter coordenadas e tempo
    tempo = dados(k).tempo(:);
    x = quadril.xFiltrado(:);

    % Garantir dimensoes compativeis
    n = min(numel(tempo), numel(x));

    tempo = tempo(1:n);
    x = x(1:n);

    % Remover valores invalidos
    validos = isfinite(tempo) & isfinite(x);

    tempo = tempo(validos);
    x = x(validos);

    if numel(tempo) < 2
        warning('Dados insuficientes em %s', arquivo);
        continue;
    end

    % Ordenar pelo tempo
    [tempo, ordem] = sort(tempo);
    x = x(ordem);

    % Normalizar o tempo
    duracao = tempo(end) - tempo(1);

    if duracao <= 0
        warning('Duracao invalida em %s', arquivo);
        continue;
    end

    percentual = (tempo - tempo(1)) / duracao * 100;

    % Centralizar pela media individual
    xCentralizado = x - mean(x);
    % Diagnostico dos ultimos pontos da trajetoria

fprintf('\nArquivo: %s\n', arquivo);
fprintf('Ultimos 5 valores de X centralizado (m):\n');

disp(xCentralizado(max(1,end-4):end));

fprintf('Duracao dos ultimos 5 pontos: %.4f s\n', ...
    tempo(end) - tempo(max(1,end-4)));
    % Remover percentuais repetidos
    [percentualUnico, indices] = unique(percentual);
    xUnico = xCentralizado(indices);

    % Interpolar na escala de 0 a 100%
    curva = interp1(percentualUnico, xUnico, ...
        tempoNormalizado, 'linear', NaN);

    % Armazenar
    if condicao == 1
        curvasC1(repeticao, :) = curva;
    else
        curvasC2(repeticao, :) = curva;
    end

end

%% 4. Calcular curvas medias

mediaC1 = mean(curvasC1, 1, 'omitnan');
mediaC2 = mean(curvasC2, 1, 'omitnan');

dpC1 = std(curvasC1, 0, 1, 'omitnan');
dpC2 = std(curvasC2, 0, 1, 'omitnan');

%% 5. Verificar repeticoes

if any(all(isnan(curvasC1), 2)) || any(all(isnan(curvasC2), 2))
    error('Uma ou mais repeticoes nao foram carregadas corretamente.');
end

%% 6. Gerar grafico

figure('Color', 'w');

hold on;
grid on;
box on;

corC1 = [0.10 0.35 0.85];
corC2 = [0.85 0.20 0.15];

% Faixa de dispersao C1
fill([tempoNormalizado fliplr(tempoNormalizado)], ...
     [mediaC1 + dpC1 fliplr(mediaC1 - dpC1)], ...
     [0.75 0.84 1.00], ...
     'FaceAlpha', 0.35, ...
     'EdgeColor', 'none', ...
     'HandleVisibility', 'off');

% Faixa de dispersao C2
fill([tempoNormalizado fliplr(tempoNormalizado)], ...
     [mediaC2 + dpC2 fliplr(mediaC2 - dpC2)], ...
     [1.00 0.79 0.73], ...
     'FaceAlpha', 0.35, ...
     'EdgeColor', 'none', ...
     'HandleVisibility', 'off');

% Linha de referencia
yline(0, 'k:', 'HandleVisibility', 'off');

% Repeticoes C1
for r = 1:3
    plot(tempoNormalizado, curvasC1(r,:), ...
        '--', 'Color', [0.55 0.68 0.90], ...
        'LineWidth', 1.2, ...
        'HandleVisibility', 'off');
end

% Repeticoes C2
for r = 1:3
    plot(tempoNormalizado, curvasC2(r,:), ...
        '--', 'Color', [0.90 0.60 0.53], ...
        'LineWidth', 1.2, ...
        'HandleVisibility', 'off');
end

% Medias
hC1 = plot(tempoNormalizado, mediaC1, ...
    '-', 'Color', corC1, 'LineWidth', 2.5);

hC2 = plot(tempoNormalizado, mediaC2, ...
    '-', 'Color', corC2, 'LineWidth', 2.5);

% Legenda
hRepC1 = plot(NaN, NaN, '--', ...
    'Color', [0.55 0.68 0.90], 'LineWidth', 1.2);

hRepC2 = plot(NaN, NaN, '--', ...
    'Color', [0.90 0.60 0.53], 'LineWidth', 1.2);

legend([hRepC1, hC1, hRepC2, hC2], ...
    {'C1 - Repeticoes', 'C1 - Media', ...
     'C2 - Repeticoes', 'C2 - Media'}, ...
    'Location', 'best');

xlabel('Tempo normalizado (% da tarefa)');
ylabel('Deslocamento horizontal relativo (m)');

title('T6 - Oscilacao horizontal do quadril');

xlim([0 100]);

hold off;

%% 7. Salvar resultados

save('oscilacao_horizontal_T6.mat', ...
    'tempoNormalizado', ...
    'curvasC1', 'curvasC2', ...
    'mediaC1', 'mediaC2', ...
    'dpC1', 'dpC2');

fprintf('\nGrafico e resultados salvos.\n');

%% FUNCAO AUXILIAR

function marcador = localizarMarcador(marcadores, termos)

    campos = fieldnames(marcadores);

    for i = 1:numel(campos)

        candidato = marcadores.(campos{i});

        nome = lower(string(candidato.nomeOriginal));
        nome = regexprep(nome, '[^a-z0-9]', '');

        for j = 1:numel(termos)

            termo = lower(string(termos{j}));
            termo = regexprep(termo, '[^a-z0-9]', '');

            if contains(nome, termo)
                marcador = candidato;
                return;
            end

        end

    end

    error('Marcador nao encontrado: %s', strjoin(termos, ', '));

end
