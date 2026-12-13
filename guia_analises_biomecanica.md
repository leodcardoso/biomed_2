# Módulo 2 --- Biomecânica

## Guia de análises, scripts e resultados para elaboração do relatório

Este documento organiza as perguntas de pesquisa, métricas, etapas de
processamento, scripts MATLAB, arquivos de resultados e orientações de
interpretação das três tarefas analisadas.

O objetivo é facilitar a consulta dos resultados e a elaboração do
relatório pela dupla responsável, sem exigir que ela reconstrua todo o
fluxo de desenvolvimento no MATLAB.

------------------------------------------------------------------------

# 1. Perguntas de pesquisa e hipóteses

## 1.1 T6 --- Equilíbrio unipodal

**Pergunta de pesquisa**

A aplicação de uma perturbação durante o equilíbrio unipodal aumenta o
deslocamento horizontal e a oscilação do quadril em comparação à
condição sem perturbação?

**Hipótese**

Espera-se que a aplicação da perturbação aumente o deslocamento
horizontal e a oscilação do quadril, indicando maior instabilidade
postural durante a manutenção do equilíbrio unipodal.

**Condições** - **C1:** equilíbrio unipodal sem perturbação. - **C2:**
equilíbrio unipodal com perturbação.

## 1.2 TP1 --- Afundo

**Pergunta de pesquisa**

A utilização de uma mochila pesada altera a profundidade e a trajetória
do joelho durante a execução do afundo?

**Hipótese**

Esperava-se que a utilização da carga pudesse reduzir a excursão
vertical do joelho, indicando uma possível redução da profundidade do
movimento.

**Condições** - **C1:** execução do afundo sem carga. - **C2:** execução
do afundo segurando uma mochila pesada.

## 1.3 TP2 --- Elevação dos braços à frente

**Pergunta de pesquisa**

A utilização de uma mochila pesada altera a amplitude e a velocidade
angular do movimento de elevação dos braços à frente?

**Condições** - **C1:** elevação dos braços à frente sem carga. -
**C2:** elevação dos braços à frente segurando uma mochila pesada.

------------------------------------------------------------------------

# 2. Métricas biomecânicas escolhidas

## 2.1 T6 --- Equilíbrio unipodal

1.  **Deslocamento horizontal do marcador do quadril (m):** diferença
    entre as posições horizontais máxima e mínima durante a tentativa.
2.  **Oscilação horizontal (RMS, m):** raiz do valor quadrático médio
    dos desvios da posição horizontal em relação à média da própria
    tentativa.

As duas métricas descrevem aspectos diferentes do movimento: o
deslocamento representa a excursão total, enquanto o RMS representa a
dispersão em torno da posição média.

## 2.2 TP1 --- Afundo

1.  **Excursão vertical do joelho (m):** diferença entre as posições
    verticais máxima e mínima do joelho durante o movimento completo. É
    utilizada como medida indireta da variação vertical do joelho
    durante o afundo.
2.  **Excursão horizontal do joelho (m):** diferença entre as posições
    horizontais máxima e mínima do joelho durante o movimento completo.
    Permite avaliar a amplitude do deslocamento horizontal do joelho.
3.  **Inclinação da perna em relação à vertical (graus):** ângulo
    geométrico entre o segmento joelho--tornozelo e a vertical. Foi
    calculada como análise complementar, mas apresentou pouca capacidade
    de diferenciar as condições.

**Limitação importante:** não há marcador do quadril disponível para
esta tarefa. Portanto, não é possível calcular o ângulo convencional de
flexão do joelho, que exige os marcadores do quadril, joelho e
tornozelo.

## 2.3 TP2 --- Elevação dos braços

1.  **Amplitude angular (graus):** diferença entre os ângulos máximo e
    mínimo durante a tentativa.
2.  **Velocidade angular absoluta média (graus/s):** média do módulo da
    velocidade angular ao longo da tentativa.

A velocidade angular máxima também foi calculada como informação
complementar para observar os picos durante a elevação e o retorno.

