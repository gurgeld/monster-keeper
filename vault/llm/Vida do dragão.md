# Vida do dragão

Quanto tempo o dragão vive e o que a idade muda. Parte de [[Visão geral]]. Ver também [[Batalha]] (fator de idade) e [[Procriação]].

Decidido no mapa de design (ticket "Vida do dragão: duração, morte e idades da procriação").

**Mudança:** antes, o monstro vivia 156 semanas, em 3 fases que multiplicavam o ganho do treino (1,25 / 1,0 / 0,5), e na fase velha os stats caíam 2% a cada 4 semanas. Agora a vida segue a curva de idade da planilha, e a idade só muda a Vitalidade.

## Duração e morte

- Todo dragão vive **300 semanas**, contadas a partir do dia em que o ovo choca. A duração é igual para todos: os genes e os cuidados não mudam a duração.
- Na semana 300 de vida, o dragão faz a ação da semana e **morre** na etapa "Idade" (ver [[Treino semanal]], "Ordem dentro da semana"). Ele sai do rancho.
- **Por quê:** *decisão do Daniel.* Na semana 300 o fator de idade é 0, então o dragão perde todas as lutas. A morte cria o prazo que faz o jogador procriar.

## O que a idade muda

- A idade muda **só a Vitalidade**, pelo fator de idade (ver [[Batalha]]).
- A idade **não muda o ganho do treino**. Não há fator de fase na fórmula (ver [[Treino semanal]]).
- Os stats **não caem** na velhice.
- **Por quê:** *decisão do Daniel.* O fator de idade já enfraquece o dragão velho na luta. Uma queda de stats seria um segundo castigo com a mesma causa.

## Fases de idade

As fases são **só nomes** para trechos do fator de idade. Elas não mudam regras, a não ser o início da procriação.

| Fase | Semanas | Fator de idade |
|---|---|---|
| Filhote | 0 a 50 | sobe de 0 a 1 |
| Auge | 51 a 100 | 1 |
| Velhice | 101 a 300 | desce de 1 a 0 |

## Idades da procriação

- **Início:** o pai e a mãe precisam ter **51 semanas** ou mais (auge ou velhice).
  **Por quê:** *decisão do Daniel.* Os stats não passam para o filho, então um filhote com um bom genoma já seria um pai perfeito. A espera obriga o jogador a criar o dragão antes de procriar, e a geração seguinte não fica rápida demais.
- **Fim para a mãe:** a última concepção é na **semana 291** de vida. O jogo bloqueia a concepção depois dela.
  **Por quê:** a gestação tem 9 semanas, e o ovo sai na etapa "Procriação", depois da etapa "Idade". Concepção na semana 291 → ovo na semana 299. Na semana 300 a mãe morre antes de pôr o ovo. O bloqueio evita uma armadilha que custa um ovo. É a mesma conta do design antigo (semana 147 em 156).
- **Fim para o pai:** não há. O pai só precisa estar vivo na semana da concepção. A concepção fixa a seed e uma cópia do genoma, então a morte do pai não muda a gestação (ver [[Procriação]]).
- **Máximo de ovos por mãe:** não há. A gestação (9 semanas) e a recuperação (3 semanas) dão no máximo 1 ovo a cada 12 semanas, cerca de 20 ovos da semana 51 à 291.
  **Por quê:** *decisão do Daniel.* O ritmo e o número de fêmeas e de vagas já limitam os ovos.

## Fora desta nota

O aviso antes da morte, o memorial e o ovo grátis quando o rancho fica vazio são decisões de [[Fluxo de telas]], [[Progressão]] e [[Economia]].
