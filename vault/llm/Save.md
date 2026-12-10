# Save

Como o jogo guarda a partida. Parte de [[Visão geral]]. Decidido no mapa de design (ticket "Saves"). Como o Godot grava na web: ver [[Exportação web]].

## O que o save guarda

O save é uma **foto do estado atual**, em JSON. O jogo não guarda a lista de ações para repetir ao carregar.

**Guarda:**

- **Partida:** seed da partida (como texto), semana, dinheiro, vagas, inscrições em torneios e loja.
- **Caderno de palavras:** cada palavra normalizada já lançada ou estudada, com a base e o número de usos. Uma palavra só estudada tem 0 usos. Ver [[Encantamento]].
- **Monstros vivos:** ID fixo, sexo, raça, stats, alelos, taxas de ganho, aspectos, atributos de estado, idade, nível, habilidades liberadas, rotina, inscrição em torneio, vitórias, títulos, palavra e força da palavra. Na mãe, também a gestação e a recuperação. Ver [[Procriação]].
- **Ovos:** raça, sexo, seed, dados dos pais (cópia) e, se estiver em incubação, o estado da incubação.
- **Memorial:** os registros dos monstros mortos.
- **Relatório da semana:** o resultado que o jogador ainda não viu.

**Não guarda:**

- **Dados de design:** a raça fica só como um ID (ex.: `tatuco`). As regras vêm do jogo.
- **Valores calculados:** ex.: a letra da taxa de ganho.
- **Histórico de lutas:** só vitórias e títulos de cada monstro.

Os números decimais (alelos e taxas de ganho) vão como **texto com os 64 bits do número**. **Por quê:** o JSON do Godot escreve só 16 dígitos e lê o texto com erro, e cerca de 15% dos números voltam diferentes no último bit. Um bit diferente pode mudar um arredondamento depois de carregar o save. O custo é que esses campos ficam ilegíveis no arquivo. *Decisão do Daniel* (ticket DAN-30). As alternativas foram o decimal legível, com o risco do último bit, e o ponto fixo, que muda as contas do modelo.

*Mudança (redesign com dragões, spec #65):* o save **não guarda o calendário**. As edições não têm mais dados sorteados (sem raça predominante), então o jogo calcula o calendário pela semana. Os oponentes de cada edição vêm da seed da edição. O texto abaixo é do design antigo.

O calendário guardado tem só as **próximas edições** que a tela mostra. O jogo gera as edições seguintes, pela seed por evento, quando a semana chega perto. Decidido na spec da versão 3 do [[Protótipo jogável]]. **Por quê:** a partida não tem fim, então um calendário inteiro não cabe no save.
As próximas edições são as das **12 semanas** a partir da semana que o jogador vai passar (o mesmo tamanho da grade da Ficha). Com 12 semanas, a tela sempre mostra pelo menos 1 edição de cada nível. Decidido no ticket "V3 08: Torneios" (DAN-36).

As listas de monstro e ovo crescem com as decisões seguintes. A obediência não entra, porque é um valor calculado. O monstro guarda a última estratégia usada, e a inscrição guarda a estratégia da edição.

**Por quê foto:** se o save repetisse as ações, uma mudança de balanceamento alteraria o passado. Um monstro poderia "renascer" com outros stats.

## Quando salva

- **Só salvamento automático.** Não há botão de salvar.
- O jogo salva depois de cada semana e de cada ação imediata: comprar, vender, estudar palavra, lançar palavra, mudar rotina, inscrever em torneio.
- **Ordem da semana:** o jogo calcula a semana inteira, salva e só depois mostra o relatório. Se a aba fechar durante uma luta, o resultado não muda, e o relatório aparece quando o jogador voltar.

**Por quê sem salvamento manual:** o jogador poderia salvar, lançar uma palavra e carregar de novo se não gostasse do resultado. Isso anularia o Desgaste e a regra que impede a venda do ovo em incubação.

## Quantos saves e como recomeçar

- **1 save por navegador.**
- O botão **Novo jogo** pede confirmação, avisa que apaga o save atual e sorteia uma seed nova. O jogador não escolhe a seed.
- Nada passa da partida antiga para a nova. Os efeitos das palavras e a relação entre música e par também mudam.
- Não há fim de jogo. A partida continua enquanto o jogador quiser.

**Por quê 1 save:** vários saves exigem uma tela de escolha e não mudam o ciclo do jogo. Quem quiser outra partida pode exportar a atual.

## Exportar e Importar

- **Exportar** baixa um arquivo com o save.
- **Importar** valida o arquivo, pede confirmação e substitui o save atual.
- O arquivo não tem criptografia. O jogador pode editar o arquivo ou reimportar um save antigo. O risco é aceito, porque o jogo é para um jogador só.

**Por quê:** o save fica preso ao navegador e pode se perder. Exportar é a única forma de backup.

**Envio de arquivo na web (DAN-31): a testar à mão.** O Godot não tem seletor de arquivo próprio na web. Por isso, o jogo cria um `<input type="file">` pela ponte JavaScript (`JavaScriptBridge`) e recebe o texto do arquivo por um callback. O teste no navegador real (Godot 4.7.1 web) ainda não foi feito. Quando for feito, registre aqui se funcionou e em qual navegador.

O campo para colar o texto do save também ficou no jogo. **Por quê:** é a reserva se o envio de arquivo falhar em algum navegador, e é o único jeito de importar no desktop. No desktop, Exportar copia o texto para a área de transferência.

**Exportar com a partida aberta** baixa o estado atual. Com o save bloqueado (versão mais nova ou inválido), baixa o arquivo como está, sem mudança. **Por quê:** se o jogo abriu a cópia, o arquivo principal tem defeito e não serve de backup.

## Mudança de versão

- O save guarda `save_version`. Cada versão tem uma função que leva o save para a versão seguinte, em sequência.
- **Antes de migrar,** o jogo guarda uma cópia do save original.
- **Mudança de balanceamento:** os monstros existentes mantêm os valores. Só os sorteios futuros usam as regras novas.
- **Save mais novo que o jogo** (ex.: versão antiga no cache): o jogo não abre o save e não o altera.
- **Migração impossível:** o jogo guarda uma cópia do save (`save.vN.json`), começa uma partida nova e mostra um aviso.

**Mudança (spec #78, decisão do Daniel):** os saves antigos deixam de funcionar, e o jogo começa uma partida nova. A versão 3 é a das mudanças de dezembro de 2026. Antes, o jogo mostrava uma mensagem e oferecia Exportar e Novo jogo. A cópia do save antigo é uma decisão da LLM (ticket #81): assim o jogo não perde o save sem deixar uma cópia.

## Proteção contra perda

- Ligar `use_custom_user_dir` com um nome fixo. **Por quê:** o caminho do save usa o nome do projeto. Se o nome mudar, o save antigo fica invisível.
- Mostrar um aviso quando `OS.is_userfs_persistent()` indicar que o save não fica guardado (ex.: aba anônima). A função pode dar falso positivo, então o aviso não é uma garantia.
- Manter o save anterior como cópia. Se o arquivo principal estiver inválido, o jogo carrega a cópia e avisa o jogador. **Por quê:** a gravação é assíncrona, e a aba pode fechar durante a gravação.