O ângulo foi calculado no ombro, considerando os vetores ombro--quadril
(tronco) e ombro--cotovelo (braço). Ele representa a relação geométrica
projetada entre tronco e braço no plano da imagem, não uma medida
tridimensional isolada da articulação do ombro.

------------------------------------------------------------------------

# 3. Processamento dos dados no MATLAB

## 3.1 Importação, conversão de unidades e vetor de tempo

**Script principal:** `processar_dados.m`

Responsabilidades identificadas no script: - Importação dos arquivos
CSV: linhas 38--59. - Identificação da coluna `Time`: linhas 98--104. -
Cálculo de `dt` e da frequência de amostragem pela diferença real do
tempo: linhas 111--117. - Identificação dos marcadores: linhas
151--183. - Conversão de centímetros para metros (`/100`): linhas
184--186. - Interpolação e filtragem: linhas 189--196. - Salvamento dos
dados processados: linhas 246--247.

**Exemplo de arquivo de entrada:** `T6_C1_R1.csv`.

**Observação sobre o tempo:** o vetor de tempo não é reconstruído com
uma taxa fixa escolhida manualmente. O processamento utiliza diretamente
os valores da coluna `Time` exportada pelo Kinovea e calcula a
frequência de amostragem por `fs = 1/dt`.

## 3.2 Identificação e seleção de marcadores únicos

Scripts: - `verificar_marcadores_duplicados.m`: verifica pares de
trajetórias por meio da distância máxima entre elas. -
`identificar_marcadores_unicos.m`: cria a estrutura `marcadoresUnicos`.

**Arquivo de saída:** `dados_processados_com_marcadores_unicos.mat`.

A tolerância atual para considerar uma trajetória duplicada é `1e-9 m`.

## 3.3 Modelo de segmentos corporais

**Script principal:** `visualizar_boneco.m`

Partes relevantes: - Seleção do ensaio: linhas 16--34. - Busca dos
marcadores: linhas 38--56. - Definição dos segmentos: linhas 63--125. -
Desenho dos segmentos: linhas 236--244. - Atualização do modelo quadro a
quadro: linhas 258--289.

Scripts auxiliares: - `verificar_posicao_marcadores.m`: mostra os
marcadores em um instante específico. - `marcadores_identicos.m`:
compara pares específicos de marcadores equivalentes.

## 3.4 Filtragem das coordenadas

A filtragem está implementada em `processar_dados.m` com os seguintes
parâmetros: - Frequência de corte: **6 Hz**. - Ordem do filtro: **2**. -
Tipo: Butterworth passa-baixas. - Aplicação: bidirecional, com
`filtfilt`.

Scripts para comparação dos sinais original e filtrado: -
`comparar_sinais.m` - `verificar_extremidade_T6.m`

## 3.5 Recálculo dos ângulos com dados filtrados

**Script geral:** `calcular_angulos_todas_repeticoes.m`

O script utiliza `xFiltrado` e `yFiltrado`. O cálculo geométrico
implementa `acosd` e `180 - anguloInterno` na função auxiliar.

Associação indicada no código: - **T6:** joelho. - **TP1:** tornozelo. -
**TP2:** ombro.

Scripts específicos: - `calcular_angulo_T6.m` -
`calcular_angulo_TP1.m` - `calcular_angulo_TP2.m`

## 3.6 Cálculo das métricas por tarefa

### T6 --- Equilíbrio unipodal

Scripts: - `calcular_metricas_T6.m` - `comparar_oscilacao_T6.m`

Métricas calculadas: - Deslocamento horizontal do quadril. - RMS
horizontal. - Médias e desvios-padrão por condição.

### TP1 --- Afundo

Scripts: - `calcular_excursao_joelho_TP1.m` -
`calcular_inclinacao_todas_TP1.m`

Métricas calculadas: - Excursão vertical e horizontal do joelho. -
Inclinação da perna em relação à vertical. - Valores mínimos, máximos e
amplitudes.

### TP2 --- Elevação dos braços

