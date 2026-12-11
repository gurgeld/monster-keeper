# Procriação

Forma de criar um [[Ovo]] a partir de 2 pais. Parte de [[Visão geral]]. Ver também [[Genoma]].

Fonte: planilha "Monster-keeper", aba [Simulador de Procriação](https://docs.google.com/spreadsheets/d/1XDiiDKyTIqaXwTNObGGCCd47liUELokw-iiyuxR69nU/edit#gid=1083588561). Se esta nota e a planilha forem diferentes, a planilha vence.

Decidido no mapa de design (ticket "Procriação: como o filho herda o genoma dos pais").

**Mudança:** esta nota substitui a versão antiga, que usava alelos de taxa de ganho, raças e aspectos de personalidade. Agora o filho herda genes.

## Regra única

- A procriação é a **regra única** de criação do genoma de um ovo. Ovos de loja, expedição e torneio usam a mesma regra com **pais fictícios** (ver [[Ovo]]).
- A regra segue [[Aleatoriedade determinística]].

## Herança do genoma

O pai X e a mãe Y têm 3 partes cada: a metade α, a metade β e o genoma completo ("o"). Ver [[Genoma]] para o corte α/β.

O filho recebe 1 das 9 combinações:

| Combinação | Probabilidade |
|---|---|
| Xα + Yα | 16% |
| Xα + Yβ | 16% |
| Xβ + Yα | 16% |
| Xβ + Yβ | 16% |
| Xo + Yα | 8% |
| Xo + Yβ | 8% |
| Xα + Yo | 8% |
| Xβ + Yo | 8% |
| Xo + Yo | 4% |

- Os genes das 2 partes se juntam como **conjunto**: um gene que está nas 2 partes conta 1 vez.
- Depois, o genoma do filho fica na ordem canônica (ver [[Genoma]]).
- Os pesos 16/8/4% são **regra fixa** (células vermelhas da planilha).
- 2 ou mais combinações podem dar o mesmo filho. A probabilidade desse filho é a soma delas.
- Um pai sem genes tem α e β vazias. A regra continua a funcionar.
- A procriação **não tem mutação**. Ver [[Mutação]].

**Exemplo:** X = `0a0f0h2c2h` (α = `0a0f0h`, β = `2c2h`), Y = `0f0i1a1d` (α = `0f0i`, β = `1a1d`). Xβ + Yα = `0f0i2c2h`.

## O que o filho herda

- O filho herda **só o genoma**. Stats treinados, idade e atributos de estado dos pais não passam.
- Os stats iniciais e o sexo são sorteados como em qualquer ovo (ver [[Ovo]]).
- **Os genes do Encantamento são herdados** como qualquer outro gene. O jogo não guarda a origem de um gene.
  **Mudança:** antes, o bônus da Palavra não era genético. Agora o Encantamento põe genes no genoma, e esses genes entram na linhagem.

## Teto da linhagem

- O filho tende a ter mais genes que os pais. Com pais sem genes em comum, o filho tem em média cerca de 1,2 × o número de genes de um pai, porque as combinações com "o" juntam mais genes.
- Uma linhagem bem planejada chega a **27 genes** (Poder 100%). Depois disso, os dragões ficam diferentes só pelo treino.
- **Por quê:** *decisão do Daniel.* O teto é o fim natural da progressão genética. O ritmo para chegar a ele (gestação, tempo de vida, raridade dos ovos) fica em [[Progressão]].

## O que o jogador vê

- O jogador vê **só os dados dos pais**. A tela não calcula nada sobre o filho (nem o Poder esperado, nem a lista de filhos possíveis).
  - Ovo do rancho: os pais são dragões do jogador, e ele vê o genoma completo deles (ver [[Genoma]]).
  - Ovo de fora: ele vê o Bônus de cada stat e o Poder dos pais fictícios (ver [[Ovo]]).
- O genoma do ovo fica oculto até o ovo chocar (ver [[Ovo]]).
- **Por quê:** *decisão do Daniel.* O jogador planeja com o que sabe dos pais, e o resultado tem risco.
- A planilha calcula o Poder esperado do filho (célula O14). Isto é só uma ferramenta de balanceamento. Nota: a fórmula usa as linhas 3–9, mas pode haver até 9 filhos (linhas 3–11).

## Par

- O par vem **só do rancho**. Não existe parceiro externo.
- O par tem **1 macho e 1 fêmea**. A fêmea é a mãe, e o macho é o pai.
- **Parentes podem procriar**, sem penalidade.
- Os pais precisam estar **vivos**.

**Por quê só no rancho:** *decisão do Daniel.* Sem parceiro externo, o jogador precisa planejar a linhagem.

**Por quê parentes sem penalidade:** os genes são só bônus, e não existem defeitos escondidos. Uma penalidade seria uma regra nova, sem base na genética do jogo.

**Mudança:** a regra "mesma raça" saiu, porque só há uma espécie.

## Concepção, gestação e recuperação

- **Concepção:** cada pai gasta a ação da semana (ver [[Treino semanal]]). A concepção sempre dá certo. Não há custo em fadiga, stats ou dinheiro.
- **Gestação:** a mãe fica grávida por **9 semanas**. Ela pode treinar e competir, sem mudança no ganho do treino ou na luta. No fim, o ovo vai para os ovos guardados e não ocupa vaga.
- **Recuperação:** depois do ovo, a mãe espera **3 semanas** para procriar de novo.
- O pai **não tem espera**. Ele pode procriar de novo na semana seguinte.
- **O jogador pode vender a mãe grávida.** O jogo avisa, e o ovo se perde.
- **A concepção fixa** a seed do ovo e uma cópia do genoma dos pais. A venda ou a morte do pai não muda a gestação, e o ovo guardado continua válido depois que os pais morrem.

**Contagem das semanas e marcação:**

- A semana da concepção é a **semana 1 da gestação**. O ovo vai para os ovos guardados na etapa "Procriação" da 9ª semana. Exemplo: concepção na semana 10 do jogo, ovo no fim da semana 18.
- A recuperação começa depois do ovo. A mãe fica bloqueada nas 3 semanas seguintes e pode conceber de novo na 4ª semana depois do ovo.
- "Conceber nesta semana" vale só para a semana que o jogador vai passar. A marcação acaba quando a semana passa.
- Um dragão tem só 1 concepção marcada por semana. A concepção usa a ação da semana. A partida de competição não usa a ação, então um dragão pode jogar uma partida e conceber na mesma semana (v0.4, ver [[Treino semanal]]).
  *Mudança (v0.4):* antes, a concepção e o torneio da mesma semana se excluíam.
- A venda de um pai ou de uma mãe com concepção marcada tira a marcação. A venda da mãe grávida mostra o aviso na confirmação, e o ovo se perde. A venda do pai durante a gestação não muda o ovo.
- O sexo do ovo é sorteado na concepção.

**Por quê o limite fica na mãe:** *decisão do Daniel.* O tempo da gestação dá o limite, e a mãe continua útil durante esse tempo. O número de fêmeas e de vagas limita a quantidade de ovos do rancho.

**Por quê sem custo de fadiga:** *decisão do Daniel.* O custo é a semana de treino que os pais perdem e o tempo da gestação.

**Por quê a venda é livre:** vender a mãe não dá vantagem, porque o jogador perde o ovo. Um bloqueio prenderia a vaga por até 9 semanas.

## Idade

- O pai e a mãe precisam ter **51 semanas** ou mais.
- A última concepção da mãe é na **semana 291** de vida. O pai não tem limite no fim.
- Não há máximo de ovos por mãe.

Regras e motivos em [[Vida do dragão]].
**Mudança:** antes, a vida tinha 156 semanas, e a última concepção era na semana 147.
