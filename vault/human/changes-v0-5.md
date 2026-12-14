- No início, em vez do jogador escolher entre 3 ovos, ele vai começar com um dragão de 50 semanas de vida, já treinado. que é sempre o mesmo
  - genoma: 0a0h1e1h

- Na fórmula de treino, trocar o Round por Round Up (ceiling), ou seja, aproximar sempre pra cima.

- Trabalho recompensa com 30 de dinheiro

- Dragões com menos de 15 semanas serão considerados bebês e não podem treinar, trabalhar ou batalhar

- Mostrar o poder genético dos rivais

- Mudar a ordem para a batalha acontecer no final da semana, ou seja, depois que o dragão treinar/descansar/trabalhar/etc. É quando o dragão vai batalhar. 

## Treino
- O fator de idade influencia o treino, da mesma forma que influencia a vitalidade
- Na fórmula de treino, trocar o 200 por 100
- Não vai ter mais limite máximo de pontos para os status
- Rebalancear todos os rivais de acordo com essas mudanças

## 1. Features

### 1.1. Escolhas antes da luta
- Antes de cada luta, cada dragão escolhe um Foco e uma Guarda.
- Vale para o dragão do jogador e para os Rivais, inclusive nas lutas entre Rivais.
- Vale para Campeonato, Torneio Imperial e Amistoso.
- O jogador pode mudar o Foco e a Guarda até o clique que passa a semana da luta.
- Se o jogador não mudar nada, o jogo repete as escolhas da última luta do dragão.
- Por enquanto, sem scout: o jogador vê todas as informações dos Rivais.

### 1.2. Foco
- O jogador escolhe 1 ataque: Golpe, Mordida ou Fogo.
- O ataque do Foco recebe a chance maior: (1 + 2 × Int / 1000) / 3.
- Cada um dos outros 2 recebe a chance menor: (1 − Int / 1000) / 3.
- A Inteligência continua importante: quanto maior, mais o dragão usa o ataque do Foco.
- Sem Foco ("Livre"), o dragão dá a chance maior ao ataque mais forte dele mesmo, sem olhar a resistência do oponente.
  - Muda a regra atual: hoje o dragão escolhe o ataque de maior dano contra o oponente.
  - Motivo: o dragão não conhece o oponente; quem estuda o oponente é o treinador.

### 1.3. Guarda
- O jogador escolhe 1 ataque para se proteger.
- A resistência a esse ataque é multiplicada por 0,8 (recebe menos dano).
- As resistências aos outros 2 ataques são multiplicadas por 1,1 (recebe mais dano).
- A soma dos 3 multiplicadores é 3,0, então a Guarda não deixa o dragão mais forte; só muda onde ele é forte.
- Sem Guarda ("Aberta"), as resistências ficam normais.
- Os valores 0,8 e 1,1 são iniciais, para ajustar no balanceamento.

### 1.4. Escolha do Rival
- Cada Rival tem um temperamento, sorteado pela seed quando o Rival nasce. Não muda na carreira.
- O Rival escolhe no início da semana da luta, com o histórico até a semana anterior. Ele não vê a escolha do jogador para a luta atual.
- Temperamentos:
  - Teimoso: Foco no ataque mais forte dele; Guarda contra o ataque mais forte do oponente.
  - Estudioso: Foco no ataque de maior dano contra o oponente; Guarda contra o Foco que o oponente mais usou nas últimas 3 lutas.
  - Esperto: faz como o Estudioso, mas imagina que o oponente vai se proteger: Foco no 2º ataque de maior dano, se o oponente usou Guarda contra o 1º em pelo menos 2 das últimas 3 lutas.
  - Imprevisível: sorteia o Foco e a Guarda pela seed.
- Motivo: se o jogador repetir sempre o mesmo Foco, o Rival Estudioso aprende e se protege. O jogador precisa variar e estudar o Rival.


### 1.5. Histórico das escolhas
- Cada luta guarda o Foco e a Guarda dos 2 dragões, junto com o resultado.
- O jogo guarda o histórico de todos os dragões: do jogador e dos Rivais, também nas lutas entre Rivais.
- Na tela do Rival, mostrar:
  - O temperamento.
  - As últimas 5 lutas: oponente, Foco, Guarda e resultado.
  - Quantas vezes ele usou cada Foco e cada Guarda na temporada.
- Na tela do dragão do jogador, mostrar a mesma informação, para o jogador ver o que os Rivais estão vendo dele.
- Na tela de inscrição/preparação da luta, mostrar lado a lado o histórico do dragão do jogador e do Rival da semana.

## 2. Rebalance

### 2.1. Batalha
- O Dano Médio passa a usar a chance de ataque do Foco (1.2) e as resistências com a Guarda (1.3).
- O resto do cálculo não muda: acerto, Vitalidade, Rounds2die e faixa de empate de 5%.

### 2.2. Para testar antes de implementar
- Simular muitas lutas com dragões e Rivais aleatórios e verificar:
  - Cada combinação de Foco e Guarda é a melhor em uma parte das lutas; nenhuma ganha sempre.
  - Escolher sem olhar o Rival não dá vantagem.
  - Escolher olhando o Rival e o histórico dá vantagem, mas um dragão bem mais treinado continua vencendo.
- Ajustar 0,8 e 1,1 da Guarda conforme o resultado.

## 3. Depois (fora desta proposta)
- Scout: pagar para ver o temperamento e o histórico atualizado dos Rivais.
