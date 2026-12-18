
%% COMPARACAO DA OSCILACAO HORIZONTAL - T6
% Marcador: Quadril
% C1: Sem perturbacao
% C2: Com perturbacao
% Trajetorias centralizadas pela media individual.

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

    % Normalizar o tempo usando a tentativa completa
    duracao = tempo(end) - tempo(1);

    if duracao <= 0
        warning('Duracao invalida em %s', arquivo);
        continue;
    end

    percentual = (tempo - tempo(1)) / duracao * 100;

    % Remover percentuais repetidos
    [percentualUnico, indices] = unique(percentual);
    xUnico = x(indices) - mean(x);

    % Interpolar a tentativa completa na escala da tarefa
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

fig = figure('Color', 'w');

hold on;
grid on;
box on;
ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';
ax.Toolbar.Visible = 'off';

corC1 = [0.10 0.35 0.85];
corC2 = [0.85 0.20 0.15];
corFaixaC1 = [0.75 0.84 1.00];
corFaixaC2 = [1.00 0.79 0.73];

% Faixa de dispersao C1
fill([tempoNormalizado fliplr(tempoNormalizado)], ...
     [mediaC1 + dpC1 fliplr(mediaC1 - dpC1)], ...
     corFaixaC1, ...
     'FaceAlpha', 0.55, ...
     'EdgeColor', 'none', ...
     'HandleVisibility', 'off');

% Faixa de dispersao C2
fill([tempoNormalizado fliplr(tempoNormalizado)], ...
     [mediaC2 + dpC2 fliplr(mediaC2 - dpC2)], ...
     corFaixaC2, ...
     'FaceAlpha', 0.55, ...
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

hFaixaC1 = patch(NaN, NaN, corFaixaC1, ...
    'FaceAlpha', 0.55, 'EdgeColor', 'none');

hFaixaC2 = patch(NaN, NaN, corFaixaC2, ...
    'FaceAlpha', 0.55, 'EdgeColor', 'none');

xlabel('Tempo normalizado (% da tarefa)');
ylabel('Deslocamento horizontal relativo (m)');

title('T6 - Oscilacao horizontal do quadril', 'Color', 'k');

legenda = legend([hRepC1, hC1, hFaixaC1, hRepC2, hC2, hFaixaC2], ...
    {'C1 - Repeticoes', 'C1 - Media', 'C1 - Media +/- 1 DP', ...
     'C2 - Repeticoes', 'C2 - Media', 'C2 - Media +/- 1 DP'}, ...
    'Location', 'best');
legenda.Color = 'w';
legenda.TextColor = 'k';

xlim([0 100]);

hold off;

%% 7. Salvar resultados

pastaProjeto = fileparts(fileparts(fileparts(mfilename('fullpath'))));
pastaResultados = fullfile(pastaProjeto, 'resultados', 'analise_T6');

if ~exist(pastaResultados, 'dir')
    mkdir(pastaResultados);
end

save(fullfile(pastaResultados, 'oscilacao_horizontal_T6.mat'), ...
    'tempoNormalizado', ...
    'curvasC1', 'curvasC2', ...
    'mediaC1', 'mediaC2', 'dpC1', 'dpC2');

exportgraphics(fig, fullfile(pastaResultados, ...
    'T6_curvas_C1_C2_oscilacao_quadril.png'), ...
    'Resolution', 300, 'BackgroundColor', 'white');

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
