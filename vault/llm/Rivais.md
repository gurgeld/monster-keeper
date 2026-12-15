# Rivais

Os dragões do mundo, gerados pelo jogo, que competem nos campeonatos. Parte de [[Visão geral]]. Ver também [[Campeonato]], [[Torneio Imperial]] e [[Amistoso]].

Decidido na revisão das mudanças de dezembro de 2026 (`vault/human/changes-v3.md`, seção 2.2, e as respostas do Daniel na revisão). Os números são iniciais, medidos na [[Simulação do Campeonato]].

**Mudança:** antes, o jogo gerava os oponentes de cada torneio na hora, e eles sumiam depois. Agora os Rivais ficam no mundo entre as temporadas.

## O que um Rival tem

- **Nome** próprio, único no mundo. O jogo cria o nome com sílabas, pela seed.
- **Temperamento** (v0.5): ver "Temperamento".
- **Genoma**, **stats** e **resistências**, como um dragão do jogador.
- O jogador vê o **Poder** do genoma do Rival (v0.5) na tela do Rival, na tabela do Campeonato e no oponente do Amistoso. Ver [[Genoma]].
- Não tem atributos de estado: na luta, a Fadiga e a Tensão dele são 0. Não come e não procria.
- **Não envelhece:** o fator de idade dele é sempre 1 (jovem adulto), também no treino.
- Há cerca de **96 competidores**: 4 reinos × 3 divisões × 8. Quando o jogador tem posição, ele ocupa uma dessas vagas.

## Rival novo

- Entra sempre na **Divisão C**.
- Genoma: Gerador de Ovo com a **raridade da loja** (a mesma do primeiro ovo do jogador). Ver [[Ovo]].
- Stats de nascimento de 10 a 30, como o ovo.
- Recebe de **20 a 45 semanas de treino** (sorteio uniforme), com a fórmula de [[Treino semanal]] e uma rotina fixa que passa pelos 6 stats, com Fator geral 1.

## Evolução

- Na **semana 1 de cada ano**, cada Rival ganha **10 semanas de treino** com a mesma rotina fixa.
- **Por quê:** *decisão do Daniel.* A subida e a queda de divisão ficam com sentido, e o custo de cálculo é baixo.

## Aposentadoria

- Cada Rival sorteia, pela seed, uma **carreira de 4 a 6 temporadas** (média 5, cerca de uma vida de dragão).
- O Rival se aposenta no fim da temporada em que completa a carreira. A vaga dele segue a regra da cadeia (ver [[Campeonato]], "Fim da temporada").
- Um Rival excluído (2 últimos da C) sai do mundo. Um Rival novo entra no lugar dele.

**Por quê o sorteio:** *decisão do Daniel.* Assim, os Rivais não se aposentam todos ao mesmo tempo.

**Por quê aposentar:** sem aposentadoria, os Rivais da Divisão A ficariam mais fortes para sempre, e o dragão do jogador, que morre na semana 300, nunca os alcançaria.

## Mundo inicial

- No novo jogo, cada reino começa com 24 Rivais novos e joga **20 temporadas escondidas** com as regras desta nota. O mundo do ano 1 é o resultado.
- **Por quê:** assim cada divisão já tem a força de regime (ver a tabela abaixo), e as carreiras já estão espalhadas. Gerar cada divisão com uma regra própria daria um mundo diferente do regime.
- O custo é pequeno: cerca de 20 × 4 × 168 = 13 mil lutas, que são só cálculos.

## Decisões da implementação (ticket #83)

Pontos que as notas não fixavam. Os números ficam em `project/data/championship_rules.tres`.

- **Início da temporada:** o treino de 10 semanas e o sorteio dos rótulos C1–C8 acontecem quando o jogo entra na semana 1 do ano. No novo jogo, isso acontece logo depois das temporadas escondidas. **Por quê:** o jogador vê as tabelas do ano já na semana 1.
- **Saída do mundo:** um Rival aposentado ou excluído fica no save até a semana 1 seguinte, para a tabela e os resultados da temporada que acabou. Na semana 1 ele sai.
- **Vagas sem candidato:** se a divisão de baixo não tem competidores suficientes para a cadeia, a vaga na A ou na B fica com um Rival novo, como na [[Simulação do Campeonato]]. É raro: precisa de mais de 4 aposentadorias numa divisão.
- **Desempenho medido** (Chrome sem tela, exportação web): o novo jogo, com as 20 temporadas escondidas, leva cerca de 0,6 s uma vez. Uma semana de partidas leva cerca de 10 ms, e a semana 39 (fim da temporada) cerca de 25 ms.

