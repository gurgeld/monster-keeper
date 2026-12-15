# Economia

De onde vem e para onde vai o dinheiro. Parte de [[Visão geral]].

Decidido no mapa de design (ticket "Economia") e revisto com as chances reais de título (ticket "Rever a economia com as chances reais de título"). Os números são iniciais, para ajustar no balanceamento.

## Fontes e saídas

- **Fontes:** prêmios do [[Campeonato]] e do [[Torneio Imperial]], apostas ganhas no [[Amistoso]], vendas e o **trabalho** (ver [[Treino semanal]]).
- **Saídas:** ovos da loja, vagas, taxas de inscrição do Campeonato, apostas perdidas, refeições (ver [[Atributos de estado]]), lançamento e estudo de palavras (ver [[Encantamento]]) e o **gasto administrativo**.

*Mudança (v0.4):* antes, não existia renda semanal. O trabalho é uma renda pequena e opcional.

*Mudança (changes-v3):* os torneios Regional, Nacional e Mundial saíram. O Regional grátis não existe mais: a Divisão C também cobra taxa. *Decisão do Daniel.* Um jogador sem dinheiro e com dragões tem a venda como fonte; sem dragão e sem ovo, ele recebe o ovo grátis. O jogo não trava.
**Por quê só estas fontes:** todo dinheiro vem de uma decisão do jogador, e o calendário fixo limita a renda. O Regional grátis garante uma fonte para quem não tem dinheiro.

## Gasto administrativo

Decidido na revisão das mudanças da v0.4 (`vault/human/changes-v0-4.md`).

- O jogo cobra **25** no início de cada mês (semanas do ano 1, 5, 9, …, 49), 13 vezes por ano, cerca de 325 por ano.
- O valor é fixo por enquanto. Mais tarde, pode virar o custo do rancho, dos empregados etc. *Decisão do Daniel.*
- **Ordem:** na semana em que o jogo cobra o gasto, ele cobra primeiro as refeições, dragão por dragão, e depois o gasto administrativo.
- **Sem dívida:** se o dinheiro não paga o gasto, o jogo cobra o que der, e o dinheiro fica em 0.
- O relatório da semana mostra o valor cobrado.

**Por quê 25:** é um custo parecido com o de 1 dragão com refeição normal (cerca de 260 por ano). Número inicial, para ajustar no balanceamento.

**Por quê refeições primeiro:** a falta de dinheiro não pode matar um dragão de fome por causa do gasto administrativo.

*Mudança (v0.4), decisão do Daniel:* antes, o rancho não tinha manutenção. O motivo era que a manutenção podia deixar o saldo negativo e exigia uma regra para dívida. A regra "o dinheiro nunca fica negativo" resolve isso, como na refeição.

## Início do jogo

- O jogo começa com **2000** de dinheiro e com o Dragão inicial, a Ignis (ver [[Ovo]]). Com este valor, o jogador pode comprar um ovo na loja já no início.

*Mudança (v0.5, `vault/human/changes-v0-5.md`), decisão do Daniel:* antes, o jogo começava com 1 ovo inicial à escolha. O dinheiro não mudou.

*Mudança (v0.4, `vault/human/changes-v0-4.md`), decisão do Daniel:* antes, o jogo começava com 1000 e sem ovo inicial. O texto abaixo explica o valor antigo e fica como histórico. O ovo inicial é sempre fêmea, então o 2º ovo da loja é o caminho para ter um par.

**Valor antigo (1000):**

**Por quê 1000:** com este valor, a escolha do preço pesa desde o início, porque um ovo barato deixa mais dinheiro para o segundo. A alternativa era 1500, que compra um par em quase toda loja que tem um. O custo de 1000 é um atraso: com as chances reais, o dinheiro chega a cerca de 370 na semana 60, e o segundo ovo vem entre as semanas 60 e 90. O segundo monstro chega ao auge perto da semana 110, quando o primeiro fica velho. Os dois ainda podem procriar, porque a procriação vale do auge até a morte (ver [[Procriação]]).
  *Mudança (ticket "Rever a economia"):* antes, o texto dizia que os dois se encontravam no auge. A alternativa de começar com 1500 traz o segundo ovo mais cedo, mas aumenta a sobra no fim (ver "Riscos a testar").

## Loja

- A loja mostra **5 ovos**. A fórmula de preço fica em [[Ovo]].
- O jogador compra quantos ovos quiser, se tiver dinheiro.
- A cada **4 semanas**, a loja troca os ovos não comprados, pela [[Aleatoriedade determinística|seed]]. Um ovo comprado não volta.
- A loja não garante um par.

**Por quê 5 ovos:** com 3, a loja tem um par (mesma raça e sexos diferentes) só em 42% das vezes. Com 5, tem em 80%.

**Por quê sem par garantido:** cada troca tem cerca de 60% de chance de trazer a raça certa com o outro sexo, e em duas trocas a chance é de cerca de 84%. Esperar custa semanas de vida do monstro, então a espera é uma decisão real.

## Torneios (design antigo, saiu)

**Substituído (changes-v3):** as taxas e os prêmios estão em [[Campeonato]] e [[Torneio Imperial]]. A tabela abaixo é histórica.

| Nível | Taxa de inscrição | Campeão | Vice |
|---|---|---|---|
| Regional | 0 | 120 | 50 |
| Nacional | 150 | 600 | 250 |
| Mundial | 400 | 1500 | 600 |

- O 3º e o 4º lugares não recebem prêmio e perdem a taxa de inscrição.
- O campeão recebe um ovo só quando luta no **nível atual** dele. Ver [[Batalha]], seção "Prêmio".

