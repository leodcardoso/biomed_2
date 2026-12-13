
%% CALCULO DO ANGULO DE FLEXAO DO JOELHO - T6
clear; clc; close all;

%% 1. Carregar dados processados
[arquivo, pasta] = uigetfile( ...
    'dados_processados_com_marcadores_unicos.mat', ...
    'Selecione os dados processados');

if isequal(arquivo, 0)
    error('Nenhum arquivo selecionado.');
end

load(fullfile(pasta, arquivo), 'dados');

%% 2. Selecionar repeticao
nomesArquivos = {dados.arquivo};

[indice, confirmado] = listdlg( ...
    'PromptString', 'Selecione uma repeticao do T6:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesArquivos);

if ~confirmado
    error('Nenhuma repeticao selecionada.');
end

ensaio = dados(indice);
marcadores = ensaio.marcadoresUnicos;

%% 3. Listar marcadores disponiveis
nomesCampos = fieldnames(marcadores);
nomesExibicao = cell(size(nomesCampos));

for i = 1:length(nomesCampos)
    nomesExibicao{i} = marcadores.(nomesCampos{i}).nomeOriginal;
end

%% 4. Selecionar os tres pontos anatomicos
disp('Selecione os marcadores na ordem solicitada.');

[indiceQuadril, ok] = listdlg( ...
    'PromptString', 'Selecione o marcador do QUADRIL:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesExibicao);

if ~ok
    error('Selecao cancelada.');
end

[indiceJoelho, ok] = listdlg( ...
    'PromptString', 'Selecione o marcador do JOELHO:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesExibicao);

if ~ok
    error('Selecao cancelada.');
end

[indiceTornozelo, ok] = listdlg( ...
    'PromptString', 'Selecione o marcador do TORNOZELO:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesExibicao);

if ~ok
    error('Selecao cancelada.');
end

quadril = marcadores.(nomesCampos{indiceQuadril});
joelho = marcadores.(nomesCampos{indiceJoelho});
tornozelo = marcadores.(nomesCampos{indiceTornozelo});

%% 5. Obter coordenadas filtradas
tempo = ensaio.tempo(:);

Qx = quadril.xFiltrado(:);
Qy = quadril.yFiltrado(:);

Jx = joelho.xFiltrado(:);
Jy = joelho.yFiltrado(:);

Tx = tornozelo.xFiltrado(:);
Ty = tornozelo.yFiltrado(:);

if any([length(tempo), length(Qx), length(Qy), ...
        length(Jx), length(Jy), length(Tx), length(Ty)] ~= length(tempo))
    error('As coordenadas possuem tamanhos diferentes.');
end

%% 6. Calcular o angulo de flexao do joelho
% Vetores partindo do joelho:
% u = quadril - joelho
% v = tornozelo - joelho

ux = Qx - Jx;
uy = Qy - Jy;

vx = Tx - Jx;
vy = Ty - Jy;

produtoEscalar = ux .* vx + uy .* vy;

normaU = sqrt(ux.^2 + uy.^2);
normaV = sqrt(vx.^2 + vy.^2);

denominador = normaU .* normaV;

% Evitar divisao por zero
cosAngulo = produtoEscalar ./ denominador;
cosAngulo(denominador < eps) = NaN;

% Evitar erros numericos no acos
cosAngulo = max(-1, min(1, cosAngulo));

anguloInterno = acosd(cosAngulo);

% Flexao: 0 graus corresponde a extensao
anguloJoelho = 180 - anguloInterno;

%% 7. Apresentar informacoes
fprintf('\n===== RESULTADO DO T6 =====\n');
fprintf('Arquivo: %s\n', ensaio.arquivo);

fprintf('Quadril: %s\n', quadril.nomeOriginal);
fprintf('Joelho: %s\n', joelho.nomeOriginal);
fprintf('Tornozelo: %s\n', tornozelo.nomeOriginal);

fprintf('\nAngulo de flexao do joelho:\n');
fprintf('Minimo: %.2f graus\n', min(anguloJoelho, [], 'omitnan'));
fprintf('Maximo: %.2f graus\n', max(anguloJoelho, [], 'omitnan'));
fprintf('Amplitude: %.2f graus\n', ...
    max(anguloJoelho, [], 'omitnan') - ...
    min(anguloJoelho, [], 'omitnan'));

%% 8. Plotar angulo ao longo do tempo
figure('Name', 'Angulo do Joelho - T6');

plot(tempo, anguloJoelho, 'b', 'LineWidth', 1.5);

xlabel('Tempo (s)');
ylabel('Angulo de flexao (graus)');
title(['Angulo do Joelho - ', ensaio.arquivo]);

grid on;
xlim([tempo(1), tempo(end)]);

