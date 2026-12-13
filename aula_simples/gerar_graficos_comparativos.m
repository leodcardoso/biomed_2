
%% GRAFICOS COMPARATIVOS - MODULO 2
% Compara C1 e C2 para T6, TP1 e TP2.
% Curvas individuais e curvas medias.
% Tempo normalizado entre 0 e 100%.

clear;
clc;
close all;

%% 1. Carregar dados processados

[arquivo, pasta] = uigetfile('*.mat', ...
    'Selecione dados_processados_com_marcadores_unicos.mat');

if isequal(arquivo, 0)
    error('Nenhum arquivo foi selecionado.');
end

S = load(fullfile(pasta, arquivo));

if ~isfield(S, 'dados')
    error('A variavel "dados" nao foi encontrada no arquivo MAT.');
end

dados = S.dados;

%% 2. Configuracoes

tempoNormalizado = linspace(0, 100, 101);

tarefas = {'T6', 'TP1', 'TP2'};

titulos = {
    'T6 - Flexao do joelho'
    'TP1 - Angulo geometrico do tornozelo'
    'TP2 - Elevacao do braco em relacao ao tronco'
};

rotulosY = {
    'Angulo do joelho (graus)'
    'Angulo geometrico do tornozelo (graus)'
    'Angulo de elevacao do braco (graus)'
};

resultados = struct();
% Vetores para armazenar as metricas individuais
arquivosTabela = strings(0,1);
tarefasTabela = strings(0,1);
condicoesTabela = strings(0,1);
repeticoesTabela = zeros(0,1);

minimosTabela = zeros(0,1);
maximosTabela = zeros(0,1);
amplitudesTabela = zeros(0,1);
mediasTabela = zeros(0,1);
%% 3. Processar cada tarefa

for t = 1:numel(tarefas)

    tarefaAtual = tarefas{t};

    curvasC1 = [];
    curvasC2 = [];

    fprintf('\nProcessando tarefa %s...\n', tarefaAtual);

    for k = 1:numel(dados)

        arquivo = dados(k).arquivo;

        % Verificar se o arquivo pertence a tarefa atual
        if ~startsWith(arquivo, tarefaAtual, 'IgnoreCase', true)
            continue;
        end

        % Identificar condicao
        tokens = regexp(arquivo, '_C([12])_R([123])', 'tokens');

        if isempty(tokens)
            warning('Nao foi possivel identificar condicao: %s', arquivo);
            continue;
        end

        condicao = str2double(tokens{1}{1});
        repeticao = str2double(tokens{1}{2});

        marcadores = dados(k).marcadoresUnicos;

        tempo = dados(k).tempo(:);

        % Calcular angulo usando coordenadas filtradas
        angulo = calcularAnguloTarefa(marcadores, tarefaAtual);

        angulo = angulo(:);

        % Garantir dimensoes compativeis
        n = min(numel(tempo), numel(angulo));

        tempo = tempo(1:n);
        angulo = angulo(1:n);
% Registrar metricas individuais da repeticao
arquivosTabela(end+1,1) = string(arquivo);
tarefasTabela(end+1,1) = string(tarefaAtual);

condicoesTabela(end+1,1) = "C" + string(condicao);
repeticoesTabela(end+1,1) = repeticao;

