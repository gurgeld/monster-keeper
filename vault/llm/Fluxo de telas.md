# Fluxo de telas

A ordem das telas no ciclo completo e o que cada tela mostra. Parte de [[Visão geral]].

Decidido no mapa de design (ticket "Fluxo de telas do ciclo completo"), com um protótipo de 3 variantes: painel com menu, linha do tempo e semana guiada. Protótipo na branch `prototype/screen-flow`.

## Mudanças da v0.4

Decidido na revisão das mudanças da v0.4 (`vault/human/changes-v0-4.md`). Estas regras valem sobre o resto da nota, que ainda tem partes do design antigo.

- **Novo jogo** → tela da Semana 1, com o Dragão inicial no rancho. Ver [[Ovo]], seção "Dragão inicial".
  *Mudança (v0.5):* antes, havia a tela obrigatória do ovo inicial.
- **Fonte e botões:** todos os tamanhos de fonte ficam **2×** maiores (16 → 32, e os títulos também). A altura mínima dos botões cresce na mesma proporção.
- **Versão:** todas as telas mostram a versão do jogo ("v0.4") no canto inferior direito. O número fica nas configurações do projeto.
- **Tela inicial (Semana):** o resumo de cada dragão mostra a **Vitalidade** da ficha (com o fator de idade, sem o efeito da Fadiga e da Tensão).
- **Tela do Campeonato:** mostra as 3 resistências de cada Rival como redução de dano ("Res. Fogo: −29%"), como na ficha. Ver [[Genoma]].
- **Ficha:** a escolha da refeição sai da ficha. As regras de refeição e a linha "senão" ficam na rotina. Ver [[Atributos de estado]].
- **Amistoso:** o jogador pode marcar o próximo Amistoso em qualquer semana. Ver [[Amistoso]].

## Mudanças da v0.5

Decidido na revisão das mudanças da v0.5 (`vault/human/changes-v0-5.md`).

- **Tela da Semana e ficha:** cada dragão mostra a ação da semana e o efeito dela em cada atributo de estado (por exemplo, "Fadiga 40 → 52"). Ver [[Treino semanal]], "Ordem da semana (v0.5)".
- **Poder dos Rivais:** na tela do Rival, na tabela do Campeonato e no oponente do Amistoso. Ver [[Rivais]].
- **Foco e Guarda:** a escolha fica na tela de inscrição e preparação da luta, com o histórico do dragão e o do Rival lado a lado. Ver [[Batalha]], "Foco e Guarda".
- **Tela do Rival:** temperamento, últimas 5 lutas e contagens da temporada. A ficha do dragão do jogador mostra o mesmo histórico.

## Mudanças da v0.6

Decidido numa sessão de perguntas com o Daniel (grill), em 2026-12-15. Spec: issue #115. O estilo visual (cores, fonte, cartões, palavras de estado) está em [[Estilo da interface]]. Estas regras valem sobre o resto da nota. A "semana guiada" continua.

- **Barra do topo:** todas as telas têm uma barra fixa com a semana, o dinheiro, as vagas, o prestígio e o botão **← Semana**. Na tela da Semana, o botão fica desativado. Os números saem da tela da Semana.
- **Grupos do "Mais":** **Competir** (Campeonato, Torneio Imperial, Amistoso), **Rancho** (Loja, Ovos, Procriação, Vagas e venda) e **Registros** (Caderno de palavras, Memorial, Jogo).
  *Mudança:* antes, os 10 botões tinham o mesmo peso.
- **Tela da Semana:** cada dragão tem um cartão, com barras para os atributos de estado. A barra mostra o número, uma palavra curta e a mudança até a luta da semana (▲12, ▼6).
  *Mudança:* substitui o texto "Fadiga 40 → 52" da v0.5. O relatório da semana fica em cartões com a cor do tipo (bom, atenção, perigo).
- **Ficha em 2 colunas:**
  - Esquerda: resumo (nome, sexo, fase e idade, vitórias, Poder, Vitalidade, gestação), barras de estado, stats e resistências, histórico de lutas.
  - Direita: **grade de 12 semanas** e, logo abaixo, a rotina (lista, regras e refeição). A grade mostra só o plano da lista e os torneios; as regras podem mudar a ação na semana.
  - No fim: Renomear e Vender. Vender fica separado e vermelho.
  - A coluna da direita é mais larga (1,25 : 1). Em 1280×720, a coluna dos eventos da grade quebra por palavra ("Partida de / competição"), não letra por letra. Numa coluna estreita, o texto da barra de estado também quebra em 2 linhas.
  **Por quê:** o jogador vê o dragão e a rotina ao mesmo tempo. Quando ele muda a rotina, a grade logo acima muda.
