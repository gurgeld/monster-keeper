# Ovo

Origem de todo dragão. Parte de [[Visão geral]]. Ver também [[Genoma]] e [[Procriação]].

Fonte: planilha "Monster-keeper", aba [Gerador de Ovo](https://docs.google.com/spreadsheets/d/1XDiiDKyTIqaXwTNObGGCCd47liUELokw-iiyuxR69nU/edit). Se esta nota e a planilha forem diferentes, a planilha vence.

Decidido no mapa de design (ticket "Ovo: como o genoma inicial é sorteado").

**Mudança:** esta nota substitui a versão antiga, que usava raças, aspectos de personalidade e taxas com letras. Agora só há dragões, e a variação vem do genoma.

## Origens do ovo

- O jogador consegue ovos de 4 formas: compra na loja, encontra em expedições, ganha em torneios e gera com a procriação no rancho.
- **Todo ovo tem pai e mãe.** O genoma sempre vem da regra da [[Procriação]].
  *Mudança (v0.5):* antes, o ovo inicial era a exceção. O Dragão inicial (abaixo) substitui o ovo inicial.
  - Ovo do rancho: os pais são 2 dragões do jogador.
  - Outros ovos (loja, expedição, torneio): os pais são **pais fictícios**.

## Dragão inicial

Decidido na revisão das mudanças da v0.5 (`vault/human/changes-v0-5.md`).

- O jogo novo começa com **1 dragão já criado**: a **Ignis**. Ela é sempre a mesma. Não há escolha.
- **Fêmea**, com **50 semanas** de idade (fase jovem). Na semana seguinte, ela chega à fase jovem adulto e pode procriar.
- **Genoma fixo:** `0a0h1e1h` (Res. Golpe, Precisão, Mordida e Precisão). Sem pais: a tela mostra "—".
- **Stats fixos:** Golpe 175, Mordida 199, Fogo 175, Velocidade 175, Precisão 203, Inteligência 175.
- Os 4 [[Atributos de estado]] começam em 0. A rotina é a de todo dragão novo.

**Por quê estes stats:** são o resultado de 26 treinos Geral nas semanas 15 a 50 (3 treinos e 1 descanso), com a fórmula da v0.5 ([[Treino semanal]]), stats iniciais 20 e Fator geral 1. *Decisão do Daniel.*

**Por quê um dragão e não um ovo:** *decisão do Daniel.* O jogador pode competir já no início.

## Ovo inicial (saiu na v0.5)

**Substituído (v0.5):** o Dragão inicial substitui o ovo inicial. O texto abaixo é histórico.

Decidido na revisão das mudanças da v0.4 (`vault/human/changes-v0-4.md`).

- A primeira tela de um jogo novo mostra **3 ovos iniciais**. A escolha é obrigatória: antes dela, o jogador não chega à loja nem à semana.
- O jogador escolhe **1** ovo. Os outros 2 somem. O ovo escolhido vai para os ovos guardados, como um ovo comprado, e não custa dinheiro.
- O genoma é **fixo**, sem procriação e sem pais:

  | Ovo | Genoma | Stats |
  |---|---|---|
  | A | `0b0g1d1g` | Golpe, Velocidade, Res. Mordida |
  | B | `0c0h1e1h` | Mordida, Precisão, Res. Fogo |
  | C | `0a0i1f1i` | Fogo, Inteligência, Res. Golpe |

  Os 3 têm o mesmo Poder (6/63 ≈ 9,5%). Cada um tem 1 ataque, 1 stat de `esp` e 1 resistência.
- O jogador vê o **Bônus genético de cada stat** antes de escolher. É uma exceção à regra do genoma oculto, porque sem esta informação não há escolha.
- A tela mostra "—" no lugar dos pais.
- Os 3 ovos são sempre **fêmeas**. *Decisão do Daniel.* **Consequência:** o primeiro macho vem da loja.
- Os stats iniciais seguem a regra comum (10 a 30, pela seed do ovo).

## Pai fictício

- Um pai fictício tem só **genoma** e **sexo**. Não tem stats treinados, idade nem nome.
- Cada ovo tem 1 pai e 1 mãe fictícios. Os 2 usam a mesma raridade, e cada um é sorteado à parte.
- O jogo sorteia os pais fictícios quando o ovo aparece (troca da loja, prêmio do torneio, achado na expedição).

## Gerador de Ovo

O Gerador de Ovo cria o genoma de um pai fictício:

1. Para cada grau (0, 1, 2), o jogo sorteia o **número de genes** (0 a 9). A probabilidade de cada número segue uma curva normal discreta: `densidade normal(n − 4,5; média; desvio)`, normalizada para somar 100%.
2. Para cada grau, o jogo sorteia as **letras** sem repetição dentro do grau. Graus diferentes podem ter a mesma letra (ex.: `0a` e `1a`).
3. O genoma fica na **ordem canônica** (ver [[Genoma]]).

## Raridade

- A **raridade** de um ovo é o conjunto das 6 variáveis da curva: média e desvio de cada grau. Ela é um dado de balanceamento, não uma regra fixa.
- Cada origem de ovo pode ter uma raridade própria. Exemplo: um torneio usa uma raridade com médias maiores, e os pais têm mais genes e genes de grau mais alto.
- **Raridade inicial (loja):** os valores atuais da planilha.

  | Grau | Média | Desvio | Resultado típico |
  |---|---|---|---|
  | 0 | −1,5 | 1 | 3 genes (±1) |
  | 1 | −2,5 | 1 | 2 genes (±1) |
  | 2 | −20 | 1 | nenhum |

- As outras raridades e os números delas ficam em [[Economia]] e [[Progressão]].

## O que o jogador vê

- De cada pai fictício: o **Bônus genético de cada stat** (em %) e o **Poder**. O jogador não vê a lista de genes.
- O **genoma do ovo fica oculto até o ovo chocar**. Isto vale para todos os ovos, também os do rancho. Ver [[Genoma]].
- **Por quê:** o jogador escolhe pelos pais, mas o resultado tem risco. Um ovo barato pode dar um dragão muito bom, ou não. Mais tarde, a [[Progressão]] pode mostrar mais informação (por exemplo, os genes dos pais).

## Genoma, sexo e stats do ovo

- O jogo cria o genoma do ovo com a regra da [[Procriação]] **na compra** (ou quando o jogador ganha ou acha o ovo). Ovo do rancho: na concepção.
- O **sexo** do ovo é sorteado quando o ovo é criado: 50% para cada lado. O jogador vê o sexo em qualquer lugar onde vê o ovo.
- **Stats iniciais:** quando o ovo choca, cada um dos 6 stats treináveis recebe um número inteiro de 10 a 30, com probabilidade igual para cada valor. Cada stat é sorteado à parte. O genoma não muda este número. As resistências vêm do genoma (ver [[Stats]]).
- Todos os sorteios usam a seed por evento, com o ID do ovo (ver [[Aleatoriedade determinística]]). O resultado fica fixo: comprar em outra semana ou carregar o save não muda o ovo.

## Preço na loja

- O preço sobe com a **média do Poder dos 2 pais**. A fórmula fica em [[Economia]].
- **Mudança:** antes, o preço dependia das letras de taxa dos pais.

## Incubação, ovos e vagas

Decidido no mapa de design (ticket "Rancho"). Ver [[Progressão]].

- A incubação é uma espera de **4 semanas**. Não tem controles (temperatura, umidade e música saíram do design).
- O jogador guarda ovos **sem limite e sem prazo**. O ovo guardado não ocupa vaga.
- Para começar a incubação, o jogador precisa de 1 vaga livre. O ovo em incubação ocupa essa vaga até chocar.
- Vários ovos podem ficar em incubação ao mesmo tempo, 1 por vaga livre. O dragão que nasce fica com o ID do ovo e com a vaga dele.
- O jogador pode vender um ovo guardado. Ele não pode vender um ovo em incubação. O preço fica em [[Economia]].

**Por quê:** o jogador nunca perde um ovo por falta de vaga, e a vaga continua a ser um limite real.

## Loja

- A loja mostra **5 ovos**. O jogador compra quantos ovos quiser, se tiver dinheiro.
- A loja troca os ovos não comprados a cada 4 semanas (semanas 5, 9, 13…). Ver [[Economia]].
- O dinheiro inicial e os preços ficam em [[Economia]].

## Fora desta nota

- **Mutação:** a versão antiga dizia que a rolagem do ovo decidia a mutação. A [[Mutação]] ainda vai ser repensada.
