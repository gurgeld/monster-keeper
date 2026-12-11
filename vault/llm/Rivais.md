# Rivais

Os dragões do mundo, gerados pelo jogo, que competem nos campeonatos. Parte de [[Visão geral]]. Ver também [[Campeonato]], [[Torneio Imperial]] e [[Amistoso]].

Decidido na revisão das mudanças de dezembro de 2026 (`vault/human/changes-v3.md`, seção 2.2, e as respostas do Daniel na revisão). Os números são iniciais, medidos na [[Simulação do Campeonato]].

**Mudança:** antes, o jogo gerava os oponentes de cada torneio na hora, e eles sumiam depois. Agora os Rivais ficam no mundo entre as temporadas.

## O que um Rival tem

- **Nome** próprio, único no mundo. O jogo cria o nome com sílabas, pela seed.
- **Genoma**, **stats** e **resistências**, como um dragão do jogador.
- Não tem atributos de estado: na luta, a Fadiga e a Tensão dele são 0. Não come e não procria.
- **Não envelhece:** o fator de idade dele é sempre 1 (auge).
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

## Força em regime

Medido na [[Simulação do Campeonato]], com a fórmula do treino com 200:

| Divisão | Stat médio dos Rivais | 10% mais fracos | 10% mais fortes |
|---|---|---|---|
| A | 748 | 607 | 820 |
| B | 689 | 585 | 779 |
| C | 571 | 442 | 710 |
