# README --- Checklist do Módulo 2: Biomecânica

**Disciplina:** Introdução à Engenharia Biomédica**Atividade:** Módulo 2 --- Biomecânica**Prazo de entrega:** 11/12/2026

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

**Resultado esperado:** dados organizados e modelos de segmentos reconstruídos para as três tarefas.

## 3. Filtragem dos dados

- [X] Aplicar filtro passa-baixas às coordenadas X e Y.
- [X] Utilizar filtro Butterworth de ordem 2.
- [X] Aplicar filtragem bidirecional (ida e volta) com `filtfilt`.
- [X] Utilizar frequência de corte inicial em torno de 6 Hz.
- [x] Comparar sinais originais e filtrados.
- [X] Recalcular os ângulos articulares com os dados filtrados.

**Resultado esperado:** sinais filtrados e preparados para os cálculos biomecânicos.

## 4. Cálculo das métricas biomecânicas

As métricas abaixo são sugestões iniciais. A seleção final deve priorizar de uma a três métricas por tarefa, com definição, unidade e trecho de cálculo claros.

### Tarefa 1 --- Equilíbrio unipodal

**Condições:** equilíbrio em um pé sem perturbação e equilíbrio em um pé recebendo perturbações provocadas pelo movimento da mão de outra pessoa.

- [ ] Definir o marcador ou segmento usado para representar a oscilação corporal.
- [ ] Calcular o deslocamento horizontal do marcador escolhido.
- [ ] Calcular a oscilação horizontal (RMS), se adequada à pergunta.
- [ ] Calcular a velocidade horizontal do marcador escolhido, se pertinente.
- [ ] Comparar a condição sem perturbação com a condição perturbada.

**Atenção:** o centro de massa calculado supondo simetria dos membros não deve ser aplicado diretamente a tarefas unipodais ou assimétricas sem justificativa. Considere um CM parcial ou discuta a limitação do modelo.

### Tarefa 2 --- Afundo

**Condições:** afundo sem carga e afundo com mochila pesada.

- [ ] Calcular o ângulo do joelho ao longo do movimento.
- [ ] Identificar o ângulo máximo de flexão do joelho.
- [ ] Calcular a amplitude angular do joelho (máximo menos mínimo).
- [ ] Calcular o deslocamento vertical do quadril, se pertinente.
- [ ] Comparar o afundo sem carga com o afundo com mochila.

### Tarefa 3 --- Elevação dos braços à frente

**Condições:** elevação dos braços à frente sem carga e segurando uma mochila pesada, em vista lateral.

- [ ] Definir os marcadores e segmentos usados para calcular o ângulo do ombro.
- [ ] Calcular o ângulo de flexão do ombro ao longo do movimento.
- [ ] Identificar a amplitude angular dos ombros.
- [ ] Calcular a inclinação angular do tronco, se pertinente.
- [ ] Calcular a velocidade angular dos ombros, se pertinente.
- [ ] Comparar a condição sem carga com a condição segurando a mochila.

**Resultado esperado da etapa 4:** métricas calculadas para todas as tentativas válidas, usando os mesmos critérios nas condições comparadas.

## 5. Análise e comparação dos resultados

- [X] Calcular as métricas para cada réplica individualmente.
- [X] Calcular a média das réplicas de cada condição.
- [X] Calcular uma medida de dispersão dos resultados.
- [X] Comparar condição base e variação usando as mesmas métricas e o mesmo trecho do movimento.
- [X] Gerar gráficos sobrepondo as curvas das duas condições.
- [X] Normalizar o tempo em porcentagem da tarefa.
- [X] Identificar as diferenças observadas entre as condições.
- [ ] Avaliar o tamanho das diferenças em relação à variação entre réplicas.
- [ ] Classificar cada hipótese como sustentada, não sustentada ou inconclusiva pelos dados.
- [ ] Registrar limitações que afetem a interpretação.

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
