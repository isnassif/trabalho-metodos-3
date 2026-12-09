# Dinâmica de um motor CC

Grupo 7 — J = 7,5 kg·m².

## Etapa 1

dω/dt = 0,8 − 0,16ω; ω(0) = 0.

ω(t) = 5(1 − e^(−0,16t)); ω(12) = 4,26696519 rad/s.

![Gráfico comparativo](resultados/grafico_etapa1.png)

| Método | h = 2 s ω(12) | Erro (%) | h = 0,5 s ω(12) | Erro (%) |
|---|---:|---:|---:|---:|
| Euler | 4,50566259 | 5,594079 | 4,32410714 | 1,339171 |
| Heun | 4,23583507 | 0,729561 | 4,26536925 | 0,037402 |
| Ponto Médio | 4,23583507 | 0,729561 | 4,26536925 | 0,037402 |
| RK3 | 4,26944725 | 0,058169 | 4,26699720 | 0,000750 |
| RK4 | 4,26680445 | 0,003767 | 4,26696468 | 0,000012 |

## Etapa 2

θ exato = 33,33146757 rad. Integração exclusiva dos pontos RK4.

| Regra | h RK4 (s) | Pontos usados | θ (rad) | Erro (%) |
|---|---:|---:|---:|---:|
| Trapézio Simples | 2,0 | 2 | 25,60082668 | 23,19322084 |
| Simpson 1/3 Simples | 2,0 | 3 | 33,21621431 | 0,34577912 |
| Simpson 3/8 Simples | 2,0 | 4 | 33,27850624 | 0,15889288 |
| Trapézio Composto | 2,0 | 7 | 33,10227688 | 0,68761056 |
| Simpson 1/3 Composto | 2,0 | 7 | 33,32789226 | 0,01072653 |
| Simpson 3/8 Composto | 2,0 | 7 | 33,32601556 | 0,01635694 |
| Trapézio Composto | 0,5 | 25 | 33,31723935 | 0,04268703 |
| Simpson 1/3 Composto | 0,5 | 25 | 33,33145498 | 0,00003776 |
| Simpson 3/8 Composto | 0,5 | 25 | 33,33144741 | 0,00006047 |

### Pontos do RK4 com h = 2 s

| t (s) | ω (rad/s) |
|---:|---:|
| 0,0 | 0,00000000 |
| 2,0 | 1,36912213 |
| 4,0 | 2,36334518 |
| 6,0 | 3,08532568 |
| 8,0 | 3,60961028 |
| 10,0 | 3,99033294 |
| 12,0 | 4,26680445 |

### Pontos do RK4 com h = 0,5 s

| t (s) | ω (rad/s) |
|---:|---:|
| 0,0 | 0,00000000 |
| 0,5 | 0,38441813 |
| 1,0 | 0,73928081 |
| 1,5 | 1,06686035 |
| 2,0 | 1,36925439 |
| 2,5 | 1,64839928 |
| 3,0 | 1,90608250 |
| 3,5 | 2,14395410 |
| 4,0 | 2,36353726 |
| 4,5 | 2,56623808 |
| 5,0 | 2,75335452 |
| 5,5 | 2,92608478 |
| 6,0 | 3,08553490 |
| 6,5 | 3,23272592 |
| 7,0 | 3,36860036 |
| 7,5 | 3,49402828 |
| 8,0 | 3,60981285 |
| 8,5 | 3,71669548 |
| 9,0 | 3,81536058 |
| 9,5 | 3,90643996 |
| 10,0 | 3,99051682 |
| 10,5 | 4,06812955 |
| 11,0 | 4,13977513 |
| 11,5 | 4,20591234 |
| 12,0 | 4,26696468 |

## Etapa 3

### Questão 1

Não. Ao reduzir h em quatro vezes, o erro de Euler caiu cerca de 4,2 vezes (5,5941% → 1,3392%); em Heun e Ponto Médio, 19,5 vezes (0,7296% → 0,0374%); no RK3, 77,5 vezes; e no RK4, 313 vezes (0,003767% → 0,000012%). Esses resultados são compatíveis com erros globais de ordens 1, 2, 3 e 4, respectivamente; os fatores teóricos 4, 16, 64 e 256 são limites assintóticos.

### Questão 2

Não houve diferença relevante: Heun e Ponto Médio tiveram o mesmo erro (0,7296% com h = 2 s e 0,0374% com h = 0,5 s). Como f(ω) = 0,8 − 0,16ω é afim, ambos produzem a atualização ωₙ₊₁ = ωₙ + h f(ωₙ) − 0,08h² f(ωₙ). Portanto, geram as mesmas velocidades, salvo arredondamento, e têm o mesmo comportamento de estabilidade neste modelo; nenhum foi mais estável com h = 2 s.

### Questão 3

É mais vantajoso usar Simpson 1/3 Composto com n = 6: foram obtidos 33,32789226 rad e erro de 0,010727% com apenas 7 pontos. O Trapézio Composto com n = 24 usou 25 pontos e apresentou 33,31723935 rad, com erro de 0,042687%. Assim, Simpson entregou erro cerca de quatro vezes menor com menos pontos. Para funções suaves, suas ordens de erro de quadratura são O(h⁴) e O(h²), respectivamente.

### Questão 4

Não. Simpson 1/3 integra as velocidades fornecidas e não corrige os erros gerados por Euler. Com h = 2 s, Euler superestima a velocidade final em 5,5941%, e os erros dos pontos também afetam o deslocamento angular calculado. Uma quadratura mais precisa reduz seu próprio erro de integração, mas não elimina o erro que já está presente na solução numérica da EDO.
