
%% VERIFICAR EXTREMIDADE DO SINAL - T6

clear;
clc;
close all;

[arquivo, pasta] = uigetfile('*.mat', ...
    'Selecione dados_processados_com_marcadores_unicos.mat');

if isequal(arquivo, 0)
    error('Nenhum arquivo selecionado.');
end

S = load(fullfile(pasta, arquivo));
dados = S.dados;

arquivosAlvo = {
    'T6_C1_R3.csv'
    'T6_C2_R2.csv'
    'T6_C2_R3.csv'
};

for a = 1:numel(arquivosAlvo)

    indice = find(strcmp({dados.arquivo}, ...
        arquivosAlvo{a}), 1);

    if isempty(indice)
        warning('Arquivo nao encontrado: %s', arquivosAlvo{a});
        continue;
    end

    ensaio = dados(indice);
    marcadores = ensaio.marcadoresUnicos;

    quadril = localizarMarcador(marcadores, {'quadril'});

    tempo = ensaio.tempo(:);
    xOriginal = quadril.x(:);
    xFiltrado = quadril.xFiltrado(:);

    n = min([numel(tempo), numel(xOriginal), numel(xFiltrado)]);

    tempo = tempo(1:n);
    xOriginal = xOriginal(1:n);
    xFiltrado = xFiltrado(1:n);

    % Selecionar ultimos 0,4 segundos
    indices = tempo >= tempo(end) - 0.4;

    figure('Color', 'w');

    plot(tempo(indices), xOriginal(indices), ...
        '--', 'LineWidth', 1.3);
    hold on;

    plot(tempo(indices), xFiltrado(indices), ...
        '-', 'LineWidth', 1.8);

    grid on;
    box on;

    xlabel('Tempo (s)');
    ylabel('Posicao horizontal X (m)');

    title(['Extremidade do sinal - ', arquivosAlvo{a}]);

    legend('Original', 'Filtrado', 'Location', 'best');

end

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
