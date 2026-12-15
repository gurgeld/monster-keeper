# Simulação do Campeonato

Medida dos números iniciais do [[Campeonato]], dos [[Rivais]] e do [[Prestígio]]. Não é regra: é o porquê dos números.

**Mudança (v0.5, ticket #109):** a simulação rodou de novo com a fórmula nova do treino (ver [[Treino semanal]]). *Decisão do Daniel:* aceitar o resultado, sem meta. Os números de entrada dos [[Rivais]] (20 a 45 semanas, +10 por temporada) não mudaram.

Script: `etc/sim/v3_balance.gd`. Ele usa as classes de lógica do jogo (genoma, Gerador de Ovo, treino, luta). Para rodar:

```
cd project && godot --headless --path . --script ../etc/sim/v3_balance.gd -- 20 45 10
```

Os 3 números são: semanas mínimas e máximas de treino do Rival novo, e semanas de treino por temporada.

## O que o modelo faz

- Um reino com 3 divisões. 20 temporadas para chegar ao regime e depois 40 temporadas medidas, com subida, queda, exclusão, aposentadoria (4 a 6 temporadas) e a cadeia de vagas.
- Dragões do jogador com 3 genéticas: a da loja (1ª geração), a do ovo do 1º da C e a do ovo do 1º da A. São 200 dragões de cada genética.
- O dragão do jogador choca na semana 5 do ano 1 e treina com a fórmula da v0.5 (100, fator de idade, arredondamento para baixo, sem teto) e as regras de [[Atributos de estado]] (refeição normal). Como filhote (semanas 0 a 14), ele sempre descansa. Depois, ele descansa quando a Fadiga chega a 50 e antes de uma partida, se a Fadiga passa de 30.
- Os Rivais treinam com a mesma fórmula e o fator de idade 1.
- Na luta, a Fadiga e a Tensão do dragão do jogador entram com as perdas da luta. Os Rivais lutam com Fadiga e Tensão 0.

## Limites

- O modelo não tem Motivação, Amistosos, procriação nem dinheiro gasto.
- Na semana de partida, o dragão do modelo não treina. A ordem da semana da v0.5 permite treinar e jogar na mesma semana (ver [[Treino semanal]]), mas o modelo não usa isso.
- O jogador do modelo joga em todas as divisões em todos os anos. A tabela mostra o resultado esperado se ele estivesse naquela divisão.

## Resultado (entrada 20 a 45 semanas, +10 por temporada)

Medido na v0.5 (ticket #109). Pontos de 42 e colocação média de 8. Um dragão da loja:

| Ano | Stat médio | Div C | Div B | Div A |
|---|---|---|---|---|
| 2 | 247 | 3,7 pts, 7,3º | 0,1 pts, 8,0º | 0,4 pts, 7,9º |
| 3 | 370 | 31,4 pts, 2,6º | 10,0 pts, 6,1º | 3,0 pts, 7,5º |
| 4 | 474 | 41,2 pts, 1,1º | 33,4 pts, 2,2º | 15,2 pts, 5,2º |
| 5 | 557 | 42,0 pts, 1,0º | 40,8 pts, 1,1º | 29,1 pts, 2,9º |
| 6 | 617 | 40,5 pts, 1,0º | 28,0 pts, 2,9º | 10,2 pts, 6,3º |

- **Caminho típico da 1ª geração:** C no ano 2 (perto do fim da tabela), sobe da C no ano 3, sobe da B no ano 4 e briga pelo topo da A no ano 5. No ano 6, o fator de idade (≈0,5) derruba o dragão.
- **Com o ovo do 1º da A:** no ano 2, o dragão fica no meio da C (5,6º). Ele sobe da C no ano 3 e da B no ano 4, e fica nos 2 primeiros da A nos anos 5 e 6 (1,3º e 2,5º).
- **Com o ovo do 1º da C:** quase igual à loja, um pouco mais forte. Na A, 4,2º no ano 4 e 1,9º no ano 5.
- **Prêmios da 1ª geração** no caminho típico (anos 2 a 5): cerca de 4700 (0 + 566 + 1616 + 2542). **Prestígio:** cerca de +370 (−114 + 71 + 172 + 236).

**O que mudou com a fórmula da v0.5:** os stats ficam com cerca de 2/3 dos valores antigos (o dragão da loja tem 557 no ano 5, antes 840). O dragão de 1 ano agora fica perto do fim da C, e não no meio: o fator de idade e o arredondamento para baixo cortam o treino do 1º ano. Do ano 3 em diante, o caminho fica quase igual ao antigo, e a 1ª geração briga pelo topo da A no ano 5.

**Por quê os números de entrada:** o Daniel pediu que a Divisão C tenha Rivais que "passaram por um ano de treino", para que um dragão de 1 ano não ganhe com facilidade. Os números foram escolhidos com a fórmula com 200. Com a fórmula da v0.5, eles continuam iguais por decisão do Daniel.

### Resultado antigo (fórmula com 200, saiu)

Histórico. Um dragão da loja:

| Ano | Stat médio | Div C | Div B | Div A |
|---|---|---|---|---|
| 2 | 540 | 15,7 pts, 5,2º | 2,7 pts, 7,5º | 2,3 pts, 7,6º |
| 3 | 720 | 37,3 pts, 1,7º | 24,4 pts, 3,8º | 8,0 pts, 6,5º |
| 4 | 788 | 41,6 pts, 1,0º | 33,8 pts, 2,1º | 18,0 pts, 4,8º |
| 5 | 840 | 41,8 pts, 1,0º | 36,3 pts, 1,7º | 19,2 pts, 4,5º |
| 6 | 885 | 32,1 pts, 2,2º | 7,1 pts, 6,8º | 2,4 pts, 7,6º |

Prêmios no caminho típico: cerca de 4300. Prestígio: cerca de +290.

## Cenários rejeitados

Medidos com a fórmula com 200 (antes da v0.5).

| Entrada, +por temporada | Dragão da loja no ano 2, Div C | Problema |
|---|---|---|
| 20–60, +20 | 3,9 pts, 7,2º | a C fica forte demais; a 1ª geração nunca sai da C |
| 10–40, +8 | 29,5 pts, 2,9º | o dragão de 1 ano já sobe; no ano 3, ganha a B |
| 0–30, +5 | 42 pts, 1º | a C e a B não oferecem desafio |
| 25–50, +15 | 6,3 pts, 6,8º | a 1ª geração não passa da B |
| 15–45, +10 | 20,6 pts, 4,4º | quase igual ao escolhido, mas a 1ª geração ganha a B no ano 4 com folga |
