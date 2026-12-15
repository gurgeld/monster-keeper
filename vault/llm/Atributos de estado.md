# Atributos de estado

Variáveis que mudam durante a vida do dragão e afetam o ganho do treino e a luta. Não são [[Stats]]. Parte de [[Visão geral]].

Decidido no mapa do redesign (ticket "Atributos de estado: como Fadiga, Tensão, Motivação e Fome mudam") e refeito na revisão das mudanças de dezembro de 2026 (`vault/human/changes-v3.md`, seção 2.3). Os números são iniciais, para ajustar no balanceamento.

**Mudança (redesign com dragões):** antes havia Fadiga, Estresse e Obediência, e os aspectos de [[Personalidade]] mudavam as regras. Agora há 4 atributos: Fadiga, Tensão, Motivação e Fome. A Tensão substitui o Estresse. A Obediência saiu. Os aspectos saíram do jogo.

**Mudança (changes-v3), decisão do Daniel:** saíram a tabela de descanso seguido, a regra "Tensão +5 com Fadiga alta", a fórmula de Motivação por título e a dieta. Entraram uma degradação natural por semana, a refeição, o efeito na luta e 2 consequências nos extremos: a morte por fome e a recusa por Motivação. Antes, nos extremos nada acontecia.

## Resumo

| Atributo | Faixa | Degradação natural por semana | Efeito no treino | Efeito na luta |
|---|---|---|---|---|
| Fadiga | 0 a 100 | −19 | de 0 até −40% | acima de 50: Precisão e Velocidade até −20% |
| Tensão | 0 a 100 | −8 | de 0 até −50% | acima de 50: Inteligência até −30% |
| Motivação | −100 a +100 | 4 em direção a 0 | de −33% até +33% | nenhum; em −100, recusa toda ação |
| Fome | −100 a +100 | +5 | de +33% até −33% | nenhum; em +100, o dragão morre |

A fórmula do efeito no treino está em [[Treino semanal]], seção "Ganho do treino". Ela não mudou.

- Os 4 valores são **inteiros**.
- No nascimento, os 4 valores são **0**. O dragão não herda nada dos pais.
- Os [[Rivais]] não têm atributos de estado.

## A conta da semana

```
novo valor = valor + efeito da ação + efeito da refeição (só a Fome) + degradação natural
```

- O jogo soma tudo e **só depois** prende o valor na faixa. Exemplo: um treino com Fadiga 0 dá 0 + 26 − 19 = 7.
- **Descansar é não fazer nada:** o descanso não tem efeito próprio. Só a degradação natural muda os valores.
- **Ordem (v0.5):** o ganho do treino usa os valores do **início da semana**. A luta usa os valores **depois da ação, da refeição e da degradação natural**. Os efeitos da partida entram depois da luta e aparecem na semana seguinte. Ver [[Treino semanal]], "Ordem da semana (v0.5)".
  - Em fórmula: `antes da luta = prender(valor + ação + refeição + degradação)`; `novo valor = prender(antes da luta + efeito da partida)`.
  *Mudança (v0.5), decisão do Daniel:* antes, a luta usava os valores do início da semana, e o treino usava os valores depois da partida.
  *Mudança (v0.4):* antes, o treino também usava os valores do início da semana, porque a partida e o treino não aconteciam na mesma semana.
- A concepção não muda nenhum atributo. Só a degradação natural e a refeição mudam os valores nessa semana.

**Por quê:** *decisão do Daniel.* Assim o descanso fica simples e previsível.