**Por quê o prêmio do Regional é baixo:** um monstro forte pode voltar a lutar nele.

**Por quê ovo só no nível atual:** em um modelo simples, a venda de ovos de prêmio foi a maior fonte de renda, com cerca de 13 mil em 312 semanas, contra 7 a 9 mil de cada nível de torneio. Com esta regra, a venda rende cerca de 4 mil. A alternativa era dar ovo em todo título e vender por 10% do preço de loja, mas a venda ainda rendia cerca de 6,7 mil.

## Vagas

| Vaga | Preço |
|---|---|
| 4ª | 1000 |
| 5ª | 2000 |
| 6ª | 4000 |

**Por quê estes preços:** com as chances reais, a 4ª vaga chega por volta da semana 125, quando a procriação começa e o jogador precisa de espaço para os filhos. A 5ª chega por volta da 166 e a 6ª por volta da 211, na 2ª geração. Cada vaga aumenta o trabalho e a renda possível de venda, então ela deve vir devagar.
  *Mudança (ticket "Rever a economia"):* antes, os preços eram 1500, 3000 e 6000. Com as chances reais, a 6ª vaga chegava na semana 243, depois do alvo (semanas 152 a 204).

## Venda

- **Ovo guardado:** 20% do preço de loja, com o limite de 400 a 900 da fórmula. Assim, ele vale de 80 a 180. A regra é a mesma para toda origem, e o ovo de procriação usa as taxas dos pais.
- **Dragão:** `preço = 2000 × Poder + 0,5 × Vitalidade`, arredondado para a dezena. Valores iniciais.
  - Exemplos: um dragão da loja com 1 ano de treino (Poder ≈ 11%, Vitalidade ≈ 540) vale cerca de 490. Um dragão do ovo da Divisão A na fase jovem adulto (Poder ≈ 42%, Vitalidade ≈ 830) vale cerca de 1250.
  - A Vitalidade já tem o fator de idade, então o dragão velho vale menos sem regra própria.
  - O jogador não pode vender um dragão inscrito no Campeonato nem um dragão classificado para o Imperial (ver [[Campeonato]] e [[Torneio Imperial]]).

*Mudança (changes-v3):* antes, o preço dependia só do nível, e na fase velha valia a metade. *Decisão do Daniel:* o preço vem da genética (potencial de gerar ovos melhores) e da Vitalidade (potencial de ganhar campeonatos).

As regras que limitam a venda ficam em [[Progressão]], seção "Venda".

**Por quê o ovo vale pouco:** o ovo do Mundial vale muito mais na linhagem do que na venda. No pior caso (1 macho e 5 fêmeas), a venda rende no máximo cerca de 75 por semana.

**Risco aceito (treinar para vender):** antes, o preço dependia só do nível para que treinar para vender não virasse uma fonte de renda. Com a Vitalidade no preço, o risco volta. O peso 0,5 é pequeno: um ovo da loja (400 a 900) mais 1 ano de refeição normal (cerca de 260) custam mais que os cerca de 490 da venda. O protótipo deve medir isso. O dragão vendido não entra no memorial.

## Ovo grátis

- O jogador recebe 1 ovo grátis quando não tem monstro, não tem ovo e o dinheiro é **menor que o preço do ovo mais barato da loja**.
- Com a loja vazia (o jogador comprou todos os ovos), o jogo usa o **menor preço possível de um ovo** (400, o limite da fórmula de preço em [[Ovo]]). **Por quê:** antes, a loja vazia dava o ovo grátis com qualquer dinheiro. Com esta regra, um jogador que pode comprar um ovo na próxima troca da loja não recebe o ovo grátis.
- A raça é sorteada pela seed. Os alelos ficam de **−10% a 0%** da base. Ver [[Ovo]].

**Por quê:** o jogo não trava em nenhuma loja, mesmo quando o jogador tem algum dinheiro, mas não pode comprar. A regra que bloqueia a última venda impede o abuso (ver [[Progressão]]).

## Riscos a testar

- **Renda apertada (changes-v3):** só 1 dragão do jogador joga o Campeonato por ano. Na [[Simulação do Campeonato]], um dragão da 1ª geração rende cerca de 4700 em prêmios (v0.5; antes, 4300) em 4 temporadas, e a refeição normal custa cerca de 260 por dragão por ano. O protótipo deve medir se o jogador consegue pagar refeições, vagas e ovos.
- **Amistoso sem risco (changes-v3):** ver [[Amistoso]], "Risco a testar".
- **Os riscos abaixo vêm do modelo antigo dos torneios.** Os números deles não valem mais.

- **Modelo de renda:** o modelo usa as chances medidas na batalha ([[Batalha]], seção "Torneio") e as fases de idade ([[Treino semanal]]). O monstro luta só no nível atual, só com raça predominante favorável ou espelho. Um monstro da 1ª geração rende cerca de 3400 líquidos na vida (de 1500 a 5500), e um da geração seguinte cerca de 5200. Mais da metade chega na fase velha, com títulos do Mundial. As taxas levam cerca de 40% do bruto, mas a inscrição ainda dá lucro. O modelo não inclui a venda de ovos de prêmio, a volta ao Regional para ganhar dinheiro nem o estudo de palavras. Protótipo na branch `prototype/battle-balance`.
- **Dinheiro sobrando:** no modelo, o jogador acumula de 11 a 23 mil até a semana 312, porque depois da 6ª vaga sobram poucas saídas. O estudo de palavras custa 100, sem limite, o que dá de 110 a 230 estudos com esta sobra (ver [[Encantamento]]). Nada obriga o jogador a estudar, então o protótipo jogável deve medir se o dinheiro ainda sobra.
