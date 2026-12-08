% 1. Define a pasta onde estão os arquivos (use '.' para a pasta atual)
pasta = '.'; 
arquivos = dir(fullfile(pasta, '*.txt'));

% 2. Abre o arquivo final para escrita ('w')
arquivoSaida = fopen(fullfile(pasta, 'arquivo_concatenado.txt'), 'w');

% 3. Loop para ler cada arquivo e escrever no arquivo final
for k = 1:length(arquivos)
    % Evita ler o próprio arquivo de saída caso ele já exista na lista
    if strcmp(arquivos(k).name, 'arquivo_concatenado.txt')
        continue;
    end
    
    caminhoCompleto = fullfile(pasta, arquivos(k).name);
    conteudo = fileread(caminhoCompleto);
    
    % Escreve o conteúdo e adiciona uma quebra de linha (\n) para separar os arquivos
    fprintf(arquivoSaida, '%s\n', conteudo);
end

% 4. Fecha o arquivo final
fclose(arquivoSaida);
disp('Concatenação concluída!');