**Detalhes da implementação** (ticket #81, decisões da LLM, a confirmar com o Daniel):

- ~~A degradação da Motivação usa o valor depois do resultado das partidas.~~ *Substituído (v0.5):* a degradação entra antes da partida. O resultado da partida entra depois.
- Um dragão que nasce na semana não paga a refeição e não faz a conta nessa semana. Ele começa a semana seguinte com os 4 valores em 0.
- Cada dragão paga a refeição na ordem dos dragões, depois da semana inteira (inclusive dos prêmios).
- *Decisão da LLM (ticket #107, a confirmar com o Daniel):* a refeição entra nos valores de antes da partida, mas o pagamento continua no fim da semana. Se o dinheiro não paga a refeição, a Fome perde o efeito da refeição. A luta não usa a Fome, então a Fadiga, a Tensão e a Motivação que a tela mostra são sempre os valores da luta. Só a Fome da tela pode ficar diferente.

## Efeito de cada ação

| Ação | Fadiga | Tensão | Fome | Motivação |
|---|---|---|---|---|
| Treino | +26 | +10 | +5 | 0 |
| Trabalho | +15 | +5 | +5 | 0 |
| Partida de competição ([[Campeonato]], [[Torneio Imperial]], [[Amistoso]]) | +30 | +12 | +7 | ver "Motivação" |
| Descanso ou concepção | 0 | 0 | 0 | 0 |

A partida não é uma ação: os efeitos dela somam aos efeitos da ação da mesma semana (v0.4).

**Consequência:** com refeição normal, um treino por semana sobe a Fadiga em 7 e a Tensão em 2. Um descanso baixa a Fadiga em 19 e a Tensão em 8.

## Efeito na luta

O jogo muda os stats do dragão só para a luta, com os valores de antes da luta (v0.5: depois da ação da semana):

```
perda da Fadiga = 20% × max(0; Fadiga − 50) ÷ 50      → multiplica Precisão e Velocidade por (1 − perda)
perda da Tensão = 30% × max(0; Tensão − 50) ÷ 50      → multiplica Inteligência por (1 − perda)
```

Exemplo: Fadiga 75 → −10% em Precisão e Velocidade. Fadiga 100 → −20%. O resultado é arredondado.

**Mudança:** antes, a luta não usava os atributos de estado (ver [[Batalha]]).

## Motivação

- **Degradação:** a cada semana, a Motivação anda 4 em direção a 0 (+4 quando é negativa, −4 quando é positiva). Ela não passa de 0: com −2, vai para 0.
- **Resultado de uma partida:**
  - Vitória: **+6**. Derrota: **−6**. Empate: 0.
  - Mais **+3** na primeira vitória deste dragão contra aquele oponente.
  - Mais **+6** na vitória contra um oponente que ganhou o último encontro entre os 2.
  - Mais **−6** na derrota contra um oponente que perdeu o último encontro entre os 2.
  - Os bônus **somam**. Exemplo: a primeira vitória depois de uma derrota dá 6 + 3 + 6 = +15.
  - "Oponente" é o dragão oponente. O jogo guarda o histórico de encontros de cada dragão do jogador.
- **Em −100**, o dragão recusa toda ação: ele descansa de forma obrigatória, e uma partida marcada vira **derrota por W.O.** A degradação natural (+4 por semana) tira o dragão desta situação.
  - *Decisão da LLM (ticket #81):* uma concepção marcada com este dragão não acontece, e o outro pai segue a rotina. Na derrota por W.O., a taxa de inscrição não volta.

## Fome

Fome positiva = com fome (o ganho cai). Fome negativa = bem alimentado (o ganho sobe).

- A **refeição** da semana não é uma ação. A **rotina** escolhe a refeição (v0.4, `vault/human/changes-v0-4.md`):
  - até 3 **regras de refeição**, na forma "se a Fome for (`<=`, `<`, `=`, `>=` ou `>`) N, Refeição Y", com N de −100 a 100;
  - a primeira regra verdadeira, em ordem, escolhe a refeição;
  - sem regra verdadeira, vale a linha **"senão"**, que é obrigatória;
  - as regras leem a Fome do **início da semana** (v0.5; na v0.4, a Fome depois da partida).
- Exemplo: "se a Fome for <= −25, Refeição pobre; se a Fome for >= 30, Refeição rica; senão, Refeição normal".

*Mudança (v0.4), decisão do Daniel:* antes, a refeição era uma configuração na ficha do dragão. Agora a ficha não tem a escolha da refeição. A refeição vem só da rotina.

| Refeição | Fome por semana | Custo semanal |
|---|---|---|
| Pobre | −6 | 2 |
| Normal | −11 | 5 |
| Rica | −16 | 10 |

- Um dragão novo começa com "senão: Refeição normal" e sem regras de refeição. Assim ele come como antes.
- **Em +100**, o dragão **morre**. O jogo mostra um aviso quando a Fome chega a **80** (o aviso para o "Avançar até um aviso").
- **Consequência:** com refeição pobre, um treino por semana sobe a Fome em 4 (5 + 5 − 6). Em cerca de 25 semanas, o dragão morre.
- **Sem dinheiro, sem comida:** se o dinheiro não paga a refeição que a rotina escolheu, o dragão fica sem comida nesta semana. Ele não paga nada, e a refeição não diminui a Fome. O jogo paga as refeições dragão por dragão, antes do gasto administrativo. O dinheiro nunca fica negativo. *Decisão do Daniel (v0.4).*
  - Isso vale só para a semana: a rotina não muda. **Por quê:** a regra é simples e clara para o jogador. Antes, a refeição caía para pobre e pagava o que desse (regra provisória). Essa regra escondia a falta de dinheiro. Agora a falta de dinheiro tem uma consequência visível na Fome.

**Por quê refeição e não ação:** uma ação de comer competiria com o treino pela única ação da semana. A refeição é uma troca entre dinheiro e ganho do treino.

## Regras da rotina

As **regras de ação** da rotina (ver [[Treino semanal]], seção "Semana e rotina") podem ler só a **Fadiga** e a **Tensão**, com N de 0 a 100.

**Por quê:** a rotina não muda a Motivação nem a Fome de forma direta. Uma regra de ação com elas faria o dragão repetir a mesma ação por muito tempo.

As **regras de refeição** leem só a **Fome** (ver "Fome"). A refeição muda a Fome de forma direta, então o problema acima não acontece.

*Mudança (v0.4):* antes, nenhuma regra lia a Fome. A nota do Daniel (`vault/human/changes-v0-4.md`) pede regras de refeição com a Fome.
