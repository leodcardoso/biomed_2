# README --- Checklist do Módulo 2: Biomecânica

**Disciplina:** Introdução à Engenharia Biomédica  
**Atividade:** Módulo 2 --- Biomecânica  
**Prazo de entrega:** 11/12/2026

> **Ponto de partida:** os vídeos, dados e marcadores já foram coletados. Este checklist cobre as etapas entre a coleta e a entrega do relatório.

Marque cada item conforme concluir.

---

## 1. Organização dos dados

- [X] Reunir os arquivos CSV exportados do Kinovea.
- [X] Separar os arquivos por tarefa.
- [X] Separar condição base e condição com variação.
- [X] Identificar as réplicas de cada condição.
- [X] Conferir se os arquivos possuem os marcadores necessários.
- [X] Conferir a taxa de quadros real (FPS) de cada vídeo.
- [X] Conferir a calibração utilizada no Kinovea.
- [X] Reunir massa corporal e medidas antropométricas da ficha de coleta.
- [X] Identificar quais colunas dos CSVs correspondem a cada marcador anatômico.

**Resultado esperado:** arquivos organizados e prontos para processamento.

## 2. Preparação no MATLAB

- [X] Criar scripts para processamento e visualização dos dados.
- [X] Importar os arquivos CSV.
- [X] Converter as coordenadas de centímetros para metros.
- [X] Criar o vetor de tempo utilizando a taxa de amostragem real.
- [X] Selecionar as trajetórias dos marcadores, evitando duplicatas.
- [X] Conferir se os dados foram importados corretamente.
- [X] Visualizar inicialmente as trajetórias dos marcadores.
- [X] Identificar marcadores com trajetórias duplicadas.
- [X] Criar uma estrutura de dados contendo apenas os marcadores únicos, preservando os dados originais.
- [X] Montar o modelo de segmentos corporais (boneco palito).
- [X] Visualizar os bonecos de palito das três tarefas (T6, TP1 e TP2).
- [X] Conferir visualmente as conexões dos segmentos corporais considerando os marcadores disponíveis nos arquivos originais.

**Observação:** o marcador do tornozelo direito da TP1 apresentou inconsistências de rastreamento. Ele foi preservado nos dados, mas excluído das visualizações e análises dessa tarefa.

**Resultado esperado:** dados organizados e modelos de segmentos reconstruídos para as três tarefas.

## 3. Filtragem dos dados

- [X] Aplicar filtro passa-baixas às coordenadas X e Y.
- [X] Utilizar filtro Butterworth de ordem 2.
- [X] Aplicar filtragem bidirecional (ida e volta) com `filtfilt`.
- [X] Utilizar frequência de corte inicial em torno de 6 Hz.
- [X] Comparar sinais originais e filtrados.
- [X] Recalcular os ângulos geométricos com os dados filtrados.

**Resultado esperado:** sinais filtrados e preparados para os cálculos biomecânicos.

## 4. Cálculo das métricas biomecânicas

### Tarefa 1 — Equilíbrio unipodal (T6)

**Condições:**
- **C1:** equilíbrio unipodal sem perturbação.
- **C2:** equilíbrio unipodal com perturbação.

**Métricas calculadas:**

1. **Deslocamento horizontal do marcador do quadril (m):** diferença entre as posições horizontais máxima e mínima durante a tentativa.
2. **Oscilação horizontal (RMS, m):** raiz do valor quadrático médio dos desvios da posição horizontal em relação à média da própria tentativa.

**Processamento e análise**

- [X] Definir o marcador utilizado como referência para a oscilação corporal.
- [X] Calcular o deslocamento horizontal para cada repetição.
- [X] Calcular o RMS horizontal para cada repetição.
- [X] Calcular médias e desvios-padrão por condição.
- [X] Gerar gráficos comparativos das condições.
- [X] Normalizar o tempo para comparação das curvas.
- [X] Manter a tentativa completa nas métricas e curvas de T6; conferir mudanças rápidas dos quadros finais no vídeo antes de atribuir sua causa.
- [X] Verificar se a variação observada no sinal da condição perturbada também aparece nos dados originais.

**Observação:** o RMS representa a dispersão da posição em torno da média de cada tentativa, enquanto o deslocamento horizontal representa a excursão total. Portanto, as duas métricas não necessariamente apresentam a mesma tendência.

**Resultados na tentativa completa:** o deslocamento horizontal foi **0,0853 ± 0,0168 m** em C1 e **0,1130 ± 0,0230 m** em C2; o RMS foi **0,0242 ± 0,0034 m** em C1 e **0,0173 ± 0,0046 m** em C2. Os resultados são mistos: o deslocamento aumentou, mas o RMS diminuiu. Portanto, a amostra não permite concluir que a hipótese de aumento de ambas as métricas foi sustentada. Mudanças rápidas no fim podem ser respostas corretivas à perturbação ou problemas de rastreamento; devem ser conferidas no vídeo. A comparação é descritiva e baseada em três repetições por condição.

### Tarefa 2 — Afundo (TP1)

