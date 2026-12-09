# Atributos de estado

Variáveis que mudam durante a vida do dragão e afetam o ganho do treino. Não são [[Stats]]. Parte de [[Visão geral]].

Decidido no mapa do redesign (ticket "Atributos de estado: como Fadiga, Tensão, Motivação e Fome mudam"). Os números são iniciais, para ajustar no balanceamento.

**Mudança (redesign com dragões):** antes havia Fadiga, Estresse e Obediência, e os aspectos de [[Personalidade]] mudavam as regras. Agora há 4 atributos: Fadiga, Tensão, Motivação e Fome. A Tensão substitui o Estresse. A Obediência saiu com a decisão de que a luta não usa os atributos de estado (ver [[Batalha]]). Os aspectos saíram do jogo.

## Resumo

| Atributo | Faixa | O que muda o valor | Efeito |
|---|---|---|---|
| Fadiga | 0 a 100 | treino, torneio, descanso | ganho do treino de 0 até −40% |
| Tensão | 0 a 100 | treino ou torneio com Fadiga alta, descanso longo | ganho do treino de 0 até −50% |
| Motivação | −100 a +100 | título e último lugar em torneio | ganho do treino de −33% até +33% |
| Fome | −100 a +100 | dieta | ganho do treino de +33% até −33% |

A fórmula do efeito está em [[Treino semanal]], seção "Ganho do treino".

- Os 4 valores são **inteiros**. O jogo prende cada valor na faixa dele.
- No nascimento, os 4 valores são **0**. O dragão não herda nada dos pais.
- **Nos extremos, nada acontece**: não há doença, fuga nem recusa de treino. O castigo é só o efeito no ganho do treino. Com Fadiga e Tensão em 100, o ganho cai para 10%.

**Por quê nada nos extremos:** o efeito no treino já castiga o excesso. A doença pode voltar como uma decisão nova, se o [[Protótipo jogável]] mostrar que o jogador ignora a Fadiga. Esta decisão tira do redesign o pilar antigo "excesso sem descanso gera doença, estresse e frustração".

## Descanso seguido

O descanso tira mais Fadiga e Tensão quando o dragão descansa várias semanas **seguidas**. O jogo conta as semanas seguidas de descanso. Qualquer outra ação zera a contagem.

| Semana seguida de descanso | 1ª | 2ª | 3ª | 4ª e depois |
|---|---|---|---|---|
| Fadiga | −10 | −20 | −30 | −30 |
| Tensão | 0 | −5 | −10 | −10 |

**Por quê:** um descanso curto quase não alivia. O jogador precisa planejar descansos longos.

## Fadiga

O cansaço desta semana. Ela sobe e desce rápido.

- **Treino:** +15.
- **Torneio:** +15, uma vez por torneio, no fim do torneio.
- **Procriação:** 0.
- **Descanso:** ver "Descanso seguido".

Exemplo de descanso a partir de 100: 100 → 90 → 70 → 40 → 10 → 0.

## Tensão

A pressão acumulada. Ela sobe e desce devagar.

- **Treino ou torneio com Fadiga de 61 ou mais** antes da ação: +5.
- As lutas não mudam a Tensão. A Motivação faz esse papel.
- **Descanso:** ver "Descanso seguido". Um só descanso não baixa a Tensão.

**Consequência esperada:** se o jogador alterna 1 treino e 1 descanso, a Fadiga sobe +5 a cada 2 semanas. Depois de cerca de 24 semanas, ela passa de 60. A partir daí, a Tensão sobe e não desce. Só 2 ou mais descansos seguidos baixam a Tensão. É a pressão que obriga o jogador a dar descansos longos.

## Motivação

O ânimo do dragão. Só o resultado final de um torneio muda o valor, 1 vez por torneio.

```
campeão (1º):      +ROUND(10 × (1 + |Motivação| ÷ 100))
último lugar (6º): −ROUND(10 × (1 + |Motivação| ÷ 100))
2º a 5º:           0
```

- O valor muda devagar perto de 0 e mais rápido perto de +100 ou −100. Exemplos: com 0, o 6º lugar tira 10. Com 80, o 6º lugar tira 18. Com −80, o título dá 18.
- O jogo aplica a mudança no fim do torneio.

*Mudança (ticket "Torneio: formato, oponentes, calendário e empate"):* antes, cada luta mudava a Motivação (vitória +, derrota −, empate 0), e o jogo aplicava a soma no fim do torneio. Com 6 dragões, cada um faz 5 lutas, e um só torneio podia mudar a Motivação em até 90. *Decisão do Daniel:* a Motivação muda por título. Só o último lugar perde, porque com 6 dragões a Motivação cairia em quase todo torneio se todo lugar sem título perdesse.
- A Motivação **não volta a 0** sozinha com o tempo.

**Por quê:** o torneio afeta o treino sem que os atributos de estado entrem na luta. Um dragão muito motivado tem mais a perder.

## Fome

Fome positiva = com fome (o ganho cai). Fome negativa = bem alimentado (o ganho sobe).

Cada dragão tem uma **dieta**. A dieta é uma configuração na ficha do dragão, não uma ação da semana.

| Dieta | Alvo da Fome | Custo semanal |
|---|---|---|
| Pouca | +50 | baixo |
| Normal | 0 | médio |
| Farta | −50 | alto |

- A cada semana, a Fome anda **10 pontos** em direção ao alvo da dieta. O treino e as lutas não mudam a Fome.
- Um dragão novo começa com a dieta **normal**.
- O custo sobe com o nível da dieta. Os valores ficam em [[Economia]].

**Por quê dieta e não ação:** uma ação de comer competiria com o treino pela única ação da semana. Uma Fome automática e sem custo deixaria o atributo sem decisão. A dieta é uma troca entre dinheiro e ganho do treino.

## Ordem na semana

- O ganho do treino usa os valores **antes** da ação da semana. Os atributos mudam depois da ação.
- A Fome anda no fim da semana.
- A concepção e a gestação não mudam nenhum atributo.

## Regras da rotina

As regras da rotina (ver [[Treino semanal]], seção "Semana e rotina") podem ler só a **Fadiga** e a **Tensão**, com N de 0 a 100.

**Por quê:** a rotina não muda a Motivação nem a Fome. Uma regra com elas faria o dragão repetir a mesma ação para sempre.
