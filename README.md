# README --- Checklist do Módulo 2: Biomecânica

**Disciplina:** Introdução à Engenharia Biomédica\
**Atividade:** Módulo 2 --- Biomecânica\
**Prazo de entrega:** 11/12/2026

> **Ponto de partida:** os vídeos, dados e marcadores já foram
> coletados. Este checklist cobre as etapas entre a coleta e a entrega
> do relatório.

Marque cada item conforme concluir.

------------------------------------------------------------------------

## 1. Organização dos dados

-   [ ] Reunir os arquivos CSV exportados do Kinovea.
-   [ ] Separar os arquivos por tarefa.
-   [ ] Separar condição base e condição com variação.
-   [ ] Identificar as réplicas de cada condição.
-   [ ] Conferir se os arquivos possuem os marcadores necessários.
-   [ ] Conferir a taxa de quadros real (FPS) de cada vídeo.
-   [ ] Conferir a calibração utilizada no Kinovea.
-   [ ] Reunir massa corporal e medidas antropométricas da ficha de
    coleta.
-   [ ] Identificar quais colunas dos CSVs correspondem a cada marcador
    anatômico.

**Resultado esperado:** arquivos organizados e prontos para
processamento.

## 2. Preparação no MATLAB

-   [ ] Criar um script principal no MATLAB.
-   [ ] Importar os arquivos CSV.
-   [ ] Converter as coordenadas de pixels para metros.
-   [ ] Criar o vetor de tempo usando o FPS real.
-   [ ] Selecionar as trajetórias dos marcadores, evitando duplicatas.
-   [ ] Conferir se os dados foram importados corretamente.
-   [ ] Visualizar inicialmente as trajetórias dos marcadores.
-   [ ] Montar o modelo de segmentos corporais (boneco palito).
-   [ ] Conferir visualmente se os segmentos representam corretamente a
    anatomia.

**Resultado esperado:** dados organizados e modelo de segmentos
reconstruído.

## 3. Filtragem dos dados

-   [ ] Aplicar filtro passa-baixas às coordenadas X e Y.
-   [ ] Utilizar filtro Butterworth de ordem 2.
-   [ ] Aplicar filtragem bidirecional (ida e volta).
-   [ ] Começar com frequência de corte em torno de 6 Hz e justificar
    eventual alteração.
-   [ ] Comparar sinais originais e filtrados.
-   [ ] Recalcular os ângulos articulares com os dados filtrados.

**Resultado esperado:** sinais filtrados e preparados para os cálculos.

## 4. Cálculo das métricas biomecânicas

As métricas abaixo são sugestões iniciais. A seleção final deve
priorizar de uma a três métricas por tarefa, com definição, unidade e
trecho de cálculo claros.

### Tarefa 1 --- Equilíbrio unipodal

**Condições:** equilíbrio em um pé sem perturbação e equilíbrio em um pé
recebendo perturbações provocadas pelo movimento da mão de outra pessoa.

-   [ ] Definir o marcador ou segmento usado para representar a
    oscilação corporal.
-   [ ] Calcular o deslocamento horizontal do marcador escolhido.
-   [ ] Calcular a oscilação horizontal (RMS), se adequada à pergunta.
-   [ ] Calcular a velocidade horizontal do marcador escolhido, se
    pertinente.
-   [ ] Comparar a condição sem perturbação com a condição perturbada.

**Atenção:** o roteiro alerta que o centro de massa calculado supondo
simetria dos membros não deve ser aplicado diretamente a tarefas
unipodais ou assimétricas sem justificativa. Considere um CM parcial ou
discuta a limitação do modelo.

### Tarefa 2 --- Afundo

**Condições:** afundo sem carga e afundo com mochila pesada.

-   [ ] Calcular o ângulo do joelho ao longo do movimento.
-   [ ] Identificar o ângulo máximo de flexão do joelho.
-   [ ] Calcular a amplitude angular do joelho (máximo menos mínimo).
-   [ ] Calcular o deslocamento vertical do quadril, se pertinente.
-   [ ] Comparar o afundo sem carga com o afundo com mochila.

### Tarefa 3 --- Elevação dos braços à frente

**Condições:** elevação dos braços à frente sem carga e segurando uma
mochila pesada, em vista lateral.

-   [ ] Definir os marcadores e segmentos usados para calcular o ângulo
    do ombro.
-   [ ] Calcular o ângulo de flexão do ombro ao longo do movimento.
-   [ ] Identificar a amplitude angular dos ombros.
-   [ ] Calcular a inclinação angular do tronco, se pertinente.
-   [ ] Calcular a velocidade angular dos ombros, se pertinente.
-   [ ] Comparar a condição sem carga com a condição segurando a
    mochila.

**Resultado esperado da etapa 4:** métricas calculadas para todas as
tentativas válidas, usando os mesmos critérios nas condições comparadas.