- **Preparação da luta:** na tela do Campeonato, o histórico do dragão e o do Rival ficam lado a lado, em painéis iguais.
- **Boas-vindas:** na Semana 1 de um jogo novo, um cartão explica o ciclo em 3 frases. O cartão some depois da primeira semana.
  *Mudança:* "Novo jogo" ainda leva à Semana 1 sem tutorial. O cartão não é um tutorial.
- **Dicas:** quando o mouse fica sobre um termo do [[Glossário]], uma dica mostra a definição.
- **Versão:** "v0.6" no canto inferior direito.

## Ordem

1. **Novo jogo** → tela da **Semana 1**, com a pendência "Compre um ovo na loja". Não há tutorial nesta versão. *Substituído (v0.4):* ver "Mudanças da v0.4".
2. A **Semana** é a tela principal. As pendências levam às outras telas.
3. O jogador clica em **Passar 1 semana** ou **Avançar até um aviso**.
4. O relatório aparece no topo da mesma tela da Semana.

**Por quê a semana guiada:** a rotina faz o trabalho repetitivo (ver [[Treino semanal]]). A pergunta de cada semana é "o que precisa de mim agora?", e a lista de pendências responde isso. O menu lateral (variante A) mostra tudo com o mesmo peso. A linha do tempo de todos os monstros (variante B) fica larga demais com 6 monstros.

## Tela da Semana

De cima para baixo:

1. **O que aconteceu** (o [[Save|relatório da semana]]): o nascimento, o resultado de torneio e a morte aparecem como cartões grandes. As ações comuns ("Força +12") ficam em uma seção fechada que o jogador pode abrir. O bloco fica na tela até o próximo clique.
2. **Pendências.**
3. **Monstros:** um resumo de cada monstro, com a ação da próxima semana.
4. **Passar 1 semana** e **Avançar até um aviso.**
5. **Mais:** Loja, Ovos, Calendário, Procriação, Caderno de palavras, Vagas e venda, Memorial, Jogo.

**Por quê o relatório fica na tela da Semana:** uma tela separada pede 1 clique a mais em cada semana. Na mesma tela, o jogador vê o passado (relatório), o presente (pendências) e o futuro (botões de passar).

### Pendências

Uma pendência mostra uma decisão possível, com um botão que leva à tela certa. Ela some quando a condição deixa de ser verdadeira.

| Condição | Botão |
|---|---|
| Sem monstro e sem ovo | Loja |
| Ovo guardado e vaga livre | Incubar |
| Incubação sem ajuste nesta semana (a 4ª semana fica destacada, porque decide o aspecto) | Ajustar |
| Monstro só descansa (rotina sem treino e sem regras) | Rotina |
| Fadiga 80 ou mais sem regra de fadiga | Rotina |
| Torneio do nível do monstro nesta semana ou na próxima, sem inscrição | Inscrever |
| Par pronto para procriar | Procriação |

- **Nenhuma pendência impede de passar a semana.**

**Por quê:** cada pendência é uma escolha válida: deixar o ovo guardado, não lutar, não procriar. Uma pendência que impede de passar exigiria um botão "ignorar", e isso seria mais uma tela.

### Avançar até um aviso

- O jogo passa semanas até acontecer um **aviso**. O limite é de **60 semanas** por clique. O jogo também para se o rancho fica sem monstro e sem ovo em incubação.
- A **lista de avisos é fixa**. O jogador não pode mudar a lista.

| Avisos |
|---|
| Ovo chocou |
| Ovo saiu da gestação |
| Resultado de torneio |
| Torneio do nível do monstro na próxima semana, sem inscrição |
| Monstro subiu de nível |
| Monstro mudou de fase de idade |
| Faltam 8 semanas de vida |
| Monstro morreu |
| Fadiga 80 ou mais |
| Estresse 70 ou mais |
| Semana de incubação (pode ajustar) |

Não são avisos: habilidade liberada, mãe pode procriar de novo, loja trocou os ovos. Esses eventos aparecem no relatório.

**Por quê lista fixa:** com uma lista configurável, o jogador pode desligar "torneio sem inscrição" e perder o calendário sem notar. A lista fixa também é uma tela a menos.

**Leitura das pendências e dos avisos na versão 3** (ticket DAN-39, sem nota anterior):

- "Nesta semana" é a semana que o jogador vai passar (a semana que a tela mostra). "Próxima semana" é a semana depois dela.
- **Torneio sem inscrição:** uma edição do nível do monstro, sem monstro inscrito, em uma semana em que o monstro não tem inscrição. Uma edição com outro monstro inscrito não conta, porque cada edição aceita só 1 monstro.
- **Monstro só descansa:** todos os passos da lista são "descansar" e a rotina não tem regras.
- **Par pronto para procriar:** um par sem motivo de bloqueio e sem concepção marcada. O jogo mostra 1 pendência para todos os pares prontos, com o número de pares.
- Um clique passa **pelo menos 1 semana**. O jogo verifica os avisos e o rancho vazio no fim de cada semana.
- **Fadiga 80 e estresse 70:** o aviso vem só na semana em que o valor chega ao limite (no início da semana, o valor era menor).

