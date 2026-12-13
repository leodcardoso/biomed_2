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

1.  **Excursão vertical total do joelho (m):** diferença entre a
    coordenada vertical máxima e mínima do joelho durante o movimento
    completo, `max(y) - min(y)`. É uma medida da amplitude vertical total
    da trajetória e uma aproximação indireta da profundidade; não é
    exatamente a distância entre a posição inicial e o ponto mais baixo.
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

**TP2:** `calcular_velocidade_angular_TP2.m` exclui os primeiros e os
últimos **0,15 s de cada repetição** ao procurar os picos de velocidade
angular. O gráfico de velocidade também omite esses trechos. A velocidade
angular absoluta média continua sendo calculada ao longo de toda a
tentativa.

**T6:** as métricas de deslocamento e RMS usam a tentativa completa; não
se aplica a elas a margem recomendada para picos de derivadas e
integração de potência. Os dados mostram mudanças rápidas do quadril
perto do fim de algumas tentativas. Como a tarefa inclui uma perturbação
externa em C2, essas mudanças podem ser uma resposta corretiva real ou
um problema de rastreamento. Sem conferir o vídeo, não é possível
determinar a causa; por isso, os dados completos foram mantidos e o
movimento deve ser interpretado com cautela.

**Integração de potência:** não se aplica no conjunto atual, pois não há
cálculo de centro de massa, energia, potência ou trabalho.

Não estão implementados:

- Centro de massa do sistema.
- Energia potencial (`Ep`) e energia cinética (`Ec`).
- Potência e trabalho positivo.
- Integração limitada às bordas válidas.

Essas grandezas não fazem parte das métricas selecionadas na seção 2 e
não são necessárias para as comparações atuais de T6, TP1 e TP2. Se o
docente exigir também centro de massa, energias, potência ou trabalho,
essa parte ainda não está processada; além do MATLAB, será necessário
confirmar massa corporal e parâmetros antropométricos dos segmentos.

------------------------------------------------------------------------

# 4. Comparação das condições e resultados

## 4.1 T6 --- Equilíbrio unipodal

### Métricas individuais e por condição

**Script:** `calcular_metricas_T6.m`

Calcula, para cada repetição: - Deslocamento horizontal máximo do
quadril. - RMS horizontal do quadril. As duas métricas usam todos os
dados filtrados válidos da tentativa.

Também calcula média e desvio-padrão de C1 e C2.

**Arquivos gerados:** - `metricas_individuais_T6.csv` -
`resumo_metricas_T6.csv`

### Sobreposição das curvas

**Script:** `comparar_oscilacao_T6.m`

-   Normaliza o tempo de 0 a 100%.
-   Sobrepõe as curvas completas de C1 e C2, com tempo normalizado de
    0 a 100%.
-   Apresenta as repetições, a média e as faixas sombreadas de média mais
    ou menos um desvio-padrão.

### Resultados observados

| Métrica | C1 — sem perturbação (média ± DP) | C2 — com perturbação (média ± DP) |
|---|---:|---:|
| Deslocamento horizontal | 0,0853 ± 0,0168 m | 0,1130 ± 0,0230 m |
| RMS horizontal | 0,0242 ± 0,0034 m | 0,0173 ± 0,0046 m |

O deslocamento médio foi 0,0278 m maior em C2, enquanto o RMS médio foi
0,0070 m menor. Os valores individuais e o resumo atualizado estão em
`resultados/analise_T6/metricas_individuais_T6.csv` e
`resultados/analise_T6/resumo_metricas_T6.csv`.

Em relação ao desvio-padrão entre repetições, a diferença do deslocamento
é da mesma ordem que a dispersão observada; a diferença do RMS também
deve ser lida considerando a variabilidade e somente três repetições por
condição.

O script `gerar_graficos_comparativos.m` também permite gerar gráficos
comparativos normalizados dos ângulos das tarefas.

### Resposta à pergunta

A hipótese previa aumento tanto do deslocamento quanto do RMS com a
perturbação. Na tentativa completa, o deslocamento médio foi maior em
C2, mas o RMS foi menor. Portanto, os resultados são mistos e **não
permitem concluir que a hipótese de aumento de ambas as métricas foi
sustentada**. A perturbação pode ter provocado uma resposta corretiva
rápida que contribuiu para o deslocamento observado, mas isso não pode
ser afirmado sem conferir o vídeo. Com três repetições por condição e
variabilidade entre ensaios, a conclusão deve permanecer descritiva.
Não foi realizado teste estatístico.