minimosTabela(end+1,1) = min(angulo);
maximosTabela(end+1,1) = max(angulo);
amplitudesTabela(end+1,1) = max(angulo) - min(angulo);
mediasTabela(end+1,1) = mean(angulo);
        % Remover valores invalidos
        validos = isfinite(tempo) & isfinite(angulo);

        tempo = tempo(validos);
        angulo = angulo(validos);

        % Verificar quantidade minima de pontos
        if numel(tempo) < 2
            warning('Dados insuficientes em %s', arquivo);
            continue;
        end

        % Normalizar tempo para 0 a 100%
        percentual = (tempo - tempo(1)) ./ ...
                     (tempo(end) - tempo(1)) * 100;

        % Interpolar angulo na escala normalizada
        [percentualUnico, indices] = unique(percentual);

        anguloUnico = angulo(indices);

        curva = interp1(percentualUnico, anguloUnico, ...
            tempoNormalizado, 'linear', NaN);

        % Armazenar curva na condicao correspondente
        if condicao == 1
            curvasC1(repeticao, :) = curva;
        elseif condicao == 2
            curvasC2(repeticao, :) = curva;
        end

        fprintf('  %s processado.\n', arquivo);

    end

    %% 4. Verificar se existem dados nas duas condicoes

    if isempty(curvasC1) || isempty(curvasC2)
        warning('Faltam dados em uma das condicoes da tarefa %s.', tarefaAtual);
        continue;
    end

    %% 5. Calcular medias e desvios-padrao

    mediaC1 = mean(curvasC1, 1, 'omitnan');
    mediaC2 = mean(curvasC2, 1, 'omitnan');

    dpC1 = std(curvasC1, 0, 1, 'omitnan');
    dpC2 = std(curvasC2, 0, 1, 'omitnan');

    %% 6. Guardar resultados

    resultados.(tarefaAtual).tempo = tempoNormalizado;
    resultados.(tarefaAtual).curvasC1 = curvasC1;
    resultados.(tarefaAtual).curvasC2 = curvasC2;
    resultados.(tarefaAtual).mediaC1 = mediaC1;
    resultados.(tarefaAtual).mediaC2 = mediaC2;
    resultados.(tarefaAtual).dpC1 = dpC1;
    resultados.(tarefaAtual).dpC2 = dpC2;


%% 7. Gerar grafico comparativo com dispersao

figure('Name', titulos{t}, 'Color', 'w');

hold on;
grid on;
box on;

% Cores das condicoes
corC1 = [0.10 0.35 0.85];
corC2 = [0.85 0.20 0.15];

corFaixaC1 = [0.75 0.84 1.00];
corFaixaC2 = [1.00 0.79 0.73];

% Faixas de desvio-padrao (media +/- 1 DP)
fill([tempoNormalizado fliplr(tempoNormalizado)], ...
     [mediaC1 + dpC1 fliplr(mediaC1 - dpC1)], ...
     corFaixaC1, ...
     'FaceAlpha', 0.45, ...
     'EdgeColor', 'none', ...
     'HandleVisibility', 'off');

fill([tempoNormalizado fliplr(tempoNormalizado)], ...
     [mediaC2 + dpC2 fliplr(mediaC2 - dpC2)], ...
     corFaixaC2, ...
     'FaceAlpha', 0.45, ...
     'EdgeColor', 'none', ...
     'HandleVisibility', 'off');

% Curvas individuais C1
for r = 1:size(curvasC1, 1)

    plot(tempoNormalizado, curvasC1(r, :), ...
        '--', ...
        'Color', [0.55 0.68 0.90], ...
        'LineWidth', 1, ...
        'HandleVisibility', 'off');

end

% Curvas individuais C2
for r = 1:size(curvasC2, 1)

    plot(tempoNormalizado, curvasC2(r, :), ...
        '--', ...
        'Color', [0.90 0.60 0.53], ...
        'LineWidth', 1, ...
        'HandleVisibility', 'off');

end

% Curvas medias
hMediaC1 = plot(tempoNormalizado, mediaC1, ...
    '-', 'Color', corC1, 'LineWidth', 2.5);

hMediaC2 = plot(tempoNormalizado, mediaC2, ...
    '-', 'Color', corC2, 'LineWidth', 2.5);

% Handles ficticios para organizar a legenda
hRepC1 = plot(NaN, NaN, '--', ...
    'Color', [0.55 0.68 0.90], 'LineWidth', 1.5);

hRepC2 = plot(NaN, NaN, '--', ...
    'Color', [0.90 0.60 0.53], 'LineWidth', 1.5);

