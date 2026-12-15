# Estilo da interface

O estilo visual das telas do jogo, desde a v0.6. Parte de [[Visão geral]]. A ordem das telas está em [[Fluxo de telas]].

Decidido numa sessão de perguntas com o Daniel (grill), em 2026-12-15. Spec: issue #115.

**Regra principal:** o estilo muda só a apresentação. As regras de jogo, os dados de design e o formato do [[Save]] não mudam.

## Paleta

| Cor | Valor | Uso |
|---|---|---|
| Pergaminho | `#f3e9d2` | fundo das telas |
| Madeira clara | `#e4cb9f` | painéis, cartões e botões |
| Madeira escura | `#a9784a` | barra do topo e bordas |
| Texto | `#4a3527` | texto normal |
| Verde | `#3f7d32` | **bom** |
| Laranja | `#c76a12` | **atenção** |
| Vermelho | `#b3362b` | **perigo** |

- A cor tem um significado. Verde, laranja e vermelho aparecem só para bom, atenção e perigo.
- Os botões mais importantes (Passar 1 semana, Avançar até um aviso) são verdes. O botão Vender da ficha e o botão que confirma uma ação perigosa (vender, novo jogo, importar) são vermelhos.

**Por quê:** antes, o jogo usava o tema padrão do Godot, quase sem cor. O Daniel pediu um rancho quente e claro. Uma cor com significado fixo ensina o jogador a ler a tela num olhar.

## Fonte

- **Nunito** (licença OFL), com o arquivo da licença ao lado da fonte, em `project/ui/fonts/`.
- O arquivo da Nunito é uma fonte variável, com peso padrão 200 (fino demais). O tema usa o peso 400 no texto e 700 nos títulos.
- Uma fonte de símbolos (DejaVu Sans) é a fonte reserva. Ela desenha os símbolos que a Nunito não tem: ← → ▲ ▼ ▸ ▾ ✓.
- O tamanho continua **2×** (texto 32). A altura mínima dos botões também continua. Ver [[Fluxo de telas]], "Mudanças da v0.4".

**Por quê:** uma fonte arredondada é fácil de ler e combina com o rancho. Sem a fonte reserva, a seta do "Fadiga 40 → 52" aparecia como um quadrado na v0.5.

**Efeito:** a fonte aumenta a exportação web (o arquivo `.pck` passou de cerca de 170 KB para cerca de 400 KB). Ver [[Exportação web]].

## Barra do topo

- Uma barra fixa no topo de todas as telas: semana, dinheiro, vagas, prestígio e o botão **← Semana**.
- A barra fica fora da área que rola.
- Na tela da Semana, o botão ← Semana fica desativado.

**Por quê:** o jogador vê estes números sem voltar à Semana, e o botão de volta fica sempre no mesmo lugar. A barra não é um menu: a "semana guiada" continua (ver [[Fluxo de telas]]).

## Grupos do "Mais"

| Grupo | Telas |
|---|---|
| **Competir** | Campeonato, Torneio Imperial, Amistoso |
| **Rancho** | Loja, Ovos, Procriação, Vagas e venda |
| **Registros** | Caderno de palavras, Memorial, Jogo |

**Por quê:** 10 botões com o mesmo peso são difíceis de ler. Com 3 grupos com nome, o jogador acha a tela mais rápido. O vault já recusou um menu lateral, porque ele mostra tudo com o mesmo peso.

## Cartões

Um cartão é um painel com uma borda da cor do tipo. Há 4 tipos:

| Tipo | Cor | Itens do relatório da semana |
|---|---|---|
| **Bom** | verde | nascimento, vitória ou título, fim de temporada com subida, prestígio a mais, ovo do rancho |
| **Atenção** | laranja | limite de Fadiga ou Tensão, recusa, refeição sem dinheiro, derrota, prestígio a menos, ovo grátis |
| **Perigo** | vermelho | limite de Fome, morte |
| **Neutro** | madeira | ações comuns, gasto administrativo, troca da loja, empate |

