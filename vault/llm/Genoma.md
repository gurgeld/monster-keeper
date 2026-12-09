# Genoma

Parte de [[Visão geral]]. Ver também [[Stats]].

Fonte: planilha "Monster-keeper", aba [Simulador de Procriação](https://docs.google.com/spreadsheets/d/1XDiiDKyTIqaXwTNObGGCCd47liUELokw-iiyuxR69nU/edit#gid=1083588561). Se esta nota e a planilha forem diferentes, a planilha vence.

Decidido no mapa de design (ticket "Genoma: estrutura e como os genes viram bônus de stat").

## Gene

- Um **gene** é um par **grau + letra**, escrito com 2 caracteres (ex.: `1h`).
- O **grau** é 0, 1 ou 2. Ele dá a **intensidade** do gene: 10%, 20% ou 40%.
- A **letra** dá o stat:

  | Letra | Stat | Letra | Stat | Letra | Stat |
  |---|---|---|---|---|---|
  | a | Res. Golpe | d | Golpe | g | Velocidade |
  | b | Res. Mordida | e | Mordida | h | Precisão |
  | c | Res. Fogo | f | Fogo | i | Inteligência |

- Não há genes negativos. Todo gene melhora um stat.

## Genoma

- O **genoma** é o **conjunto** dos genes de um dragão. Um gene não aparece 2 vezes.
- Por isso, o genoma tem no máximo 27 genes (9 letras × 3 graus).
  **Mudança:** o mapa dizia que o genoma podia crescer sem limite. A regra do conjunto dá um teto natural de 27 genes.
- O mesmo stat pode ter genes de graus diferentes (ex.: `0a`, `1a` e `2a`).
- O genoma fica sempre na **ordem canônica**: primeiro o grau, depois a letra (ex.: `0a0f0h2c2h`). O genoma do ovo também é ordenado.

## Metades α e β

- A procriação corta o genoma em 2 metades pela posição. Com `n` genes, a **metade α** recebe os primeiros `⌈n/2⌉` genes e a **metade β** recebe o resto. Com 1 gene só, β = α.
- Com a ordem canônica, α fica com os genes de grau mais baixo e β fica com os de grau mais alto. Ex.: `0a0f0h2c2h` → α = `0a0f0h`, β = `2c2h`.
  **Por quê:** é intencional. Herdar a metade β de um pai é o modo de passar os genes fortes. Isto dá ao jogador um objetivo claro na [[Procriação]].

## Bônus genético

As intensidades dos genes do mesmo stat **se somam** (`soma`).

- **6 stats treináveis** (Golpe, Mordida, Fogo, Velocidade, Precisão, Inteligência): Bônus genético = `1 + soma`. Ele multiplica o ganho do treino (o "Bonus Genético" da aba Treino). Sem genes = 100%. Máximo = 170%.
- **3 resistências** (Res. Golpe, Res. Mordida, Res. Fogo): Bônus genético = `1 / (1 + soma)`. Este número **é** a resistência: o multiplicador do dano recebido na batalha. O genoma fixa a resistência, e o treino não muda nada. Sem genes = 100% (dano total). Mínimo ≈ 59%.

## Poder

- `Poder = (nº de genes grau 0 × 1 + nº grau 1 × 2 + nº grau 2 × 4) / 63`.
- 63 é o valor do genoma completo (27 genes). O Poder vai de 0% a 100%.
- O Poder é só um indicador da qualidade genética. Por agora, nenhuma mecânica usa o Poder.

## O que o jogador vê

- O jogador vê a lista de genes, o Bônus genético de cada stat em % e o Poder.
  **Por quê:** a procriação é um quebra-cabeça de metades. Sem esta informação, o jogador não pode planejar.
- Resistência: a tela mostra a **redução de dano** (`1 − valor`, ex.: "Res. Fogo: −29% de dano"). Assim, um número maior é melhor, como nos outros stats. O cálculo usa o multiplicador.
- **Exceção: o genoma de um ovo fica oculto até o ovo chocar.** Dos pais fictícios, o jogador vê só o Bônus de cada stat e o Poder. Ver [[Ovo]].
  **Mudança (ticket "Ovo"):** antes, tudo era visível. A compra de um ovo passa a ter risco.
- Mais tarde, a [[Progressão]] pode esconder parte desta informação no início (por exemplo, com uma árvore de habilidades ou um item que dá mais informação). Por agora, tudo aparece.
