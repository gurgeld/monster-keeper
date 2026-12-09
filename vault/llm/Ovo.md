# Ovo

Parte da criação de monstro, junto com [[Palavra]] e [[Personalidade|incubação]]. Os três substituem o CD do original. Parte de [[Visão geral]].

**Papel no design:** o ovo dá **previsibilidade e agência**. O jogador sabe de antemão o que pode nascer.

## Decidido

- O ovo define a **raça**. Ver [[Raças]].
- O jogador consegue ovos de 5 formas:
  - compra em uma loja (no início do jogo, é a única forma);
  - encontra em expedições;
  - ganha em torneios (só o campeão, no nível atual dele; a raça é a do campeão e a qualidade sobe com o nível, ver [[Batalha]]);
  - gera procriando monstros (ver [[Procriação]]).
- **Todo ovo tem pai e mãe.** Ovos que não vêm de procriação (comprados, achados, ganhos) são gerados a partir de um pai e uma mãe **fictícios**. Assim existe uma regra só para criar monstros: a [[Procriação]].
- **Pais fictícios:** mesma raça do ovo. Cada alelo = base da raça × um fator sorteado com [[Aleatoriedade determinística]]. Na loja e no Regional, o fator vai de −10% a +10%. No Nacional e no Mundial, a faixa é maior (tabela em [[Procriação]], seção "Limite da linhagem"). No ovo grátis, vai de −10% a 0%. Cada um tem 3 aspectos diferentes e sem opostos, sorteados da lista em [[Personalidade]].
  *Mudança (ticket "Procriação"):* antes, todo pai fictício usava ±10%. A qualidade do ovo de torneio não tinha definição, e a linhagem ficava só 10% acima da base.
- Todo ovo tem **sexo**, sorteado na criação com 50% para cada lado. O jogador vê o sexo em qualquer lugar onde vê o ovo. Ver [[Procriação]].
- O jogador vê só as informações dos pais do ovo (raça, taxas, os 3 aspectos de cada um etc.). O resultado é probabilístico.
- A rolagem do ovo também decide a [[Mutação]].
- Stats iniciais do recém-nascido: base da raça ±10% (ver [[Stats]]).

## Ovos e vagas

Decidido no mapa de design (ticket "Rancho"). Ver [[Progressão]].

- O jogador guarda ovos **sem limite e sem prazo**. O ovo guardado não ocupa vaga.
- Para começar a incubação, o jogador precisa de 1 vaga livre. O ovo em incubação ocupa essa vaga até chocar, durante 4 semanas. Ver [[Personalidade]].
- Vários ovos podem ficar em incubação ao mesmo tempo, 1 por vaga livre. O monstro que nasce fica com o ID do ovo e com a vaga dele. *Leitura da regra na versão 3* (ticket DAN-32): o vault não limitava a 1 ovo, e a vaga já é o limite.
- O jogador pode vender um ovo guardado. Ele não pode vender um ovo em incubação. Ver [[Progressão]], seção "Venda". O preço fica em [[Economia]].

**Por quê:** o jogador nunca perde um ovo por falta de vaga, e a vaga continua a ser um limite real.

## Loja (versão 2 do protótipo)

- O jogo começa com **1000** de dinheiro.
- A loja mostra **5 ovos**, de raças sorteadas entre as [[Raças]]. Podem repetir.
- Para cada ovo, o jogador vê raça, preço e as letras de taxa do pai e da mãe.
- **Preço** depende da qualidade esperada: q = média da soma das taxas dos dois pais.
  Preço = 650 + (q − 6,0) × 1250, arredondado para dezena, limitado a **400–900**.
- O jogador compra quantos ovos quiser, se tiver dinheiro. A loja troca os ovos não comprados a cada 4 semanas (semanas 5, 9, 13…). Ver [[Economia]].
  *Mudança (ticket "Economia"):* antes, o jogador comprava 1 ovo. Para formar um par, ele precisa comprar mais de um.

## Em aberto

- Ovos de "qualidade" diferente em lojas diferentes?
