# Prestígio

A fama do jogador. Parte de [[Visão geral]]. Ver também [[Campeonato]], [[Torneio Imperial]], [[Amistoso]] e [[Economia]].

Decidido na revisão das mudanças de dezembro de 2026 (`vault/human/changes-v3.md`, seção 1.1). Os valores são iniciais, para ajustar no balanceamento.

## Regras

- O prestígio **pertence ao jogador**, não ao dragão.
- Vai de **0 a 1000**. O jogo começa com 0 e prende o valor nessa faixa.
- Muda a cada partida de um dragão do jogador, em **todas as competições**, também no Amistoso. *Decisão do Daniel.*
- A vitória soma e a derrota tira o **mesmo valor**. O empate não muda nada. A derrota por W.O. conta como derrota.

| Competição | Valor por partida |
|---|---|
| Amistoso | 3 |
| Campeonato, Divisão C | 10 |
| Campeonato, Divisão B | 20 |
| Campeonato, Divisão A | 40 |
| Torneio Imperial | 80 |

**Por quê o valor depende da competição:** uma vitória contra oponentes mais fortes vale mais.

**Por quê o Amistoso vale pouco:** o jogador vê o oponente antes (ver [[Amistoso]], "Risco a testar") e pode jogar com vários dragões, em 19 semanas por ano.

**Ordem de grandeza** (da [[Simulação do Campeonato]]): um dragão da 1ª geração termina com cerca de 370 de prestígio (v0.5; antes, 300) depois de 4 temporadas. Um jogador que fica no topo da Divisão A ganha cerca de 400 por ano, mais o Imperial. O valor 1000 chega por volta do ano 8 a 10.

## Ovos da loja

- A raridade da loja anda em **linha reta** entre a raridade do prestígio 0 e a do prestígio 1000. O jogo interpola as 6 variáveis (média e desvio de cada grau).
- A troca da loja usa o prestígio da semana da troca.

| Prestígio | Médias dos graus 0, 1, 2 | Desvios |
|---|---|---|
| 0 | −1,5 / −2,5 / −20 (a loja de hoje) | 1 / 1 / 1 |
| 1000 | 0,0 / −1,0 / −2,5 (o ovo do 1º da Divisão B) | 1 / 1 / 1 |

- A média do grau 2 sai de −20, então genes de grau 2 só aparecem na loja com prestígio alto (perto de 850 ou mais).
- O ovo grátis não muda com o prestígio (ver [[Economia]]).

## Decisões da implementação (ticket #87)

Pontos que a nota não fixava. Os valores ficam em `project/data/rules.tres`, e a raridade do prestígio 1000 em `project/data/rarities/shop_top_prestige.tres` (um arquivo próprio, para ajustar sem mudar o ovo do 1º da Divisão B).

- **Divisão da partida:** o Campeonato usa a divisão em que o jogador joga na temporada da partida.
- **Ordem na semana:** o prestígio muda logo depois de cada partida. A troca da loja vem no fim da semana, então ela já usa o prestígio com as partidas daquela semana.
- **Relatório:** mostra a soma das mudanças da semana (ou das semanas de "Avançar até um aviso"), depois do limite de 0 e 1000.
