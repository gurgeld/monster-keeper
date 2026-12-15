# Batalha

Parte de [[Visão geral]]. Ver também [[Stats]] e [[Genoma]].

Fonte: planilha "Monster-keeper", abas [Batalha](https://docs.google.com/spreadsheets/d/1XDiiDKyTIqaXwTNObGGCCd47liUELokw-iiyuxR69nU/edit#gid=2101965751) e [Vitalidade](https://docs.google.com/spreadsheets/d/1XDiiDKyTIqaXwTNObGGCCd47liUELokw-iiyuxR69nU/edit). Se esta nota e a planilha disserem coisas diferentes, a planilha vence.

**Mudança (redesign com dragões, ticket "Batalha e Vitalidade: regras da simulação"):** antes, a luta era uma simulação em ticks, com habilidades de raça, tipos de dano, estratégia e obediência. Agora a luta é **um cálculo**: o jogo compara a resistência de cada dragão na luta com as fórmulas da planilha. Não há rounds, sorteios nem escolhas do jogador. O design antigo está no fim desta nota, para revisão.

## Decidido

- A luta é **1 contra 1** e é um **cálculo**, sem rounds. O mesmo par de dragões, com os mesmos stats e a mesma idade, dá sempre o mesmo resultado.
- Antes de cada luta, cada dragão escolhe um **Foco** e uma **Guarda** (v0.5). Ver "Foco e Guarda". A tela mostra o resultado: vencedor ou empate.
  *Mudança (v0.5):* antes, o jogador não escolhia nada.
- A luta usa os **stats**, as **resistências**, a **idade** e, só para o dragão do jogador, a **Fadiga** e a **Tensão**, que baixam alguns stats acima de 50 (ver [[Atributos de estado]], "Efeito na luta"). A Motivação e a Fome não mudam a luta. A obediência saiu.
  *Mudança (changes-v3):* antes, nenhum atributo de estado mudava a luta. *Decisão do Daniel.*
- Cada luta começa com a **Vitalidade cheia**. Não há ferimento nem cura entre lutas.

## Cálculo da luta

As fórmulas vêm da aba Batalha. X ataca Y; o cálculo de Y contra X é igual.

1. **Acerto** (Precisão P de X contra Velocidade V de Y):
   - Se P ≥ V: `acerto = min(98%; 59,4% + 38,6% × (P − V) / V)`
   - Se P < V: `acerto = max(36%; 59,4% − 46,8% × (V − P) / V)`
2. **Dano de cada ataque** (Golpe, Mordida, Fogo): `dano = ROUND(ataque de X × resistência de Y ao mesmo tipo / 10)`.
3. **Chance de cada ataque** (Inteligência de X), com `i = min(1; Int / 1000)`:
   - O ataque do Foco: `(1 + 2 × i) / 3`.
   - Cada um dos outros: `(1 − i) / 3`.
   - Sem Foco ("Livre"), o ataque com o **maior stat** de X (Golpe, Mordida ou Fogo, depois das perdas pela Fadiga e pela Tensão) recebe a chance maior. Ele não olha a resistência do oponente.
   - Se 2 ataques empatam no maior stat, os 2 recebem a chance do maior.
   - *Mudança (v0.5):* antes, o ataque de maior dano contra o oponente recebia a chance maior. **Por quê:** o dragão não conhece o oponente; quem estuda o oponente é o treinador.
   - *Mudança (v0.5):* `i` tem o limite de 1, porque os stats não têm mais teto. Com Inteligência 1000 ou mais, o dragão sempre usa o ataque do Foco. Sem o limite, a chance menor fica negativa. A média ponderada abaixo divide pela soma das chances, então o resultado continua válido.
4. **Dano Médio** de X = média dos 3 danos, ponderada pelas chances, × acerto.
5. **Rounds2die** de X = Vitalidade de X ÷ Dano Médio de Y. É o número estimado de rounds que X aguenta.
   - Se o Dano Médio de Y é 0, X não recebe dano: o Rounds2die de X é 1.000.000 (um valor finito, não infinito). Assim X vence quem recebe dano, 2 dragões sem dano empatam, e a margem fica no máximo 2. Com stats a partir de 10, este caso não acontece no jogo; a regra só protege a conta.

## Foco e Guarda

Decidido na revisão das mudanças da v0.5 (`vault/human/changes-v0-5.md`). Os valores são iniciais, para ajustar no balanceamento.

### Escolha antes da luta

- Antes de cada luta, cada dragão escolhe 1 **Foco** e 1 **Guarda**. Vale para o dragão do jogador e para os [[Rivais]], também nas lutas entre Rivais, no [[Campeonato]], no [[Torneio Imperial]] e no [[Amistoso]].
- O jogador pode mudar o Foco e a Guarda até o clique que passa a semana da luta.
- Se o jogador não muda nada, o jogo repete as escolhas da última luta do dragão. Na 1ª luta do dragão, o Foco é **Livre** e a Guarda é **Aberta**.
- Os Rivais escolhem pelo temperamento (ver [[Rivais]], "Temperamento").
  *Mudança (ticket #113):* a regra provisória do ticket #111 (os Rivais lutam com Livre e Aberta) saiu. O temperamento entrou.
- A escolha fica no dragão e no save. Um save de antes da v0.5 recebe Livre e Aberta.
- Por enquanto, sem scout: o jogador vê todas as informações dos Rivais, também o temperamento. **Risco aceito:** o jogador pode calcular a escolha de um Rival Teimoso, Estudioso ou Esperto. A tela não mostra uma previsão.

### Foco

- O jogador escolhe 1 ataque: Golpe, Mordida ou Fogo. O ataque do Foco recebe a chance maior (ver "Cálculo da luta", passo 3).
- Sem Foco: **Livre**.

### Guarda

- O jogador escolhe 1 ataque para se proteger. A resistência a esse ataque é multiplicada por **0,8** (o dragão recebe menos dano).
- As resistências aos outros 2 ataques são multiplicadas por **1,1** (o dragão recebe mais dano).
- A soma dos 3 multiplicadores é 3,0. A Guarda não deixa o dragão mais forte: ela só muda onde ele é forte.
- Sem Guarda: **Aberta**, com as resistências normais.
- O dano (passo 2) e o Dano Médio usam as resistências com a Guarda. O resto do cálculo não muda.

### Histórico das escolhas

- Cada luta guarda o Foco e a Guarda dos 2 dragões e o resultado. Vale para todos os dragões, também nas lutas entre Rivais.
- O jogo guarda, para cada dragão, as **últimas 5 lutas** e as **contagens de cada Foco e Guarda na temporada**. As contagens recomeçam na semana 1. Uma derrota por W.O. não entra.
- **Tela do Rival:** o temperamento, as últimas 5 lutas (oponente, Foco, Guarda e resultado) e as contagens da temporada.
- **Ficha do dragão do jogador:** a mesma informação, para o jogador ver o que os Rivais veem dele.
- **Tela de inscrição e preparação da luta:** o histórico do dragão do jogador e o do Rival da semana, lado a lado.

*Implementação (ticket #112):*

- Cada luta do histórico guarda: o nome do oponente, o Foco, a Guarda, o resultado e os **ataques com a chance maior**. Com Foco, é o ataque do Foco. Com Livre, são os ataques com o maior stat (depois das perdas pela Fadiga e pela Tensão); com empate no maior stat, são 2 ou 3 ataques. O temperamento (ver [[Rivais]]) lê este valor para "Livre conta como o ataque que recebeu a chance maior".
- As contagens têm 4 valores para o Foco (Golpe, Mordida, Fogo, Livre) e 4 para a Guarda (Golpe, Mordida, Fogo, Aberta).
- Uma luta por W.O. não entra no histórico dos 2 lados, porque não houve luta.
- As contagens recomeçam no início da semana 1, também nas temporadas escondidas do mundo inicial. As últimas 5 lutas continuam.
- O save guarda o histórico (versão 10). Um save mais antigo recebe o histórico vazio.

**Por quê guardar só isto:** as telas mostram 5 lutas, e os temperamentos leem 3. Com cerca de 96 Rivais e 20 temporadas escondidas, guardar tudo deixaria o save grande.

### Simulação antes da implementação

Antes da implementação, um protótipo fora do jogo simula muitas lutas, com a fórmula de treino da v0.5. Os critérios:

- Cada combinação de Foco e Guarda (com Livre e Aberta) é a melhor em pelo menos **5%** das lutas.
- Uma escolha aleatória fica a **±2 pontos** de "Livre e Aberta" (escolher sem olhar o Rival não dá vantagem).
- A melhor resposta ao Rival ganha de **+10 a +25 pontos** contra um oponente igual.
- Com **20% a mais** em todos os stats, o dragão vence pelo menos **85%** das lutas, com qualquer escolha.

Se um critério falha, o protótipo ajusta 0,8 e 1,1.

#### Resultado (ticket #110)

Protótipo: `etc/sim/v05_focus_guard.gd`. Ele usa o Rival novo e o treino do jogo (fórmula da v0.5) e o cálculo da luta do jogo. Só o Foco e a Guarda estão no script.

Como o protótipo mede (suposições minhas, para o Daniel confirmar):

- 3000 pares. O dragão e o Rival vêm do mesmo sorteio: um Rival novo (20 a 45 semanas), e depois de 0 a 100 semanas a mais, iguais para os 2. Fator de idade 1, sem Fadiga e sem Tensão. Stat médio: 301 (10% mais fracos) a 647 (10% mais fortes).
- Uma **luta** é 1 par e 1 escolha do Rival. O Rival escolhe ao acaso entre as 16 combinações.
- **Pontos** = % de vitórias + metade dos empates.
- C1: uma combinação é "a melhor" quando dá o melhor resultado (vitória, empate ou derrota) contra a escolha do Rival. Com empate no melhor resultado, todas as combinações empatadas contam.
- C4: o dragão tem os 6 stats × 1,2. Conta só vitória. Vale o mínimo entre as 16 escolhas do dragão.

Medido com 0,8 e 1,1:

| Critério | Alvo | Medido | Passa |
|---|---|---|---|
| C1: cada combinação é a melhor | ≥ 5% | mínimo 66,0% (Fogo + Aberta) | sim |
| C2: escolha aleatória − Livre e Aberta | ±2 | −3,0 (50,3 contra 53,3) | **não** |
| C3: melhor resposta − Livre e Aberta | +10 a +25 | +19,5 (72,8) | sim |
| C4: +20% em todos os stats vence | ≥ 85% | mínimo 89,6% (Fogo + Fogo) | sim |

- A escolha muda o resultado em 51% das lutas. Nas outras, as 16 escolhas dão o mesmo resultado. Por isso o C1 fica alto. Só nas lutas em que a escolha muda o resultado, o mínimo é 33,9%.
- **Por quê o C2 falha:** o Foco. Só a Guarda ao acaso (com Livre) dá +0,2. Só o Foco ao acaso (com Aberta) dá −3,3. O Livre dá a chance maior ao maior stat. Um Foco ao acaso escolhe um ataque mais fraco em cerca de 2 de 3 lutas.
- **Os multiplicadores não corrigem o C2.** A busca testou a Guarda de 0,50 a 0,98 (os outros 2 com a soma 3,0). O C2 fica de −1,8 a −3,5. Com a Guarda abaixo de 0,60, o C2 passa, mas o C3 passa de +25 e o C4 fica abaixo de 85%.
- **Nenhum par passa os 4 critérios.** O par mais perto é **0,74 e 1,13**: C1 61,9%, C2 −2,6, C3 +24,4, C4 88,6%.
- Observação: com a soma 3,0, a Guarda Aberta nunca dá **menos** dano esperado que a melhor Guarda. Se "a melhor" fosse a de maior margem (e não o melhor resultado), a Aberta nunca seria a melhor, e o Livre só empataria com o Foco no maior stat. O C1 só faz sentido com o resultado da luta.

**Valores finais:** **0,8 e 1,1**. *Decisão do Daniel (2026-12-15):* aceitar o C2 em −3. Os outros 3 critérios passam com folga, e nenhum par de multiplicadores corrige o C2, porque o Foco causa a falha. Os critérios não mudaram.

## Vencedor e empate

- Vence o dragão com o **maior Rounds2die**.
- **Empate:** se a diferença entre os 2 Rounds2die é menor que **5% da média dos dois**, a luta empata. Com os dois valores iguais (por exemplo, 0 e 0), a luta também empata.
  - Em fórmula: empate se `|R_X − R_Y| < 0,05 × (R_X + R_Y) / 2`, ou se `R_X = R_Y`.
  - O valor 5% é inicial, para ajustar no balanceamento.

**Por quê um cálculo:** decisão do Daniel. Por enquanto, o jogador só precisa saber quem venceu. Uma luta round a round, com registro, pode voltar mais tarde (mapa: "Estratégia na batalha").

**Por quê uma faixa de empate:** sem sorteio, uma diferença muito pequena decidiria a luta. A faixa de 5% trata dragões quase iguais como iguais.

## Vitalidade

`Vitalidade = média(Golpe, Mordida, Fogo, Velocidade, Precisão, Inteligência) × fator de idade`

- As resistências não entram na média.
- A idade conta em semanas desde o nascimento (quando o ovo choca).
- O fator de idade segue a curva da aba Vitalidade. Em cada trecho de 50 semanas, `u` vai de 0 a 1:

| Semanas | Fator | Início → fim |
|---|---|---|
| 0 | 0 | 0 |
| 1–50 | `1 − (1 − s/50)²` | 0,04 → 1 (crescimento) |
| 51–100 | 1 | 1 (jovem adulto) |
| 101–150 | `1 − 0,05u²` | 1 → 0,95 |
| 151–200 | `0,95 − 0,05u − 0,05u²` | 0,95 → 0,85 |
| 201–250 | `0,85 − 0,15u − 0,05u²` | 0,85 → 0,65 |
| 251–300 | `0,65 − 0,25u − 0,4u²` | 0,65 → 0 |
| > 300 | 0 | 0 |

- **Idade mínima (v0.5):** um filhote (semanas 0 a 14) não luta. Ver [[Vida do dragão]].
  *Mudança (v0.5), decisão do Daniel:* antes, não havia idade mínima, e o recém-nascido perdia quase toda luta.
- Na semana 300, o dragão morre (ver [[Vida do dragão]]).

**Ordem de grandeza** (não é regra): com os 6 stats iguais e o fator de idade 1, a Vitalidade é igual ao valor do ataque, e o Rounds2die fica perto de `16,8 / resistência`. Com resistência 100%, ≈17; com a resistência mínima (≈59%), ≈28. A escala dos stats quase não muda esta conta.

## Torneio (design antigo, saiu)

**Substituído (changes-v3):** o [[Campeonato]], o [[Torneio Imperial]] e o [[Amistoso]] substituem este torneio. Os oponentes agora são [[Rivais]]. O texto abaixo é histórico.

Decidido no ticket "Torneio: formato, oponentes, calendário e empate" do mapa do redesign. Os números são iniciais, para ajustar no balanceamento. Os níveis ficam em [[Progressão]]. Os valores de taxa, prêmio e raridade do ovo de prêmio ficam em [[Economia]].

**Mudança (redesign com dragões):** antes, o torneio tinha 4 monstros, uma raça predominante por edição e desempate por Vida restante. As raças e a Vida restante saíram, e o torneio passou a ter 6 dragões. *Decisão do Daniel.*

### Formato

- **Pontos corridos com 6 dragões:** o dragão do jogador e 5 oponentes. Todos lutam contra todos, então cada dragão faz **5 lutas**.
- Cada luta usa o cálculo de "Cálculo da luta". As lutas entre oponentes usam o mesmo cálculo. O jogador vê só o resultado na tabela.
- **Pontos:** vitória 2, empate 1, derrota 0.
- **Desempate**, nesta ordem:
  1. Confronto direto.
  2. Maior soma das margens de todas as lutas. Margem de X contra Y = `(R_X − R_Y) ÷ ((R_X + R_Y) / 2)`, com `R` = Rounds2die. Com `R_X = R_Y`, a margem é 0.
  3. A seed da edição ([[Aleatoriedade determinística]]): cada dragão recebe um número, e o maior fica na frente.

**Por quê pontos corridos:** todo dragão faz todas as lutas, mesmo quando perde a primeira.

**Por quê empate vale 1:** o empate é um resultado novo do cálculo (faixa de 5%). Ele vale menos que a vitória e mais que a derrota.

### Níveis e calendário

- Os níveis Regional, Nacional e Mundial e as regras de subida não mudam. Ver [[Progressão]], seção "Níveis".
- O calendário é **fixo**, e o jogador vê as próximas edições com antecedência.
- Regional a cada 4 semanas, Nacional a cada 8, Mundial a cada 12. A edição acontece nas **semanas múltiplas do intervalo**. Na semana 24, por exemplo, há os 3 níveis.
- Uma edição não tem tema (sem "raça predominante" e sem "ataque predominante"). *Decisão do Daniel, por enquanto:* as resistências já pesam em toda luta. Um ataque predominante pode voltar no balanceamento.

**Por quê calendário fixo:** sem data fixa, o jogador pode lutar toda semana no nível mais fácil para ganhar dinheiro. A data fixa também obriga a preparar o dragão para ela.

### Oponentes

- Cada oponente é um dragão gerado assim, com a seed da edição:
  1. O genoma vem do Gerador de Ovo com a **raridade do nível** (ver [[Ovo]], seção "Raridade").
  2. O oponente recebe um número de **semanas de treino** sorteado na faixa do nível. Ele treina com a fórmula de [[Treino semanal]], em uma rotina fixa que passa pelos 6 stats.
  3. O fator de idade do oponente é sempre **1** (auge).
- A força dos oponentes é fixa para cada nível e não acompanha a força do jogador.
- A raridade e a faixa de semanas de cada nível são dados de balanceamento.

**Por quê as regras do dragão do jogador:** um nível difícil quer dizer "mais treino e um genoma melhor". O oponente não precisa de regras próprias.

**Por quê força fixa:** se a força acompanhar o jogador, treinar mais não dá vantagem clara.

### O que o jogador vê

- **Na inscrição:** o nível e a **faixa de stats** do nível. Os oponentes ficam escondidos.
- **Depois do torneio:** a tabela e os stats e as resistências de cada oponente.

**Por quê:** a luta é um cálculo sem sorteio. Com os oponentes visíveis antes, o jogador sabe o resultado antes de lutar. Depois do torneio, ele aprende com a derrota.

### Idade

- **Idade mínima (v0.5):** um filhote (semanas 0 a 14) não luta (ver acima).
  *Mudança (v0.5):* antes, não havia idade mínima, porque a curva de Vitalidade já castigava quem inscrevia um filhote.
- A luta usa a idade do início da semana, porque a idade muda depois das ações.

### Inscrição

- O jogador inscreve **1 dragão por edição**. Em semanas com mais de um nível, dragões diferentes podem lutar em níveis diferentes.
- O prazo vai até o clique que passa a semana do torneio.
- O Regional é **grátis**. Nacional e Mundial cobram taxa na inscrição.
- Cancelar antes desse clique, ou vender o dragão inscrito, devolve a taxa.
- O torneio inteiro gasta 1 semana e usa a ação da semana do dragão. Os efeitos em Fadiga, Tensão e Motivação estão em [[Atributos de estado]].

**Por quê 1 dragão por edição:** 2 dragões do mesmo jogador se enfrentariam, e ele poderia combinar o resultado na tabela.

**Por quê o Regional é grátis:** um jogador sem dinheiro precisa de um modo de ganhar dinheiro.

### Prêmio

- Só o **campeão** e o **vice** recebem dinheiro. Do 3º ao 6º lugar, ninguém recebe, e quem pagou taxa perde a taxa.
- Só o campeão no **nível atual** dele recebe um **ovo**. O ovo tem pais fictícios com a raridade do ovo de torneio daquele nível (ver [[Ovo]]). Em um nível abaixo, o campeão recebe só o dinheiro.
- Todo campeão ganha **1 título**, também em um nível abaixo. O título aparece no memorial.

*Mudança:* a regra antiga "o ovo tem a raça do campeão" saiu com as raças.

## Design antigo (a revisar)

As partes abaixo vêm do design antigo (monstros, raças, ticks, habilidades). Não use como regra até essa revisão.

### Decidido (design antigo)

- O jogador é o **treinador**, não o lutador. A batalha é uma simulação. O monstro decide as ações.
- O jogador só define a estratégia antes da batalha.
- Se o monstro segue a estratégia depende de **obediência, Inteligência, estresse, fadiga** e outros atributos.
- As habilidades de cada raça escalam com stats diferentes (ver [[Raças]]).

### Formato da simulação

Decidido no mapa de design (ticket "Formato da simulação de batalha").

- **Tempo em ticks.** Cada monstro tem uma barra que enche a cada tick, mais rápido com mais Velocidade. Quando a barra enche, o monstro age, e a sobra passa para a próxima ação.
  *Mudança (ticket "Balanceamento numérico da batalha"):* antes, a barra zerava. Com isso, a Velocidade agia em degraus: um ponto a mais podia não mudar nada ou dar uma ação a mais.
- **1 contra 1.** Times ficam fora desta versão.
- **Fim da luta:** Vida zero, ou limite de ticks. No limite, vence quem tem mais Vida em %. Empate exato é sorteado pela seed ([[Aleatoriedade determinística]]).
- **Vida não persiste.** Cada luta começa com Vida cheia. Não há ferimento entre lutas.

#### Ações

- O monstro só usa **habilidades**. Todo golpe é uma habilidade.
- A lista de habilidades de cada raça e a regra para liberar cada uma estão em [[Raças]].
- Cada raça tem 1 **habilidade básica sem espera**. As outras têm **espera** depois do uso, contada em **ações do próprio monstro**. Assim o monstro nunca fica sem opção.
  *Mudança (protótipo de batalha):* antes, a espera era em ticks. Com ticks, o monstro rápido agia mais vezes durante a mesma espera e usava menos as habilidades fortes, e a variedade caía conforme ele treinava Velocidade.
- O monstro escolhe a habilidade por **sorteio com pesos**, pela seed. Os pesos são fixos. A Inteligência define se ele escolhe a habilidade que explora o ponto fraco do oponente.
  *Mudança (ticket "Estratégia antes da luta e obediência"):* antes, a estratégia mudava os pesos. Ver a seção "Estratégia e obediência".
- O monstro **pode pular a ação** por desobediência. A fadiga age por meio da obediência. Ver a seção "Estratégia e obediência".
- **Defesa e esquiva são passivas**: reagem ao golpe do oponente. Não existe ação "Defender".

#### Papel dos stats

| Stat | Papel na luta |
|---|---|
| Vida | Pontos de vida: stat Vida + 90. |
| Força | Aumenta o dano dos golpes que escalam com ela. |
| Inteligência | Escolha da habilidade e obediência. Escala habilidades da Runoxa. |
| Precisão | Chance de acertar. Escala a 4ª habilidade de toda raça. |
| Velocidade | Frequência de ação. Entra também na esquiva. |
| Defesa | Reduz o dano recebido. |

- **Esquiva** não é stat. Vem da Velocidade do defensor contra a Precisão do atacante.
- Cada habilidade escala com um stat. O stat que a fortalece e o tipo de dano são escolhas separadas da habilidade.

#### Tipos de dano

- 3 tipos: **cortante, perfurante, impactante**. Todo golpe tem 1 tipo.
- Cada raça tem 1 resistência, 1 fraqueza e 1 tipo neutro, **fixos pela raça** (sem herança). Fraco ×1,5, neutro ×1,0, resistente ×0,5.
- Valores iniciais por raça: ver [[Raças]].

**Por quê tipos de dano e não stats do alvo:** o Daniel quis fraquezas naturais que deem sentido a escolher a raça certa para cada torneio. Com 3 tipos só, o ciclo fica simples de aprender.

**Por quê perfil fixo por raça:** a genética já cuida da taxa de ganho. Um segundo sistema de herança só para resistência complicaria sem ganho claro.

**Por quê Vida não persiste:** ferimento entre lutas exigiria doença e cura, que estão fora de escopo.

**Fora de escopo:** elementos e tabela de tipos estilo Pokémon; times; ferimento persistente.

#### Decisões do protótipo

Decidido no mapa de design (ticket "Protótipo de batalha simulada no terminal"). As habilidades e fórmulas do protótipo eram provisórias, então os percentuais mostram só tendências.

- **Duração:** o alvo é de **9 a 30 ações por luta**, somando os dois monstros.
  *Mudança (ticket "Balanceamento numérico da batalha"):* antes, o alvo era de 13 a 25 ações. Esse intervalo não cabe nas regras de tipo: no espelho, os golpes principais recebem ×0,5, e contra outra raça o lado favorecido causa ×1,5. Com os valores escolhidos, 10 das 18 combinações testadas ficam em 13 a 25, e todas ficam em 9 a 30.
- **Sem sistema de sorte:** o monstro mais treinado deve vencer. A surpresa vem da desobediência, não de uma rolagem extra.
- **Multiplicadores de tipo:** ficam em ×1,5 e ×0,5.

**Por quê lutas longas:** com 4 a 8 ações, um único golpe podia tirar quase toda a Vida. O jogador vê poucas lutas por torneio, então cada luta precisa ter o que acompanhar.

**Por quê sem sistema de sorte:** no teste, 10% a mais em todos os stats venceu 89% a 100% das lutas, mesmo com variação de dano de ±50%. Em 20 ações, a variação de dano se compensa. Já pular 25% das ações reduziu as vitórias a 4% a 15%. A desobediência também liga o estresse à luta.

**Por quê manter ×1,5 e ×0,5:** com pesos menores, o ciclo entre as raças se quebrou no teste, e o Tatuço passou a vencer a Runoxa e a empatar com o Vulpi. Isso tira o sentido de escolher a raça certa. O custo é que a raça errada quase sempre perde com o mesmo treino: a raça favorecida vence de 85% a 100%. Com 25% a mais em todos os stats, a raça em desvantagem vence cerca de 55% a 75% (ver "Números da luta"). O jogador vê a raça predominante no calendário e pode se preparar.

### Estratégia e obediência

Decidido no mapa de design (ticket "Estratégia antes da luta e obediência"). Os números são iniciais, para ajustar no balanceamento. A fórmula da obediência está em [[Atributos de estado]].

#### Estratégia

- O jogador escolhe **1 estratégia por edição**, na inscrição, e pode mudar até o clique que passa a semana. O jogo sugere a última estratégia usada pelo monstro.
- Há 3 estratégias: **Equilibrada**, **Ataque** e **Guarda**.

| Estratégia | Efeito |
|---|---|
| Equilibrada | Nenhum. |
| Ataque | +15% de dano, −30% de Defesa. |
| Guarda | −15% de dano. A fraqueza recebida passa de ×1,5 para ×1,0. |

*Mudança (ticket "Balanceamento numérico da batalha"):* antes, a Guarda dava +40% de Defesa, e o Ataque dava +20% de dano e −40% de Defesa. Só com dano e Defesa, a melhor estratégia dependia mais da raça do próprio monstro do que do oponente.

**Por quê a Guarda age na fraqueza:** o jogador vê os tipos dos oponentes na inscrição, então a escolha usa uma informação que ele tem. Em vantagem, o Ataque é melhor. Em desvantagem, a Guarda é melhor. No espelho, depende da raça.

| Confronto (50 semanas de treino, obediência 100) | Equilibrada | Ataque | Guarda |
|---|---|---|---|
| Espelho do Tatuço | 50% | 51% | **72%** |
| Espelho do Vulpi | 49% | 56% | **65%** |
| Espelho da Runoxa | 51% | **62%** | 61% |
| Vulpi x Runoxa (desvantagem) | 9% | 17% | **22%** |
| Runoxa x Vulpi (vantagem) | 91% | **92%** | 78% |

**Limite aceito:** Tatuço x Vulpi fica em 0% e Vulpi x Tatuço fica perto de 100% com qualquer estratégia, quando o treino é igual.

**Por quê não pesos:** o teste com as 4 habilidades de [[Raças]] mostrou que os pesos quase não mudam a luta, porque a espera decide o que está pronto. Com peso ×1000, a Forte do Tatuço sobe só de 25% para 31% de uso, e as vitórias mudam no máximo cerca de 8 pontos. Com esperas menores (0/1/1/2), o foco ×3 leva a Cobertura a cerca de 50% de uso, mas as vitórias mudam no máximo 11 pontos, e na maioria dos casos bem menos. Essa opção também mudaria a decisão das habilidades.

**Por quê 1 estratégia por edição:** a decisão é preparar o monstro para a raça predominante e aceitar o risco do terceiro oponente.

**Fora desta versão:** estratégias de Velocidade e Precisão. As 3 estratégias já criam a decisão. A revisão ficou para o balanceamento, porque antes a Velocidade dominava a luta. Agora ela não domina, e mesmo assim essas estratégias não são necessárias.

#### O que acontece a cada ação

O jogo verifica a obediência quando chega a vez do monstro, pela seed ([[Aleatoriedade determinística]]):

1. **Segue a estratégia?** A chance em % é igual à obediência. O resultado vale até a próxima ação do monstro. Se ele ignora a estratégia, usa os valores normais nesse período, sem bônus e sem penalidade.
2. **Pula a ação?** Só acontece com obediência abaixo de 50. A chance em % é (50 − obediência) ÷ 2, com máximo de 25%.

- **Ação pulada conta para a espera,** porque continua a ser uma vez do monstro.
- O registro da luta mostra as 2 formas de desobediência: "ignora a estratégia" e "ignora a ordem e não faz nada".

**Por quê 2 níveis:** ignorar a estratégia custa pouco (muda as vitórias em no máximo 9 pontos). Pular custa muito: em um espelho, pular 10% das ações leva a 31% a 39% de vitórias, e pular 25% leva a 14% a 26%. Só pular castigaria demais a obediência média. Só ignorar deixaria a obediência quase sem efeito.

**Por quê a ação pulada conta para a espera:** o monstro já perde a ação. Atrasar também as habilidades dobraria o castigo.

#### Oponentes

- Os oponentes **não têm obediência**. Sempre usam a Equilibrada e nunca pulam ações.
- Na inscrição, o jogador vê a **raça e os tipos de dano dos 3 oponentes**, e a faixa de stats do nível. Os stats de cada oponente ficam escondidos.

**Por quê sem obediência:** o jogador não veria esses valores, então eles só dariam variação sem explicação. A dificuldade vem da faixa de stats do nível.

**Por quê mostrar os tipos:** o tipo é fixo por raça. Esconder só obrigaria o jogador a decorar uma tabela.

**Por quê esconder os stats:** com os stats visíveis, o jogador pode calcular o resultado antes da luta.

**Fora de escopo:** foco em uma habilidade escolhida pelo jogador; uma estratégia para cada oponente.

### Números da luta

Decidido no mapa de design (ticket "Balanceamento numérico da batalha"). São valores iniciais: um script buscou os valores, e eles foram arredondados à mão. Protótipo na branch `prototype/battle-balance`. Potência e espera das habilidades: ver [[Raças]].

**Semana de treino** é a medida usada no balanceamento. Com a rotina de 3 treinos e 1 descanso, 1 semana sobe cada stat em cerca de 1 × a taxa de ganho, se o treino for dividido por igual. A soma dos stats é 300 + 6 × semanas.

```
Barra por tick = 20 + Velocidade × 0,05 (cheia em 100; a sobra continua)
Limite da luta = 600 ticks
Vida na luta   = stat Vida + 90
Acerto         = 0,85 + 0,35 × (Precisão − Velocidade do alvo) ÷ (Precisão + Velocidade do alvo), de 35% a 98%
Dano           = S × potência ÷ 100 × S ÷ (S + 0,4 × Defesa do alvo) × tipo × 0,5 × variação
```

- **S** é o stat que escala a habilidade. A **variação** é de ±10%. O dano é arredondado, com mínimo de 1.
- **Escolha do ponto fraco:** a chance é Inteligência ÷ (Inteligência + 100). Nesse caso, o monstro sorteia só entre as habilidades prontas que têm o melhor tipo contra o alvo.

Medido com treino dividido por igual:

| Medida | Antes | Agora |
|---|---|---|
| Espelho do Tatuço, em ações | 58 a 60 (mais de 120 no Regional) | 21 a 30 |
| Runoxa x Vulpi, em ações | 11 a 12 | 9 a 17 |
| +30% de Velocidade no espelho (50 semanas) | 72% a 96% | 70% a 73% |

**Por quê a Defesa pesa 0,4:** com peso 1,0, o espelho do Tatuço ficava muito longo. A Defesa dele também aumenta o dano do Rolo blindado.

**Por quê Vida + 90:** a soma fixa reduz a diferença de duração entre raças de muita e de pouca Vida.

**Riscos a testar:**

- **Força:** agora é o stat mais forte na maioria dos espelhos: +30% vence de 68% a 92%. O protótipo jogável deve medir se ela pesa demais.
- **Inteligência:** em Tatuço e Vulpi, +30% fica em cerca de 50%. Ver [[Atributos de estado]].
- **Limites do modelo:** o treino está sempre dividido por igual. Monstros especializados foram medidos só em parte. A genética melhor foi medida só como taxa 20% maior. As fases de idade estão em [[Treino semanal]].
- **Golpe grande:** o maior golpe medido nas lutas entre raças diferentes tira 38% da Vida. Monstros especializados podem passar disso.