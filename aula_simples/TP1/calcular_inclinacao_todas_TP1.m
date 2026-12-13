
%% CALCULO DA INCLINACAO DA PERNA - TODAS AS REPETICOES TP1
% C1: Afundo sem carga
% C2: Afundo com carga
% Marcadores: joelho esquerdo e tornozelo esquerdo
% Angulo medido em relacao a vertical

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

%% 2. Inicializar resultados

arquivos = strings(0,1);
condicoes = strings(0,1);
repeticoes = zeros(0,1);

anguloMinimo = zeros(0,1);
anguloMaximo = zeros(0,1);
amplitudeAngular = zeros(0,1);

%% 3. Processar todas as repeticoes TP1

for k = 1:numel(dados)

    arquivo = dados(k).arquivo;

    if ~startsWith(arquivo, 'TP1', 'IgnoreCase', true)
        continue;
    end

    fprintf('\nProcessando: %s\n', arquivo);

    % Identificar condicao e repeticao
    tokens = regexp(arquivo, ...
        'TP1_C([12])_R([123])', 'tokens', 'once');

    if isempty(tokens)
        warning('Nome de arquivo fora do padrao: %s', arquivo);
        continue;
    end

    condicao = str2double(tokens{1});
    repeticao = str2double(tokens{2});

    % Localizar marcadores
    marcadores = dados(k).marcadoresUnicos;

    joelho = localizarMarcador(marcadores, {'joelhoe'});
    tornozelo = localizarMarcador(marcadores, {'tornozeloe'});

    % Coordenadas filtradas
    xJoelho = joelho.xFiltrado(:);
    yJoelho = joelho.yFiltrado(:);

    xTornozelo = tornozelo.xFiltrado(:);
    yTornozelo = tornozelo.yFiltrado(:);

    % Garantir dimensoes compativeis
    n = min([numel(xJoelho), numel(yJoelho), ...
        numel(xTornozelo), numel(yTornozelo)]);

    xJoelho = xJoelho(1:n);
    yJoelho = yJoelho(1:n);

    xTornozelo = xTornozelo(1:n);
    yTornozelo = yTornozelo(1:n);

    % Remover amostras invalidas
    validos = isfinite(xJoelho) & isfinite(yJoelho) & ...
        isfinite(xTornozelo) & isfinite(yTornozelo);

    xJoelho = xJoelho(validos);
    yJoelho = yJoelho(validos);

    xTornozelo = xTornozelo(validos);
    yTornozelo = yTornozelo(validos);

    if numel(xJoelho) < 2
        warning('Dados insuficientes em %s', arquivo);
        continue;
    end

    %% Calcular inclinacao em relacao a vertical

    dx = xJoelho - xTornozelo;
    dy = yJoelho - yTornozelo;

    angulo = atan2d(abs(dx), abs(dy));

    %% Calcular metricas

    minimo = min(angulo);
    maximo = max(angulo);
    amplitude = maximo - minimo;

    %% Armazenar resultados

    arquivos(end+1,1) = string(arquivo);
    condicoes(end+1,1) = "C" + string(condicao);
    repeticoes(end+1,1) = repeticao;

    anguloMinimo(end+1,1) = minimo;
    anguloMaximo(end+1,1) = maximo;
    amplitudeAngular(end+1,1) = amplitude;

    fprintf('Minimo: %.2f graus\n', minimo);
    fprintf('Maximo: %.2f graus\n', maximo);
    fprintf('Amplitude: %.2f graus\n', amplitude);

end

%% 4. Tabela individual

tabelaIndividual = table( ...
    arquivos, condicoes, repeticoes, ...
    anguloMinimo, anguloMaximo, amplitudeAngular, ...
    'VariableNames', { ...
        'Arquivo', 'Condicao', 'Repeticao', ...
        'Minimo_graus', 'Maximo_graus', 'Amplitude_graus'});

disp(' ');
disp('===== RESULTADOS INDIVIDUAIS - TP1 =====');
disp(tabelaIndividual);

%% 5. Resumo por condicao

condicoesUnicas = ["C1"; "C2"];

condicaoResumo = strings(0,1);
N = zeros(0,1);

mediaMaximo = zeros(0,1);
dpMaximo = zeros(0,1);

mediaAmplitude = zeros(0,1);
dpAmplitude = zeros(0,1);

for c = 1:numel(condicoesUnicas)

    indices = condicoes == condicoesUnicas(c);

    if ~any(indices)
        continue;
    end

    valoresMaximo = anguloMaximo(indices);
    valoresAmplitude = amplitudeAngular(indices);

    condicaoResumo(end+1,1) = condicoesUnicas(c);
    N(end+1,1) = sum(indices);

    mediaMaximo(end+1,1) = mean(valoresMaximo);
    dpMaximo(end+1,1) = std(valoresMaximo);

    mediaAmplitude(end+1,1) = mean(valoresAmplitude);
    dpAmplitude(end+1,1) = std(valoresAmplitude);

end

tabelaResumo = table( ...
    condicaoResumo, N, ...
    mediaMaximo, dpMaximo, ...
    mediaAmplitude, dpAmplitude, ...
    'VariableNames', { ...
        'Condicao', 'N', ...
        'Media_Maximo_graus', 'DP_Maximo_graus', ...
        'Media_Amplitude_graus', 'DP_Amplitude_graus'});

disp(' ');
disp('===== RESUMO POR CONDICAO - TP1 =====');
disp(tabelaResumo);

%% 6. Salvar resultados

pastaProjeto = fileparts(fileparts(fileparts(mfilename('fullpath'))));
pastaResultados = fullfile(pastaProjeto, 'resultados', 'analise_TP1');

if ~exist(pastaResultados, 'dir')
    mkdir(pastaResultados);
end

save(fullfile(pastaResultados, 'resultados_inclinacao_TP1.mat'), ...
    'tabelaIndividual', 'tabelaResumo');

writetable(tabelaIndividual, fullfile(pastaResultados, ...
    'metricas_individuais_TP1.csv'));
writetable(tabelaResumo, fullfile(pastaResultados, ...
    'resumo_metricas_TP1.csv'));

fprintf('\nResultados da TP1 salvos com sucesso.\n');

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
