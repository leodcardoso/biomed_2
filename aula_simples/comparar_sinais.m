
%% COMPARACAO ENTRE SINAIS ORIGINAIS E FILTRADOS

clear;
clc;
close all;

%% 1. CARREGAR DADOS

[arquivo, pasta] = uigetfile( ...
    'dados_processados_com_marcadores_unicos.mat', ...
    'Selecione os dados processados');

if isequal(arquivo, 0)
    error('Nenhum arquivo selecionado.');
end

load(fullfile(pasta, arquivo), 'dados');

%% 2. SELECIONAR REPETICAO

nomesArquivos = {dados.arquivo};

[indice, confirmado] = listdlg( ...
    'PromptString', 'Selecione uma repeticao:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesArquivos, ...
    'ListSize', [350 250]);

if ~confirmado
    error('Nenhuma repeticao selecionada.');
end

ensaio = dados(indice);

%% 3. SELECIONAR MARCADOR

marcadores = ensaio.marcadoresUnicos;
nomesCampos = fieldnames(marcadores);

nomesExibicao = cell(size(nomesCampos));

for i = 1:length(nomesCampos)
    nomesExibicao{i} = marcadores.(nomesCampos{i}).nomeOriginal;
end

[indiceMarcador, confirmado] = listdlg( ...
    'PromptString', 'Selecione um marcador:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesExibicao, ...
    'ListSize', [350 300]);

if ~confirmado
    error('Nenhum marcador selecionado.');
end

marcador = marcadores.(nomesCampos{indiceMarcador});

%% 4. EXTRAIR SINAIS

tempo = ensaio.tempo(:);

xOriginal = marcador.x(:);
yOriginal = marcador.y(:);

xFiltrado = marcador.xFiltrado(:);
yFiltrado = marcador.yFiltrado(:);

%% 5. VERIFICAR DIMENSOES

if length(tempo) ~= length(xOriginal) || ...
   length(tempo) ~= length(yOriginal) || ...
   length(tempo) ~= length(xFiltrado) || ...
   length(tempo) ~= length(yFiltrado)

    error('Os sinais possuem tamanhos diferentes do vetor de tempo.');
end

%% 6. COMPARAR COORDENADA X

figure('Color', 'w', ...
    'Name', 'Comparacao - Coordenada X');

plot(tempo, xOriginal, ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 1);

hold on;

plot(tempo, xFiltrado, ...
    'b', 'LineWidth', 1.5);

grid on;

xlabel('Tempo (s)');
ylabel('Posicao X (m)');

title(['Coordenada X - ' marcador.nomeOriginal], ...
    'Interpreter', 'none');

legend('Original', 'Filtrado');

%% 7. COMPARAR COORDENADA Y

figure('Color', 'w', ...
    'Name', 'Comparacao - Coordenada Y');

plot(tempo, yOriginal, ...
    'Color', [0.65 0.65 0.65], ...
    'LineWidth', 1);

hold on;

plot(tempo, yFiltrado, ...
    'r', 'LineWidth', 1.5);

grid on;

xlabel('Tempo (s)');
ylabel('Posicao Y (m)');

title(['Coordenada Y - ' marcador.nomeOriginal], ...
    'Interpreter', 'none');

legend('Original', 'Filtrado');

%% 8. INFORMACOES DO ENSAIO

fprintf('\n====================================\n');
fprintf('COMPARACAO DOS SINAIS\n');
fprintf('====================================\n');

fprintf('Arquivo: %s\n', ensaio.arquivo);
fprintf('Marcador: %s\n', marcador.nomeOriginal);
fprintf('Amostras: %d\n', length(tempo));

fprintf('\nComparacao concluida.\n');
