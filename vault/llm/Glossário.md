# Glossário

Termos do domínio do jogo, com um significado só. Ver [[Visão geral]].

**Raça**: tipo de monstro (ex.: Tatuço). Define taxas base, stats iniciais e habilidades. Ver [[Raças]].
_Evitar_: espécie, tipo.

**Dragão**: o ser que o jogador cria. Só há uma espécie. Ver [[Visão geral]].
_Evitar_: monstro, criatura.

**Stat**: um dos 9 valores do dragão: 6 treináveis (Golpe, Mordida, Fogo, Velocidade, Precisão, Inteligência, de 0 sem teto) e 3 resistências (Res. Golpe, Res. Mordida, Res. Fogo). Ver [[Stats]].
_Evitar_: atributo (reservado para coisas que não são stats, como fadiga).

**Resistência**: stat que multiplica o dano recebido de um tipo de ataque. O genoma fixa o valor, e o treino não muda nada. Ver [[Genoma]].

**Ataque**: um dos 3 tipos de ataque do dragão: Golpe, Mordida ou Fogo. Cada um tem um stat e uma resistência do mesmo nome. Ver [[Batalha]].
_Evitar_: habilidade, golpe (é só um dos 3).

**Luta**: confronto de 2 dragões. É um cálculo, sem rounds: vence o maior Rounds2die. Ver [[Batalha]].
_Evitar_: batalha (é o nome do sistema), combate.

**Vitalidade**: quanto dano o dragão aguenta numa luta. É a média dos 6 stats treináveis × o fator de idade. Não é treinada e é cheia em toda luta. Ver [[Batalha]].
_Evitar_: vida, HP.

**Fator de idade**: número de 0 a 1 que multiplica a Vitalidade e o ganho do treino. Sobe até a semana 50, fica em 1 até a semana 100 e cai até 0 na semana 300. Ver [[Batalha]].

**Acerto**: chance de um ataque acertar, de 36% a 98%. Vem da Precisão do atacante contra a Velocidade do defensor. Ver [[Batalha]].
_Evitar_: esquiva (é o lado do defensor).

**Dano Médio**: dano esperado de um dragão por round: média dos 3 ataques, ponderada pela escolha (Inteligência), × acerto. Ver [[Batalha]].

**Rounds2die**: número estimado de rounds que um dragão aguenta: Vitalidade ÷ Dano Médio do oponente. Decide a luta. Ver [[Batalha]].

**Empate**: resultado de uma luta em que os 2 Rounds2die diferem menos que 5% da média dos dois. Ver [[Batalha]].

**Gene**: par grau + letra (ex.: `1h`). Dá uma intensidade a um stat. Ver [[Genoma]].

**Grau (do gene)**: 0, 1 ou 2. Dá a intensidade do gene: 10%, 20% ou 40%. Ver [[Genoma]].
_Evitar_: nível (é do torneio), tier.

**Genoma**: o conjunto dos genes de um dragão, sem repetição, na ordem canônica (grau, depois letra). No máximo 27 genes. Ver [[Genoma]].

**Metade α / Metade β**: as 2 partes do genoma que a procriação usa. α tem os primeiros genes da ordem canônica, β tem o resto. Ver [[Genoma]].

**Bônus genético**: o valor de um stat que vem do genoma. Nos stats treináveis, multiplica o ganho do treino. Nas resistências, é o próprio valor. Ver [[Genoma]].
_Evitar_: taxa de ganho, facilidade.

**Poder**: indicador da qualidade do genoma, de 0% a 100%. Ver [[Genoma]].

**Ovo**: origem de todo dragão. Tem pai, mãe e sexo. O genoma dele fica oculto até chocar. Ver [[Ovo]].

**Pai fictício**: pai ou mãe gerado pelo jogo para um ovo que não veio do rancho (loja, expedição, torneio). Tem só genoma e sexo. Ver [[Ovo]].

**Raridade (do ovo)**: conjunto dos valores que o Gerador de Ovo usa para criar os pais fictícios. Uma raridade maior dá pais com genes melhores. Ver [[Ovo]].
_Evitar_: nível (é do torneio), qualidade, tipo.

**Loja**: lugar onde o jogador compra ovos. Mostra 5 ovos e troca os não comprados a cada 4 semanas. Ver [[Economia]].

