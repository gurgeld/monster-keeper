# Treino semanal

Parte de [[Visão geral]]. Ver também [[Stats]], [[Genoma]] e [[Atributos de estado]].

Fonte: planilha "Monster-keeper", aba [Treino](https://docs.google.com/spreadsheets/d/1XDiiDKyTIqaXwTNObGGCCd47liUELokw-iiyuxR69nU/edit#gid=698485020). Se esta nota e a planilha disserem coisas diferentes, a planilha vence.

**Mudança (redesign com dragões, ticket "Treino: ganho de pontos e modificadores"):** antes, havia 6 treinos (1 por stat), o ganho usava a taxa de ganho da Palavra, os aspectos de Personalidade e o fator da fase de idade. Agora o ganho vem da fórmula da planilha. Os equipamentos saíram por enquanto.

## Treinos

O dragão faz no máximo **1 treino por semana**. Há **7 treinos**. Cada treino dá pontos a 2 ou mais stats, conforme a tabela **Modificador** (dados fixos da planilha). Os nomes são provisórios: os nomes finais vêm depois.

| Stat | Golpe | Mordida | Fogo | Geral | Velocidade | Precisão | Inteligência |
|---|---|---|---|---|---|---|---|
| Golpe | 100% | 0 | 0 | 33,3% | 0 | 0 | 0 |
| Mordida | 0 | 100% | 0 | 33,3% | 0 | 0 | 0 |
| Fogo | 0 | 0 | 100% | 33,3% | 0 | 0 | 0 |
| Velocidade | 66,7% | 33,3% | 0 | 33,3% | 100% | 33,3% | 66,7% |
| Precisão | 0 | 66,7% | 33,3% | 33,3% | 66,7% | 100% | 33,3% |
| Inteligência | 33,3% | 0 | 66,7% | 33,3% | 33,3% | 66,7% | 100% |

Na planilha, os treinos são "Treino 1" a "Treino 7", nesta ordem. Cada treino soma 200%: todos os treinos rendem o mesmo total, e só a distribuição muda.

Nenhum treino baixa um stat (não há Modificador negativo). As 3 resistências não são treinadas: o genoma fixa o valor delas (ver [[Genoma]]).

## Ganho do treino

Para cada um dos 6 stats treináveis:

```
ganho(stat) = ARREDONDAR.PARA.BAIXO( 100 × FatorGeral × FatorIdade × BônusGenético(stat) × Modificador(treino, stat) / ∛pontos(stat) )

FatorGeral  = (1 − (0,4 × Fadiga + 0,5 × Tensão)) × (1 + Motivação / 3) × (1 − Fome / 3)
```

- **Mudança (changes-v3):** o número no início da fórmula passou de 100 para 200. *Decisão do Daniel*, depois de testar o jogo. O Daniel atualiza a planilha.
- **Mudança (v0.5, `vault/human/changes-v0-5.md`), decisão do Daniel:** o número volta para **100**, o arredondamento passa a ser **para baixo**, o **fator de idade** entra na fórmula e o **teto de 999 sai**.
- **Retorno decrescente:** o ganho divide pela raiz cúbica dos pontos atuais **do próprio stat**. Um stat baixo sobe rápido, mesmo quando é o stat secundário do treino.
- **Bônus genético:** o de cada stat (`1 + soma` das intensidades dos genes daquele stat). Ver [[Genoma]].
- **Fator geral:** é igual para os 6 stats. Ele vem dos [[Atributos de estado]] do dragão.
- **Fator de idade:** o mesmo da Vitalidade (ver [[Batalha]]). Um dragão jovem ou idoso treina menos. Os [[Rivais]] usam o fator 1.
- **Arredondamento:** para baixo, uma vez por stat, no fim. Um stat alto com Modificador pequeno, ou um dragão com fator de idade baixo, pode ganhar 0.
  *Mudança (v0.5):* antes, o arredondamento era o normal. O Daniel considerou o arredondamento para cima, mas escolheu para baixo.
- **Sem teto** (v0.5): o stat não tem limite. Antes, o stat parava em 999. O ovo começa com stats de 10 a 30 (ver [[Ovo]]), então a raiz cúbica nunca é zero.
- **Sem equipamento:** nada mais multiplica o ganho.

**Exemplo** (treino Golpe, Fator geral 100%, fator de idade 1): Golpe 100 pontos com Bônus 130% → +28; Velocidade 50 pontos com Bônus 100% → +18; Inteligência 20 pontos com Bônus 110% → +13.

### Faixas dos atributos de estado

| Atributo | Faixa | Efeito no ganho |
|---|---|---|
| Fadiga | 0 a 100% | de 0 até −40% |
| Tensão | 0 a 100% | de 0 até −50% |
| Motivação | −100% a +100% | de −33% até +33% |
| Fome | −100% a +100% | de +33% até −33% |

- Fome positiva = com fome (o ganho cai). Fome negativa = **bem alimentado** (o ganho sobe).
- Com Fadiga e Tensão no máximo, a primeira parte do Fator geral fica em 10%. Então o ganho nunca fica negativo.
- Como cada atributo sobe e desce está em [[Atributos de estado]].

**Por quê:** é a regra da planilha. As faixas fazem a fórmula ter sentido: sem elas, Fadiga e Tensão altas dariam um ganho negativo.

## Semana e rotina

Decidido no mapa de design antigo (ticket "Rancho"). Mantido no redesign. Os limites são iniciais, para ajustar no balanceamento.

- **Relógio único:** todos os dragões usam a mesma semana e envelhecem juntos.
- **Cada dragão tem 1 ação por semana:** treinar, descansar, trabalhar ou procriar. O descanso usa a semana inteira.
- **A partida não é uma ação** (v0.4). Uma partida de competição ([[Campeonato]], [[Torneio Imperial]] ou [[Amistoso]]) acontece **depois** da ação da semana (v0.5). O dragão pode jogar uma partida e treinar, descansar, trabalhar ou procriar na mesma semana. Ver "Ordem da semana (v0.5)".
- **Filhote** (semanas 0 a 14, v0.5): não pode treinar, trabalhar nem jogar partidas. Ele sempre descansa, e o jogo ignora a rotina dele. Ver [[Vida do dragão]].
- **Cada clique passa 1 semana.** O jogo executa a rotina de todos os dragões.
- Cada dragão tem uma **rotina** com 2 partes:
  - uma **lista** de até 8 passos, que se repete; cada passo é um treino ou um descanso;
  - até 3 **regras de ação**, na forma "se o atributo de estado X for (`<=`, `<`, `=`, `>=` ou `>`) N, fazer a ação Y". O jogador escolhe X, o comparador, N e Y;
  - até 3 **regras de refeição** e uma linha **"senão"**. Ver [[Atributos de estado]], seção "Fome".
- **Como o jogo escolhe a ação:**
  1. O jogo lê os valores do início da semana.
  2. A primeira regra verdadeira, em ordem, decide a ação. Nesta semana, a lista não anda.
  3. Se nenhuma regra é verdadeira, o jogo usa o próximo passo da lista.
- A lista recomeça do passo 1 só quando a **lista** muda. Se o jogador muda só as regras, a lista continua no mesmo passo. A lista precisa de pelo menos 1 passo.
- Um dragão novo começa com a rotina "descansar", sem regras e com "senão: Refeição normal".
- As regras de ação podem ler só a **Fadiga** e a **Tensão**, com N de 0 a 100. Ver [[Atributos de estado]], seção "Regras da rotina".
- Cada passo da lista e a ação de cada regra podem ser um treino, um descanso ou um trabalho.

*Mudança (v0.4):* antes, a regra só aceitava "N ou mais" (`>=`). As regras antigas continuam válidas como `>=`.

**Por quê rotina:** com 6 dragões durante muitas semanas, o jogador teria centenas de decisões.

### Rotina salva

Decidido na revisão das mudanças de dezembro de 2026 (`vault/human/changes-v3.md`, seção 1.2).

- O jogador pode **salvar a rotina** de um dragão como um **modelo** com nome. O modelo tem a lista, as regras de ação, as regras de refeição e a linha "senão".
- **Aplicar** um modelo a um dragão **copia** tudo isso. Depois, editar o modelo não muda os dragões, e editar a rotina de um dragão não muda o modelo.
- Aplicar um modelo conta como mudar a lista: a lista recomeça do passo 1.
- Não há limite de modelos. O jogador pode renomear e apagar um modelo.

**Por quê cópia:** uma rotina ligada ao modelo mudaria vários dragões sem aviso.

### Trabalho

Decidido na revisão das mudanças da v0.4 (`vault/human/changes-v0-4.md`).

- **Trabalhar** é uma ação da semana, ao lado de treinar e descansar.
- O dragão recebe **+30** de dinheiro e não ganha stat. O valor é fixo e não depende dos stats.
  *Mudança (v0.5), decisão do Daniel:* antes, o trabalho dava +10.
- Efeitos nos [[Atributos de estado]]: Fadiga +15, Tensão +5, Fome +5.
- Um dragão com Motivação −100 recusa o trabalho, como toda ação: ele descansa e não recebe dinheiro.

**Por quê pouco:** com refeição normal (−5), o trabalho rende cerca de +25 por semana (antes, +5). É uma renda pequena de propósito, para não ser melhor que competir. Números iniciais, para ajustar no balanceamento.

### Ordem da semana (v0.5)

Decidido na revisão das mudanças da v0.5 (`vault/human/changes-v0-5.md`). Imagine a semana assim: a ação acontece de segunda a sábado, e a partida acontece no domingo. Para cada dragão:

1. **Início da semana:** a rotina decide a ação e a refeição, com os valores do início da semana. A tela mostra a ação e o **efeito dela em cada atributo de estado** (por exemplo, "Fadiga 40 → 52"), para o jogador saber como o dragão vai estar na partida.
2. **De segunda a sábado:** a ação, a refeição e a degradação natural acontecem. O jogo prende cada valor na faixa dele. O ganho do treino usa os valores do início da semana.
3. **Domingo:** a **partida** (se houver). A luta usa os stats depois do treino e os atributos de estado do passo 2. São os valores que a tela mostrou no passo 1.
4. **Depois da partida:** os efeitos da partida entram nos atributos de estado, e o jogo prende o valor na faixa. O jogador vê os valores novos no início da semana seguinte.

- O W.O. acontece se a Motivação está em −100 no domingo. Um dragão com Motivação −100 no início da semana recusa a ação e descansa.
- A luta usa a idade do início da semana.
- O oponente do [[Amistoso]] continua escolhido no início da semana.

*Mudança (v0.5), decisão do Daniel:* antes, a partida vinha antes da ação e pesava no treino da mesma semana. Agora o treino pesa na partida da mesma semana, e a partida pesa só na semana seguinte. **Por quê:** o jogador vê com antecedência como o dragão vai estar na partida.

### Ordem da semana (v0.4, saiu)

**Substituída (v0.5):** ver "Ordem da semana (v0.5)". O texto abaixo é histórico.

Decidido na revisão das mudanças da v0.4 (`vault/human/changes-v0-4.md`). Para cada dragão:

1. **Partida** (se houver), com os valores do início da semana.
2. Os **efeitos da partida** entram nos atributos de estado (Fadiga, Tensão, Fome, Motivação).
3. A **rotina decide** a ação e a refeição, com os valores depois da partida.
4. A **ação** acontece. O ganho do treino usa os valores depois da partida.
5. A **degradação natural** entra 1 vez, no fim da semana.

- Um dragão com Motivação −100 ainda perde a partida por W.O. e descansa.
- *Decisões da LLM (ticket #95):* os valores depois da partida ficam presos na faixa só para a rotina e o ganho do treino. A conta da semana continua a somar tudo e a prender o valor só no fim. Uma derrota por W.O. não tem efeito de partida.
- **Exemplo:** com refeição normal, partida e treino na mesma semana somam Fadiga +37 (30 + 26 − 19).

*Mudança (v0.4), decisão do Daniel:* antes, a partida usava a ação da semana, e o dragão não treinava nessa semana. A partida vem antes da ação, então ela pesa no treino da mesma semana.

**Por quê 1 ação por dragão:** uma quantidade pequena de ações para dividir castiga quem tem mais dragões, porque a idade continua a contar.

**Risco a testar:** o jogador pode encontrar uma rotina que serve para todos os dragões e deixar de pensar nos atributos de estado. O protótipo jogável deve testar isso.

**Telas:** a rotina fica na ficha do dragão, e o jogador pode passar várias semanas com "Avançar até um aviso". Ver [[Fluxo de telas]].

## Design antigo (a revisar)

As partes abaixo vêm do design antigo (monstros, raças, 156 semanas). Elas dependem de decisões ainda abertas no mapa do redesign: "Atributos de estado", "Vida do dragão" e "Limpeza do vault". Não use como regra até essa revisão.

### Semana de torneio

**Substituída (changes-v3):** a semana de partida do [[Campeonato]] substitui esta regra. Os efeitos da partida estão em [[Atributos de estado]].

Decidido no mapa de design (ticket "Torneio e níveis"). Ver [[Batalha]], seção "Torneio".

- O torneio inteiro gasta **1 semana** e usa a ação dessa semana do monstro inscrito.
- A inscrição tem prioridade sobre as regras da rotina, porque o jogador escolheu lutar. A lista não anda nessa semana.
- O torneio soma **+20 de fadiga**, igual a um treino, e não dá ganho de stat. A fadiga muda só no fim do torneio.
- Os outros monstros seguem a rotina normal.

**Por quê:** lutar tem um custo real, porque o monstro perde uma semana de treino.

### Semana de concepção

Decidido no mapa de design (ticket "Procriação"). Ver [[Procriação]].

- A concepção usa a ação da semana dos 2 pais. Ela não soma fadiga.
- Como no torneio, a concepção tem prioridade sobre as regras da rotina, porque o jogador a escolheu. A lista não anda nessa semana.
- Um monstro inscrito em um torneio não pode procriar na mesma semana, porque só tem 1 ação.
- A gestação não usa ações. Durante a gestação, a mãe segue a rotina e pode lutar em torneios.

### Ordem dentro da semana

**A rever (changes-v3):** a etapa 2 passa a ter as partidas do [[Campeonato]], do [[Torneio Imperial]] e do [[Amistoso]], com o [[Prestígio]]. A etapa 6 passa a ter o fim da temporada (semana 39) e o treino dos [[Rivais]] (semana 1). A refeição e a degradação natural ficam no fim da semana. O ticket de implementação fixa a ordem nova.

Decidido na spec da versão 3 do [[Protótipo jogável]]. Quando o jogador passa a semana, o jogo faz estes passos, nesta ordem:

1. **Decide a ação de cada monstro**, com os valores do início da semana: inscrição em torneio, depois concepção, depois a primeira regra verdadeira da rotina, depois o próximo passo da lista.
2. **Executa as ações:** treino, descanso, concepção e torneios. Prêmios, ovos de prêmio e subida de nível entram aqui.
3. **Idade:** cada monstro fica 1 semana mais velho. Troca de fase, queda da velhice e morte acontecem aqui. A morte cancela as inscrições futuras e devolve a taxa.
4. **Procriação:** a gestação e a recuperação andam. No fim da gestação, o ovo vai para os ovos guardados.
5. **Incubação:** a incubação anda. Depois da 4ª semana, o ovo choca.
6. **Mundo:** a semana do jogo sobe 1. A loja troca os ovos a cada 4 semanas. O jogo verifica a regra do ovo grátis.
7. **Relatório e save:** o jogo monta o relatório e salva. Só depois a tela mostra o relatório (ver [[Save]]).

**Por quê:** a ação usa o estado do início da semana, como as regras da rotina já pedem. A idade vem depois da ação, então o monstro na última semana de vida ainda faz a ação dessa semana.

### Tempo de vida

Decidido no mapa de design (ticket "Tempo de vida"). Substitui o limite fixo de 52 semanas do protótipo.

- O monstro vive **156 semanas** (3 anos de jogo), contadas a partir do dia em que o ovo choca. Igual para todos: sem diferença por raça ou genética.
- A idade tem **3 fases**:

| Fase | Semanas | Fator da fase | Efeito |
|---|---|---|---|
| Jovem | 1 a 40 | 1,25 | O treino rende mais. |
| Auge | 41 a 110 | 1,0 | O treino rende o normal. A força máxima fica no fim do auge. |
| Velho | 111 a 156 | 0,5 | O treino rende menos. Os stats caem devagar. |

- No fim das 156 semanas o monstro **morre e some**. O jogo avisa a partir da fase velha.
- Ao morrer, o jogador ganha um registro na tela "memorial": nome, raça, stats finais, vitórias (lutas ganhas) e títulos (torneios ganhos). O registro não tem efeito no jogo.
- Se o jogador fica sem monstro e sem ovo, ele compra um ovo na loja. Sem dinheiro para o ovo mais barato, recebe um ovo grátis de qualidade baixa (ver [[Economia]]). Assim o jogo nunca trava. A venda não pode abrir este caminho: ver [[Progressão]], seção "Venda".
- Só pode procriar quem está vivo e na fase auge ou velho. Ver [[Procriação]].

**Por quê:** a morte cria o prazo que faz o jogador procriar. A fase jovem curta e o auge longo dão tempo para competir. O número exato de cada fase e o tamanho do bônus ou da perda são números iniciais, para ajustar no balanceamento.

**Contagem das semanas** (decidido no ticket DAN-35, com a leitura mais simples do vault):

- A idade sobe na etapa "Idade" da semana (ver "Ordem dentro da semana"). Na semana 156 de vida, o monstro faz a ação e morre nessa mesma etapa. A idade não passa de 156.
- O aviso "faltam 8 semanas de vida" aparece 1 vez, no relatório da semana em que o monstro chega à semana **148** de vida (156 − 148 = 8). É a mesma conta da [[Procriação]]: na semana 147, a mãe ainda tem 9 semanas de vida.
- A grade de 12 semanas da ficha termina na semana da morte.

**Fora de escopo:** duração diferente por raça ou genética; bônus ou item depois da morte.

#### Números das fases

Decidido no mapa de design (ticket "Números das fases de idade"). São valores iniciais, para ajustar no balanceamento.

- **Ganho do treino:**

  ```
  Ganho = 10 × taxa de ganho × fator de fadiga × (1 + efeitos dos aspectos) × fator da fase
  ```

  O resultado é arredondado. O fator da fase multiplica o ganho. Ele não entra na soma dos aspectos.
- **Troca de fase:** o fator muda de uma vez, nas semanas 41 e 111. Não há mudança gradual.
- **Queda da velhice:** na fase velha, a cada 4 semanas (semanas 114, 118 e assim por diante), cada stat perde **2%** do valor, com arredondamento normal. A queda acontece com qualquer ação da semana.
  - O stat continua a ser um número inteiro.
  - Um stat alto perde mais pontos que um stat baixo. Um stat muito baixo pode não cair (20 × 2% = 0,4, que arredonda para 0).
  - O stat nunca chega a zero, então não há valor mínimo.
  - Habilidades liberadas não se perdem (ver [[Raças]]). Por isso, o monstro guarda a lista das habilidades liberadas, e o jogo não a calcula de novo pelos stats atuais. O jogo verifica a liberação depois da ação da semana e no nascimento, antes da queda.
- A fase não muda a fadiga nem o estresse. Na obediência, a fase jovem tira 10 (ver [[Atributos de estado]]).

Medido com o modelo da batalha (ver [[Batalha]], seção "Torneio"), com os scripts `age.js` e `age2.js` da branch `prototype/battle-balance`. O monstro luta só em edições com raça favorável ou espelho, e o treino é dividido por igual. O modelo não tem estresse, aspectos nem genética melhor.

| Medida (1ª geração) | Valor |
|---|---|
| Mundial abre (título do Nacional) | cerca da semana 56 |
| 1º título Mundial | semanas 96 a 108 |
| Título Mundial até a semana 110 | 67% a 78% dos monstros |
| Título Mundial até a semana 156 | 95% a 98% dos monstros |
| Chance de título Mundial por edição (raça favorável), semana 108 → 156, se treina | 80% a 93% → 50% a 82% |
| Mesma chance se só descansa na fase velha | 80% a 93% → 11% a 37% |
| Mesma chance no espelho, se treina | 51% a 66% → 23% a 25% |

Com taxas 20% maiores (próxima geração), o 1º título Mundial vem por volta da semana 84.

**Por quê 1,25 na fase jovem:** com ×1,0, só 40% a 57% ganham o Mundial até o fim do auge. Com ×2,0, a 1ª geração ganha o título nas semanas 72 a 84, e a próxima geração quase não mostra ganho.

**Por quê 0,5 e 2% a cada 4 semanas na fase velha:** os stats caem devagar mesmo com treino. O monstro velho ainda compete, mas a chance cai a cada edição, e isso cria pressão para procriar. Treinar na fase velha continua a valer a pena: na semana 156, a soma dos stats fica cerca de 110 pontos acima da soma de quem só descansa. Com platô (×0,5 e queda menor), a fase velha não perde força. Com queda forte (×0,25 e 0,8% por semana), a chance de título cai para 2% a 14% na semana 156.

**Por quê a cada 4 semanas, e não toda semana:** 0,5% por semana daria parte decimal nos stats. No teste, as 2 formas tiveram quase o mesmo resultado.

**Por quê multiplicar:** somar a fase aos aspectos mudaria o valor de um aspecto conforme a idade.

*Mudança:* antes, a nota dizia que o auge é a "melhor fase para competir". Na 1ª geração, a força máxima fica na troca entre auge e velho (semanas 108 a 120), e as primeiras edições da fase velha são quase iguais às últimas do auge.
