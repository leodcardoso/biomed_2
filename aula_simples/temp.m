
%% LISTAR MARCADORES UNICOS DE UMA REPETICAO

clear;
clc;

[arquivo, pasta] = uigetfile( ...
    'dados_processados_com_marcadores_unicos.mat');

if isequal(arquivo, 0)
    error('Arquivo nao selecionado.');
end

load(fullfile(pasta, arquivo), 'dados');

nomesArquivos = {dados.arquivo};

[indice, confirmado] = listdlg( ...
    'PromptString', 'Selecione uma repeticao de TP1 ou TP2:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesArquivos, ...
    'ListSize', [350 250]);

if ~confirmado
    error('Nenhuma repeticao selecionada.');
end

marcadores = dados(indice).marcadoresUnicos;
nomes = fieldnames(marcadores);

fprintf('\n====================================\n');
fprintf('ARQUIVO: %s\n', dados(indice).arquivo);
fprintf('TOTAL DE MARCADORES: %d\n', length(nomes));
fprintf('====================================\n');

for i = 1:length(nomes)
    m = marcadores.(nomes{i});
    fprintf('%2d | %s\n', i, m.nomeOriginal);
end