Scripts: - `calcular_velocidade_angular_TP2.m` -
`comparar_trajetorias_TP2.m`

A velocidade angular é calculada pela derivada temporal do ângulo,
utilizando `gradient(angulo, t)` em `calcular_velocidade_angular_TP2.m`.

## 3.7 Margem de 0,15 s nas bordas

O roteiro recomenda descartar uma pequena margem nas bordas do sinal
(por exemplo, 0,15 s) ao procurar picos de derivadas e ao integrar
potência.

**Situação identificada no conjunto de scripts:** não foi encontrada uma
margem explícita de 0,15 s aplicada à procura de picos ou à integração.

Também não foram encontrados scripts que implementem explicitamente: -
Centro de massa do sistema. - Energia potencial (`Ep`). - Energia
cinética (`Ec`). - Potência. - Trabalho positivo. - Integração com
descarte das bordas. - `findpeaks` com margem de tempo. - Integração por
`trapz` ou `cumtrapz` limitada às bordas.

Portanto, esses itens precisariam ser implementados caso façam parte do
planejamento final. As métricas atualmente implementadas são
principalmente deslocamentos, RMS, excursões, ângulos e velocidade
angular.

------------------------------------------------------------------------

# 4. Comparação das condições e resultados

## 4.1 T6 --- Equilíbrio unipodal

### Métricas individuais e por condição

**Script:** `calcular_metricas_T6.m`

Calcula, para cada repetição: - Deslocamento horizontal máximo do
quadril. - RMS horizontal do quadril.

Também calcula média e desvio-padrão de C1 e C2.

**Arquivos gerados:** - `metricas_individuais_T6.csv` -
`resumo_metricas_T6.csv`

### Sobreposição das curvas

**Script:** `comparar_oscilacao_T6.m`

-   Normaliza o tempo de 0 a 100%.
-   Sobrepõe as curvas de C1 e C2.
-   Apresenta todas as repetições, a média e a faixa de dispersão.

O script `gerar_graficos_comparativos.m` também permite gerar gráficos
comparativos normalizados dos ângulos das tarefas.

### Resposta à pergunta

A perturbação altera a oscilação horizontal do quadril. A conclusão deve
comparar a magnitude da diferença entre C1 e C2 com a dispersão das três
repetições.

Como não foi aplicado teste estatístico, a classificação deve ser
baseada no tamanho da diferença frente à variação observada.

### Limitações

-   A análise foi realizada a partir da projeção 2D da captura.
-   O marcador do quadril representa o movimento corporal apenas em uma
    posição aproximada.
-   Movimentos fora do plano do vídeo podem não ser registrados.
-   Apenas três repetições por condição limitam a representatividade.
-   Deslocamento e RMS podem mostrar tendências diferentes e não
    representam diretamente a estabilidade dinâmica.

## 4.2 TP1 --- Afundo

### Métricas individuais e por condição

**Script:** `calcular_excursao_joelho_TP1.m`

Calcula: - Excursão vertical do joelho. - Excursão horizontal do
joelho. - Valores individuais das seis repetições. - Média e
desvio-padrão de C1 e C2.

**Arquivos gerados:** - `excursao_individual_TP1.csv` -
`resumo_excursao_TP1.csv`

**Script complementar:** `calcular_inclinacao_todas_TP1.m`

Calcula: - Inclinação da perna em relação à vertical. - Mínimo, máximo e
amplitude individual. - Média e desvio-padrão por condição.

**Arquivos gerados:** - `metricas_individuais_TP1.csv` -
`resumo_metricas_TP1.csv`

### Sobreposição das curvas

**Script:** `comparar_trajetoria_vertical_TP1.m`

-   Normaliza o tempo em porcentagem da tarefa.
-   Sobrepõe as trajetórias verticais dos joelhos esquerdo e direito.
-   Calcula a profundidade individual e o tempo do ponto mais baixo.

O script `calcular_inclinacao_TP1.m` permite conferir individualmente a
inclinação da perna.