**Dragão inicial**: o dragão que o jogador recebe no início do jogo, a Ignis. É sempre a mesma: fêmea, 50 semanas de idade, genoma `0a0h1e1h`, sem pais, já treinado. Substitui o Ovo inicial (v0.5). Ver [[Ovo]].

**Ovo inicial** *(saiu, v0.5)*: um dos 3 ovos à escolha no início do jogo. O Dragão inicial substitui o ovo inicial.

**Ovo grátis**: ovo de qualidade baixa que o jogador recebe quando não tem monstro, não tem ovo e não pode comprar o ovo mais barato da loja. Ver [[Economia]].

**Gasto administrativo**: valor fixo que o jogo cobra no início de cada mês. O dinheiro nunca fica negativo. Ver [[Economia]].
_Evitar_: manutenção, taxa.

**Trabalho**: ação da semana que dá um pouco de dinheiro e nenhum ganho de stat. Ver [[Treino semanal]].
_Evitar_: emprego, serviço.

**Taxa de inscrição**: dinheiro que o jogador paga a cada temporada para inscrever um dragão no Campeonato. O valor depende da divisão. Ver [[Economia]].
_Evitar_: "taxa" sozinha (é a taxa de ganho).

**Procriação**: regra que cria o genoma de um ovo a partir do genoma do pai e da mãe. Vale para todo ovo, também com pais fictícios. Ver [[Procriação]].
_Evitar_: cruzamento, reprodução.

**Combinação (da procriação)**: uma das 9 formas de juntar partes dos pais (metade α, metade β ou genoma completo de cada um). Cada uma tem probabilidade fixa: 16%, 8% ou 4%. Ver [[Procriação]].

**Concepção**: semana em que um par do rancho procria. Usa a ação da semana dos 2 pais. Ver [[Procriação]].

**Gestação**: as 9 semanas entre a concepção e a saída do ovo. A mãe pode treinar e competir. Ver [[Procriação]].

**Recuperação**: as 3 semanas depois da saída do ovo, em que a mãe não procria. Ver [[Procriação]].
_Evitar_: descanso (é uma ação da semana), espera (é da habilidade).

**Encantamento**: passo opcional do início da incubação. O jogador lança uma palavra sobre o ovo, e a palavra põe 1 gene no genoma. No máximo 1 por ovo. Ver [[Encantamento]].

**Palavra**: as 5 letras que o jogador lança no Encantamento. No mesmo save, a mesma palavra dá sempre a mesma base. Ver [[Encantamento]].

**Base (do encantamento)**: resultado que a palavra escolhe numa tabela com pesos (ex.: `1atq`). Define o grau e o alvo do gene: uma letra exata, um grupo ou `gen` (qualquer letra). Ver [[Encantamento]].

**Grupo (de letras)**: `res` (Res. Golpe, Res. Mordida, Res. Fogo), `atq` (Golpe, Mordida, Fogo) ou `esp` (Velocidade, Precisão, Inteligência). Ver [[Encantamento]].

**Uso (de palavra)**: cada ovo em que o jogador lança a palavra. O estudo não conta como uso. Ver [[Encantamento]].

**Estudo (de palavra)**: compra do conhecimento da base de uma palavra, sem ovo. Coloca a palavra no caderno e não conta como uso. Ver [[Encantamento]].
_Evitar_: teste, pesquisa.

**Caderno de palavras**: lista das palavras já lançadas ou estudadas, com a base e o número de usos. Ver [[Encantamento]].

**Incubação**: as 4 semanas de espera até o ovo chocar. O ovo ocupa 1 vaga. Ver [[Ovo]].

**Balança**: regra da incubação em que a música escolhe um par de aspectos, e a temperatura e a umidade escolhem o lado do par. Ver [[Personalidade]].

**Perfil (do ovo)**: as 2 zonas pequenas da grade de temperatura e umidade, 1 para cada aspecto do par. A seed de cada ovo sorteia o perfil, e ele não é herdado. Ver [[Personalidade]].
_Evitar_: perfil de combinação.

**Indefinido**: resultado da balança fora das 2 zonas do perfil. O ovo fica cinza. Se a última semana terminar assim, a seed do ovo sorteia 1 aspecto do par da música. Ver [[Personalidade]].

**Aspecto de personalidade**: traço do monstro com custo e benefício. Fica fixo por toda a vida. Todo monstro tem 3 (incubação, mãe, pai), diferentes e sem opostos. Ver [[Personalidade]].