### Limitações

-   A análise foi realizada a partir da projeção 2D da captura.
-   O marcador do quadril representa o movimento corporal apenas em uma
    posição aproximada.
-   Movimentos fora do plano do vídeo podem não ser registrados.
-   Apenas três repetições por condição limitam a representatividade.
-   Deslocamento e RMS podem mostrar tendências diferentes e não
    representam diretamente a estabilidade dinâmica.
-   Mudanças rápidas do marcador nos quadros finais podem representar
    respostas corretivas à perturbação ou problemas de rastreamento; é
    necessário conferir o vídeo antes de atribuir uma causa.

## 4.2 TP1 --- Afundo

### Métricas individuais e por condição

**Script:** `calcular_excursao_joelho_TP1.m`

Calcula: - Excursão vertical do joelho. - Excursão horizontal do
joelho. - Valores individuais das seis repetições. - Média e
desvio-padrão de C1 e C2.

**Arquivos gerados:** `excursao_individual_TP1.csv` e
`resumo_excursao_TP1.csv`, em `resultados/analise_TP1/`.

**Script complementar:** `calcular_inclinacao_todas_TP1.m`

Calcula: - Inclinação da perna em relação à vertical. - Mínimo, máximo e
amplitude individual. - Média e desvio-padrão por condição.

**Arquivos gerados:** `metricas_individuais_TP1.csv` e
`resumo_metricas_TP1.csv`, em `resultados/analise_TP1/`. A primeira
tabela contém mínimos, máximos e amplitude da inclinação por repetição;
a segunda contém média e desvio-padrão por condição.

### Sobreposição das curvas

**Script:** `comparar_trajetoria_vertical_TP1.m`

-   Normaliza o tempo em porcentagem da tarefa.
-   Sobrepõe a trajetória vertical do joelho esquerdo, em coordenada
    absoluta e em deslocamento relativo à posição inicial.
-   Salva as figuras `trajetoria_joelho.png` e
    `TP1_deslocamento_vertical_joelho_C1_C2.png`, sem a entrada espúria
    `data1`, além dos dados interpolados em `trajetorias_verticais_TP1.mat`.
-   A curva relativa ajuda a visualizar a descida e o retorno; a métrica
    principal continua sendo a excursão total `max(y) - min(y)`.

O script `calcular_inclinacao_TP1.m` permite conferir individualmente a
inclinação da perna.

### Resultados observados

Excursão vertical total do joelho (`max(y) - min(y)`) no movimento
completo:

| Condição | n | Média (m) | Desvio-padrão (m) |
|---|---:|---:|---:|
| C1 — sem carga | 3 | 0,4458 | 0,0063 |
| C2 — com mochila | 3 | 0,4738 | 0,0127 |

A diferença entre as médias é `C2 - C1 = 0,0281 m` (aproximadamente
2,81 cm). Os valores anteriormente citados de 0,4358 m e 0,4674 m
correspondiam à distância entre a posição inicial e o ponto mais baixo,
uma métrica diferente, e foram substituídos aqui pela excursão total
escolhida.

Como medida complementar, a amplitude da inclinação da perna foi
`83,08 ± 1,29°` em C1 e `81,35 ± 0,80°` em C2. Os valores por repetição
estão em `metricas_individuais_TP1.csv` e o resumo está em
`resumo_metricas_TP1.csv`; a diferença pequena deve ser interpretada com
cautela, considerando a dispersão e o caráter complementar dessa medida.

### Resposta à pergunta

Para a métrica escolhida, a excursão vertical total foi maior em C2 do
que em C1. Assim, os dados não sustentam a hipótese direcional de que a
mochila reduziria a excursão vertical. A dispersão entre repetições
também foi maior em C2 (DP de 0,0127 m, contra 0,0063 m em C1); com
apenas três repetições por condição, a conclusão é descritiva e não
deve ser generalizada. Como a excursão total é uma aproximação da
profundidade, ela não demonstra por si só que o participante desceu
mais em relação à posição inicial.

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
módulo. - Velocidade angular absoluta média. Os picos são procurados
após excluir 0,15 s de cada extremidade; a média absoluta usa a tentativa
completa.

Também apresenta médias e desvios-padrão das duas condições.

O script também calcula a amplitude angular para cada tentativa usando o
mesmo ângulo e coordenadas filtradas. Assim, os dois resultados
selecionados para TP2 ficam reunidos nas tabelas abaixo.

**Arquivos gerados em `resultados/analise_TP2/`:**

