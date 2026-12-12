
clear; clc; close all;

%% CONFIGURACOES
pastaDados = uigetdir(pwd, 'Selecione a pasta com os arquivos CSV');

if isequal(pastaDados, 0)
    error('Nenhuma pasta selecionada.');
end

frequenciaCorte = 6;  % Hz
ordemFiltro = 2;

%% LOCALIZAR ARQUIVOS
arquivos = dir(fullfile(pastaDados, '*.csv'));

if isempty(arquivos)
    error('Nenhum arquivo CSV encontrado na pasta.');
end

% Ordenar nomes
[~, ordem] = sort({arquivos.name});
arquivos = arquivos(ordem);

dados = struct([]);
fprintf('\n===== PROCESSAMENTO DOS ARQUIVOS =====\n');

%% PROCESSAR CADA ARQUIVO
for k = 1:length(arquivos)

    nomeArquivo = arquivos(k).name;
    caminhoArquivo = fullfile(pastaDados, nomeArquivo);

    fprintf('\nArquivo: %s\n', nomeArquivo);

    %% IDENTIFICAR TAREFA, CONDICAO E REPETICAO
    tokens = regexp(nomeArquivo, ...
        '^(T6|TP1|TP2)_C([12])_R([123])\.csv$', ...
        'tokens', 'once', 'ignorecase');

    if isempty(tokens)
        warning('Nome fora do padrao esperado: %s', nomeArquivo);
        continue;
    end

    tarefa = upper(tokens{1});
    condicao = str2double(tokens{2});
    repeticao = str2double(tokens{3});

    %% IMPORTAR DADOS
    % readcell preserva os nomes originais das colunas.
    bruto = readcell(caminhoArquivo, 'Delimiter', ';');

    cabecalhos = string(bruto(1, :));

    fprintf('\n===== DIAGNOSTICO DOS CABECALHOS =====\n');

for j = 1:length(cabecalhos)
    fprintf('%d | [%s]\n', j, cabecalhos(j));
end

fprintf('\n===== COLUNAS TERMINADAS EM _X =====\n');

nomesColunas = strip(cabecalhos);

for j = 1:length(nomesColunas)
    if endsWith(nomesColunas(j), "_X", 'IgnoreCase', true)
        fprintf('Encontrada: [%s]\n', nomesColunas(j));
    end
end
    
    quantidadeLinhas = size(bruto, 1) - 1;
    quantidadeColunas = size(bruto, 2);

    matriz = nan(quantidadeLinhas, quantidadeColunas);

    % Converter os valores para numeros.
    % Tambem trata numeros armazenados com virgula decimal.
    for j = 1:quantidadeColunas

        coluna = bruto(2:end, j);

        for i = 1:quantidadeLinhas

            valor = coluna{i};

            if isnumeric(valor)
                matriz(i,j) = valor;

            elseif ischar(valor) || isstring(valor)
                texto = strrep(string(valor), ',', '.');
                matriz(i,j) = str2double(texto);
            end
        end
    end

    %% IDENTIFICAR TEMPO
    indiceTempo = find(strcmpi(strtrim(cabecalhos), 'Time'), 1);

    if isempty(indiceTempo)
        error('Coluna Time nao encontrada em %s.', nomeArquivo);
    end

    tempo = matriz(:, indiceTempo);

    % Remover linhas sem tempo valido
    linhasValidas = isfinite(tempo);
    tempo = tempo(linhasValidas);
    matriz = matriz(linhasValidas, :);

    % Garantir tempo crescente
    if any(diff(tempo) <= 0)
        error('Tempo nao crescente ou repetido em %s.', nomeArquivo);
    end

    %% FREQUENCIA DE AMOSTRAGEM
    dt = median(diff(tempo));
    fs = 1 / dt;

    % Frequencia de Nyquist
    nyquist = fs / 2;

    fc = frequenciaCorte;

    if fc >= nyquist
        fc = 0.8 * nyquist;
        warning(['Corte ajustado para %.2f Hz em %s ', ...
                 'porque a frequencia de Nyquist e %.2f Hz.'], ...
                 fc, nomeArquivo, nyquist);
    end

    %% PROJETAR FILTRO BUTTERWORTH
    [b, a] = butter(ordemFiltro, fc / nyquist, 'low');

    %% INICIALIZAR ESTRUTURA
    dados(k).arquivo = nomeArquivo;
    dados(k).tarefa = tarefa;
    dados(k).condicao = condicao;
    dados(k).repeticao = repeticao;
    dados(k).tempo = tempo;
    dados(k).fs = fs;
    dados(k).fc = fc;
    dados(k).marcadores = struct();

    %% IDENTIFICAR TODOS OS MARCADORES

