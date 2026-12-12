
%% VISUALIZAR BONECO DE PALITO - T6
clear;
clc;
close all;

%% 1. CARREGAR DADOS COM MARCADORES UNICOS

[arquivo, pasta] = uigetfile('dados_processados_com_marcadores_unicos.mat', ...
    'Selecione os dados processados com marcadores unicos');

if isequal(arquivo, 0)
    error('Arquivo nao selecionado.');
end

load(fullfile(pasta, arquivo), 'dados');

%% 2. SELECIONAR REPETICAO

if isfield(dados, 'arquivo')
    nomesArquivos = {dados.arquivo};
else
    nomesArquivos = {dados.arquivo};
end

[indice, confirmado] = listdlg( ...
    'PromptString', 'Selecione a repeticao:', ...
    'SelectionMode', 'single', ...
    'ListString', nomesArquivos, ...
    'ListSize', [350 250]);

if ~confirmado
    return;
end

ensaio = dados(indice);

tempo = ensaio.tempo;
marcadores = ensaio.marcadoresUnicos;
nomesMarcadores = fieldnames(marcadores);

%% 3. IDENTIFICAR MARCADORES

arquivoAtual = upper(nomesArquivos{indice});

cabeca    = buscarMarcador(marcadores, 'cabeca');
ombro     = buscarMarcador(marcadores, 'ombro');
cotovelo  = buscarMarcador(marcadores, 'cotovelo');
pulso     = buscarMarcador(marcadores, 'pulso');
quadril   = buscarMarcador(marcadores, 'quadril');

if contains(arquivoAtual, 'TP1')

    joelho = buscarMarcador(marcadores, 'joelho_E');
    tornozelo = buscarMarcador(marcadores, 'tornozelo_E');
    calcanhar = buscarMarcador(marcadores, 'calcanhar_e');
    pontaPe = buscarMarcador(marcadores, 'ponta_do_pe_E');

elseif contains(arquivo, 'TP2')

    fprintf('\nTarefa identificada: TP2 - ELEVACAO DO BRACO\n');

    % Conexoes dos segmentos corporais

    conexoes = {
        cabeca, ombro;
        ombro, quadril;
        ombro, cotovelo;
        cotovelo, pulso
    };

    nomes = {
        'Cabeca - Ombro';
        'Ombro - Quadril';
        'Ombro - Cotovelo';
        'Cotovelo - Pulso'
    };

else

    joelho = buscarMarcador(marcadores, 'joelho');
    tornozelo = buscarMarcador(marcadores, 'tornozelo');
    calcanhar = buscarMarcador(marcadores, 'calcanhar');
    pontaPe = buscarMarcador(marcadores, 'ponta_do_pe');

end
if isempty(pontaPe)
    pontaPe = buscarMarcador(marcadores, 'ponta_do_pe');
end
if isempty(pontaPe)
    pontaPe = buscarMarcador(marcadores, 'ponta do pe');
end

if isempty(pontaPe)
    pontaPe = buscarMarcador(marcadores, 'pe esq');
end


fprintf('\n===== MARCADORES LOCALIZADOS =====\n');

fprintf('Cabeca: %d\n', ~isempty(cabeca));
fprintf('Ombro: %d\n', ~isempty(ombro));
fprintf('Cotovelo: %d\n', ~isempty(cotovelo));
fprintf('Pulso: %d\n', ~isempty(pulso));
fprintf('Joelho E: %d\n', ~isempty(joelho));
fprintf('Tornozelo E: %d\n', ~isempty(tornozelo));
fprintf('Calcanhar E: %d\n', ~isempty(calcanhar));
fprintf('Ponta pe E: %d\n', ~isempty(pontaPe));

%% 4. DEFINIR SEGMENTOS CONFORME A TAREFA

arquivoAtual = upper(nomesArquivos{indice});

if contains(arquivoAtual, 'TP1')

    fprintf('\nTarefa identificada: TP1 - AVANCO\n');

    % Marcadores do lado esquerdo
    % Marcadores do lado direito
    % A cabeca e o braco utilizam os marcadores disponiveis.

    conexoes = {
        cabeca, ombro;
        ombro, cotovelo;
        cotovelo, pulso;
        joelho, tornozelo;
        tornozelo, calcanhar;
        calcanhar, pontaPe;
    };

    nomes = {
        'Cabeca - Ombro';
        'Ombro - Cotovelo';
        'Cotovelo - Pulso';
        'Joelho E - Tornozelo E';
        'Tornozelo E - Calcanhar E';
        'Calcanhar E - Ponta do pe E'
    };

    % Conexoes adicionais do lado direito
    joelhoD = buscarMarcador(marcadores, 'joelho_D');
    tornozeloD = buscarMarcador(marcadores, 'tornozelo_D');
    pontaPeD = buscarMarcador(marcadores, 'ponta_do_pe_D');

    conexoes = [
        conexoes;
        {joelhoD, tornozeloD};
        {tornozeloD, pontaPeD}
    ];

    nomes = [
        nomes;
        {'Joelho D - Tornozelo D'};
        {'Tornozelo D - Ponta do pe D'}
    ];