**Aspecto oposto**: aspecto que não pode existir no mesmo monstro que o seu par (ex.: Rebelde e Leal). Ver [[Personalidade]].

**Atributo de estado**: variável que muda durante a vida do dragão e afeta o treino: Fadiga, Tensão, Motivação e Fome. Não é stat. Ver [[Atributos de estado]].
_Evitar_: estado mental, humor.

**Obediência** *(design antigo, a revisar)*: atributo de estado de 0 a 100, calculado na hora com Inteligência, fase de idade, aspectos, estresse e fadiga. Decide se o monstro segue a estratégia e, abaixo de 50, se pula a ação. Ver [[Atributos de estado]] e [[Batalha]].

**Estratégia** *(design antigo, saiu)*: escolha do jogador para uma edição: Equilibrada, Ataque ou Guarda. Vale enquanto o monstro obedece. O Foco e a Guarda (v0.5) substituem a estratégia. Ver [[Batalha]].
_Evitar_: postura, tática.

**Foco**: escolha de cada dragão antes de cada luta: 1 ataque (Golpe, Mordida ou Fogo), que recebe a chance maior. Sem Foco, o dragão luta "Livre". Ver [[Batalha]].
_Evitar_: estratégia, ataque preferido.

**Guarda**: escolha de cada dragão antes de cada luta: 1 ataque contra o qual ele se protege. A resistência a esse ataque fica menor (menos dano), e as resistências aos outros 2 ficam maiores. Sem Guarda, o dragão luta com a Guarda "Aberta", com as resistências normais. Ver [[Batalha]].
_Evitar_: defesa, estratégia Guarda (design antigo).

**Temperamento**: regra fixa com que um Rival escolhe o Foco e a Guarda: Teimoso, Estudioso, Esperto ou Imprevisível. A seed sorteia o temperamento quando o Rival nasce, com chance igual, e ele não muda. Ver [[Rivais]].
_Evitar_: personalidade, aspecto (são do design antigo).

**Histórico (de escolhas)**: as últimas 5 lutas de um dragão (oponente, Foco, Guarda e resultado) e as contagens de cada Foco e Guarda na temporada. Os Rivais usam o histórico para escolher. Uma derrota por W.O. não entra. Ver [[Batalha]].

**Mutação**: bônus raro rolado no ovo, não herdado. Ver [[Mutação]].

**Fadiga**: atributo de estado de 0 a 100%. Cansaço do dragão. Reduz o ganho do treino e, acima de 50, a Precisão e a Velocidade na luta. Ver [[Atributos de estado]].

**Tensão**: atributo de estado de 0 a 100%. Reduz o ganho do treino e, acima de 50, a Inteligência na luta. Substitui o antigo estresse. Ver [[Atributos de estado]].
_Evitar_: estresse, nervosismo.

**Motivação**: atributo de estado de −100% a +100%. Muda o ganho do treino de −33% a +33%. Em −100, o dragão recusa toda ação. Ver [[Atributos de estado]].

**Fome**: atributo de estado de −100% a +100%. Positiva = com fome (o ganho do treino cai até −33%); negativa = bem alimentado (o ganho sobe até +33%). Em +100, o dragão morre. A refeição baixa o valor. Ver [[Atributos de estado]].

**Refeição**: o que o dragão come na semana (pobre, normal ou rica). Baixa a Fome e tem custo semanal. As regras de refeição da rotina escolhem a refeição; sem regra verdadeira, vale a linha "senão". Não é uma ação da semana. Substitui a antiga dieta. Ver [[Atributos de estado]].
_Evitar_: dieta, comida, ração, alimentação.

**Treino**: uma das 7 opções de treino da semana (Golpe, Mordida, Fogo, Geral, Velocidade, Precisão, Inteligência; nomes provisórios). Dá pontos a 2 ou mais stats. Ver [[Treino semanal]].

**Modificador (do treino)**: a parte do ganho que um treino dá a um stat (0%, 33,3%, 66,7% ou 100%). Cada treino soma 200%. Ver [[Treino semanal]].
_Evitar_: fração, bônus de treino.

**Fator geral**: número que junta o efeito dos 4 atributos de estado no ganho do treino. É igual para os 6 stats. Ver [[Treino semanal]].