hFaixaC1 = patch(NaN, NaN, corFaixaC1, ...
    'FaceAlpha', 0.45, 'EdgeColor', 'none');

hFaixaC2 = patch(NaN, NaN, corFaixaC2, ...
    'FaceAlpha', 0.45, 'EdgeColor', 'none');

xlabel('Tempo normalizado (% da tarefa)');
ylabel(rotulosY{t});

title(titulos{t});

legend([hRepC1, hMediaC1, hFaixaC1, ...
        hRepC2, hMediaC2, hFaixaC2], ...
       {'C1 - Repeticoes', ...
        'C1 - Media', ...
        'C1 - Media +/- 1 DP', ...
        'C2 - Repeticoes', ...
        'C2 - Media', ...
        'C2 - Media +/- 1 DP'}, ...
       'Location', 'best');

xlim([0 100]);

hold off;

    %% 8. Mostrar resumo no console

    fprintf('\n===== %s =====\n', tarefaAtual);

    fprintf('C1: %d repeticoes\n', size(curvasC1, 1));
    fprintf('C2: %d repeticoes\n', size(curvasC2, 1));

    fprintf('Media angular geral C1: %.2f graus\n', ...
        mean(mediaC1, 'omitnan'));

    fprintf('Media angular geral C2: %.2f graus\n', ...
        mean(mediaC2, 'omitnan'));

end


%% 9. Gerar tabelas finais

% Tabela com os resultados de cada repeticao
tabelaIndividual = table( ...
    arquivosTabela, ...
    tarefasTabela, ...
    condicoesTabela, ...
    repeticoesTabela, ...
    minimosTabela, ...
    maximosTabela, ...
    amplitudesTabela, ...
    mediasTabela, ...
    'VariableNames', { ...
        'Arquivo', ...
        'Tarefa', ...
        'Condicao', ...
        'Repeticao', ...
        'Minimo_graus', ...
        'Maximo_graus', ...
        'Amplitude_graus', ...
        'Media_graus'});

disp('===== RESULTADOS INDIVIDUAIS =====');
disp(tabelaIndividual);

% Resumo por tarefa e condicao
tarefasResumo = strings(0,1);
condicoesResumo = strings(0,1);
numeroRepeticoes = zeros(0,1);

mediaAmplitude = zeros(0,1);
dpAmplitude = zeros(0,1);

mediaAngular = zeros(0,1);
dpAngular = zeros(0,1);

for t = 1:numel(tarefas)

    for c = 1:2

        tarefaAtual = string(tarefas{t});
        condicaoAtual = "C" + string(c);

        indices = tarefasTabela == tarefaAtual & ...
                  condicoesTabela == condicaoAtual;

        if ~any(indices)
            continue;
        end

        amplitudes = amplitudesTabela(indices);
        medias = mediasTabela(indices);

        tarefasResumo(end+1,1) = tarefaAtual;
        condicoesResumo(end+1,1) = condicaoAtual;

        numeroRepeticoes(end+1,1) = sum(indices);

        mediaAmplitude(end+1,1) = mean(amplitudes);
        dpAmplitude(end+1,1) = std(amplitudes);

        mediaAngular(end+1,1) = mean(medias);
        dpAngular(end+1,1) = std(medias);

    end

end

tabelaResumo = table( ...
    tarefasResumo, ...
    condicoesResumo, ...
    numeroRepeticoes, ...
    mediaAmplitude, ...
    dpAmplitude, ...
    mediaAngular, ...
    dpAngular, ...
    'VariableNames', { ...
        'Tarefa', ...
        'Condicao', ...
        'N', ...
        'Media_Amplitude_graus', ...
        'DP_Amplitude_graus', ...
        'Media_Angular_graus', ...
        'DP_Media_Angular_graus'});

disp('===== RESUMO POR TAREFA E CONDICAO =====');
disp(tabelaResumo);

