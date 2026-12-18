
% =========================================================
% INSPECAO DE CSV - MODULO 2 BIOMECANICA
% =========================================================

clear; clc; close all;

%% 1. CONFIGURACAO

pastaDados = '../exportados';

% ESCOLHA O ARQUIVO PELO NOME:
nomeArquivo = 'TP2_C2_R3.csv';

caminhoArquivo = fullfile(pastaDados, nomeArquivo);

%% 2. LEITURA DOS DADOS

% Ler os cabecalhos
opcoes = detectImportOptions(caminhoArquivo, ...
    'Delimiter', ';', ...
    'DecimalSeparator', ',');

% Importar os dados
dadosTabela = readtable(caminhoArquivo, opcoes);

%% 3. INFORMACOES GERAIS

fprintf('\n====================================\n');
fprintf('       INSPECAO DO ARQUIVO CSV\n');
fprintf('====================================\n');

fprintf('\nArquivo: %s\n', nomeArquivo);
fprintf('Numero de linhas: %d\n', height(dadosTabela));
fprintf('Numero de colunas: %d\n', width(dadosTabela));

%% 4. LISTAR TODAS AS COLUNAS

nomesColunas = dadosTabela.Properties.VariableNames;

fprintf('\n========== COLUNAS DO CSV ==========\n');

for i = 1:length(nomesColunas)

    fprintf('%3d | %-30s\n', i, nomesColunas{i});

end

%% 5. MOSTRAR AMOSTRA DOS DADOS

fprintf('\n========== PRIMEIRAS 5 LINHAS ==========\n');

disp(dadosTabela(1:min(5,height(dadosTabela)), :));

%% 6. GERAR TABELA DE IDENTIFICACAO

numeroColunas = width(dadosTabela);

colunaInfo = table( ...
    (1:numeroColunas)', ...
    string(nomesColunas)', ...
    'VariableNames', {'NumeroColuna', 'NomeColuna'});

fprintf('\n========== TABELA DE COLUNAS ==========\n');

disp(colunaInfo);

%% 7. EXPORTAR RESULTADO PARA TXT

arquivoSaida = fullfile(pastaDados, ...
    [erase(nomeArquivo,'.csv'), '_inspecao.txt']);

fid = fopen(arquivoSaida, 'w');

fprintf(fid, 'ARQUIVO: %s\n', nomeArquivo);
fprintf(fid, 'LINHAS: %d\n', height(dadosTabela));
fprintf(fid, 'COLUNAS: %d\n\n', numeroColunas);

for i = 1:numeroColunas

    fprintf(fid, '%3d | %s\n', ...
        i, nomesColunas{i});

end

fclose(fid);

fprintf('\n====================================\n');
fprintf('Inspecao concluida!\n');
fprintf('Resultado salvo em:\n%s\n', arquivoSaida);
fprintf('====================================\n');