**Competição**: o Campeonato, o Torneio ou o Amistoso. Um dragão do jogador joga no máximo 1 competição por semana. Ver [[Batalha]].

**Partida**: uma luta marcada no calendário de uma competição. A luta é o cálculo; a partida é o evento. A partida não usa a ação da semana: ela acontece antes da ação. Ver [[Batalha]].
_Evitar_: jogo, confronto.

**Temporada**: 1 ano de competições. Ver [[Batalha]].

**Campeonato (Real)**: competição de pontos corridos de cada reino, com 3 divisões de 8 dragões e 14 partidas por dragão na temporada. Ver [[Batalha]].
_Evitar_: liga, torneio.

**Competidor**: um dos 8 participantes de uma divisão do Campeonato (C1 a C8): o jogador ou um Rival. Ver [[Batalha]].

**Rival**: dragão do mundo, gerado pelo jogo, que compete nos campeonatos dos 4 reinos. Tem nome, genoma e stats, e não tem atributos de estado. Fica mais forte a cada temporada e se aposenta depois de algumas temporadas. Ver [[Batalha]].
_Evitar_: NPC, pré-gerado, oponente (é o papel numa partida).

**Divisão**: grupo de 8 competidores do Campeonato: A (a mais forte), B ou C. A posição na divisão pertence ao competidor. Para o jogador, ela pertence ao jogador e não ao dragão: ele pode trocar de dragão entre as temporadas. Ver [[Batalha]].
_Evitar_: nível, liga.

**Reino**: Norte, Sul, Leste ou Oeste. Cada reino tem o seu Campeonato. O jogador é do Reino do Leste. Ver [[Batalha]].

**Torneio (Imperial)**: competição mata-mata entre os 2 primeiros da Divisão A de cada reino na temporada anterior. Ver [[Batalha]].
_Evitar_: campeonato, copa.

**Amistoso**: partida opcional, com aposta, contra o dragão mais parecido em Vitalidade e resistências. Ver [[Batalha]].

**Prestígio**: pontos do jogador, de 0 a 1000. Sobe com vitórias e desce com derrotas em qualquer competição. Melhora os ovos da loja. Ver [[Progressão]].
_Evitar_: fama, reputação.

**Torneio (de pontos corridos)** *(design antigo, saiu)*: evento com 6 dragões, em edições Regional, Nacional e Mundial. O Campeonato, o Torneio Imperial e o Amistoso substituem este torneio. Também saíram **Edição**, **Tabela** (do torneio antigo), **Título** e **Nível** (Regional, Nacional, Mundial).

**Tick** *(design antigo, a revisar)*: passo de tempo da batalha. A barra de cada monstro enche a cada tick, mais rápido com mais Velocidade. Ver [[Batalha]].
_Evitar_: turno, rodada.

**Habilidade** *(design antigo, a revisar)*: golpe de batalha de uma raça. Tem tipo de dano, stat que a fortalece e espera. Toda ação do monstro na luta é uma habilidade. Ver [[Batalha]].
_Evitar_: ataque, golpe, magia.

**Posição (de habilidade)** *(design antigo, a revisar)*: lugar da habilidade na estrutura igual a toda raça: 1. Básica, 2. Forte, 3. Cobertura, 4. Precisa. Ver [[Raças]].

**Habilidade liberada** *(design antigo, a revisar)*: habilidade que o monstro pode usar, porque o stat chegou ao mínimo. Depois de liberada, não se perde. A básica vem desde o nascimento. Ver [[Raças]].
_Evitar_: aprendida, desbloqueada.

**Potência**: número que define a força de uma habilidade na fórmula de dano. Escondido do jogador. Ver [[Raças]].

**Peso (de habilidade)** *(design antigo, a revisar)*: número que define a chance de sorteio de uma habilidade entre as disponíveis. Escondido do jogador. Ver [[Batalha]].

**Espera** *(design antigo, a revisar)*: número de ações do próprio monstro em que uma habilidade fica indisponível depois do uso. Ver [[Batalha]].
_Evitar_: cooldown, recarga.

**Tipo de dano** *(design antigo, a revisar)*: cortante, perfurante ou impactante. Cada habilidade tem um. Cada raça tem 1 fraqueza, 1 resistência e 1 neutro. Ver [[Batalha]].
_Evitar_: elemento.

**Tipo principal** *(design antigo, a revisar)*: tipo de dano da maioria das habilidades de uma raça. Cria o ciclo entre as raças. Ver [[Raças]].