- `resultados_velocidade_TP2.csv`: amplitude angular, velocidade média
  absoluta e picos por repetição.
- `resumo_velocidade_TP2.csv`: médias e desvios-padrão por condição.
- `TP2_velocidade_angular_C1_C2.png`: curvas de velocidade, sem os
  trechos de borda usados para a análise dos picos.

### Sobreposição das curvas

**Script:** `comparar_trajetorias_TP2.m`

-   Normaliza o tempo em porcentagem da tarefa.
-   Sobrepõe os ângulos das seis repetições.

O script `calcular_velocidade_angular_TP2.m` também sobrepõe as
velocidades normalizadas de C1 e C2.

O script `gerar_graficos_comparativos.m` gera gráficos adicionais com
média e dispersão.

### Resultados observados

**Amplitude angular (média ± desvio-padrão):** - **C1:** 96,13 ± 2,16°.
- **C2:** 102,85 ± 4,49°.

**Velocidade angular absoluta média (média ± desvio-padrão):** -
**C1:** 48,73 ± 3,35°/s. - **C2:** 58,12 ± 4,67°/s.

Após excluir 0,15 s de cada borda, os picos médios (média ± desvio-padrão)
foram:

| Métrica (graus/s) | C1 — sem carga | C2 — com mochila |
|---|---:|---:|
| Pico de elevação | 128,57 ± 4,35 | 125,34 ± 8,58 |
| Pico de retorno (sinal negativo) | −110,15 ± 36,60 | −85,77 ± 4,04 |
| Pico em módulo | 133,86 ± 12,32 | 125,34 ± 8,58 |

### Resposta à pergunta

As médias da amplitude angular e da velocidade angular absoluta foram
maiores em C2. Os picos médios de elevação foram semelhantes, enquanto
os picos de retorno apresentaram grande dispersão em C1. Assim, os
resultados descritivos sugerem diferenças nas médias, mas a variabilidade
entre apenas três repetições por condição exige cautela.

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
curvas verticais do joelho esquerdo em coordenada absoluta e relativa. -
`calcular_inclinacao_todas_TP1.m`: gráfico e resultados da inclinação da
perna.

As curvas são normalizadas em 0--100% da tarefa e exportadas em
`resultados/analise_TP1/`.

**Tabelas** `excursao_individual_TP1.csv`, `resumo_excursao_TP1.csv`,
`metricas_individuais_TP1.csv` e `resumo_metricas_TP1.csv`, todas em
`resultados/analise_TP1/`.

## 5.3 TP2 --- Elevação dos braços

**Curvas base × variação** - `comparar_trajetorias_TP2.m`: curvas
angulares do ombro em 0--100% da tarefa. -
`calcular_velocidade_angular_TP2.m`: curvas e resultados das velocidades
angulares. - `gerar_graficos_comparativos.m`: comparação adicional entre
condições.

**Tabelas** `resultados_velocidade_TP2.csv` e
`resumo_velocidade_TP2.csv`, em `resultados/analise_TP2/`. A primeira
contém amplitude angular, velocidade média absoluta e picos por
repetição; a segunda contém média e desvio-padrão por condição.

------------------------------------------------------------------------

# 6. Síntese das conclusões registradas

-   **T6:** usando a tentativa completa, o deslocamento horizontal médio
    foi maior em C2, mas o RMS médio foi menor. Os resultados são mistos
    e não permitem concluir que a hipótese de aumento de ambas as métricas
    foi sustentada. As mudanças rápidas no fim devem ser conferidas no
    vídeo antes de serem interpretadas.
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

Esses dados de coleta devem ser transcritos dos registros e vídeos; não
precisam de novo processamento MATLAB. As imagens dos bonecos estão em
`resultados/bonecos_palito/`, mas a coerência anatômica dos segmentos
deve ser conferida visualmente com o vídeo e o mapa de marcadores.

**Atenção:** não afirmar que uma hipótese foi confirmada apenas porque
as médias seguem a direção esperada. A interpretação deve considerar a
magnitude da diferença e a variabilidade entre repetições. Não foi
realizado teste estatístico.

------------------------------------------------------------------------

# 8. Observações sobre a reprodução dos resultados

Os arquivos de resultados foram regenerados e organizados nas pastas
`resultados/analise_T6/`, `resultados/analise_TP1/`,
`resultados/analise_TP2/` e `resultados/bonecos_palito/`. Para escrever o
relatório com as métricas selecionadas, não é necessário executar MATLAB
novamente. A margem de 0,15 s é usada nos picos de velocidade angular da
TP2; não há integração de potência porque essa grandeza não foi
selecionada.

