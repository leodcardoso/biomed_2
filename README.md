# Biomecânica — reprodução dos resultados

Este guia descreve como reproduzir as análises apresentadas no relatório. Os scripts MATLAB estão em `codigos/` e os 18 arquivos CSV originais devem estar em `Dados/`.

## Requisitos

- MATLAB com **Signal Processing Toolbox** (`butter` e `filtfilt`).
- Pastas `Dados/`, `codigos/` e `resultados/` mantidas na raiz do projeto.

## Execução

1. Abra a raiz do projeto como pasta de trabalho no MATLAB.
2. Execute `codigos/processamento_comum/processar_dados.m` e selecione `Dados/`. O script processa os CSVs e cria `Dados/dados_processados.mat`.
3. Execute `codigos/processamento_comum/identificar_marcadores_unicos.m` e selecione esse MAT. O arquivo `dados_processados_com_marcadores_unicos.mat` será salvo na pasta de trabalho atual; mantenha a raiz do projeto como pasta de trabalho.
4. Selecione o MAT com marcadores únicos quando solicitado e execute:
   - **T6:** `codigos/T6/calcular_metricas_T6.m` e `codigos/T6/comparar_oscilacao_T6.m`.
   - **TP1:** `codigos/TP1/calcular_excursao_joelho_TP1.m` e `codigos/TP1/comparar_trajetoria_vertical_TP1.m`.
   - **TP2:** `codigos/TP2/comparar_trajetorias_TP2.m` e `codigos/TP2/calcular_velocidade_angular_TP2.m`.

As tabelas e os gráficos exportados pelos scripts são gravados nas subpastas de `resultados/analise_T6/`, `resultados/analise_TP1/` e `resultados/analise_TP2/`.

## Observações

- `codigos/processamento_comum/visualizar_boneco.m` abre uma animação dos marcadores e segmentos, mas não exporta uma imagem estática. As imagens existentes estão em `resultados/bonecos_palito/`.
- `codigos/TP2/comparar_trajetorias_TP2.m` exibe o gráfico angular, mas não o salva como PNG.
- a pasta chamada `auxilar` tem codigos usados durante o desenvolvimento e debug, não precisa ser usada.