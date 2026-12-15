# Simulação do Campeonato

Medida dos números iniciais do [[Campeonato]], dos [[Rivais]] e do [[Prestígio]]. Não é regra: é o porquê dos números.

**A rever (v0.5):** os resultados abaixo usam a fórmula do treino com 200. A v0.5 mudou a fórmula (ver [[Treino semanal]]). *Decisão do Daniel:* rodar a simulação de novo, aceitar o resultado e registrar os números novos aqui.

Script: `etc/sim/v3_balance.gd`. Ele usa as classes de lógica do jogo (genoma, Gerador de Ovo, treino, luta). Para rodar:

```
cd project && godot --headless --path . --script ../etc/sim/v3_balance.gd -- 20 45 10
```

Os 3 números são: semanas mínimas e máximas de treino do Rival novo, e semanas de treino por temporada.

## O que o modelo faz

- Um reino com 3 divisões. 20 temporadas para chegar ao regime e depois 40 temporadas medidas, com subida, queda, exclusão, aposentadoria (4 a 6 temporadas) e a cadeia de vagas.
- Dragões do jogador com 3 genéticas: a da loja (1ª geração), a do ovo do 1º da C e a do ovo do 1º da A. São 200 dragões de cada genética.
- O dragão do jogador choca na semana 5 do ano 1 e treina com a fórmula com 200 e as regras novas de [[Atributos de estado]] (refeição normal). Ele descansa quando a Fadiga chega a 50 e antes de uma partida, se a Fadiga passa de 30.
- Na luta, a Fadiga e a Tensão do dragão do jogador entram com as perdas da luta. Os Rivais lutam com Fadiga e Tensão 0.

## Limites

- O modelo não tem Motivação, Amistosos, procriação nem dinheiro gasto.
- O jogador do modelo joga em todas as divisões em todos os anos. A tabela mostra o resultado esperado se ele estivesse naquela divisão.

## Resultado (entrada 20 a 45 semanas, +10 por temporada)

Pontos de 42 e colocação média de 8. Um dragão da loja:

| Ano | Stat médio | Div C | Div B | Div A |
|---|---|---|---|---|
| 2 | 540 | 15,7 pts, 5,2º | 2,7 pts, 7,5º | 2,3 pts, 7,6º |
| 3 | 720 | 37,3 pts, 1,7º | 24,4 pts, 3,8º | 8,0 pts, 6,5º |
| 4 | 788 | 41,6 pts, 1,0º | 33,8 pts, 2,1º | 18,0 pts, 4,8º |
| 5 | 840 | 41,8 pts, 1,0º | 36,3 pts, 1,7º | 19,2 pts, 4,5º |
| 6 | 885 | 32,1 pts, 2,2º | 7,1 pts, 6,8º | 2,4 pts, 7,6º |

- **Caminho típico da 1ª geração:** C no ano 2 (meio da tabela), sobe da C no ano 3, sobe da B no ano 4 e fica no meio da A no ano 5. No ano 6, o fator de idade (≈0,5) derruba o dragão.
- **Com o ovo do 1º da A:** o dragão sobe da C no ano 2 e fica nos 2 primeiros da A nos anos 4 e 5.
- **Prêmios da 1ª geração** no caminho típico: cerca de 4300 (52 + 1094 + 1852 + 1298). **Prestígio:** cerca de +290.

**Por quê esta escolha:** o Daniel pediu que a Divisão C tenha Rivais que "passaram por um ano de treino", para que um dragão de 1 ano não ganhe com facilidade. Com estes números, o dragão de 1 ano da loja fica no meio da C, e só uma genética melhor briga pelo topo da A.

## Cenários rejeitados

| Entrada, +por temporada | Dragão da loja no ano 2, Div C | Problema |
|---|---|---|
| 20–60, +20 | 3,9 pts, 7,2º | a C fica forte demais; a 1ª geração nunca sai da C |
| 10–40, +8 | 29,5 pts, 2,9º | o dragão de 1 ano já sobe; no ano 3, ganha a B |
| 0–30, +5 | 42 pts, 1º | a C e a B não oferecem desafio |
| 25–50, +15 | 6,3 pts, 6,8º | a 1ª geração não passa da B |
| 15–45, +10 | 20,6 pts, 4,4º | quase igual ao escolhido, mas a 1ª geração ganha a B no ano 4 com folga |