O cálculo de centro de massa, energia, potência e trabalho positivo não
está implementado. Esses cálculos só são necessários se o grupo decidir
incluí-los além das métricas selecionadas; nesse caso, será preciso
confirmar os parâmetros antropométricos dos segmentos e refazer o
processamento correspondente.

Os arquivos `.mat` guardam dados e resultados intermediários; para
inserir figuras no relatório, devem ser utilizados gráficos exportados
em formato de imagem ou PDF.

------------------------------------------------------------------------

# 9. Figuras salvas na pasta `resultados`

Esta seção descreve as imagens já exportadas. Os caminhos abaixo são
relativos à raiz do projeto. As curvas com eixo horizontal em
`Tempo normalizado (%)` permitem comparar repetições com durações
diferentes; cada curva continua representando uma tentativa individual.

## 9.1 T6 --- Equilíbrio unipodal

### `resultados/analise_T6/T6_curvas_C1_C2_oscilacao_quadril.png`

Compara o deslocamento horizontal relativo do quadril nas condições C1
(sem perturbação) e C2 (com perturbação). As linhas tracejadas
representam as repetições e as linhas sólidas representam as médias.
As faixas sombreadas mostram média mais ou menos um desvio-padrão. O
tempo é normalizado em 0--100% e o gráfico mostra a tentativa completa,
inclusive as mudanças rápidas perto do fim. Elas podem ser uma resposta
à perturbação ou um problema de rastreamento; conferir o vídeo antes de
atribuir uma interpretação.

### `resultados/analise_T6/T6_angulo_variacoes.png`

Compara o ângulo de flexão do joelho ao longo da tarefa, com curvas de
repetições e médias para C1 e C2. É uma análise angular complementar;
não mostra o deslocamento horizontal do quadril nem substitui a figura
de oscilação para responder à pergunta principal de T6.

### `resultados/analise_T6/T6_angulo_variacoes_dp.png`

Mostra a mesma comparação do ângulo do joelho da figura anterior, agora
com uma faixa sombreada de média mais ou menos um desvio-padrão. A faixa
representa dispersão entre repetições, não um intervalo de confiança.

## 9.2 TP1 --- Afundo

### `resultados/analise_TP1/TP1_deslocamento_vertical_joelho_C1_C2.png`

Mostra o deslocamento vertical do joelho em relação à posição inicial
durante o afundo, para as três repetições de cada condição. Valores mais
negativos indicam deslocamento para baixo. A figura documenta a forma e
o momento da descida e do retorno. A métrica principal reportada é a
amplitude vertical total da curva, `max(y) - min(y)`, que é invariante
à subtração da posição inicial; não é apenas o módulo do valor mínimo
relativo. A linha de referência da posição inicial não aparece como uma
série adicional na legenda.

### `resultados/analise_TP1/trajetoria_joelho.png`

Mostra a coordenada vertical absoluta do joelho ao longo da tarefa,
normalizada em porcentagem do tempo. Diferentemente da figura anterior,
não subtrai a posição inicial de cada repetição. Pode ajudar a
visualizar a trajetória geral, mas diferenças na posição de origem
também aparecem no gráfico.

### `resultados/talvez_nao_usar/TP1_angulo_variacoes.png`

Compara o ângulo geométrico do tornozelo ao longo da tarefa, com as
repetições e médias de C1 e C2. É uma medida complementar e não mede
diretamente a profundidade do afundo ou a flexão do joelho. A pasta
`talvez_nao_usar` indica que esta figura não foi selecionada como
resultado principal.

### `resultados/talvez_nao_usar/TP1_angulo_variacoes_dp.png`

Mostra o mesmo ângulo geométrico do tornozelo, com faixas de média mais
ou menos um desvio-padrão. A faixa é descritiva da variabilidade das
repetições; a métrica tem a mesma limitação da figura angular anterior.

## 9.3 TP2 --- Elevação dos braços

### `resultados/analise_TP2/TP2_angulos_ombro_C1_C2.png`

Sobrepõe o ângulo entre tronco e braço para cada repetição de C1 e C2.
O eixo horizontal está normalizado de 0 a 100% da tarefa. Mostra o
perfil do movimento, incluindo elevação e retorno, e ajuda a comparar
amplitude e forma das curvas.

### `resultados/analise_TP2/TP2_angulo_variacoes.png`