## 5. Análise e comparação dos resultados

-   [ ] Calcular as métricas para cada réplica individualmente.
-   [ ] Calcular a média das réplicas de cada condição.
-   [ ] Calcular uma medida de dispersão dos resultados.
-   [ ] Comparar condição base e variação usando as mesmas métricas e o
    mesmo trecho do movimento.
-   [ ] Gerar gráficos sobrepondo as curvas das duas condições.
-   [ ] Normalizar o tempo em porcentagem da tarefa quando as durações
    forem diferentes.
-   [ ] Identificar as diferenças observadas entre as condições.
-   [ ] Avaliar o tamanho das diferenças em relação à variação entre
    réplicas.
-   [ ] Classificar cada hipótese como sustentada, não sustentada ou
    inconclusiva pelos dados.
-   [ ] Registrar limitações que afetem a interpretação.

**Resultado esperado:** tabelas comparativas, gráficos e interpretação
fundamentada nos dados.

## 6. Preparação dos materiais do relatório

-   [ ] Criar os gráficos finais com títulos.
-   [ ] Identificar os eixos e incluir unidades.
-   [ ] Incluir legendas com tarefa, condição e réplica.
-   [ ] Preparar tabelas com os valores das métricas por réplica.
-   [ ] Preparar tabelas com médias e dispersões.
-   [ ] Salvar imagens dos bonecos palito em instantes representativos
    de cada tarefa.
-   [ ] Organizar os códigos MATLAB utilizados.
-   [ ] Conferir se os scripts permitem reproduzir os resultados.

**Resultado esperado:** figuras, tabelas e códigos prontos para compor o
relatório.

## 7. Elaboração do relatório

Seguir a estrutura indicada no roteiro:

-   [ ] Introdução.
-   [ ] Objetivos e hipóteses.
-   [ ] Materiais e métodos.
-   [ ] Resultados e discussão --- Tarefa 1.
-   [ ] Resultados e discussão --- Tarefa 2.
-   [ ] Resultados e discussão --- Tarefa 3.
-   [ ] Conclusão.
-   [ ] Referências.
-   [ ] Apêndice de código.

### Conferência do conteúdo mínimo

-   [ ] Incluir tabela com as três perguntas, condições comparadas e
    métricas escolhidas.
-   [ ] Descrever o setup da coleta.
-   [ ] Incluir o mapa dos marcadores.
-   [ ] Apresentar o modelo de segmentos corporais.
-   [ ] Informar os parâmetros de processamento.
-   [ ] Apresentar curvas comparativas das condições.
-   [ ] Apresentar tabela de métricas por réplica.
-   [ ] Responder à pergunta de pesquisa de cada tarefa.
-   [ ] Discutir as principais limitações da análise 2D e das hipóteses
    do modelo.
-   [ ] Conferir eixos, unidades, legendas e identificação de tarefa,
    condição e réplica em todas as figuras.

## 8. Revisão e entrega

-   [ ] Revisar cálculos, unidades e convenções angulares.
-   [ ] Conferir se os gráficos correspondem aos dados e às condições
    corretas.
-   [ ] Conferir se as conclusões respondem às perguntas de pesquisa.
-   [ ] Verificar se os scripts não dependem de caminhos locais fixos.
-   [ ] Exportar o relatório em PDF.
-   [ ] Conferir os nomes dos integrantes.
-   [ ] Separar os scripts MATLAB (`.m`).
-   [ ] Separar os arquivos de dados necessários para reproduzir os
    resultados.
-   [ ] Conferir todos os arquivos antes da entrega.

------------------------------------------------------------------------

## Observações importantes do roteiro

-   Usar pelo menos uma réplica válida de cada condição de cada tarefa;
    o uso das três réplicas é recomendado.
-   Filtrar as coordenadas antes de calcular derivadas.
-   Descartar uma pequena margem nas bordas do sinal (por exemplo,
    0,15 s) ao procurar picos de derivadas e integrar potência.
-   Comparar as mesmas métricas no mesmo trecho do movimento.
-   A projeção do centro de massa na base é uma medida geométrica; não é
    centro de pressão nem prova, isoladamente, de equilíbrio.
-   Movimentos fora do plano, perspectiva e artefatos de tecido mole
    podem alterar comprimentos e ângulos aparentes.
-   Não é obrigatório que os resultados confirmem as hipóteses;
    resultados contrários ou inconclusivos são válidos quando discutidos
    com base nos dados.

## Controle de progresso

  Etapa                          Status
  ------------------------------ ----------
  1\. Organização dos dados      Pendente
  2\. Preparação no MATLAB       Pendente
  3\. Filtragem dos dados        Pendente
  4\. Cálculo das métricas       Pendente
  5\. Análise e comparação       Pendente
  6\. Preparação dos materiais   Pendente
  7\. Elaboração do relatório    Pendente
  8\. Revisão e entrega          Pendente
