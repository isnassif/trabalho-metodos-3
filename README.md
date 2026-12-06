# Trabalho Métodos 3 — Etapa 1 (parte de Ikhlas)

Implementação em GNU Octave para a dinâmica do motor CC:

\[
J\,\frac{d\omega}{dt}+b\omega=\tau,
\qquad \tau=6,\; b=1{,}2,\; J=4+0{,}5N,
\qquad \omega(0)=0.
\]

O intervalo é `t = 0..12 s`, com `h = 2 s` e `h = 0.5 s`. O número do grupo `N` **não foi presumido**: ele deve ser informado explicitamente.

## Arquivos

- `parametros.m`: cria a estrutura de parâmetros a partir de `numero_grupo`.
- `solucao_analitica.m`: calcula a solução exata.
- `euler.m`, `heun.m` e `ponto_medio.m`: métodos numéricos solicitados.
- `teste_etapa1.m`: executa os métodos, apresenta `omega(12)`, erro absoluto e erro relativo percentual.

## Como executar

1. Abra esta pasta no GNU Octave.
2. Em `teste_etapa1.m`, substitua `numero_grupo = [];` pelo número correto do grupo.
3. Execute `teste_etapa1`.

Os métodos também podem ser chamados de forma modular, por exemplo:

```octave
p = parametros(3);
[t, omega] = heun(p, 0.5);
```

## Resposta — Questão 2 da Etapa 3

Para a equação do motor, a função de inclinação é afim e autônoma:
`f(omega) = (tau - b*omega)/J = a + c*omega`.
Em cada passo, Heun produz
`omega_(n+1) = omega_n + h*f(omega_n) + (h^2/2)*c*f(omega_n)`.
O método do ponto médio produz a mesma expressão, pois avalia `f` em
`omega_n + (h/2)*f(omega_n)` e `f` é linear. Assim, com a mesma condição
inicial e o mesmo passo, os dois métodos geram os mesmos valores (salvo
arredondamento de máquina) e, portanto, os mesmos erros relativos. Ambos são
de segunda ordem; reduzir `h` de 2 s para 0,5 s tende a reduzir o erro global.
