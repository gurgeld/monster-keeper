# Amistoso

Partida opcional, com aposta. Parte de [[Visão geral]]. Ver também [[Campeonato]], [[Rivais]] e [[Calendário]].

Decidido na revisão das mudanças de dezembro de 2026 (`vault/human/changes-v3.md`, seção 2.2.3).

## Regras

- **Semanas do ano:** 1, 4, 9, 11, 14, 17, 19, 22, 24, 27, 30, 32, 35, 37, 40, 43, 45, 48 e 50.
- O jogador escolhe 1 dragão e o valor da aposta, até o clique que passa a semana.
- O jogador pode pôr vários dragões em Amistosos na mesma semana. Um mesmo dragão faz no máximo 1 competição por semana. Um dragão com partida do [[Campeonato]] nessa semana não pode jogar o Amistoso.
- **Oponente:** o [[Rivais|Rival]] do Reino do Leste com a menor distância:

  ```
  distância = |V_R − V_J| ÷ V_J + |MR_R − MR_J| ÷ MR_J
  ```

  V = Vitalidade, MR = média das 3 resistências, J = dragão do jogador, R = Rival. Se 2 Rivais têm a mesma distância, decide a seed.
- O jogador **vê o oponente e todos os stats dele** antes de confirmar. *Decisão do Daniel, por enquanto.*
- Um Rival pode lutar no Amistoso na mesma semana de uma partida dele no Campeonato, porque não tem atributos de estado.
- **Aposta:** de 1 até todo o dinheiro do jogador, paga ao confirmar.
  - Vitória: o jogador recebe o dobro da aposta.
  - Empate: o jogador recebe a aposta de volta.
  - Derrota: o jogador perde a aposta.
- O Amistoso muda o [[Prestígio]] e os [[Atributos de estado]] como qualquer competição.

## Risco a testar

A luta não tem sorteio: o resultado vem só dos stats, das resistências, da idade e dos atributos de estado. O jogador vê todos os stats do oponente, então pode saber o resultado antes de apostar e apostar tudo só quando vai ganhar. Com 19 semanas de Amistoso por ano e vários dragões, isso pode virar uma fonte de dinheiro e de prestígio sem risco.

O Daniel escolheu mostrar tudo enquanto testa. As alternativas, se o teste mostrar o problema: mostrar só a Vitalidade e a média das resistências, ou pôr um fator aleatório na luta.
