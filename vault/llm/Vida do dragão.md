# Vida do dragão

Quanto tempo o dragão vive e o que a idade muda. Parte de [[Visão geral]]. Ver também [[Batalha]] (fator de idade) e [[Procriação]].

Decidido no mapa de design (ticket "Vida do dragão: duração, morte e idades da procriação").

**Mudança:** antes, o monstro vivia 156 semanas, em 3 fases que multiplicavam o ganho do treino (1,25 / 1,0 / 0,5), e na fase velha os stats caíam 2% a cada 4 semanas. Agora a vida segue a curva de idade da planilha, e a idade só muda a Vitalidade.

## Duração e morte

- Todo dragão vive **300 semanas**, contadas a partir do dia em que o ovo choca. A duração é igual para todos: os genes e os cuidados não mudam a duração.
- Na semana 300 de vida, o dragão faz a ação da semana e **morre** na etapa "Idade" (ver [[Treino semanal]], "Ordem dentro da semana"). Ele sai do rancho.
- **Por quê:** *decisão do Daniel.* Na semana 300 o fator de idade é 0, então o dragão perde todas as lutas. A morte cria o prazo que faz o jogador procriar.

## O que a idade muda

- A idade muda a **Vitalidade** e o **ganho do treino**, pelo mesmo fator de idade (ver [[Batalha]] e [[Treino semanal]]).
  *Mudança (v0.5), decisão do Daniel:* antes, a idade mudava só a Vitalidade.
- O **filhote** não pode treinar, trabalhar nem jogar partidas (ver "Fases de idade").
- Os stats **não caem** com a idade.
- **Por quê:** *decisão do Daniel.* O fator de idade já enfraquece o dragão velho na luta. Uma queda de stats seria um segundo castigo com a mesma causa.

## Fases de idade

Decidido na revisão das mudanças da v0.5 (`vault/human/changes-v0-5.md`).

| Fase | Semanas | Fator de idade | Regra |
|---|---|---|---|
| Filhote | 0 a 14 | sobe de 0 a cerca de 0,48 | Não treina, não trabalha e não joga partidas. Sempre descansa. |
| Jovem | 15 a 50 | sobe até 1 | — |
| Jovem adulto | 51 a 100 | 1 | Início da procriação. |
| Adulto | 101 a 200 | desce de 1 a 0,85 | — |
| Idoso | 201 a 300 | desce de 0,85 a 0 | — |

- A fase do filhote ignora a rotina: o jogo recusa o filhote nas competições (inscrição, substituto e marcação do Amistoso).
- As outras fases são só nomes.
- Os [[Rivais]] nunca são filhotes.

*Mudança (v0.5), decisão do Daniel:* antes, havia 3 fases (filhote 0 a 50, auge 51 a 100, velhice 101 a 300), e não havia idade mínima para treinar ou lutar.

## Idades da procriação

- **Início:** o pai e a mãe precisam ter **51 semanas** ou mais (jovem adulto em diante).
  **Por quê:** *decisão do Daniel.* Os stats não passam para o filho, então um filhote com um bom genoma já seria um pai perfeito. A espera obriga o jogador a criar o dragão antes de procriar, e a geração seguinte não fica rápida demais.
- **Fim para a mãe:** a última concepção é na **semana 291** de vida. O jogo bloqueia a concepção depois dela.
  **Por quê:** a gestação tem 9 semanas, e o ovo sai na etapa "Procriação", depois da etapa "Idade". Concepção na semana 291 → ovo na semana 299. Na semana 300 a mãe morre antes de pôr o ovo. O bloqueio evita uma armadilha que custa um ovo. É a mesma conta do design antigo (semana 147 em 156).
- **Fim para o pai:** não há. O pai só precisa estar vivo na semana da concepção. A concepção fixa a seed e uma cópia do genoma, então a morte do pai não muda a gestação (ver [[Procriação]]).
- **Máximo de ovos por mãe:** não há. A gestação (9 semanas) e a recuperação (3 semanas) dão no máximo 1 ovo a cada 12 semanas, cerca de 20 ovos da semana 51 à 291.
  **Por quê:** *decisão do Daniel.* O ritmo e o número de fêmeas e de vagas já limitam os ovos.

## Fora desta nota

O aviso antes da morte, o memorial e o ovo grátis quando o rancho fica vazio são decisões de [[Fluxo de telas]], [[Progressão]] e [[Economia]].
