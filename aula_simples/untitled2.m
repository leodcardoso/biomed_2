
%% VERIFICAR TRAJETORIA HORIZONTAL DO QUADRIL - T6

clear;
clc;
close all;

% Carregar dados
[arquivo, pasta] = uigetfile('*.mat', ...
    'Selecione dados_processados_com_marcadores_unicos.mat');

if isequal(arquivo, 0)
    error('Nenhum arquivo selecionado.');
end

S = load(fullfile(pasta, arquivo));
dados = S.dados;

% Selecionar uma repeticao representativa
indice = find(strcmp({dados.arquivo}, 'T6_C1_R1.csv'), 1);

if isempty(indice)
    error('T6_C1_R1.csv nao foi encontrado.');
end

ensaio = dados(indice);
marcadores = ensaio.marcadoresUnicos;

% Localizar quadril
campos = fieldnames(marcadores);
quadril = [];

for i = 1:numel(campos)

    candidato = marcadores.(campos{i});
    nome = lower(string(candidato.nomeOriginal));
    nome = regexprep(nome, '[^a-z0-9]', '');

    if contains(nome, 'quadril')
        quadril = candidato;
        break;
    end

end

if isempty(quadril)
    error('Marcador do quadril nao encontrado.');
end

% Dados filtrados
tempo = ensaio.tempo(:);
x = quadril.xFiltrado(:);

% Garantir dimensoes compativeis
n = min(numel(tempo), numel(x));
tempo = tempo(1:n);
x = x(1:n);

% Grafico da posicao horizontal
figure('Color', 'w');

plot(tempo, x, 'b', 'LineWidth', 1.5);

grid on;
box on;

xlabel('Tempo (s)');
ylabel('Posicao horizontal X (m)');
title('T6 - Trajetoria horizontal do quadril - C1 R1');

fprintf('Arquivo: %s\n', ensaio.arquivo);
fprintf('Marcador utilizado: %s\n', quadril.nomeOriginal);
fprintf('Deslocamento horizontal: %.4f m\n', max(x)-min(x));
