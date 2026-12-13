
%% TP1 - EXCURSAO HORIZONTAL E VERTICAL DO JOELHO
% C1: Afundo sem carga
% C2: Afundo com mochila
% Movimento completo: inicio, afundo e retorno.
% Marcador: Joelho esquerdo
% Coordenadas filtradas.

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

excursaoVertical = zeros(0,1);
excursaoHorizontal = zeros(0,1);

yMinimo = zeros(0,1);
yMaximo = zeros(0,1);

xMinimo = zeros(0,1);
xMaximo = zeros(0,1);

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

    %% Localizar marcador do joelho

    marcadores = dados(k).marcadoresUnicos;

    joelho = localizarMarcador(marcadores, {'joelhoe'});

    %% Obter coordenadas filtradas

    x = joelho.xFiltrado(:);
    y = joelho.yFiltrado(:);

    % Garantir dimensoes compativeis
    n = min(numel(x), numel(y));

    x = x(1:n);
    y = y(1:n);

    % Remover amostras invalidas
    validos = isfinite(x) & isfinite(y);

    x = x(validos);
    y = y(validos);

    if numel(x) < 2
        warning('Dados insuficientes em %s', arquivo);
        continue;
    end

    %% Calcular excursões

    % Extremos horizontais
    xmin = min(x);
    xmax = max(x);

    % Extremos verticais
    ymin = min(y);
    ymax = max(y);

    % Excursao total em cada eixo
    dx = xmax - xmin;
    dy = ymax - ymin;

    %% Armazenar resultados

    arquivos(end+1,1) = string(arquivo);
    condicoes(end+1,1) = "C" + string(condicao);
    repeticoes(end+1,1) = repeticao;

    excursaoHorizontal(end+1,1) = dx;
    excursaoVertical(end+1,1) = dy;

    xMinimo(end+1,1) = xmin;
    xMaximo(end+1,1) = xmax;

    yMinimo(end+1,1) = ymin;
    yMaximo(end+1,1) = ymax;

    fprintf('Excursao horizontal: %.4f m\n', dx);
    fprintf('Excursao vertical: %.4f m\n', dy);

end

%% 4. Tabela individual

tabelaIndividual = table( ...
    arquivos, condicoes, repeticoes, ...
    excursaoVertical, excursaoHorizontal, ...
    yMinimo, yMaximo, xMinimo, xMaximo, ...
    'VariableNames', { ...
        'Arquivo', ...
        'Condicao', ...
        'Repeticao', ...
        'ExcursaoVertical_m', ...
        'ExcursaoHorizontal_m', ...
        'Ymin_m', ...
        'Ymax_m', ...
        'Xmin_m', ...
        'Xmax_m'});

disp(' ');
disp('===== RESULTADOS INDIVIDUAIS - TP1 =====');
disp(tabelaIndividual);

%% 5. Resumo por condicao

condicoesUnicas = ["C1"; "C2"];

condicaoResumo = strings(0,1);
N = zeros(0,1);

mediaVertical = zeros(0,1);
dpVertical = zeros(0,1);

mediaHorizontal = zeros(0,1);
dpHorizontal = zeros(0,1);

for c = 1:numel(condicoesUnicas)

    indices = condicoes == condicoesUnicas(c);

    if ~any(indices)
        continue;
    end

    valoresVertical = excursaoVertical(indices);
    valoresHorizontal = excursaoHorizontal(indices);

    condicaoResumo(end+1,1) = condicoesUnicas(c);
    N(end+1,1) = sum(indices);

    mediaVertical(end+1,1) = mean(valoresVertical);
    dpVertical(end+1,1) = std(valoresVertical);

    mediaHorizontal(end+1,1) = mean(valoresHorizontal);
    dpHorizontal(end+1,1) = std(valoresHorizontal);

end

tabelaResumo = table( ...
    condicaoResumo, N, ...
    mediaVertical, dpVertical, ...
    mediaHorizontal, dpHorizontal, ...
    'VariableNames', { ...
        'Condicao', ...
        'N', ...
        'Media_ExcursaoVertical_m', ...
        'DP_ExcursaoVertical_m', ...
        'Media_ExcursaoHorizontal_m', ...
        'DP_ExcursaoHorizontal_m'});

disp(' ');
disp('===== RESUMO POR CONDICAO - TP1 =====');
disp(tabelaResumo);

%% 6. Salvar resultados

pastaProjeto = fileparts(fileparts(fileparts(mfilename('fullpath'))));
pastaResultados = fullfile(pastaProjeto, 'resultados', 'analise_TP1');

if ~exist(pastaResultados, 'dir')
    mkdir(pastaResultados);
end

save(fullfile(pastaResultados, 'resultados_excursao_joelho_TP1.mat'), ...
    'tabelaIndividual', 'tabelaResumo');

writetable(tabelaIndividual, fullfile(pastaResultados, ...
    'excursao_individual_TP1.csv'));
writetable(tabelaResumo, fullfile(pastaResultados, ...
    'resumo_excursao_TP1.csv'));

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
