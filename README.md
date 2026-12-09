
# Motor CC — Grupo 7

Integração de código: Lucas Guerra. Parâmetros: J = 7,5 kg·m²,
torque = 6 N·m, atrito = 1,2 N·m·s/rad e velocidade inicial nula.

## Execução

Abra a pasta do projeto no GNU Octave e execute:

```octave
main
```

Esse script chama os códigos dos integrantes nas pastas originais, adaptando
as interfaces de Euler/Heun/Ponto Médio e RK3/RK4.

Para executar ou entregar apenas um arquivo, utilize:

```octave
motor_cc_final
```

O arquivo único incorpora as implementações dos métodos, antes do bloco de
execução, e funciona sem os outros arquivos `.m`. Não é necessário executar
os dois scripts: ambos fazem os mesmos cálculos. No arquivo único, as funções
recebem o prefixo `mc_` para evitar conflito com funções externas.

## Saídas

Os scripts criam a pasta `resultados` junto ao arquivo executado, contendo:

- `tabela_etapa1.csv`: dez linhas com velocidade final e erros dos cinco métodos
  para h = 2 s e h = 0,5 s.
- `tabela_etapa2.csv`: nove combinações de regra e malha, com deslocamento,
  número de pontos efetivamente usados e erros. A coluna `h_rk4_s` identifica
  o passo da malha de origem; as regras simples selecionam os pontos exigidos
  pelo enunciado (extremos; 0/6/12; ou 0/4/8/12).
- `pontos_rk4_h2.csv` e `pontos_rk4_h05.csv`: pontos discretos do RK4.
- `pontos_rk4.mat` e `resultados_completos.mat`: vetores e tabelas numéricas.
- `grafico_etapa1.png`: comparação dos cinco métodos com h = 2 s e a solução
  analítica. Heun e Ponto Médio se sobrepõem neste modelo linear.

Os erros relativos são calculados como `100 * abs(valor - exato) / abs(exato)`.
A integração numérica recebe exclusivamente os pontos RK4, sem substituir as
velocidades pela solução analítica. Todos os métodos são implementados
manualmente, sem resolvedores prontos de EDO ou quadratura.

Valores de referência: omega(12) = 4,266965189348 rad/s e
theta = 33,331467566573 rad.

## Verificação realizada

Uma conferência independente das recorrências confirmou os dez resultados
da EDO e as nove integrais, incluindo os valores já registrados na Etapa 2.
Também foram conferidas a exatidão polinomial das regras de integração e a
incorporação dos onze corpos de função no arquivo único.

O GNU Octave não foi encontrado neste computador. A execução no interpretador
Octave e a inspeção do gráfico gerado ainda precisam ser feitas; a conferência
numérica independente não substitui essa execução.

## Relatório final

O relatório completo está em `resultados/Relatorio_Motor_CC_Grupo_7.pdf`,
com três páginas: identificação do Grupo 7 e modelo, gráfico comparativo,
tabelas das Etapas 1 e 2, pontos discretos do RK4 e respostas às quatro
questões da Etapa 3. O texto editável está em `relatorio_motor_cc_grupo7.md`.

Na Questão 3, Simpson 1/3 Composto com n = 6 apresentou erro de 0,01072653%
usando 7 pontos, enquanto Trapézio Composto com n = 24 apresentou erro de
0,04268703% usando 25 pontos. Portanto, Simpson foi mais preciso com menos
pontos neste caso.

As dez aproximações finais da EDO e as nove integrais dos arquivos CSV foram
conferidas por cálculo independente. O PDF foi renderizado e revisado nas
três páginas. Essa revisão não substitui a execução do script no GNU Octave.
