
%% DIAGNOSTICO DA QUANTIDADE DE MARCADORES T6
pastaCSV = "C:\Users\leo\projeto\biomed_2\Dados\TP2"
arquivos = dir(fullfile(pastaCSV, 'TP2_*.csv'));

for k = 1:length(arquivos)

    caminho = fullfile(arquivos(k).folder, arquivos(k).name);

    fid = fopen(caminho, 'r');
    linha = fgetl(fid);
    fclose(fid);

    cabecalhos = split(string(linha), ';');
    cabecalhos = strip(cabecalhos, '"');

    indicesX = find(endsWith(cabecalhos, '/X', ...
        'IgnoreCase', true));

    fprintf('%s | %d marcadores\n', ...
        arquivos(k).name, length(indicesX));

end
