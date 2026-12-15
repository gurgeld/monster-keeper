# Campeonato

O Campeonato Real: a competição principal de cada reino. Parte de [[Visão geral]]. Ver também [[Rivais]], [[Torneio Imperial]], [[Amistoso]], [[Prestígio]] e [[Calendário]].

Decidido na revisão das mudanças de dezembro de 2026 (`vault/human/changes-v3.md`, seções 2.2 e 2.2.1, e as respostas do Daniel na revisão). Os números marcados como iniciais são para ajustar no balanceamento.

**Mudança:** o Campeonato, o [[Torneio Imperial]] e o [[Amistoso]] substituem os torneios Regional, Nacional e Mundial. O nível do dragão, a subida de nível e o título saíram. Ver [[Batalha]], seção "Torneio (design antigo)".

## Formato

- Há **4 reinos**: Norte, Sul, Leste e Oeste. O jogador pertence ao **Reino do Leste**.
- Cada reino tem o seu Campeonato, com **3 divisões**: A (a mais forte), B e C.
- Cada divisão tem **8 competidores**, com os rótulos C1 a C8. A seed escolhe os rótulos em cada temporada.
- O jogo simula os 4 campeonatos completos. O jogador vê todas as tabelas e todos os resultados, também dos reinos e divisões em que não joga.
- Uma **temporada** = 1 ano. Cada competidor faz **14 partidas**: 2 contra cada um dos outros 7. São 56 partidas por divisão.
- **1 partida por semana**, nas semanas ímpares de 13 a 39, com 4 partidas por divisão em cada semana:

| Semanas | Partidas |
|---|---|
| 13 e 27 | C1×C2, C3×C4, C5×C6, C7×C8 |
| 15 e 29 | C1×C3, C2×C4, C5×C7, C6×C8 |
| 17 e 31 | C1×C4, C2×C6, C3×C7, C5×C8 |
| 19 e 33 | C1×C5, C2×C3, C6×C7, C4×C8 |
| 21 e 35 | C1×C6, C2×C5, C4×C7, C3×C8 |
| 23 e 37 | C1×C7, C2×C8, C4×C6, C3×C5 |
| 25 e 39 | C1×C8, C2×C7, C3×C6, C4×C5 |

- Cada partida é uma luta de [[Batalha]], com os [[Atributos de estado]] do dragão do jogador na luta.

## Pontos e desempate

- Vitória 3, empate 1, derrota 0.
- Desempate: maior **Vitalidade** na semana 39 (a da última partida). Se ainda houver empate, decide a seed.
- Uma derrota por **W.O.** vale 0 pontos, e o oponente ganha a vitória.

## Fim da temporada

O jogo fecha a temporada depois das partidas da semana 39, nesta ordem:

1. **Prêmios** do 1º, 2º e 3º de cada divisão. O 1º recebe também um ovo.
2. **Subida e queda:** os 2 primeiros da B e da C sobem. Os 2 últimos da A e da B descem.
3. **Exclusão:** os 2 últimos da C ficam fora do Campeonato do ano seguinte.
4. **Classificação para o Imperial:** os 2 primeiros da A vão ao [[Torneio Imperial]] do ano seguinte.
5. **Aposentadoria** dos [[Rivais]] que completaram a carreira.
6. **Vagas:** uma vaga aberta numa divisão (por aposentadoria, ou porque o jogador perdeu a posição) fica com o competidor mais bem colocado da divisão de baixo que ainda não subiu: o 3º, depois o 4º, e assim por diante. O jogo preenche a A primeiro, depois a B. As vagas que sobram na C ficam com [[Rivais]] novos. O jogador entra nesta regra como qualquer competidor.

**Por quê a cadeia:** *decisão do Daniel.* Um dragão novo sempre entra pela C, e as divisões continuam com 8 competidores.

## A posição do jogador

- **A posição na divisão pertence ao jogador**, não ao dragão. *Decisão do Daniel.*
- O jogador começa o jogo **sem posição**. A primeira inscrição põe o jogador na **Divisão C**.
- O jogador inscreve **1 dragão por temporada**. Ele só pode trocar o dragão na janela de inscrição.
- Se o jogador tem posição e não se inscreve numa temporada, ele **perde a posição**. Na próxima inscrição, ele entra na C.
- Se o jogador fica nos 2 últimos da C, ele **não pode se inscrever** na temporada seguinte. Depois dela, ele pode entrar de novo na C.
- Se o jogador põe um dragão pior e cai de divisão, o problema é dele. O jogador precisa preparar um dragão bom antes de trocar.

**Por quê a posição é do jogador:** *decisão do Daniel*, que mudou a primeira resposta. Isso liga o Campeonato ao planejamento de longo prazo do rancho.