- Fim de temporada sem subida: neutro (atenção se o dragão desce de divisão).
- Fim do Torneio Imperial: bom no 1º lugar, senão neutro.
- Os avisos de save (save com defeito, save antigo) ficam num cartão de atenção.
- As ações comuns da semana ficam numa seção fechada, como antes.
- Ordem do relatório: o importante primeiro. Perigo, depois atenção, depois bom, depois neutro; dentro do mesmo tipo, a ordem do relatório. Os avisos de "Avançar até um aviso" ficam juntos, no lugar do aviso mais grave. A seção fechada das ações comuns fica no fim do relatório.
- Uma partida por W.O. é sempre uma derrota do jogador no jogo, então é de atenção. O tipo de uma partida segue o resultado.
- Na Semana, cada dragão tem um cartão. Na Loja, cada ovo tem um cartão.

**Por quê:** na v0.5, o relatório era uma lista de linhas, e uma vitória tinha o mesmo peso que a Fome perto de 100. Com a cor do tipo, o jogador vê primeiro o que é importante.

## Palavras de estado

Cada atributo de estado tem uma barra, com o número, uma palavra curta e a mudança até a luta da semana (▲12, ▼6). A barra substitui o texto "Fadiga 40 → 52". Ver [[Atributos de estado]].

| Atributo | Bom | Atenção | Perigo |
|---|---|---|---|
| Fadiga | < 50 "Bem" | 50 a 79 "Cansada" | ≥ 80 "Exausta" |
| Tensão | < 50 "Bem" | 50 a 69 "Tensa" | ≥ 70 "Muito tensa" |
| Fome | < 50 "Satisfeita" | 50 a 79 "Com fome" | ≥ 80 "Faminta" |
| Motivação | > 0 "Animada" | 0 a −49 "Desanimada" | ≤ −50 "Rebelde" |

- Os limites vêm das regras: 50 é o limite da luta; 80 e 70 são os avisos de Fadiga e de Tensão; 80 é o aviso de Fome (a morte é em 100).
- As palavras concordam com o sexo do dragão (Cansada ou Cansado).
- **O limite −50 da Motivação é só da interface.** Nenhuma regra usa −50. Ele mostra o caminho até a recusa em −100.

**Por quê:** a cor de uma barra combina com os avisos que o jogo já dá. O jogador entende o valor sem decorar os limites.

**Conflito aberto:** a palavra "Rebelde" também é o nome de um aspecto (ver [[Personalidade]]). Um jogador pode confundir "Motivação −60 · Rebelde" com o aspecto Rebelde. O Daniel decide se a palavra muda.

## Dicas

- Quando o mouse fica sobre um termo (Vitalidade, Poder, Foco, Guarda, Rounds2die, Resistência…), uma dica mostra a definição do [[Glossário]].
- O jogo exportado não lê o vault. Então o projeto tem uma cópia das definições, em `project/data/glossary.tres`.
- Um teste compara a cópia com o texto do [[Glossário]]. Quando um termo muda no Glossário, mude a cópia também, senão o teste falha.

**Por quê:** o jogador aprende o jogo sem sair da tela, e o jogo e o vault dizem a mesma coisa.

## Boas-vindas

- Um cartão verde na Semana 1 de um jogo novo, antes do primeiro relatório. Ele explica o ciclo em 3 frases: cuidar da Ignis → lutar no Campeonato → criar ovos.
- O cartão some quando o jogador passa a primeira semana. O save não muda.

**Por quê:** um jogador novo não sabia o que fazer primeiro. Um tutorial passo a passo fica fora desta versão.

## Animação leve

- Os cartões do relatório aparecem com um fade de 0,2 s quando a Semana abre depois de passar semanas.
- Os botões mudam de cor quando o mouse fica sobre eles (pelo tema).
- Nenhuma animação bloqueia a entrada do jogador.

**Por quê:** a tela parece viva, e o "Avançar até um aviso" continua rápido.

## Fora desta versão

- Arte dos dragões e sprites.
- Layout para celular e toque. O alvo é uma janela de cerca de 1280×720 no computador.
- Animações maiores (números que contam, transições entre telas), música e efeitos de som.
