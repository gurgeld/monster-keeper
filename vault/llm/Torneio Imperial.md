# Torneio Imperial

Competição mata-mata entre os melhores dos 4 reinos. Parte de [[Visão geral]]. Ver também [[Campeonato]] e [[Calendário]].

Decidido na revisão das mudanças de dezembro de 2026 (`vault/human/changes-v3.md`, seção 2.2.2). Os números marcados como iniciais são para ajustar no balanceamento.

## Participantes

- Os **2 primeiros da Divisão A** do [[Campeonato]] de cada reino. São 8 dragões.
- O Campeonato do ano N classifica para o Imperial do **ano N+1**. *Decisão do Daniel.*
- **Ano 1:** não há Campeonato anterior. Entram os 2 [[Rivais]] com mais Vitalidade da Divisão A de cada reino.
- Se o jogador se classifica, ele luta com **o mesmo dragão do Campeonato**. Se o dragão morre, o jogador escolhe um substituto, como no Campeonato. *Decisão do Daniel.*

## Chaves

As semanas são do ano N+1.

| Semana | Partida |
|---|---|
| 1 | Quartas 1: 1º Norte × 2º Leste |
| 1 | Quartas 2: 1º Sul × 2º Oeste |
| 4 | Quartas 3: 1º Leste × 2º Sul |
| 4 | Quartas 4: 1º Oeste × 2º Norte |
| 7 | Semifinal 1: vencedor Q1 × vencedor Q2 |
| 7 | Semifinal 2: vencedor Q3 × vencedor Q4 |
| 10 | Disputa do 3º: perdedor S1 × perdedor S2 |
| 10 | Final: vencedor S1 × vencedor S2 |

- **Empate:** vence o dragão com mais Vitalidade. Se ainda houver empate, decide a seed.
- A partida não usa a ação da semana do dragão, como no [[Campeonato]] (v0.4).

## Prêmios

Valores iniciais. O 1º recebe também um ovo.

| 1º | 2º | 3º | Raridade do ovo do 1º (médias dos graus 0, 1, 2) |
|---|---|---|---|
| 10000 | 5000 | 2500 | 2,0 / 1,0 / −0,5 |

**Por quê uma raridade nova:** o ovo do Imperial deve ser melhor que o ovo da Divisão A, porque só 1 de 8 campeões o ganha.

## Venda

O jogador não pode vender o dragão classificado, desde a classificação (semana 39 do ano N) até o fim da participação dele no Imperial.

*Leitura:* o Daniel disse "semanas 1 a 10". Estendi o bloqueio às semanas 40 a 52, quando o dragão já está classificado. Sem isso, o jogador poderia vender o dragão e mudar o participante sem que ele morresse.

## Decisões da implementação (ticket #85)

Pontos que as notas não fixavam. *Decisões da LLM, a confirmar com o Daniel.* Os números ficam em `project/data/championship_rules.tres`.

- **Classificação:** o jogo monta o Imperial do ano seguinte depois das partidas da semana 39, antes da subida e da queda. A classificação usa a tabela da Divisão A, com o mesmo desempate do [[Campeonato]].
- **Ano 1:** o desempate da Vitalidade é a seed.
- **Rival aposentado:** um Rival classificado que se aposenta no fim da temporada fica no mundo até o Imperial acabar. Ele não treina na semana 1, porque saiu do Campeonato.
- **Empate na partida:** o resultado da luta continua empate. A Motivação e o [[Prestígio]] mudam pelo empate (o prestígio não muda), mas o vencedor da chave sai da Vitalidade e depois da seed.
- **Fim da participação:** acontece na semana da última partida do jogador: a derrota nas quartas, ou a semana 10 (final ou disputa do 3º). Nessa semana, o jogo paga o prêmio, dá o ovo e grava a colocação do dragão. A venda volta a ser possível.
- **Colocação:** 1º a 4º, ou "eliminado nas quartas". A colocação fica com o dragão que joga a última partida do jogador. O memorial mostra as colocações do Imperial.
- **Substituto e W.O.:** como no Campeonato. O jogador escolhe o substituto a qualquer momento depois da morte, sem custo. Sem dragão no clique da semana da partida, a partida é derrota por W.O. Uma recusa por Motivação também é derrota por W.O.
- **Avisos:** a semana com partida do jogador e o fim da participação. **Pendências:** "Escolher substituto" e a partida desta semana.