### Resultados observados

Excursão vertical média do joelho: - **C1:** aproximadamente 0,4358 m. -
**C2:** aproximadamente 0,4674 m. - **Diferença:** aproximadamente
0,0316 m.

### Resposta à pergunta

A mochila aumentou a excursão vertical média do joelho. Portanto, a
hipótese original --- de que a carga reduziria a profundidade do
movimento --- não foi sustentada pela amostra analisada.

A diferença também esteve próxima da variação entre repetições, exigindo
cautela. Os dados podem indicar uma tendência, mas não permitem
generalizar ou demonstrar causalidade.

### Limitações

-   Não há marcador do quadril; portanto, não é possível calcular o
    ângulo convencional de flexão do joelho.
-   A excursão vertical do joelho é apenas uma estimativa indireta da
    profundidade.
-   A visão lateral limita a análise às coordenadas no plano da imagem.
-   A profundidade relativa pode ser afetada pela posição da câmera,
    calibração e rastreamento.
-   O tornozelo direito apresentou inconsistências e não foi utilizado
    nas análises.
-   O modelo não considera diretamente a inclinação do tronco, a posição
    relativa do corpo ou a carga externa.
-   Apenas seis repetições no total foram utilizadas.

## 4.3 TP2 --- Elevação dos braços

### Métricas individuais e por condição

**Script:** `calcular_angulos_todas_repeticoes.m`

-   Calcula o ângulo do ombro para todas as repetições.
-   Apresenta mínimo, máximo, amplitude e média individual.
-   Gera `resultados_angulos_todas_repeticoes.csv`.

**Script:** `calcular_velocidade_angular_TP2.m`

Calcula a velocidade angular pela derivada temporal e apresenta, para
cada repetição: - Pico de elevação. - Pico de retorno. - Pico em
módulo. - Velocidade angular absoluta média.

Também apresenta médias e desvios-padrão das duas condições.

**Arquivo gerado:** `resultados_velocidade_TP2.csv`.

### Sobreposição das curvas

**Script:** `comparar_trajetorias_TP2.m`

-   Normaliza o tempo em porcentagem da tarefa.
-   Sobrepõe os ângulos das seis repetições.

O script `calcular_velocidade_angular_TP2.m` também sobrepõe as
velocidades normalizadas de C1 e C2.

O script `gerar_graficos_comparativos.m` gera gráficos adicionais com
média e dispersão.

### Resultados observados

**Amplitude angular média:** - **C1:** aproximadamente 96,13°. - **C2:**
aproximadamente 102,85°.

**Velocidade angular absoluta média:** - **C1:** aproximadamente
48,73°/s. - **C2:** aproximadamente 58,12°/s.

### Resposta à pergunta

Os dados sugerem que a mochila altera a amplitude e a velocidade média
do movimento: as médias foram maiores na condição com carga.

Entretanto, os dados não permitem concluir uma diferença causal
definitiva. É necessário considerar os picos individuais, o
desvio-padrão e a quantidade limitada de repetições.

### Limitações

-   O ângulo é calculado no plano 2D da captura lateral.
-   Não representa diretamente os graus de liberdade 3D da articulação
    do ombro.
-   Mudanças no tronco, compensações do corpo ou pequenas diferenças de
    orientação afetam o resultado.
-   O sinal derivado pode ampliar ruídos, mesmo após a filtragem.
-   A mochila pode modificar a distribuição de massa sem permitir
    inferir diretamente a carga muscular.
-   Apenas três repetições por condição limitam a identificação da
    variabilidade real.

------------------------------------------------------------------------

# 5. Figuras e tabelas para o relatório

## 5.1 T6 --- Equilíbrio unipodal

**Curvas base × variação** - `comparar_oscilacao_T6.m`: sobrepõe C1 e C2
em tempo normalizado de 0 a 100%, com repetições individuais, médias e
dispersão. - `gerar_graficos_comparativos.m`: gera comparações
adicionais dos resultados e intervalos de variação.

