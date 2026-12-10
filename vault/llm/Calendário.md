# Calendário

Como o jogo conta o tempo. Parte de [[Visão geral]]. Ver também [[Campeonato]], [[Torneio Imperial]] e [[Amistoso]].

Decidido na revisão das mudanças de dezembro de 2026 (`vault/human/changes-v3.md`, seção 2.1).

## Unidades

| Unidade | Tamanho |
|---|---|
| Semana | a unidade mínima. Cada dragão tem 1 ação por semana. |
| Mês | 4 semanas. Os meses têm números (1 a 13). |
| Estação | 13 semanas: primavera, verão, outono, inverno. |
| Ano | 52 semanas = 4 estações = 13 meses. |

- Todo ano começa na semana 1, que é também o início do mês 1 e da primavera.
- O jogo começa na **semana 1 do ano 1**.
- Uma semana do jogo é uma semana absoluta (1, 2, 3, …). O jogo calcula o resto:
  - ano = `(semana − 1) ÷ 52 + 1` (divisão inteira);
  - semana do ano = `(semana − 1) mod 52 + 1`;
  - mês = `(semana do ano − 1) ÷ 4 + 1`;
  - estação = `(semana do ano − 1) ÷ 13`: 0 primavera, 1 verão, 2 outono, 3 inverno.
- A tela mostra a data assim: "Ano 2 · Mês 3 · Semana 10 · Primavera". "Semana 10" é a semana do ano.
- A idade do dragão continua em semanas.

**Por quê só para mostrar:** *decisão do Daniel.* Por enquanto, a estação e o mês não mudam nenhuma regra. O ano marca a [[Campeonato|temporada]].

**Consequência:** a troca da loja a cada 4 semanas (semanas 5, 9, 13…) cai sempre no início de um mês.

## Semanas fixas de cada ano

| Semanas do ano | Evento |
|---|---|
| 1, 4, 7, 10 | [[Torneio Imperial]] |
| 1 a 12 | fim da janela de inscrição do [[Campeonato]] (fecha no clique que passa a semana 12) |
| 13, 15, …, 39 (ímpares) | partidas do [[Campeonato]] |
| 40 a 52 | início da janela de inscrição da próxima temporada |
| 1, 4, 9, 11, 14, 17, 19, 22, 24, 27, 30, 32, 35, 37, 40, 43, 45, 48, 50 | [[Amistoso]] |