% Salvar arquivos
save('resultados_graficos_comparativos.mat', ...
    'resultados', 'tabelaIndividual', 'tabelaResumo');

writetable(tabelaIndividual, ...
    'resultados_individuais.csv');

writetable(tabelaResumo, ...
    'resumo_condicoes.csv');

fprintf('\nProcessamento concluido.\n');
fprintf('Tabelas e graficos gerados com sucesso.\n');

%% FUNCOES AUXILIARES

function angulo = calcularAnguloTarefa(marcadores, tarefa)

    if strcmp(tarefa, 'T6')

        quadril = localizarMarcador(marcadores, {'quadril'});
        joelho = localizarMarcador(marcadores, {'joelho'});
        tornozelo = localizarMarcador(marcadores, ...
            {'tornozeloesq', 'tornozeloe'});

        angulo = calcularAngulo( ...
            quadril.xFiltrado, quadril.yFiltrado, ...
            joelho.xFiltrado, joelho.yFiltrado, ...
            tornozelo.xFiltrado, tornozelo.yFiltrado, ...
            'externo');

    elseif strcmp(tarefa, 'TP1')

        joelho = localizarMarcador(marcadores, {'joelhoe'});
        tornozelo = localizarMarcador(marcadores, {'tornozeloe'});
        pontaPe = localizarMarcador(marcadores, ...
            {'ponta_do_pe_e', 'ponto_do_pe_e'});

        angulo = calcularAngulo( ...
            joelho.xFiltrado, joelho.yFiltrado, ...
            tornozelo.xFiltrado, tornozelo.yFiltrado, ...
            pontaPe.xFiltrado, pontaPe.yFiltrado, ...
            'externo');

    elseif strcmp(tarefa, 'TP2')

        quadril = localizarMarcador(marcadores, {'quadril'});
        ombro = localizarMarcador(marcadores, {'ombro'});
        cotovelo = localizarMarcador(marcadores, {'cotovelo'});

        angulo = calcularAngulo( ...
            quadril.xFiltrado, quadril.yFiltrado, ...
            ombro.xFiltrado, ombro.yFiltrado, ...
            cotovelo.xFiltrado, cotovelo.yFiltrado, ...
            'interno');

    else
        error('Tarefa desconhecida: %s', tarefa);
    end

end


function angulo = calcularAngulo(x1, y1, x2, y2, x3, y3, tipo)

    % Vetores com origem no ponto central (ponto 2)
    v1 = [x1(:) - x2(:), y1(:) - y2(:)];
    v2 = [x3(:) - x2(:), y3(:) - y2(:)];

    produtoEscalar = sum(v1 .* v2, 2);

    norma1 = sqrt(sum(v1.^2, 2));
    norma2 = sqrt(sum(v2.^2, 2));

    denominador = norma1 .* norma2;

    cosseno = produtoEscalar ./ denominador;

    cosseno = max(-1, min(1, cosseno));

    anguloInterno = acosd(cosseno);

    if strcmp(tipo, 'externo')
        angulo = 180 - anguloInterno;
    else
        angulo = anguloInterno;
    end

    angulo(denominador == 0) = NaN;

end


function marcador = localizarMarcador(marcadores, termos)

    campos = fieldnames(marcadores);

    termosNormalizados = cell(size(termos));

    for j = 1:numel(termos)
        termo = lower(string(termos{j}));
        termo = regexprep(termo, '[^a-z0-9]', '');
        termosNormalizados{j} = char(termo);
    end

    for i = 1:numel(campos)

        candidato = marcadores.(campos{i});

        nome = lower(string(candidato.nomeOriginal));
        nome = regexprep(nome, '[^a-z0-9]', '');

        for j = 1:numel(termosNormalizados)

            if contains(nome, termosNormalizados{j})
                marcador = candidato;
                return;
            end

        end

    end

    error('Marcador nao encontrado. Termos procurados: %s', ...
        strjoin(termosNormalizados, ', '));

end
