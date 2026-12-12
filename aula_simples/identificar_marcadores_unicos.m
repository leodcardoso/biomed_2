
clear; clc; close all;

% Carregar dados processados
[arquivo, pasta] = uigetfile('dados_processados.mat', ...
    'Selecione dados_processados.mat');

if isequal(arquivo, 0)
    error('Arquivo nao selecionado.');
end

load(fullfile(pasta, arquivo), 'dados');

tolerancia = 1e-9; % metros

relatorio = {};

%% PROCESSAR CADA ARQUIVO

for k = 1:length(dados)

    nomes = fieldnames(dados(k).marcadores);

    dados(k).marcadoresUnicos = struct();

    nomesUnicos = {};

    fprintf('\n====================================\n');
    fprintf('ARQUIVO: %s\n', dados(k).arquivo);

    %% COMPARAR TRAJETORIAS

    for i = 1:length(nomes)

        marcadorAtual = dados(k).marcadores.(nomes{i});

        duplicado = false;

        for j = 1:length(nomesUnicos)

            marcadorReferencia = ...
                dados(k).marcadoresUnicos.(nomesUnicos{j});

            x1 = marcadorAtual.xFiltrado;
            y1 = marcadorAtual.yFiltrado;

            x2 = marcadorReferencia.xFiltrado;
            y2 = marcadorReferencia.yFiltrado;

            % Verificar se possuem o mesmo numero de amostras
            if length(x1) ~= length(x2) || ...
               length(y1) ~= length(y2)
                continue;
            end

            % Verificar se todas as coordenadas sao validas
            validos = isfinite(x1) & isfinite(y1) & ...
                      isfinite(x2) & isfinite(y2);

            if ~all(validos)
                continue;
            end

            % Calcular distancia entre as trajetorias
            distancia = hypot(x1 - x2, y1 - y2);

            distanciaMaxima = max(distancia);

            if distanciaMaxima <= tolerancia

                duplicado = true;

                fprintf('\nDuplicata: %s\n', ...
                    marcadorAtual.nomeOriginal);

                fprintf('Representante: %s\n', ...
                    marcadorReferencia.nomeOriginal);

                fprintf('Distancia maxima: %.12g m\n', ...
                    distanciaMaxima);

                relatorio(end+1,:) = { ...
                    dados(k).arquivo, ...
                    marcadorAtual.nomeOriginal, ...
                    marcadorReferencia.nomeOriginal, ...
                    distanciaMaxima};

                break;
            end
        end

        %% ADICIONAR SOMENTE SE FOR UNICO

        if ~duplicado

            dados(k).marcadoresUnicos.(nomes{i}) = ...
                marcadorAtual;

            nomesUnicos{end+1} = nomes{i};

        end
    end

    %% RESUMO DO ARQUIVO

    fprintf('\nMarcadores originais: %d\n', length(nomes));
    fprintf('Marcadores unicos: %d\n', length(nomesUnicos));
    fprintf('Duplicatas: %d\n', length(nomes) - length(nomesUnicos));

end

%% GERAR TABELA DE DUPLICATAS

if isempty(relatorio)

    tabelaDuplicatas = table();

else

    tabelaDuplicatas = cell2table(relatorio, ...
        'VariableNames', { ...
        'Arquivo', ...
        'MarcadorDuplicado', ...
        'MarcadorRepresentante', ...
        'DistanciaMaxima_m'});

end

disp(' ');
disp('===== RELATORIO GERAL DE DUPLICATAS =====');
disp(tabelaDuplicatas);

%% SALVAR RESULTADO SEM SOBRESCREVER O ORIGINAL

save('dados_processados_com_marcadores_unicos.mat', ...
    'dados', 'tabelaDuplicatas');

fprintf('\nProcessamento concluido!\n');
fprintf('Arquivo salvo com marcadores unicos.\n');
