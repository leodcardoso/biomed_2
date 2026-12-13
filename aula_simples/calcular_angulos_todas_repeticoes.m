
clear;
clc;
close all;

%% 1. Carregar dados processados com marcadores unicos

[arquivo, pasta] = uigetfile('*.mat', ...
    'Selecione dados_processados_com_marcadores_unicos.mat');

if isequal(arquivo, 0)
    error('Nenhum arquivo foi selecionado.');
end

load(fullfile(pasta, arquivo), 'dados');

%% 2. Inicializar resultados

resultados = table();

fprintf('\n===== CALCULO DOS ANGULOS =====\n');

%% 3. Percorrer todos os ensaios

for k = 1:numel(dados)

    arquivo = dados(k).arquivo;

    fprintf('\nProcessando: %s\n', arquivo);

    marcadores = dados(k).marcadoresUnicos;
    tempo = dados(k).tempo(:);

    % Identificar a tarefa pelo nome do arquivo
    if startsWith(arquivo, 'T6', 'IgnoreCase', true)

        tarefa = 'T6';

        % Quadril, joelho e tornozelo esquerdo
        quadril = localizarMarcador(marcadores, {'quadril'});
        joelho = localizarMarcador(marcadores, {'joelho'});
        tornozelo = localizarMarcador(marcadores, {'tornozeloesq', 'tornozeloe'});

        % Angulo de flexao do joelho
        angulo = calcularAngulo(            quadril.xFiltrado, quadril.yFiltrado, ...
            joelho.xFiltrado, joelho.yFiltrado, ...
            tornozelo.xFiltrado, tornozelo.yFiltrado, ...
            'externo');

    elseif startsWith(arquivo, 'TP1', 'IgnoreCase', true)

        tarefa = 'TP1';

        % Joelho, tornozelo e ponta do pe esquerdo
        joelho = localizarMarcador(marcadores, {'joelhoe'});
        tornozelo = localizarMarcador(marcadores, {'tornozeloe'});
pontaPe = localizarMarcador(marcadores, ...
    {'ponta_do_pe_e', 'ponto_do_pe_e'});

        % Angulo geometrico no tornozelo
        angulo = calcularAngulo(            joelho.xFiltrado, joelho.yFiltrado, ...
            tornozelo.xFiltrado, tornozelo.yFiltrado, ...
            pontaPe.xFiltrado, pontaPe.yFiltrado, ...
            'externo');

    elseif startsWith(arquivo, 'TP2', 'IgnoreCase', true)

        tarefa = 'TP2';

        % Quadril, ombro e cotovelo esquerdo
        quadril = localizarMarcador(marcadores, {'quadrile'});
        ombro = localizarMarcador(marcadores, {'ombroe'});
        cotovelo = localizarMarcador(marcadores, {'cotoveloe'});

        % Angulo do braco em relacao ao tronco
        angulo = calcularAngulo(            quadril.xFiltrado, quadril.yFiltrado, ...
            ombro.xFiltrado, ombro.yFiltrado, ...
            cotovelo.xFiltrado, cotovelo.yFiltrado, ...
            'interno');

    else
        fprintf('[IGNORADO] Tarefa nao reconhecida.\n');
        continue;
    end

    %% 4. Calcular estatisticas

    angulo = angulo(:);

    valoresValidos = angulo(isfinite(angulo));

    if isempty(valoresValidos)
        fprintf('[ERRO] Nenhum angulo valido calculado.\n');
        continue;
    end

    minimo = min(valoresValidos);
    maximo = max(valoresValidos);
    amplitude = maximo - minimo;
    media = mean(valoresValidos);

    %% 5. Identificar condicao e repeticao pelo nome

    tokens = regexp(arquivo, ...
        'C(\d+)_R(\d+)', 'tokens', 'once');

    if isempty(tokens)
        condicao = NaN;
        repeticao = NaN;
    else
        condicao = str2double(tokens{1});
        repeticao = str2double(tokens{2});
    end

    %% 6. Adicionar a tabela

    novaLinha = table( ...
        string(arquivo), ...
        string(tarefa), ...
        condicao, ...
        repeticao, ...
        minimo, ...
        maximo, ...
        amplitude, ...
        media, ...
        'VariableNames', { ...
        'Arquivo', 'Tarefa', 'Condicao', 'Repeticao', ...
        'Minimo_graus', 'Maximo_graus', ...
        'Amplitude_graus', 'Media_graus'});

    resultados = [resultados; novaLinha];

    fprintf('Minimo: %.2f graus\n', minimo);
    fprintf('Maximo: %.2f graus\n', maximo);
    fprintf('Amplitude: %.2f graus\n', amplitude);
    fprintf('Media: %.2f graus\n', media);

end

%% 7. Exibir e salvar resultados

fprintf('\n===== TABELA FINAL =====\n');
disp(resultados);

writetable(resultados, 'resultados_angulos_todas_repeticoes.csv');

save('resultados_angulos_todas_repeticoes.mat', ...
    'resultados');

fprintf('\nResultados salvos com sucesso.\n');


%% =========================================================
% FUNCOES AUXILIARES
% ==========================================================
function marcador = localizarMarcador(marcadores, termos)

    campos = fieldnames(marcadores);

    % Normalizar os termos procurados
    termosNormalizados = cell(size(termos));

    for j = 1:numel(termos)
        termo = lower(string(termos{j}));
        termo = regexprep(termo, '[^a-z0-9]', '');
        termosNormalizados{j} = char(termo);
    end

    % Procurar nos marcadores disponíveis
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

function angulo = calcularAngulo( ...
    x1, y1, x2, y2, x3, y3, tipo)

    % Garantir vetores coluna
    x1 = x1(:);
    y1 = y1(:);
    x2 = x2(:);
    y2 = y2(:);
    x3 = x3(:);
    y3 = y3(:);

    % Vetores com origem no marcador central
    v1x = x1 - x2;
    v1y = y1 - y2;

    v2x = x3 - x2;
    v2y = y3 - y2;

    produto = v1x .* v2x + v1y .* v2y;

    norma1 = hypot(v1x, v1y);
    norma2 = hypot(v2x, v2y);

    denominador = norma1 .* norma2;

    cosseno = produto ./ denominador;

    % Evitar erros numericos no acosd
    cosseno = max(-1, min(1, cosseno));

    anguloInterno = acosd(cosseno);

    if strcmpi(tipo, 'externo')
        angulo = 180 - anguloInterno;
    else
        angulo = anguloInterno;
    end

    % Remover pontos sem geometria valida
    angulo(denominador == 0 | ~isfinite(denominador)) = NaN;

end
