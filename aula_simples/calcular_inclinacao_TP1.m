
%% TP1 - INCLINACAO DO SEGMENTO DA PERNA

clear;
clc;
close all;

%% Carregar dados

[arquivo, pasta] = uigetfile('*.mat', ...
    'Selecione dados_processados_com_marcadores_unicos.mat');

if isequal(arquivo, 0)
    error('Nenhum arquivo selecionado.');
end

S = load(fullfile(pasta, arquivo));
dados = S.dados;

%% Selecionar TP1_C1_R1

indice = find(strcmp({dados.arquivo}, 'TP1_C1_R1.csv'), 1);

if isempty(indice)
    error('TP1_C1_R1.csv nao encontrado.');
end

ensaio = dados(indice);
marcadores = ensaio.marcadoresUnicos;

%% Localizar marcadores

joelho = localizarMarcador(marcadores, {'joelhoe'});
tornozelo = localizarMarcador(marcadores, {'tornozeloe'});

%% Obter coordenadas filtradas

tempo = ensaio.tempo(:);

xJoelho = joelho.xFiltrado(:);
yJoelho = joelho.yFiltrado(:);

xTornozelo = tornozelo.xFiltrado(:);
yTornozelo = tornozelo.yFiltrado(:);

%% Garantir dimensoes compativeis

n = min([numel(tempo), numel(xJoelho), ...
    numel(yJoelho), numel(xTornozelo), numel(yTornozelo)]);

tempo = tempo(1:n);

xJoelho = xJoelho(1:n);
yJoelho = yJoelho(1:n);

xTornozelo = xTornozelo(1:n);
yTornozelo = yTornozelo(1:n);

%% Calcular inclinacao da perna

dx = xJoelho - xTornozelo;
dy = yJoelho - yTornozelo;

angulo = atan2d(abs(dx), abs(dy));

%% Calcular metricas

anguloMinimo = min(angulo);
anguloMaximo = max(angulo);
amplitude = anguloMaximo - anguloMinimo;

%% Mostrar resultados

fprintf('\n===== TP1 - C1 R1 =====\n');

fprintf('Joelho: %s\n', joelho.nomeOriginal);
fprintf('Tornozelo: %s\n', tornozelo.nomeOriginal);

fprintf('Inclinacao minima: %.2f graus\n', anguloMinimo);
fprintf('Inclinacao maxima: %.2f graus\n', anguloMaximo);
fprintf('Amplitude: %.2f graus\n', amplitude);

%% Grafico

figure('Color', 'w');

plot(tempo, angulo, 'b', 'LineWidth', 1.5);

grid on;
box on;

xlabel('Tempo (s)');
ylabel('Inclinacao da perna (graus)');

title('TP1 - Inclinacao da perna em relacao a vertical - C1 R1');

%% Funcao auxiliar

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