**Tabelas** - `calcular_metricas_T6.m` - `metricas_individuais_T6.csv` -
`resumo_metricas_T6.csv`

As tabelas apresentam o deslocamento horizontal e o RMS do quadril por
repetição, além da média e do desvio-padrão por condição.

## 5.2 TP1 --- Afundo

**Curvas base × variação** - `comparar_trajetoria_vertical_TP1.m`:
curvas verticais do joelho esquerdo e direito. -
`calcular_inclinacao_todas_TP1.m`: gráfico e resultados da inclinação da
perna.

As curvas são normalizadas em 0--100% da tarefa.

**Tabelas** - `calcular_excursao_joelho_TP1.m` -
`excursao_individual_TP1.csv` - `resumo_excursao_TP1.csv` -
`metricas_individuais_TP1.csv`: resultados da inclinação.

## 5.3 TP2 --- Elevação dos braços

**Curvas base × variação** - `comparar_trajetorias_TP2.m`: curvas
angulares do ombro em 0--100% da tarefa. -
`calcular_velocidade_angular_TP2.m`: curvas e resultados das velocidades
angulares. - `gerar_graficos_comparativos.m`: comparação adicional entre
condições.

**Tabelas** - `calcular_angulos_todas_repeticoes.m` -
`calcular_velocidade_angular_TP2.m` -
`resultados_angulos_todas_repeticoes.csv` -
`resultados_velocidade_TP2.csv`

------------------------------------------------------------------------

# 6. Síntese das conclusões registradas

-   **T6:** a conclusão depende da comparação entre a diferença das
    médias e a dispersão das repetições. É necessário avaliar os
    resultados individuais antes de classificar a hipótese.
-   **TP1:** hipótese de redução da profundidade não sustentada; a
    excursão vertical média foi maior com carga.
-   **TP2:** há uma tendência de aumento da amplitude e da velocidade
    angular absoluta média com carga, mas os dados não permitem
    confirmar uma diferença causal definitiva.

Em todas as tarefas, os resultados são descritivos e não substituem
inferência estatística ou uma análise tridimensional completa.

------------------------------------------------------------------------

# 7. Recomendações para a elaboração do relatório

Para cada tarefa, incluir:

1.  A pergunta de pesquisa e a hipótese.
2.  As condições comparadas.
3.  A definição das métricas e suas unidades.
4.  As curvas de C1 e C2, preferencialmente com as repetições
    individuais e a média.
5.  Uma tabela com os resultados de cada repetição.
6.  Média e desvio-padrão por condição.
7.  Interpretação da diferença entre condições, considerando a
    dispersão.
8.  Limitações específicas da tarefa.

Também devem ser apresentados: - Setup da coleta. - Taxa de quadros e
calibração. - Massa corporal e medidas antropométricas utilizadas,
quando aplicável. - Mapa dos marcadores. - Modelo de segmentos
corporais. - Parâmetros de processamento e filtragem. - Um boneco de
palito em instante representativo de cada tarefa. - Limitações gerais da
análise 2D.

**Atenção:** não afirmar que uma hipótese foi confirmada apenas porque
as médias seguem a direção esperada. A interpretação deve considerar a
magnitude da diferença e a variabilidade entre repetições. Não foi
realizado teste estatístico.

------------------------------------------------------------------------

# 8. Observações sobre a reprodução dos resultados

Os nomes e as funções dos scripts foram organizados conforme o
levantamento disponível. Antes da entrega definitiva, recomenda-se
conferir a execução dos scripts em uma pasta independente, verificar
dependências entre arquivos e retirar caminhos locais fixos.

O conjunto de scripts identificado não implementa atualmente o cálculo
de centro de massa, energia, potência ou trabalho positivo, nem o
descarte explícito de 0,15 s nas bordas para picos e integrações. Esses
cálculos não devem ser descritos no relatório como realizados.

Os arquivos `.mat` guardam dados e resultados intermediários; para
inserir figuras no relatório, devem ser utilizados gráficos exportados
em formato de imagem ou PDF.
