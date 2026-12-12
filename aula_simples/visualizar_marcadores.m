
clear; clc; close all;

% Carregar dados processados
[arquivo, pasta] = uigetfile('dados_processados.mat', ...
    'Selecione dados_processados.mat');

if isequal(arquivo, 0)
    error('Arquivo nao selecionado.');
end

load(fullfile(pasta, arquivo), 'dados');

% Listar arquivos disponíveis
fprintf('\n===== ARQUIVOS DISPONIVEIS =====\n');

for k = 1:length(dados)
    fprintf('%d - %s\n', k, dados(k).arquivo);
end

indice = input('\nDigite o numero do arquivo: ');

if indice < 1 || indice > length(dados) || indice ~= floor(indice)
    error('Indice invalido.');
end

% Selecionar arquivo
d = dados(indice);
campos = fieldnames(d.marcadores);

%% GRAFICO X E Y AO LONGO DO TEMPO
figure('Name', d.arquivo);

tiledlayout(2,1);

nexttile;
hold on;
grid on;

for k = 1:length(campos)
    m = d.marcadores.(campos{k});
    plot(d.tempo, m.xFiltrado, ...
        'DisplayName', m.nomeOriginal);
end

title('Coordenadas X filtradas');
xlabel('Tempo (s)');
ylabel('X (m)');
legend('Location', 'eastoutside');

nexttile;
hold on;
grid on;

for k = 1:length(campos)
    m = d.marcadores.(campos{k});
    plot(d.tempo, m.yFiltrado, ...
        'DisplayName', m.nomeOriginal);
end

title('Coordenadas Y filtradas');
xlabel('Tempo (s)');
ylabel('Y (m)');
legend('Location', 'eastoutside');

%% TRAJETORIAS NO PLANO
figure('Name', ['Trajetorias - ' d.arquivo]);
hold on;
grid on;
axis equal;

for k = 1:length(campos)
    m = d.marcadores.(campos{k});

    plot(m.xFiltrado, m.yFiltrado, ...
        'DisplayName', m.nomeOriginal);
end

title(['Trajetorias dos marcadores - ' d.arquivo]);
xlabel('X (m)');
ylabel('Y (m)');
legend('Location', 'eastoutside');