**Tipo secundário**: tipo de dano da Cobertura. É a fraqueza da própria raça. Ver [[Raças]].

**Semana**: unidade mínima de tempo do jogo. Todos os monstros usam a mesma semana. Cada monstro tem uma ação por semana. Ver [[Treino semanal]].

**Mês**: 4 semanas. Um ano tem 13 meses, contados com números. Ver [[Calendário]].

**Estação**: 13 semanas: primavera, verão, outono ou inverno. A primavera começa na semana 1 do ano. Ver [[Calendário]].

**Ano**: 52 semanas (4 estações, 13 meses). Ver [[Calendário]].

**Fase (de idade)**: filhote (semanas 0 a 14), jovem (15 a 50), jovem adulto (51 a 100), adulto (101 a 200) ou idoso (201 a 300). O filhote não pode treinar, trabalhar nem lutar. O jovem adulto é o início da procriação. Ver [[Vida do dragão]].
_Evitar_: estágio, idade (para a fase), bebê, auge, velhice, velho.
*Mudança (v0.5):* antes, havia 3 fases: filhote (0 a 50), auge (51 a 100) e velhice (101 a 300), e a fase não mudava nenhuma regra.

**Fator da fase** *(design antigo, a revisar)*: número que multiplicava o ganho do treino: 1,25 no jovem, 1,0 no auge, 0,5 no velho. Não está no ganho do redesign. Ver [[Treino semanal]].

**Queda da velhice** *(design antigo, saiu)*: na fase velha, cada stat perdia 2% a cada 4 semanas. No redesign, os stats não caem: o fator de idade já enfraquece o dragão velho. Ver [[Vida do dragão]].

**Semana de treino** *(design antigo, a revisar)*: medida do balanceamento. 1 semana sobe cada stat em cerca de 1 × a taxa de ganho, com a rotina de 3 treinos e 1 descanso e o treino dividido por igual. Define a força dos oponentes. Ver [[Batalha]].

**Rancho**: lugar dos monstros do jogador. Ver [[Progressão]].

**Vaga**: lugar para 1 monstro vivo ou 1 ovo em incubação no rancho. Ver [[Progressão]].
_Evitar_: slot.

**Rotina**: plano de ações de um monstro, com uma lista que se repete e regras. O jogo executa a rotina quando a semana passa. Ver [[Treino semanal]].

**Regra (da rotina)**: condição da rotina, na forma "se o atributo de estado X for (`<=`, `<`, `=`, `>=` ou `>`) N, fazer a ação Y". Ver [[Treino semanal]].

**Fase (de idade)**: um dos 5 períodos da vida do dragão: filhote, jovem, jovem adulto, adulto e idoso. Ver a definição acima e [[Vida do dragão]].
_Evitar_: estágio, era.

**Regra de refeição**: condição da rotina, na forma "se a Fome for (`<=`, `<`, `=`, `>=` ou `>`) N, Refeição Y". No máximo 3. Lê a Fome depois da partida da semana. Ver [[Atributos de estado]].

**Memorial**: tela com o registro dos monstros que morreram. Não tem efeito no jogo. Ver [[Treino semanal]].

**Seed da partida**: número que define toda a aleatoriedade de uma partida. Também serve como "variável do save" da palavra. Ver [[Aleatoriedade determinística]].

**Seed por evento**: seed de um sorteio, calculada a partir da seed da partida, da semana, do ID do monstro ou ovo e do tipo de sorteio. Ver [[Aleatoriedade determinística]].

**Save**: foto do estado atual da partida. Há 1 save por navegador, e o jogo salva sozinho. Ver [[Save]].
_Evitar_: slot, jogo salvo.

**Relatório da semana**: resultado da semana que o jogador ainda não viu. Fica no save. Aparece no topo da tela da Semana. Ver [[Save]] e [[Fluxo de telas]].

**Pendência**: decisão possível que a tela da Semana mostra, com um botão para a tela certa (ex.: ovo guardado e vaga livre). Não impede de passar a semana. Ver [[Fluxo de telas]].
_Evitar_: tarefa, alerta.

**Aviso**: evento que faz o "Avançar até um aviso" parar (ex.: ovo chocou). A lista é fixa. Ver [[Fluxo de telas]].
_Evitar_: alerta, notificação.