**Condições:**
- **C1:** execução do afundo sem carga.
- **C2:** execução do afundo segurando uma mochila pesada.

**Protocolo do movimento:** o participante inicia com os dois pés lado a lado, realiza o movimento de afundo e retorna à posição inicial, novamente com os pés lado a lado. A análise considera o movimento completo, desde a posição inicial até o retorno.

#### Pergunta de pesquisa

A utilização de uma mochila pesada altera a profundidade e a trajetória do joelho durante a execução do afundo?

**Hipótese:** esperava-se que a utilização da carga pudesse reduzir a excursão vertical do joelho, indicando uma possível redução da profundidade do movimento.

#### Marcadores disponíveis

- Joelho esquerdo;
- Tornozelo esquerdo;
- Ponta do pé esquerdo;
- Outros marcadores disponíveis na coleta, sem marcador do quadril.

**Limitação:** como não há marcador do quadril, não é possível calcular o ângulo convencional de flexão do joelho, que exige os marcadores do quadril, joelho e tornozelo.

#### Métricas biomecânicas selecionadas

1. **Excursão vertical do joelho (m):** diferença entre as posições verticais máxima e mínima do joelho durante o movimento completo. É utilizada como medida indireta da variação vertical do joelho durante o afundo.

2. **Excursão horizontal do joelho (m):** diferença entre as posições horizontais máxima e mínima do joelho durante o movimento completo. Permite avaliar a amplitude do deslocamento horizontal do joelho.

3. **Inclinação da perna em relação à vertical (graus):** ângulo geométrico entre o segmento joelho–tornozelo e a vertical. Foi calculada como análise complementar, mas apresentou pouca capacidade de diferenciar as condições.

#### Processamento e análise

- [X] Identificar os marcadores disponíveis nas repetições.
- [X] Verificar a ausência do marcador do quadril.
- [X] Calcular a inclinação da perna em relação à vertical para as seis repetições.
- [X] Calcular a inclinação mínima, máxima e sua amplitude.
- [X] Calcular médias e desvios-padrão da inclinação por condição.
- [X] Calcular a excursão vertical do joelho para cada repetição.
- [X] Calcular a excursão horizontal do joelho para cada repetição.
- [X] Calcular médias e desvios-padrão das métricas por condição.
- [X] Gerar gráficos das trajetórias verticais do joelho, comparando C1 e C2.
- [X] Normalizar o tempo em porcentagem da tarefa para comparar as curvas.
- [X] Avaliar as diferenças entre as condições considerando a variação entre repetições.
- [X] Visualizar instantes representativos da repetição C2_R1 para verificar a continuidade do movimento.

**Resultados observados:** a excursão vertical total do joelho (`máximo − mínimo` durante o movimento completo) foi de **0,4458 ± 0,0063 m** em C1 e **0,4738 ± 0,0127 m** em C2, com três repetições por condição. A diferença entre as médias foi de aproximadamente **2,81 cm**, maior em C2. Portanto, a hipótese de que a mochila reduziria a excursão vertical não foi sustentada por esta métrica. C2 também apresentou maior dispersão entre as repetições. Esses valores representam a amplitude vertical total, não a distância da posição inicial até o ponto mais baixo; a excursão é apenas uma aproximação indireta da profundidade.

**Critério de comparação:** utilizar as mesmas métricas e o mesmo intervalo de movimento nas condições C1 e C2, considerando a execução completa, desde a posição inicial até o retorno dos pés lado a lado.

**Limitação de interpretação:** a excursão vertical do joelho é uma medida indireta da profundidade do movimento e não substitui a medida de deslocamento do quadril ou o ângulo articular de flexão do joelho.

### Tarefa 3 — Elevação dos braços à frente (TP2)

**Condições:**
- **C1:** elevação dos braços à frente sem carga.
- **C2:** elevação dos braços à frente segurando uma mochila pesada.

A coleta foi realizada em vista lateral.

#### Pergunta de pesquisa

A utilização de uma mochila pesada altera a amplitude e a velocidade angular do movimento de elevação dos braços à frente?

#### Marcadores e segmentos utilizados

- Quadril;
- Ombro;
- Cotovelo.

O ângulo foi calculado no ombro, considerando os vetores ombro–quadril (tronco) e ombro–cotovelo (braço).

**Limitação:** o ângulo representa a relação geométrica projetada entre tronco e braço no plano da imagem, não uma medida tridimensional isolada da articulação do ombro.

#### Métricas biomecânicas selecionadas

1. **Amplitude angular (graus):** diferença entre os ângulos máximo e mínimo durante a tentativa.
2. **Velocidade angular absoluta média (graus/s):** média do módulo da velocidade angular ao longo da tentativa.

A velocidade angular máxima foi calculada como informação complementar para observar os picos de velocidade durante a elevação e o retorno.

#### Processamento e análise

