# Pendências da v0.5

Pontos que ficaram abertos na implementação da v0.5 (spec #103, tickets #104 a #113). *Decisão do Daniel:* eles vão para outra versão. Até lá, o jogo funciona como está descrito aqui.

## Para decidir

1. **Pais da Ignis** ([[Ovo]], ticket #104). O ticket pede "sem pais (a tela mostra —)". A ficha do dragão não tem uma linha de pais para nenhum dragão, e o dragão não guarda os pais (só o ovo guarda). Para mostrar "—", o dragão precisa guardar os pais. Isso é uma mudança nova.
2. **O W.O. nunca acontece** ([[Atributos de estado]], [[Treino semanal]], ticket #107). A regra diz "W.O. só com Motivação −100 no domingo". A degradação natural leva a Motivação 4 pontos na direção de 0 antes da partida. Assim, um dragão com −100 no início da semana tem −96 no domingo. Com os dados atuais, o W.O. não acontece. Os testes do W.O. põem a degradação em 0.
3. **Refeição antes da partida** ([[Atributos de estado]], ticket #107). O efeito da refeição entra nos valores de antes da partida, mas o pagamento continua no fim da semana. Se o dinheiro não paga a refeição, a Fome perde o efeito, e a Fome da prévia fica diferente da Fome real. A luta não usa a Fome.
4. **Desempates na escolha dos Rivais** ([[Rivais]], ticket #113). Hoje vale esta regra:
   - Um empate no maior stat ou no maior dano usa a ordem Golpe, Mordida, Fogo. Isso vale para o Teimoso, o Estudioso, o Esperto e o 2º ataque do Esperto.
   - Um empate na contagem que vem da mesma luta Livre também usa a ordem Golpe, Mordida, Fogo.
5. **Outras leituras da escolha dos Rivais** ([[Rivais]], ticket #113):
   - Uma luta com Foco conta só o Foco, também com Inteligência 0, em que os 3 ataques têm a mesma chance.
   - O "maior dano" usa o dano arredondado do jogo, sem a Guarda.
   - Com menos de 3 lutas no histórico, o Estudioso e o Esperto usam as lutas que existem.
6. **Filhote nas inscrições** ([[Vida do dragão]], ticket #105):
   - A recusa usa a idade no momento do clique, não a idade na semana da partida. Um filhote de 14 semanas não pode se inscrever, mesmo que tenha 15 semanas no início da temporada.
   - Se o jogador só tem filhotes, as pendências "inscrever" e "escolher substituto" continuam visíveis. A ação é recusada, e o jogo mostra o motivo.
7. **A escolha do Foco e da Guarda fica no dragão** ([[Batalha]], ticket #111). A escolha não fica em cada inscrição. Uma escolha feita numa semana sem luta vale para a próxima luta.

## Para verificar

- **Planilha do Daniel** ([[Batalha]]): agora o Livre dá a chance maior ao ataque com o maior stat, e não mais ao de maior dano. Os valores de referência dos testes mudaram. Por exemplo, o Dano Médio de Y foi de 49,00 para 43,02. A planilha pode ainda usar a regra antiga.
- **Critério C2 do Foco e da Guarda** ([[Batalha]], ticket #110). O Daniel aceitou 0,8 e 1,1 com C2 = −3,0 (o limite é ±2). A causa é o Foco Livre. Uma mudança no Livre pode corrigir o C2.
- **Simulação do Campeonato** ([[Simulação do Campeonato]], ticket #109):
  - O modelo não treina nas semanas de partida, mas a ordem da v0.5 permite isso.
  - Os efeitos nos atributos de estado do modelo não foram comparados com os valores da v0.5.
  - No ano 2, um dragão da loja fica perto da zona de exclusão da Divisão C.
- **Nota `changes-v0-5.md` do Daniel**: ela ainda diz "arredondamento para cima". O Daniel confirmou "para baixo" (ver [[Treino semanal]]).