## Temperamento

Decidido na revisão das mudanças da v0.5 (`vault/human/changes-v0-5.md`). Ver [[Batalha]], "Foco e Guarda".

- Cada Rival tem 1 temperamento. A seed sorteia o temperamento quando o Rival nasce, com **25%** para cada. Ele não muda na carreira.
- Na migração do save, a seed de cada Rival antigo sorteia o temperamento dele.
- O Rival escolhe o Foco e a Guarda **no início da semana da luta**, com o histórico até a semana anterior. Ele não vê a escolha do jogador para a luta atual.

| Temperamento | Foco | Guarda |
|---|---|---|
| Teimoso | o ataque com o maior stat dele | contra o ataque com o maior stat do oponente |
| Estudioso | o ataque de maior dano contra o oponente (resistências sem Guarda) | contra o Foco que o oponente mais usou nas últimas 3 lutas |
| Esperto | como o Estudioso. Mas, se o oponente usou Guarda contra o 1º ataque de maior dano em pelo menos 2 das últimas 3 lutas, Foco no 2º ataque de maior dano | como o Estudioso |
| Imprevisível | sorteado pela seed entre os 3 ataques | sorteada pela seed entre os 3 ataques |

Casos sem dados:

- **Oponente sem lutas no histórico:** o Estudioso e o Esperto escolhem a Guarda pela regra do Teimoso.
- **Luta "Livre" no histórico:** conta como o ataque que recebeu a chance maior nessa luta.
- **Empate na contagem:** conta o Foco usado por último.

**Por quê:** se o jogador repete sempre o mesmo Foco, o Rival Estudioso aprende e se protege. O jogador precisa variar e estudar o Rival.

### Detalhes da contagem e dos empates (ticket #113)

- **Livre com ataques empatados** (*decisão do Daniel*): numa luta Livre em que 2 ou 3 ataques empataram na chance maior, cada ataque empatado conta 1 uso.
- **Luta com Foco:** conta só o ataque do Foco. *Decisão da LLM:* também quando a Inteligência 0 dá a mesma chance aos 3 ataques.
- **Empate na contagem que vem da mesma luta** (o Foco usado por último é uma luta Livre com 2 ataques empatados): conta o 1º na ordem Golpe, Mordida, Fogo. *Decisão da LLM, a confirmar.*
- **Empate no maior stat ou no maior dano** (Teimoso, Estudioso, Esperto, e o 2º ataque de maior dano do Esperto): conta o 1º na ordem Golpe, Mordida, Fogo. *Decisão da LLM, a confirmar.*
- **Menos de 3 lutas no histórico:** o Estudioso e o Esperto usam as lutas que existem. O Esperto troca de Foco só com 2 Guardas contra o 1º ataque.
- **"Até a semana anterior":** um Rival que luta 2 vezes na mesma semana (o Amistoso e o Campeonato, ou o Amistoso e o Torneio Imperial) já tem a 1ª luta no histórico. O oponente da 2ª luta não vê essa luta: ele escolhe com as lutas das semanas anteriores.
- **Seed:** a seed de cada escolha vem da seed do jogo, da semana, do Rival e da competição. O Imprevisível sorteia o Foco e a Guarda com ela. A seed de cada Rival sorteia o temperamento, também na migração do save (versão 11).

**Depois (fora da v0.5):** scout: pagar para ver o temperamento e o histórico atualizado dos Rivais.

## Força em regime

Medido na [[Simulação do Campeonato]], com a fórmula do treino da v0.5 (ticket #109):

| Divisão | Stat médio dos Rivais | 10% mais fracos | 10% mais fortes |
|---|---|---|---|
| A | 466 | 359 | 543 |
| B | 408 | 344 | 478 |
| C | 331 | 258 | 406 |

*Mudança (v0.5), decisão do Daniel:* a fórmula do treino mudou (100, fator de idade, arredondamento para baixo, sem teto), e o Daniel aceitou o resultado. Com a fórmula com 200, os números eram A 748 (607 a 820), B 689 (585 a 779) e C 571 (442 a 710).
