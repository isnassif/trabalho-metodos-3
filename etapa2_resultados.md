# Etapa 2 e Questão 3 — Felipe Amorim

- **Grupo:** 7
- **Momento de inércia ($J$):** $J = 4,0 + 0,5 \times 7 = 7,50\ \text{kg}\cdot\text{m}^2$
- **Parâmetros do modelo:** $\tau = 6,0\ \text{N}\cdot\text{m}$, $b = 1,2\ \text{N}\cdot\text{m}\cdot\text{s/rad}$, $\omega(0) = 0\ \text{rad/s}$, $t \in [0, 12]\ \text{s}$
- **Pontos utilizados:** exclusivamente os pontos discretos $(t_i, \omega_i)$ obtidos pelo método **RK4** nas malhas $h = 2\ \text{s}$ ($n = 6$) e $h = 0,5\ \text{s}$ ($n = 24$).

## 1. Integral Analítica Exata

$$\theta = \int_{0}^{12} \frac{\tau}{b}\left(1 - e^{-(b/J)t}\right) dt = \frac{\tau}{b}\left[t - \frac{J}{b}\left(1 - e^{-(b/J)t}\right)\right]_{0}^{12}$$

Substituindo os parâmetros do Grupo 7 ($\tau/b = 5$, $J/b = 6,25$, $b/J = 0,16$):

$$\theta_{\text{exata}} = 5 \left[12 - 6,25\left(1 - e^{-1,92}\right)\right] = 33,33146757\ \text{rad}$$

## 2. Tabela Consolidada da Etapa 2

| Malha | Regra de Integração | Pontos usados | $\theta$ numérico (rad) | Erro absoluto (rad) | Erro relativo (%) |
| :--- | :--- | :---: | :---: | :---: | :---: |
| $h = 2\ \text{s}$ ($n = 6$) | Trapézio Simples ($t = 0, 12$) | 2 | 25,60082668 | $7,73064088 \times 10^{0}$ | 23,19322084% |
| $h = 2\ \text{s}$ ($n = 6$) | Simpson 1/3 Simples ($t = 0, 6, 12$) | 3 | 33,21621431 | $1,15253257 \times 10^{-1}$ | 0,34577912% |
| $h = 2\ \text{s}$ ($n = 6$) | Simpson 3/8 Simples ($t = 0, 4, 8, 12$) | 4 | 33,27850624 | $5,29613294 \times 10^{-2}$ | 0,15889288% |
| $h = 2\ \text{s}$ ($n = 6$) | Trapézio Composto ($n = 6$) | 7 | 33,10227688 | $2,29190691 \times 10^{-1}$ | 0,68761056% |
| $h = 2\ \text{s}$ ($n = 6$) | Simpson 1/3 Composto ($n = 6$) | 7 | 33,32789226 | $3,57530934 \times 10^{-3}$ | 0,01072653% |
| $h = 2\ \text{s}$ ($n = 6$) | Simpson 3/8 Composto ($n = 6$, 2 blocos) | 7 | 33,32601556 | $5,45200680 \times 10^{-3}$ | 0,01635694% |
| $h = 0,5\ \text{s}$ ($n = 24$) | Trapézio Composto ($n = 24$) | 25 | 33,31723935 | $1,42282148 \times 10^{-2}$ | 0,04268703% |
| $h = 0,5\ \text{s}$ ($n = 24$) | Simpson 1/3 Composto ($n = 24$) | 25 | 33,33145498 | $1,25852592 \times 10^{-5}$ | 0,00003776% |
| $h = 0,5\ \text{s}$ ($n = 24$) | Simpson 3/8 Composto ($n = 24$, 8 blocos) | 25 | 33,33144741 | $2,01548102 \times 10^{-5}$ | 0,00006047% |

*Valor de referência (integral analítica exata): $\theta_{\text{exata}} = 33,33146757\ \text{rad}$.*

## 3. Resposta da Questão 3 (Etapa 3 — Análise Crítica)

**3. Custo computacional vs. precisão (Integração):** É claramente mais vantajoso utilizar **Simpson 1/3 Composto com $n = 6$**, pois essa alternativa entregou maior precisão utilizando muito menos pontos. Com apenas 7 pontos ($h = 2\ \text{s}$), Simpson 1/3 Composto obteve $\theta = 33,32789226\ \text{rad}$ e erro relativo de **0,010727%**, enquanto o Trapézio Composto com $n = 24$ (25 pontos, $h = 0,5\ \text{s}$) alcançou $\theta = 33,31723935\ \text{rad}$ e erro relativo de **0,042687%** — quase 4 vezes maior mesmo exigindo 4 vezes mais subintervalos. Isso ocorre porque a regra de Simpson 1/3 possui erro de truncamento de quarta ordem, $O(h^4)$, superando com folga a convergência de segunda ordem, $O(h^2)$, do método dos Trapézios para funções suaves como $\omega(t)$.

## 4. Arquivos Entregues (em `Códigos/`)

- `Códigos/integral_analitica.m` — cálculo da integral analítica exata $\theta$.
- `Códigos/trapezio.m` — implementação manual do Trapézio Simples e Composto.
- `Códigos/simpson13.m` — implementação manual de Simpson 1/3 Simples e Composto.
- `Códigos/simpson38.m` — implementação manual de Simpson 3/8 Simples e Composto.
- `Códigos/teste_etapa2.m` — script de execução e validação da Etapa 2 para o Grupo 7.