- [X] Definir os marcadores e segmentos usados para calcular o ângulo projetado do ombro.
- [X] Calcular o ângulo ao longo do movimento para as seis repetições.
- [X] Identificar os ângulos mínimo e máximo e calcular a amplitude angular.
- [X] Calcular médias e desvios-padrão da amplitude por condição.
- [X] Calcular a velocidade angular a partir da derivada temporal do ângulo.
- [X] Calcular a velocidade angular máxima durante a elevação e o retorno.
- [X] Excluir 0,15 s de cada borda ao procurar os picos de velocidade angular.
- [X] Calcular a velocidade angular absoluta média.
- [X] Gerar gráficos comparativos dos ângulos das seis repetições.
- [X] Gerar gráficos comparativos das velocidades angulares.
- [X] Normalizar o tempo em porcentagem da tarefa.
- [X] Comparar as métricas entre C1 e C2, considerando a variação entre repetições.

**Resultados observados:** a amplitude angular foi **96,13 ± 2,16°** em C1 e **102,85 ± 4,49°** em C2. A velocidade angular absoluta média foi **48,73 ± 3,35°/s** em C1 e **58,12 ± 4,67°/s** em C2. Excluindo 0,15 s de cada borda ao procurar picos, o pico médio de elevação foi **128,57 ± 4,35°/s** em C1 e **125,34 ± 8,58°/s** em C2; os picos foram semelhantes. A tabela por repetição e o resumo por condição estão em `resultados/analise_TP2/resultados_velocidade_TP2.csv` e `resultados/analise_TP2/resumo_velocidade_TP2.csv`. A comparação é descritiva e baseada em três repetições por condição.

**Resultado esperado da etapa 4:** métricas calculadas para todas as tentativas válidas, usando os mesmos critérios nas condições comparadas.

## 5. Análise e comparação dos resultados

- [X] Calcular as métricas para cada réplica individualmente.
- [X] Calcular a média das réplicas de cada condição.
- [X] Calcular uma medida de dispersão dos resultados.
- [X] Comparar condição base e variação usando as mesmas métricas e o mesmo trecho do movimento.
- [X] Gerar gráficos sobrepondo as curvas das condições.
- [X] Normalizar o tempo em porcentagem da tarefa.
- [X] Identificar as diferenças observadas entre as condições.
- [X] Avaliar o tamanho das diferenças em relação à variação entre réplicas.
- [X] Classificar cada hipótese como sustentada, não sustentada ou inconclusiva pelos dados no guia de análises.
- [X] Registrar e discutir as limitações que afetam a interpretação no guia de análises.

**Observação:** as comparações são descritivas e consideram apenas três repetições por condição. Não foi realizada inferência estatística.

**Resultado esperado:** tabelas comparativas, gráficos e interpretação fundamentada nos dados.

## 6. Preparação dos materiais para o relatório

- [X] Criar os gráficos comparativos.
- [X] Identificar os eixos e incluir unidades.
- [X] Incluir legendas com tarefa, condição e réplica.
- [X] Preparar tabelas com os valores das métricas por réplica.
- [X] Preparar tabelas com médias e dispersões.
- [X] Salvar imagens dos bonecos palito em instantes representativos.
- [X] Organizar os códigos MATLAB utilizados.
- [ ] Conferir se os scripts permitem reproduzir os resultados.
- [ ] Selecionar as figuras e tabelas definitivas para o relatório.

**Resultado esperado:** figuras, tabelas e códigos prontos para compor o relatório.

## 7. Elaboração do relatório

Seguir a estrutura indicada no roteiro:

- [ ] Introdução.
- [ ] Objetivos e hipóteses.
- [ ] Materiais e métodos.
- [ ] Resultados e discussão --- Tarefa 1.
- [ ] Resultados e discussão --- Tarefa 2.
- [ ] Resultados e discussão --- Tarefa 3.
- [ ] Conclusão.
- [ ] Referências.
- [ ] Apêndice de código.

### Conferência do conteúdo mínimo

- [ ] Incluir tabela com as três perguntas, condições comparadas e métricas escolhidas.
- [ ] Descrever o setup da coleta.
- [ ] Incluir o mapa dos marcadores.
- [ ] Apresentar o modelo de segmentos corporais.
- [ ] Informar os parâmetros de processamento.
- [ ] Apresentar curvas comparativas das condições.
- [ ] Apresentar tabela de métricas por réplica.
- [ ] Apresentar médias e dispersões.
- [ ] Responder à pergunta de pesquisa de cada tarefa.
- [ ] Discutir as principais limitações da análise 2D e das hipóteses do modelo.
- [ ] Conferir eixos, unidades, legendas e identificação de tarefa, condição e réplica em todas as figuras.

## 8. Revisão e entrega

- [ ] Revisar cálculos, unidades e convenções angulares.
- [ ] Conferir se os gráficos correspondem aos dados e às condições corretas.
- [ ] Conferir se as conclusões respondem às perguntas de pesquisa.
- [ ] Verificar se os scripts não dependem de caminhos locais fixos.
- [ ] Exportar o relatório em PDF.
- [ ] Conferir os nomes dos integrantes.
- [ ] Separar os scripts MATLAB (`.m`).
- [ ] Separar os arquivos de dados necessários para reproduzir os resultados.
- [ ] Conferir todos os arquivos antes da entrega.