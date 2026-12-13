
%% METRICAS DE OSCILACAO HORIZONTAL - T6
% Marcador utilizado: Quadril
% Condicoes:
% C1 - Equilibrio sem perturbacao
% C2 - Equilibrio com perturbacao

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

deslocamentoX = zeros(0,1);
rmsX = zeros(0,1);

%% 3. Processar as seis repeticoes

for k = 1:numel(dados)

    arquivo = dados(k).arquivo;

    if ~startsWith(arquivo, 'T6', 'IgnoreCase', true)
        continue;
    end

    fprintf('\nProcessando: %s\n', arquivo);

    % Identificar condicao e repeticao
    tokens = regexp(arquivo, ...
        'T6_C([12])_R([123])', 'tokens', 'once');

    if isempty(tokens)
        warning('Nome de arquivo fora do padrao: %s', arquivo);
        continue;
    end

    condicao = str2double(tokens{1});
    repeticao = str2double(tokens{2});

    % Localizar marcador do quadril
    marcadores = dados(k).marcadoresUnicos;

    quadril = localizarMarcador(marcadores, {'quadril'});

    % Obter tempo e coordenada horizontal filtrada
    tempo = dados(k).tempo(:);
    x = quadril.xFiltrado(:);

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

    %% 4. Calcular metricas

    % Deslocamento horizontal total
    dx = max(x) - min(x);

    % RMS da oscilacao em torno da posicao media
    rms = sqrt(mean((x - mean(x)).^2));

    %% 5. Armazenar resultados

    arquivos(end+1,1) = string(arquivo);

    condicoes(end+1,1) = "C" + string(condicao);

    repeticoes(end+1,1) = repeticao;

    deslocamentoX(end+1,1) = dx;

    rmsX(end+1,1) = rms;

    fprintf('Deslocamento horizontal: %.4f m\n', dx);
    fprintf('RMS horizontal: %.4f m\n', rms);

end

%% 6. Tabela individual

tabelaIndividual = table( ...
    arquivos, condicoes, repeticoes, ...
    deslocamentoX, rmsX, ...
    'VariableNames', { ...
        'Arquivo', ...
        'Condicao', ...
        'Repeticao', ...
        'DeslocamentoX_m', ...
        'RMS_X_m'});

disp(' ');
disp('===== RESULTADOS INDIVIDUAIS - T6 =====');
disp(tabelaIndividual);

%% 7. Resumo por condicao

condicoesUnicas = ["C1"; "C2"];

condicaoResumo = strings(0,1);
numeroRepeticoes = zeros(0,1);

mediaDeslocamento = zeros(0,1);
dpDeslocamento = zeros(0,1);

mediaRMS = zeros(0,1);
dpRMS = zeros(0,1);

for c = 1:numel(condicoesUnicas)

    indices = condicoes == condicoesUnicas(c);

    if ~any(indices)
        continue;
    end

    valoresDx = deslocamentoX(indices);
    valoresRMS = rmsX(indices);

    condicaoResumo(end+1,1) = condicoesUnicas(c);

    numeroRepeticoes(end+1,1) = sum(indices);

    mediaDeslocamento(end+1,1) = mean(valoresDx);
    dpDeslocamento(end+1,1) = std(valoresDx);

    mediaRMS(end+1,1) = mean(valoresRMS);
    dpRMS(end+1,1) = std(valoresRMS);

end

tabelaResumo = table( ...
    condicaoResumo, numeroRepeticoes, ...
    mediaDeslocamento, dpDeslocamento, ...
    mediaRMS, dpRMS, ...
    'VariableNames', { ...
        'Condicao', ...
        'N', ...
        'Media_DeslocamentoX_m', ...
        'DP_DeslocamentoX_m', ...
        'Media_RMS_X_m', ...
        'DP_RMS_X_m'});

disp(' ');
disp('===== RESUMO POR CONDICAO - T6 =====');
disp(tabelaResumo);

%% 8. Salvar resultados

pastaProjeto = fileparts(fileparts(fileparts(mfilename('fullpath'))));
pastaResultados = fullfile(pastaProjeto, 'resultados', 'analise_T6');

if ~exist(pastaResultados, 'dir')
    mkdir(pastaResultados);
end

save(fullfile(pastaResultados, 'resultados_metricas_T6.mat'), ...
    'tabelaIndividual', 'tabelaResumo');

writetable(tabelaIndividual, fullfile(pastaResultados, ...
    'metricas_individuais_T6.csv'));
writetable(tabelaResumo, fullfile(pastaResultados, ...
    'resumo_metricas_T6.csv'));

fprintf('\nMetricas da T6 calculadas e salvas.\n');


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