**Por quê:** com um aviso pelo valor atual, um monstro com fadiga 100 pararia o "Avançar até um aviso" toda semana, e o botão faria o mesmo que "Passar 1 semana". A pendência "fadiga 80 ou mais sem regra de fadiga" continua a mostrar o problema.

**Efeito medido:** com os dados atuais, o limite de 60 semanas não acontece quando o rancho tem um monstro. O aviso "torneio na próxima semana sem inscrição" vem a cada 4 semanas (Regional) ou 12 semanas (Mundial) no máximo. Os testes usam dados com torneios raros para verificar o limite. Em teste headless, 60 semanas com 6 monstros e 27 torneios levam cerca de 50 ms.

## Ficha do monstro

A rotina fica na mesma tela da ficha. De cima para baixo:

1. **Resumo:** nome, raça, sexo, fase e idade, nível, fadiga, estresse, obediência, gestação.
2. **Grade de 12 semanas** do monstro: o plano da lista da rotina, os torneios com inscrição, a concepção, a gestação, as mudanças de fase e a morte. As regras podem mudar a ação na hora, então a grade mostra só o plano.
3. **Rotina:** a lista (até 8 passos) e as regras (até 3). Ver [[Treino semanal]].
4. **Stats e taxas de ganho:** valor, letra e os 2 stats que a palavra mudou. Ver [[Stats]].
5. **Aspectos:** os 3 aspectos, com a origem (incubação, mãe, pai), o benefício e o custo. Ver [[Personalidade]].
6. **Habilidades:** as 4, com tipo de dano. As bloqueadas mostram o stat mínimo. Ver [[Raças]].
7. Vitórias, títulos, **Renomear** e **Vender**.

**Por quê na mesma tela:** quando o jogador muda a rotina, a grade muda logo acima, e ele vê o efeito na hora.

## Outras telas (menu "Mais")

- **Loja:** 5 ovos, com raça, sexo, preço, as letras e os aspectos dos 2 pais, e a semana da próxima troca. Ver [[Ovo]].
- **Ovos:** os ovos guardados e o ovo em incubação. Botões Incubar (precisa de vaga livre) e Vender.
- **Incubação:** primeiro, lançar a [[Encantamento|Palavra]]. Uma palavra do caderno mostra o efeito. Uma palavra fora do caderno mostra "efeito desconhecido", com Estudar e "Lançar sem estudar". Depois, 1 ajuste por semana (música, temperatura, umidade) e a cor do resultado da semana passada. Ver [[Personalidade]].
- **Calendário:** as próximas edições, com nível, raça predominante, terceiro oponente, taxa de inscrição e prêmio. O botão Inscrever abre a **Inscrição**: raça e tipos dos 3 oponentes, faixa de stats do nível, monstro (com a obediência), estratégia e taxa. Ver [[Batalha]].
- **Procriação:** os pares possíveis, com as letras dos 2 pais lado a lado e os aspectos. Um par bloqueado mostra o motivo. Botão "Conceber nesta semana". Ver [[Procriação]].
- **Caderno de palavras:** as palavras com o efeito atual e os usos, e o campo para estudar.
- **Vagas e venda:** comprar vaga e vender monstros. Ver [[Progressão]] e [[Economia]].
- **Memorial.**
- **Jogo:** Exportar, Importar e Novo jogo. Ver [[Save]].

## Nascimento

- O nascimento aparece como cartão no relatório: o efeito da palavra, os 3 aspectos com a origem, os stats e as taxas.
- O jogo **sorteia o nome**. O jogador pode mudar o nome no cartão ou na ficha, a qualquer momento.
- O nome sai de uma **lista fixa de nomes** em um arquivo de dados, pela seed do ovo (decidido na spec da versão 3 do [[Protótipo jogável]]).

**Por quê:** um campo de nome obrigatório interromperia o "Avançar até um aviso" a cada ovo.

## Fora desta versão

- **Copiar rotina de outro monstro.** Com 8 passos e 3 regras, montar uma rotina demora menos de 1 minuto. O protótipo jogável precisa medir o risco de uma rotina que serve para todos (ver [[Treino semanal]]) sem nada que aumente esse risco. Volta se o teste mostrar que montar rotinas é cansativo.
- Tutorial.
- Lista de avisos configurável.