%% IDENTIFICAR TODOS OS MARCADORES
nomesColunas = strip(string(cabecalhos));

% Localizar colunas X (os cabecalhos terminam em /X)
indicesX = find(endsWith(nomesColunas, "/X", 'IgnoreCase', true));

% Inicializar estrutura dos marcadores
dados(k).marcadores = struct();

for i = 1:length(indicesX)

    j = indicesX(i);
    nomeX = nomesColunas(j);

    % Nome do marcador, removendo apenas /X
    nomeMarcador = extractBefore(nomeX, strlength(nomeX) - 1);

    % Encontrar coluna Y correspondente
    nomeY = nomeMarcador + "/Y";

    indiceY = find(strcmpi(nomesColunas, nomeY), 1);

    if isempty(indiceY)
        warning('Coluna Y nao encontrada para %s em %s.', ...
            nomeX, nomeArquivo);
        continue;
    end

    % Criar nome valido para campo da estrutura
    campo = matlab.lang.makeValidName(char(nomeMarcador));

    % Evitar sobrescrever marcadores
    if isfield(dados(k).marcadores, campo)
        campo = matlab.lang.makeUniqueStrings( ...
            campo, fieldnames(dados(k).marcadores));
    end

    %% COORDENADAS EM METROS
    x = matriz(:,j) / 100;
    y = matriz(:,indiceY) / 100;

    %% INTERPOLAR FALTANTES
    x = preencherFaltantes(x, tempo);
    y = preencherFaltantes(y, tempo);

    %% FILTRAGEM
    if length(x) > 3 * (max(length(a), length(b)) - 1)

        xFiltrado = filtfilt(b, a, x);
        yFiltrado = filtfilt(b, a, y);

    else
        warning('Poucas amostras para filtrar %s em %s.', ...
            nomeMarcador, nomeArquivo);

        xFiltrado = x;
        yFiltrado = y;
    end

    %% ARMAZENAR
    dados(k).marcadores.(campo).nomeOriginal = char(nomeMarcador);

    dados(k).marcadores.(campo).x = x;
    dados(k).marcadores.(campo).y = y;

    dados(k).marcadores.(campo).xFiltrado = xFiltrado;
    dados(k).marcadores.(campo).yFiltrado = yFiltrado;

end

%% VERIFICACAO DOS MARCADORES
campos = fieldnames(dados(k).marcadores);

fprintf('\nMarcadores identificados: %d\n', length(campos));
fprintf('\nVerificacao dos marcadores:\n');

for m = 1:length(campos)

    marcador = dados(k).marcadores.(campos{m});

    fprintf('%s | X validos: %d | Y validos: %d\n', ...
        marcador.nomeOriginal, ...
        sum(isfinite(marcador.xFiltrado)), ...
        sum(isfinite(marcador.yFiltrado)));

end

    %% RESUMO DO ARQUIVO
    campos = fieldnames(dados(k).marcadores);

    fprintf('  Tarefa: %s | Condicao: %d | Repeticao: %d\n', ...
        tarefa, condicao, repeticao);

    fprintf('  Amostras: %d\n', length(tempo));
    fprintf('  Duracao: %.3f s\n', tempo(end)-tempo(1));
    fprintf('  Frequencia de amostragem: %.2f Hz\n', fs);
    fprintf('  Marcadores identificados: %d\n', length(campos));

    for m = 1:length(campos)
        fprintf('    %s\n', ...
            dados(k).marcadores.(campos{m}).nomeOriginal);
    end
end

%% REMOVER POSICOES VAZIAS
dados = dados(~arrayfun(@isempty, {dados.arquivo}));

%% SALVAR RESULTADOS
save(fullfile(pastaDados, 'dados_processados.mat'), ...
    'dados', 'frequenciaCorte', 'ordemFiltro');

fprintf('\n===== PROCESSAMENTO CONCLUIDO =====\n');
fprintf('Arquivos processados: %d\n', length(dados));
fprintf('Resultado salvo em dados_processados.mat\n');

%% FUNCAO PARA PREENCHER VALORES AUSENTES
function sinal = preencherFaltantes(sinal, tempo)

    sinal = double(sinal(:));

    validos = isfinite(sinal);

    if all(validos)
        return;
    end

    if sum(validos) < 2
        warning('Sinal com menos de dois pontos validos.');
        sinal(:) = NaN;
        return;
    end

    sinal = interp1(tempo(validos), sinal(validos), ...
        tempo, 'linear', 'extrap');
end