Também compara o ângulo de elevação do braço em relação ao tronco,
exibindo repetições e média para cada condição. É uma representação
adicional da trajetória angular; pode ser usada no lugar da figura
`TP2_angulos_ombro_C1_C2.png` se for a versão escolhida para o relatório.

### `resultados/analise_TP2/TP2_angulo_variacoes_dp.png`

Mostra a comparação angular com faixas de média mais ou menos um
desvio-padrão. As faixas indicam a dispersão observada entre repetições,
não significância estatística.

### `resultados/analise_TP2/TP2_velocidade_angular_C1_C2.png`

Mostra a velocidade angular do braço ao longo da tarefa. Valores
positivos e negativos correspondem aos sentidos opostos do movimento
(elevação e retorno, conforme a convenção do cálculo). Pode ser usada
para discutir velocidade média e picos. Os primeiros e últimos 0,15 s
de cada repetição são omitidos, e a legenda identifica somente as seis
repetições, sem a entrada espúria `data1`.

## 9.4 Bonecos palito em instantes representativos

As imagens a seguir mostram a posição dos marcadores e as conexões
segmentares em um instante de cada repetição indicada no nome. Servem para documentar a reconstrução 2D do corpo e apoiar a inspeção dos
segmentos; não são gráficos de resultados nem representam a trajetória
inteira. A validação anatômica final exige compará-los com o vídeo e o
mapa de marcadores; as imagens sozinhas não comprovam que todas as
conexões estejam corretas.

- `resultados/bonecos_palito/T6_C1_R1.png`: T6, condição sem perturbação,
  repetição 1.
- `resultados/bonecos_palito/T6_C2_R1.png`: T6, condição com
  perturbação, repetição 1.
- `resultados/bonecos_palito/TP1_C1_R1.png`: afundo sem carga,
  repetição 1.
- `resultados/bonecos_palito/TP1_C2_R1.png`: afundo com mochila,
  repetição 1.
- `resultados/bonecos_palito/TP2_C1_R1.png`: elevação dos braços sem
  carga, repetição 1.
- `resultados/bonecos_palito/TP2_C2_R1.png`: elevação dos braços com
  mochila, repetição 1.

## 9.5 Seleção sugerida para o relatório

Para manter o relatório focado nas perguntas e métricas principais,
priorizar:

1. Um boneco palito por tarefa, escolhendo a condição e o instante mais
   representativos.
2. T6: `T6_curvas_C1_C2_oscilacao_quadril.png`.
3. TP1: `TP1_deslocamento_vertical_joelho_C1_C2.png`.
4. TP2: `TP2_angulos_ombro_C1_C2.png` e
   `TP2_velocidade_angular_C1_C2.png`, se ambas as métricas forem
   discutidas.

As figuras de ângulo do joelho em T6 e de ângulo do tornozelo em TP1 são
complementares; incluí-las somente se forem explicadas como análises
adicionais. A figura de deslocamento vertical de TP1 foi regenerada sem
a entrada espúria `data1`. Antes da entrega, conferir unidades, nomes
das condições, identificação das repetições e legendas. Para T6, as
métricas usam a tentativa completa; interpretar as mudanças rápidas
finais com cautela e conferir o vídeo.

------------------------------------------------------------------------

# 10. Situação da entrega MATLAB

Para as métricas selecionadas nas três tarefas, os resultados por
repetição, as médias e os desvios-padrão, as curvas comparativas e as
figuras de referência estão salvos em `resultados/`. O outro grupo pode
usar diretamente esses CSVs e PNGs para escrever o relatório; não precisa
executar MATLAB nem recalcular as métricas.

Antes de concluir o relatório, ainda é necessário:

- Conferir os bonecos palito com o vídeo e o mapa de marcadores. As
  conexões e comprimentos dos segmentos nos quadros escolhidos parecem
  plausíveis, mas isso não confirma sozinho a identidade anatômica dos
  pontos rastreados.
- Rever os quadros finais de T6 para interpretar as mudanças rápidas do
  quadril sem presumir que sejam erro de rastreamento.
- Transcrever para métodos os dados da coleta (setup, taxa de quadros,
  calibração e informações antropométricas aplicáveis) a partir dos
  registros originais.
- Usar as conclusões descritivas e limitações registradas neste guia.

O cálculo de centro de massa, energias, potência e trabalho positivo não
foi incluído, pois essas grandezas não estão entre as métricas
selecionadas. Se o roteiro ou o docente exigir esses cálculos
adicionalmente, o processamento MATLAB ainda não estará completo para
esse escopo ampliado.