elseif contains(arquivoAtual, 'TP2')

    fprintf('\nTarefa identificada: TP2 - ELEVACAO DO BRACO\n');

    conexoes = {
        cabeca, ombro;
        ombro, quadril;
        ombro, cotovelo;
        cotovelo, pulso
    };

    nomes = {
        'Cabeca - Ombro';
        'Ombro - Quadril';
        'Ombro - Cotovelo';
        'Cotovelo - Pulso'
    };

else

    % Mantem as conexoes anteriores do T6
    conexoes = {
        cabeca, ombro;
        ombro, cotovelo;
        cotovelo, pulso;
        ombro, quadril;
        quadril, joelho;
        joelho, tornozelo;
        tornozelo, calcanhar;
        calcanhar, pontaPe
    };

    nomes = {
        'Cabeca - Ombro';
        'Ombro - Cotovelo';
        'Cotovelo - Pulso';
        'Ombro - Quadril';
        'Quadril - Joelho';
        'Joelho - Tornozelo';
        'Tornozelo - Calcanhar';
        'Calcanhar - Ponta do pe'
    };

end


%% 5. CONFIGURAR FIGURA

figure('Color', 'w', ...
       'Name', ['Boneco - ' nomesArquivos{indice}]);

hold on;
grid on;
axis equal;

xlabel('X (m)');
ylabel('Y (m)');

title(nomesArquivos{indice}, 'Interpreter', 'none');

% Limites dos eixos considerando todos os marcadores

todosX = [];
todosY = [];

for i = 1:length(nomesMarcadores)
    m = marcadores.(nomesMarcadores{i});
    todosX = [todosX; m.xFiltrado(:)];
    todosY = [todosY; m.yFiltrado(:)];
end

todosX = todosX(isfinite(todosX));
todosY = todosY(isfinite(todosY));

margem = 0.10;

xlim([min(todosX)-margem, max(todosX)+margem]);
ylim([min(todosY)-margem, max(todosY)+margem]);

% Criar linhas dos segmentos

hLinhas = gobjects(size(conexoes,1), 1);

for i = 1:size(conexoes,1)
    hLinhas(i) = plot(nan, nan, '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 5);
end

% Pontos de todos os marcadores

hPontos = plot(nan, nan, 'ro', ...
    'MarkerFaceColor', 'r', ...
    'MarkerSize', 6);

hTexto = text(0.02, 0.95, '', ...
    'Units', 'normalized', ...
    'FontSize', 11);

%% 6. ANIMACAO

for t = 1:length(tempo)

    % Atualizar segmentos
    for i = 1:size(conexoes,1)

        m1 = conexoes{i,1};
        m2 = conexoes{i,2};

        if isempty(m1) || isempty(m2)
            set(hLinhas(i), 'XData', nan, 'YData', nan);
            continue;
        end

        x = [m1.xFiltrado(t), m2.xFiltrado(t)];
        y = [m1.yFiltrado(t), m2.yFiltrado(t)];

        set(hLinhas(i), 'XData', x, 'YData', y);
    end

    % Atualizar todos os pontos
    xPontos = [];
    yPontos = [];

    for i = 1:length(nomesMarcadores)
        m = marcadores.(nomesMarcadores{i});

        xPontos(end+1) = m.xFiltrado(t);
        yPontos(end+1) = m.yFiltrado(t);
    end

    set(hPontos, 'XData', xPontos, 'YData', yPontos);

    set(hTexto, 'String', sprintf('Tempo: %.2f s', tempo(t)));

    drawnow;
    pause(0.01);
end

%% FUNCAO AUXILIAR

function marcador = buscarMarcador(marcadores, termo)

    marcador = [];
    campos = fieldnames(marcadores);

    termo = normalizarTexto(termo);

    for i = 1:length(campos)

        atual = marcadores.(campos{i});
        nome = normalizarTexto(atual.nomeOriginal);

        if contains(nome, termo)
            marcador = atual;
            return;
        end
    end
end

function texto = normalizarTexto(texto)

    texto = lower(char(texto));

    texto = strrep(texto, 'á', 'a');
    texto = strrep(texto, 'à', 'a');
    texto = strrep(texto, 'ã', 'a');
    texto = strrep(texto, 'â', 'a');
    texto = strrep(texto, 'é', 'e');
    texto = strrep(texto, 'ê', 'e');
    texto = strrep(texto, 'í', 'i');
    texto = strrep(texto, 'ó', 'o');
    texto = strrep(texto, 'ô', 'o');
    texto = strrep(texto, 'õ', 'o');
    texto = strrep(texto, 'ú', 'u');
    texto = strrep(texto, 'ç', 'c');
end
