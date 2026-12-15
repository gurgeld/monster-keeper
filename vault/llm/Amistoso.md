# Amistoso

Partida opcional, com aposta. Parte de [[Visão geral]]. Ver também [[Campeonato]], [[Rivais]] e [[Calendário]].

Decidido na revisão das mudanças de dezembro de 2026 (`vault/human/changes-v3.md`, seção 2.2.3).

## Regras

- **Semanas do ano:** 1, 4, 9, 11, 14, 17, 19, 22, 24, 27, 30, 32, 35, 37, 40, 43, 45, 48 e 50.
- **Marcação** (v0.4): em qualquer semana, o jogador marca 1 dragão e o valor da aposta para o **próximo** Amistoso. Ele não pode marcar para os Amistosos seguintes. O prazo vai até o clique que passa a semana do Amistoso.
- O jogador pode pôr vários dragões em Amistosos na mesma semana. Um mesmo dragão faz no máximo 1 competição por semana. Um dragão com partida do [[Campeonato]] nessa semana não pode jogar o Amistoso.
- **Oponente:** o [[Rivais|Rival]] do Reino do Leste com a menor distância:

  ```
  distância = |V_R − V_J| ÷ V_J + |MR_R − MR_J| ÷ MR_J
  ```

  V = Vitalidade, MR = média das 3 resistências, J = dragão do jogador, R = Rival. Se 2 Rivais têm a mesma distância, decide a seed.
- O jogo escolhe o oponente **no início da semana do Amistoso**, com os valores dessa semana. Antes disso, a tela mostra o **oponente provável** (o mais próximo agora) e todos os stats dele. *Decisão do Daniel, por enquanto.*
- Um Rival pode lutar no Amistoso na mesma semana de uma partida dele no Campeonato, porque não tem atributos de estado.
- **Aposta:** de 1 até todo o dinheiro do jogador, paga na marcação.
- **Cancelamento:** o jogador pode cancelar a marcação até o clique que passa a semana anterior ao Amistoso. A aposta volta.
- **Dragão perdido:** se o dragão morre ou é vendido antes do Amistoso, a marcação é cancelada e a aposta volta.
- O jogo recusa a marcação de um dragão que tem partida do [[Campeonato]] na semana do próximo Amistoso.
- O jogo recusa a marcação de um **filhote** (semanas 0 a 14 na semana do Amistoso). Ver [[Vida do dragão]]. (v0.5)
  - Vitória: o jogador recebe o dobro da aposta.
  - Empate: o jogador recebe a aposta de volta.
  - Derrota: o jogador perde a aposta.
- O Amistoso muda o [[Prestígio]] e os [[Atributos de estado]] como qualquer competição.

## Decisões da implementação (ticket #86)

Pontos que a nota não fixava. As semanas ficam em `project/data/rules.tres`.

- **V_J** é a Vitalidade da ficha (com o fator de idade), sem o efeito da Fadiga e da Tensão. A luta usa a Fadiga e a Tensão de antes da luta (v0.5: depois da ação da semana).
- ~~**O oponente fica fixo na confirmação.**~~ *Substituído (v0.4):* o oponente é escolhido no início da semana do Amistoso.
- **Empate na distância:** a seed de cada par (dragão, Rival) naquela semana decide. A ordem dos Rivais na lista não muda o resultado.
- ~~**Sem cancelamento.**~~ *Substituído (v0.4):* ver "Cancelamento" e "Dragão perdido" acima.
- **W.O.:** um dragão com Motivação −100 pode entrar no Amistoso. Na semana, ele descansa, perde a aposta e não luta. A Motivação não muda pelo resultado, e o encontro não entra no histórico.

*Mudança (v0.4, `vault/human/changes-v0-4.md`), decisão do Daniel:* antes, o jogador escolhia o dragão só na semana do Amistoso, e o oponente ficava fixo na confirmação. Com a marcação antes, a Vitalidade do dragão pode mudar até a semana do Amistoso. Por isso, o oponente é escolhido nessa semana, e o jogador pode cancelar.

## Decisões da implementação (ticket #100)

- **Marcação na semana do Amistoso:** o jogo escolhe o oponente logo na marcação. O jogador não pode cancelar essa marcação, porque o prazo já passou.
- **Oponente provável:** é a mesma conta do oponente, com os valores de agora e a seed da semana do Amistoso. Se nada mudar até essa semana, o oponente provável é o oponente.
- **Substituto no Campeonato ou no Torneio Imperial:** o jogo recusa como substituto um dragão marcado para um Amistoso numa semana em que o substituto tem partida. O jogador cancela a marcação primeiro.

## Risco a testar

A luta não tem sorteio: o resultado vem só dos stats, das resistências, da idade e dos atributos de estado. O jogador vê todos os stats do oponente, então pode saber o resultado antes de apostar e apostar tudo só quando vai ganhar. Com 19 semanas de Amistoso por ano e vários dragões, isso pode virar uma fonte de dinheiro e de prestígio sem risco.

O Daniel escolheu mostrar tudo enquanto testa. As alternativas, se o teste mostrar o problema: mostrar só a Vitalidade e a média das resistências, ou pôr um fator aleatório na luta.
