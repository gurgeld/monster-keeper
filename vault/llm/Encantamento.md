# Encantamento

Passo opcional do início da incubação: o jogador lança uma **palavra** sobre o ovo, e a palavra põe **1 gene** no genoma do ovo. Parte de [[Visão geral]]. Ver também [[Ovo]] e [[Genoma]].

Fonte: planilha "Monster-keeper", aba [Encantamento](https://docs.google.com/spreadsheets/d/1XDiiDKyTIqaXwTNObGGCCd47liUELokw-iiyuxR69nU/edit). Se esta nota e a planilha forem diferentes, a planilha vence.

Decidido no mapa de design (ticket "Encantamento: como a palavra e a seed escolhem um gene").

**Mudança:** esta nota substitui a nota "Palavra". A palavra antiga mudava a taxa de ganho de 2 stats, com bônus, penalidade, pontos e desgaste. Agora o Encantamento põe um gene, e o gene é herdado na [[Procriação]].

## Quando

- O Encantamento é um passo **opcional** do início da incubação. O jogador põe o ovo numa vaga, pode lançar 1 palavra, e a incubação começa. Depois disso, não há como lançar.
- Vale para todo ovo: loja, expedição, torneio e rancho.
- **No máximo 1 Encantamento por ovo.** A planilha testa 2 em sequência, mas isso só serve para testar a aplicação.

## Palavra

- A palavra tem **exatamente 5 letras**, como na planilha.
  **Mudança:** antes, a palavra tinha de 3 a 7 letras. O hash da planilha só funciona com 5 letras (26^5 = 2^5 × 13^5).
- O jogo converte a palavra para maiúsculas e tira os acentos (`é` → `E`, `ç` → `C`). Ele recusa qualquer outro caractere (número, espaço, símbolo). Depois da conversão, a palavra precisa ter 5 letras de A a Z. Ex.: "MAÇÃS" = "MACAS".

## Base

1. O hash Feistel da planilha transforma a palavra e a **seed da partida** num número entre 0 e 1. A planilha usa uma chave de 9 dígitos; no jogo, esta chave vem da seed da partida (ver [[Aleatoriedade determinística]]).
2. O número escolhe 1 das 39 **bases** da tabela com pesos (soma 351):

   | Bases | Peso cada |
   |---|---|
   | `0gen` | 81 |
   | `0res`, `0atq`, `0esp` | 27 |
   | `0a`..`0i` | 9 |
   | `1gen` | 27 |
   | `1res`, `1atq`, `1esp` | 9 |
   | `1a`..`1i` | 3 |
   | `2gen` | 9 |
   | `2res`, `2atq`, `2esp` | 3 |
   | `2a`..`2i` | 1 |

   Chance por grau: grau 0 = 69,2% (243/351), grau 1 = 23,1% (81/351), grau 2 = 7,7% (27/351).
   *Correção:* antes, esta linha dizia 66,7% e 25,6%, uma conta errada. Os pesos da tabela não mudaram.

- Uma base tem um grau e um alvo. O alvo é uma letra exata (ex.: `1h`), um **grupo** (`res` = a, b, c; `atq` = d, e, f; `esp` = g, h, i) ou `gen` (qualquer letra).
- Os pesos e as bases são **dados fixos do design** (células cinza). O jogador não vê as chances.
- Para cada seed, cada palavra dá um número diferente (o hash é uma permutação). **No mesmo save, a mesma palavra dá sempre a mesma base.** Em outro save, ela dá outra base.
  **Por quê:** a palavra boa é uma descoberta do jogador naquele save, e uma lista de palavras de outro jogador não serve.

## Gene

A base põe 1 gene no genoma do ovo, com a regra da planilha:

1. Base com letra exata: se o genoma não tem o gene, o gene entra. Se já tem, entra outro gene do mesmo grau e do mesmo grupo. Se o grupo está cheio, entra outro gene do mesmo grau, com qualquer letra livre.
2. Base com grupo ou `gen`: entra um gene do grau da base, com uma letra livre do grupo. Se o grupo está cheio, entra qualquer letra livre do grau.
3. Se o grau já tem as 9 letras, **nada muda**. O lançamento conta como uso.
4. O genoma volta para a ordem canônica (ver [[Genoma]]).

- A **letra** sorteada (passos 1 e 2) vem da **seed por evento** do ovo, não do hash. Assim, a palavra que dá `1atq` dá sempre um gene de ataque de grau 1, mas a letra pode mudar de ovo para ovo.
- **Sem penalidade.** O Encantamento só põe genes, e não existem genes negativos.
- O gene do Encantamento é um gene normal. O filho herda esse gene (ver [[Procriação]]).

## Reuso

- O jogador pode lançar a mesma palavra **sem limite**. Não há desgaste.
  **Mudança:** o desgaste da palavra antiga saiu. *Decisão do Daniel.* O teto de 27 genes (ver [[Genoma]]) e o preço do lançamento limitam o abuso.

## Custo

- **Lançamento:** preço fixo em dinheiro.
- **Estudo:** o jogador paga para saber a base de uma palavra sem ovo. O estudo não conta como uso e põe a palavra no caderno. Ele mostra só a base, não a letra, porque a letra depende do ovo.
- Os dois valores ficam em [[Economia]].
- **Por quê pago:** sem limite de uso, um lançamento grátis faz de todo ovo uma tentativa grátis de achar uma palavra boa. O estudo deixa o jogador explorar sem gastar ovos.

## O que o jogador vê

- No lançamento ou no estudo de uma palavra nova, o jogador vê a **base na hora**. A palavra vai para o caderno.
- O **gene** (a letra) aparece só quando o ovo choca, porque o genoma do ovo está oculto (ver [[Ovo]]).
- **Por quê:** o caderno fica certo sem esperar 4 semanas. O risco continua na letra e no genoma do ovo.

## Caderno de palavras

- Lista cada palavra já lançada ou estudada, com a **base** e o **número de usos**. Uma palavra só estudada tem 0 usos.