**Ano 1 = preparação:** o primeiro ovo choca por volta da semana 5. Na semana 13, o dragão tem cerca de 8 semanas, e a Vitalidade dele é cerca de 30% da Vitalidade de um Rival. Se ele entrar no ano 1, deve ficar nos 2 últimos e ser excluído no ano 2. A escolha esperada é não se inscrever no ano 1 e jogar só [[Amistoso|Amistosos]]. O jogo não castiga essa escolha, porque o jogador ainda não tem posição.

## Inscrição

- **Janela:** da semana 40 de um ano até o clique que passa a semana 12 do ano seguinte. No ano 1, a janela vai da semana 1 à semana 12.
- **Taxa de inscrição**, paga no ato. O valor depende da divisão do jogador (valores iniciais):

| Divisão | Taxa |
|---|---|
| C | 50 |
| B | 150 |
| A | 400 |

- Na janela, o jogador pode **trocar o dragão** quantas vezes quiser, sem pagar de novo.
- *Leitura (a confirmar):* cancelar a inscrição dentro da janela devolve a taxa, como a regra antiga.
- **Morte durante a temporada:** o jogo não devolve a taxa. O jogador escolhe um substituto (qualquer dragão vivo do rancho), e os pontos continuam com o jogador. Se ele não escolhe até o clique que passa a semana da próxima partida, essa partida é uma derrota por W.O.
- **Venda:** o jogador não pode vender o dragão inscrito, desde a inscrição até o fim da temporada (semana 39). Na janela, ele pode trocar o dragão inscrito e depois vender o antigo.

## A semana de partida

- A partida **não usa a ação da semana**. Ela acontece **depois** da ação (v0.5), e o dragão segue a rotina na mesma semana. Ver [[Treino semanal]], "Ordem da semana (v0.5)".
  *Mudança (v0.5):* na v0.4, a partida vinha antes da ação.
- Um **filhote** (semanas 0 a 14) não pode jogar: o jogo recusa a inscrição e o substituto. Ver [[Vida do dragão]].
  *Mudança (v0.4):* antes, a partida usava a ação da semana, e a lista da rotina não andava nessa semana.
- Um dragão do jogador faz **no máximo 1 competição por semana** (Campeonato, [[Torneio Imperial]] ou [[Amistoso]]).
- Um dragão com **Motivação −100** recusa a ação: a partida é uma derrota por W.O. (ver [[Atributos de estado]]).

## Prêmios

Valores iniciais. O 1º lugar recebe também um ovo, com pais fictícios da raridade da linha (ver [[Ovo]], seção "Raridade").

| Divisão | 1º | 2º | 3º | Raridade do ovo do 1º (médias dos graus 0, 1, 2) |
|---|---|---|---|---|
| C | 1500 | 750 | 400 | −1,0 / −2,0 / −4,0 |
| B | 3000 | 1500 | 800 | 0,0 / −1,0 / −2,5 |
| A | 6000 | 3000 | 1500 | 1,0 / 0,0 / −1,5 |

As 3 raridades são as dos antigos ovos de prêmio do Regional, do Nacional e do Mundial.

**Por quê estes prêmios:** só 1 dragão do jogador joga por ano, e o Campeonato é a fonte principal de renda. A refeição normal custa cerca de 260 por dragão por ano (ver [[Economia]]). Na [[Simulação do Campeonato]], um dragão da 1ª geração rende cerca de 4700 em prêmios (v0.5; antes, 4300) nas 4 temporadas em que joga (C, C, B, A), menos 650 de taxas. A refeição de 3 dragões custa cerca de 780 por ano. A renda fica apertada, e isso é um risco a testar.

## Decisões da implementação (ticket #84)

Pontos que as notas não fixavam. *Decisões da LLM, a confirmar com o Daniel.* Os números ficam em `project/data/championship_rules.tres`.

- **Entrada na C:** o jogo põe o jogador na tabela no clique que passa a semana 12. O jogador fica com o rótulo do Rival mais novo da C, e esse Rival sai do mundo. **Por quê:** a C tem sempre 8 competidores, e o Rival mais novo é um dos que entraram no fim da temporada anterior.
- **Perda da posição:** também acontece no clique que passa a semana 12. A cadeia de vagas usa a colocação da temporada anterior: a vaga fica com o mais bem colocado da divisão de baixo que continua nela. A vaga que sobra na C fica com um Rival novo, que recebe também as 10 semanas de treino do início da temporada.
- **W.O.:** sem luta, a Motivação não muda pelo resultado, e o histórico de encontros não muda. Só a degradação natural muda a Motivação.
- **Substituto:** o jogador escolhe o substituto a qualquer momento depois da morte, também na janela, sem custo.
- **Avisos** (param o "Avançar até um aviso"): a semana 12 sem inscrição, quando o jogador pode se inscrever; a semana com partida do jogador; o fim da temporada, com a colocação.
- **Pendências:** a janela aberta sem inscrição; "Escolher substituto"; a partida desta semana.
- **Memorial:** mostra as colocações de cada temporada do dragão. A colocação fica com o dragão inscrito no fim da temporada. As colocações do [[Torneio Imperial]] também entram (ver a nota dele).
