# Regras e fórmulas da planilha "Monster-keeper"

Fonte: Google Sheet "Monster-keeper", `spreadsheetId 1XDiiDKyTIqaXwTNObGGCCd47liUELokw-iiyuxR69nU`. Leitura feita em 2026-12-09 com a API do Google Sheets (`userEnteredValue` para fórmulas, `get_values` para valores). Ticket: #43.

Todas as células usadas de cada aba foram lidas. As colunas da direita (Gerador de Ovo até AG, Procriação até BC, Encantamento até AO) e as linhas de baixo (Batalha até 1516, Vitalidade até 1001) estão vazias, exceto o que este documento cita. Nenhuma célula tem nota (`note`).

Os valores de exemplo mudam a cada recálculo, porque muitas células usam `RAND()`. Os números de exemplo aqui são de uma leitura só.

A planilha usa a sintaxe pt-BR: `;` separa argumentos e `,` é o separador decimal.

## Convenção de cores (informada pelo Daniel)

- **Fundo azul = parâmetro.** É uma entrada ajustável. O Daniel muda o valor para testar o simulador. O valor atual é só um exemplo, não uma regra.
- **Fundo vermelho = fórmula.** É a regra. Não muda.
- **Outro fundo** (cinza = rótulo ou tabela de dados; branco = célula auxiliar). A convenção não diz nada sobre estas células.

As cores foram lidas com `effectiveFormat.backgroundColor`. Azul ≈ RGB (0,79; 0,85; 0,97) ou (0,81; 0,89; 0,95). Vermelho ≈ (0,96; 0,80; 0,80). Cinza = (0,4; 0,4; 0,4).

Consequência: uma conclusão que depende só de um valor azul vale apenas "com os valores atuais dos parâmetros". Cada aba tem uma lista "Parâmetros ajustáveis".

## Conceitos comuns

- **Gene**: texto de 2 caracteres `<tier><letra>`. Tier `0`, `1`, `2` = intensidade 10%, 20%, 40%. Letra `a`–`i` = stat.
- **Stats** (letra → stat): a Res. Golpe, b Res. Mordida, c Res. Fogo, d Golpe, e Mordida, f Fogo, g Velocidade, h Precisão, i Inteligência.
- **Grupos de letras** (aba Encantamento): `res` = a,b,c; `atq` = d,e,f; `esp` = g,h,i.
- **Genoma**: concatenação de genes, por exemplo `0a0f0h2c2h`.
- **Metades α e β**: o genoma é cortado em duas metades pela posição (ver Procriação). A ordem dos genes muda o corte.

---

## 1. Gerador de Ovo

Gera um genoma aleatório para um ovo novo.

### Parâmetros ajustáveis (azul)

| Célula | Significado | Valor atual |
|---|---|---|
| C4 / D4 | Média / desvio da curva de nº de genes tier 0 | -1,5 / 1 |
| C5 / D5 | Média / desvio da curva de nº de genes tier 1 | -2,5 / 1 |
| C6 / D6 | Média / desvio da curva de nº de genes tier 2 | -20 / 1 |

Fórmulas (vermelho): E4:E6 e H4:M13. Outras: B3:B6 e G4:G13 (cinza, rótulos); O4:Y30 (branco, sorteio de letras e montagem dos genes).

### Entradas

Tabela B3:D6 (valores atuais):

| Dígito (tier) | Média | Desvio |
|---|---|---|
| 0 | -1,5 | 1 |
| 1 | -2,5 | 1 |
| 2 | -20 | 1 |

### Passo 1: distribuição do número de genes por tier

Para cada número de letras `n` de 0 a 9 (G4:G13) e cada tier `t`:

- `Dist_t(n) = densidade normal (n − 4,5; média_t; desvio_t)`.
  - O valor 4,5 vem de `AVERAGE($G$13)/2` = 9/2. É uma constante.
  - Original (H4): `=NORM.DIST($G4-(AVERAGE($G$13)/2);$C$4;$D$4;FALSE)`
- `Prob_t(n) = Dist_t(n) / soma de Dist_t(0..9)`. Original (K4): `=H4/SUM(H$4:H$13)`

Resultado com os valores atuais dos parâmetros (arredondado):

| n | Prob. tier 0 | Prob. tier 1 | Prob. tier 2 |
|---|---|---|---|
| 0 | 0,4% | 5,4% | 100% |
| 1 | 5,4% | 24,3% | 0% |
| 2 | 24,2% | 40,1% | 0% |
| 3 | 39,9% | 24,3% | 0% |
| 4 | 24,2% | 5,4% | 0% |
| 5 | 5,4% | 0,4% | 0% |
| 6 | 0,4% | 0,0% | 0% |
| 7–9 | 0,0% | 0,0% | 0% |

Consequência, com os valores atuais dos parâmetros: o ovo tem quase sempre 3 genes tier 0 (±1) e 2 genes tier 1 (±1), e não tem gene tier 2 (média −20). Para mudar isto, basta mudar C4:D6. A regra fixa é: o nº de genes de cada tier (0 a 9) segue uma curva normal discreta, deslocada em 4,5 e normalizada.

### Passo 2: sortear quantos genes de cada tier ("Bases", E4:E6)

- Sorteio por CDF inversa: soma acumulada das probabilidades e conta quantas ficam abaixo de um `RAND()`.
- Original (E4): `=INDEX($G$4:$G$13;COUNTIF(SCAN(0;K$4:K$13;LAMBDA(acc;v;acc + v));"<"&RAND()) + 1)`
- E5 usa a coluna L (tier 1). E6 usa a coluna M (tier 2).

### Passo 3: sortear as letras (O4:O30, Q4:Y30)

- Há 3 blocos de 9 linhas: linhas 4–12 = tier 0, 13–21 = tier 1, 22–30 = tier 2.
- A primeira linha de cada bloco tem a lista completa `a`..`i`.
- Cada linha sorteia uma letra da lista: `=INDEX(Q4:Y4;RANDBETWEEN(1;COUNTA(Q4:Y4)))`.
- A linha seguinte recebe a lista sem a letra sorteada: `= FILTER(Q4:Y4;Q4:Y4<>O4)`.
- Resultado: sorteio **sem repetição dentro do mesmo tier**. Entre tiers diferentes a letra pode repetir (por exemplo `0a` e `1a`).

### Passo 4: montar os genes (P4:P30)

- Uma linha vira gene se o índice dela no bloco é ≤ número sorteado no Passo 2.
- Original (P4, tier 0): `= IF($E$4>=ROW()-2;0&O4;"")`. Tier 1 (P13): `= IF($E$5>=ROW()-11;1&O13;"")`. Tier 2 (P22): `= IF($E$6>=ROW()-20;2&O22;"")`.

### Saída

- Os genes não vazios de P4:P30. **Não existe célula que junta os genes num texto único.** A ordem natural é: genes tier 0 na ordem do sorteio, depois genes tier 1 na ordem do sorteio. Os genes não estão em ordem alfabética.

### Pontos abertos

1. A saída não está ordenada. Na Procriação e no Encantamento o genoma é ordenado. Como o corte α/β depende da ordem, a ordem do genoma do ovo muda a herança. O genoma do ovo deve ser ordenado?
2. A aba não usa a **raça** nem a **palavra**. O CLAUDE.md diz que o ovo define a raça. Não há relação entre raça e distribuição de genes na planilha.

---

## 2. Simulador de Procriação

Calcula os filhos possíveis de dois pais X e Y, a probabilidade de cada filho, o "Poder" e o "Bônus" de cada stat.

### Parâmetros ajustáveis (azul)

| Célula | Significado | Valor atual |
|---|---|---|
| C3 | Genoma do pai/mãe X | `0a0f0h2c2h` |
| D3 | Genoma do pai/mãe Y | `0f0i1a1d` |

Fórmulas (vermelho): E3, C4:E6, C10:E18, **H3:K11 (inclusive as probabilidades 16/8/4%, que são números digitados mas estão em vermelho, então são regra fixa)**, M3:O11, T3:V29. Outras: Q3:S29 (cinza: gene, intensidade, stat); N14:O14 (branco, resumo).

### Entradas

- C3 e D3: genomas dos pais (parâmetros, ver acima).
- Tabela Q3:S29 (cinza): cada gene (`0a`..`2i`), intensidade (0,1 / 0,2 / 0,4) e nome do stat.

### Corte α / β (linhas 4 e 5)

- α = primeiros `EVEN(CEILING(LEN/2))` caracteres. Original (C4): `=MID(C3;1;EVEN(CEILING(LEN(C3)/2)))`
- β = o resto. Se o genoma tem 1 gene só, β = α. Original (C5): `=IF(LEN(C3)=2;C3;MID(C3;EVEN(CEILING(LEN(C3)/2))+1;999))`
- Em genes: com `n` genes, α recebe `ceil(n/2)` genes e β recebe `floor(n/2)` genes. Exemplo: 5 genes → α 3, β 2.
- "o" (genoma completo) = α & β.

### Combinações (G3:K11)

Probabilidades fixas (H3:H11, vermelho = regra):

| Combinação | Probabilidade |
|---|---|
| Xα + Yα | 16% |
| Xα + Yβ | 16% |
| Xβ + Yα | 16% |
| Xβ + Yβ | 16% |
| Xo + Yα | 8% |
| Xo + Yβ | 8% |
| Xα + Yo | 8% |
| Xβ + Yo | 8% |
| Xo + Yo | 4% |

Soma = 100%.

Resultado de cada combinação (K): junta os dois textos, separa em genes, remove genes repetidos (`UNIQUE`), ordena (`SORT`) e junta de novo.

- Original (K3): `=JOIN("";SORT(UNIQUE(TOCOL(ARRAYFORMULA(ARRAYFORMULA(MID(I3&J3;SEQUENCE(1;LEN(I3&J3);1;2);1))&ARRAYFORMULA(MID(I3&J3;SEQUENCE(1;LEN(I3&J3);2;2);1)))))))`
- Consequência: o mesmo gene nos dois pais **não soma**. Mas o mesmo stat em tiers diferentes (`0a` e `1a`) fica nos dois.
- A ordenação é de texto: primeiro todos os tier 0, depois tier 1, depois tier 2; dentro do tier, por letra.

### Filhos possíveis (M3:O11)

- M = lista única e ordenada dos resultados: `=SORT(UNIQUE(K3:K11))`.
- N = soma das probabilidades das combinações que dão o mesmo filho: `= IF(ISBLANK(M3);;SUMIF($K$3:$K$11;M3;$H$3:$H$11))`.
- O = Poder do filho (fórmula abaixo).
- N14 = média do Poder dos pais: `=AVERAGE(C6:D6)`.
- O14 = Poder esperado do filho (média ponderada): `=AVERAGE.WEIGHTED(O3:O9;N3:N9)`.
  - Atenção: o intervalo é só até a linha 9, mas pode haver até 9 filhos (até a linha 11). Possível erro de intervalo.

### Filho Aleatório (E3)

- Sorteia um filho da lista M com os pesos N.
- Original: `=INDEX(INDIRECT("M3:M"&2+COUNTA(M3:M11));MATCH(RAND();VSTACK(0;SCAN(0;INDIRECT("N3:N"&2+COUNTA(M3:M11));LAMBDA(acc;v;acc+v)))))`

### Poder (linha 6 e coluna O)

- Poder = (nº de genes tier 0 × 1 + nº tier 1 × 2 + nº tier 2 × 4) / 63.
- 63 = 9 letras × (1 + 2 + 4). É o genoma máximo: os 27 genes possíveis.
- Original (C6): `=(((LEN(C3)-LEN(SUBSTITUTE(C3;"0";"")))*1)+((LEN(C3)-LEN(SUBSTITUTE(C3;"1";"")))*2)+((LEN(C3)-LEN(SUBSTITUTE(C3;"2";"")))*4))*(1/63)`
- Exemplo: `0a0f0h2c2h` = (3×1 + 2×4)/63 = 17,5%.
- Os pesos 1/2/4 seguem as intensidades 10/20/40%.

### Bônus por stat (B10:E18)

- Para cada gene do genoma: intensidade do gene no stat dele (T3:V29). Original (T3): `= COUNTIF(<genes de C3>;$Q3)*$R3`.
- Soma por stat: `soma = SUMIFS(T$3:T;$S$3:$S;<stat>)`.
- Stats de resistência (Res. Golpe, Res. Mordida, Res. Fogo): **Bônus = 1 / (1 + soma)**. Original (C10): `=1/(1+SUMIFS(T$3:T;$S$3:$S;$B10))`.
- Outros 6 stats: **Bônus = 1 + soma**. Original (C13): `=1+SUMIFS(T$3:T;$S$3:$S;$B13)`.
- Exemplo X (`0a0f0h2c2h`): Res. Golpe 1/1,1 = 91%; Res. Fogo 1/1,4 = 71%; Fogo 110%; Precisão 1 + 0,1 + 0,4 = 150%.
- As intensidades somam sem limite. Um stat com `0x`, `1x` e `2x` chega a +70%.

### Pontos abertos

1. O que o "Bônus" significa? No CLAUDE.md, a palavra e a herança mudam a "facilidade de ganhar stats". Na aba Batalha, a resistência é um multiplicador do dano recebido (menor = melhor). Para Res., o Bônus fica < 100%. Se o Bônus é a facilidade de treino, um gene de Res. **piora** o treino de Res. Se o Bônus é o valor do multiplicador de dano, ele não é "facilidade". Qual é a intenção?
2. A herança é só de genes (facilidade). A planilha não tem herança de stats ponderados ("linhagem") citada no CLAUDE.md.
3. As probabilidades 16/8/4% são fixas. Existe mutação? A planilha não tem mutação.
4. O14 usa O3:O9 e N3:N9, mas a lista de filhos vai até a linha 11. É erro? (O14 é branco, fora da convenção.)

---

## 3. Encantamento

Usa uma **palavra** e uma **seed** para escolher uma "base" numa tabela com pesos. Depois aplica a base ao genoma: adiciona um gene.

### Parâmetros ajustáveis (azul)

| Célula | Significado | Valor atual |
|---|---|---|
| I4 | Seed de teste | 771446360 |
| J4 | Palavra de teste | FILHA |
| P3 | Base 1 a aplicar (Encantamento 1) | `1gen` |
| P4 | Base 2 a aplicar (Encantamento 2) | `0c` |
| P5 | Genoma inicial | `0f0i1a1d2c2h` |

Fórmulas (vermelho): G4:G42, I5 e J5 (geram seed e palavra aleatórias de teste), K4:M5, P6, P7. Outras: B3:F42 (cinza: ID, nome, base, tier, **peso**).

Nota: P3 e P4 são parâmetros. Por isso eles não estão ligados a M4/M5: o Daniel escolhe a base à mão para testar a aplicação. A ligação "base sorteada → aplicação" é do jogo, não da planilha.

### Tabela de bases (B3:G42)

39 bases, com peso (F, cinza) e probabilidade = peso / soma dos pesos (G: `=F4/SUM($F$4:$F$42)`). Soma dos pesos = 351.

| Bases | Peso cada | Prob. cada |
|---|---|---|
| `0gen` | 81 | 23,08% |
| `0res`, `0atq`, `0esp` | 27 | 7,69% |
| `0a`..`0i` | 9 | 2,56% |
| `1gen` | 27 | 7,69% |
| `1res`, `1atq`, `1esp` | 9 | 2,56% |
| `1a`..`1i` | 3 | 0,85% |
| `2gen` | 9 | 2,56% |
| `2res`, `2atq`, `2esp` | 3 | 0,85% |
| `2a`..`2i` | 1 | 0,28% |

Probabilidade total por tier: tier 0 = 66,7%, tier 1 = 25,6%, tier 2 = 7,7%. A coluna E ("Tier", 1 a 9) é só um rótulo de raridade e não entra em fórmula.

Significado das bases:
- `<t>gen`: um gene tier `t`, letra qualquer.
- `<t>res` / `<t>atq` / `<t>esp`: um gene tier `t` com letra do grupo.
- `<t><letra>`: aquele gene exato.

### Entradas (I3:J5)

- I = Seed (número de 9 dígitos). Linha 4: parâmetro (azul). Linha 5: fórmula `=RANDBETWEEN(100000001;999999999)`.
- J = Palavra. Linha 4: parâmetro (azul). Linha 5: fórmula, 5 letras aleatórias `=CHAR(RANDBETWEEN(65;90))&...` (5 vezes).
- A linha 4 testa uma combinação escolhida. A linha 5 testa uma combinação aleatória.

### Hash palavra + seed → número entre 0 e 1 (K)

Original (K4):

```
=LET(
  x; (CODE(MID(UPPER(J4);1;1))-65)*26^4 + ... + (CODE(MID(UPPER(J4);5;1))-65)*26^0;
  a; 2^5;
  b; 13^5;
  la; INT(x / b);
  ra; MOD(x; b);
  lb; MOD(la + MOD(ra * ra + MID(I4;1;4); a); a);
  rb; MOD(ra + MOD(lb * MID(I4;2;4) + MID(I4;3;4); b); b);
  lc; MOD(lb + MOD(rb * MID(I4;4;4) + rb * rb; a); a);
  rc; MOD(rb + MOD(lc * MID(I4;5;4) + MID(I4;6;4); b); b);
  (lc * b + rc) / 26^5
)
```

Em linguagem simples:

1. A palavra (5 letras, A–Z) vira um número `x` na base 26. `x` vai de 0 a 26^5 − 1 = 11.881.375.
2. `x` é dividido em duas partes: `la = x div 13^5` (0..31) e `ra = x mod 13^5` (0..371.292). Note que 26^5 = 2^5 × 13^5.
3. A seed fornece 6 chaves de 4 dígitos, com sobreposição: k1 = dígitos 1–4, k2 = 2–5, k3 = 3–6, k4 = 4–7, k5 = 5–8, k6 = 6–9.
4. São 2 rodadas de uma rede de Feistel:
   - `lb = (la + (ra² + k1) mod 32) mod 32`
   - `rb = (ra + (lb × k2 + k3) mod 13^5) mod 13^5`
   - `lc = (lb + (rb × k4 + rb²) mod 32) mod 32`
   - `rc = (rb + (lc × k5 + k6) mod 13^5) mod 13^5`
5. Resultado = `(lc × 13^5 + rc) / 26^5`, um número em [0, 1).

Propriedade: para uma seed fixa, a função é uma **permutação** das 26^5 palavras. Palavras diferentes dão números diferentes. Isto foi conferido: reproduzi a fórmula em Python e obtive os mesmos valores da planilha (FILHA + 771446360 = 12,77%; XFEWA + 746434082 = 1,97%). As 17.576 palavras `???AA` dão 17.576 valores distintos.

### Escolha da base (L, M)

- L = ID da base: CDF inversa com o número do hash. Original (L4): `=INDEX($B$4:$B$42;COUNTIF(SCAN(0;$G$4:$G$42;LAMBDA(acc;v;acc + v));"<"&K4) + 1)`
- M = código da base: `=XLOOKUP(L4; $B$4:$B$42;$D$4:$D$42)`.
- Exemplo: 12,77% < 23,08% → ID 1 → `0gen`.

### Aplicação ao genoma (O3:P6)

- P3 ("Base 1") e P4 ("Base 2"): parâmetros (azul). Valores atuais `1gen` e `0c`.
- P5 = Genoma inicial: parâmetro (azul). Valor atual `0f0i1a1d2c2h`.
- P6 = Encantamento 1 = aplica P3 a P5. P7 = Encantamento 2 = aplica P4 a P6.

Regra da fórmula grande (P6/P7), em linguagem simples. Seja a base `nb` = tier `t` + sufixo `s`:

1. Separa o genoma em genes e em grupos por tier.
2. Para cada tier e cada grupo (`gen`, `res`, `atq`, `esp`), monta a lista de letras **que o genoma ainda não tem naquele tier**. Sorteia uma dessas letras com `RANDBETWEEN`.
3. Se `s` é uma letra (base de gene exato):
   - Se o genoma não tem o gene → adiciona o gene.
   - Se o genoma já tem o gene → adiciona outro gene do mesmo tier e do mesmo grupo da letra (sorteado). Se o grupo está cheio → um gene do mesmo tier, qualquer letra livre (sorteado).
4. Se `s` é `gen`/`res`/`atq`/`esp`: adiciona um gene sorteado do tier `t` no grupo pedido. Se o grupo está cheio → qualquer letra livre do tier.
5. Se não há letra livre no tier → nada é adicionado (`IFERROR(...;"")`).
6. O genoma resultante é ordenado: `CONCATENATE(TRANSPOSE(SORT(VSTACK(ch_nb;g_array))))`.

Exemplo da planilha: `0f0i1a1d2c2h` + `1gen` → `0f0i1a1d1f2c2h` (sorteou `1f`); + `0c` → `0c0f0i1a1d1f2c2h`.

### Pontos abertos

1. A palavra tem exatamente 5 letras na fórmula. O CLAUDE.md diz 3 a 7 letras. Como fazer o hash para outros tamanhos? (26^3 a 26^7 não fatoram como 2^5 × 13^5.)
2. Só letras A–Z. Acentos, Ç, números e espaços não são tratados (`CODE − 65` fica fora de 0..25).
3. A seed precisa de 9 dígitos. Se a seed tem menos, `MID` retorna texto vazio.
4. O CLAUDE.md diz que a palavra dá "bônus e penalidades" na facilidade de ganhar stats. A planilha só **adiciona** um gene. Não há penalidade. Existe base negativa?
5. A seed é "gerada por save" (CLAUDE.md). A mesma palavra no mesmo save dá sempre a mesma base. É a intenção? Quantas vezes um monstro pode ser encantado?
6. A escolha da letra dentro do grupo usa `RANDBETWEEN`, não o hash. Isto precisa virar determinístico (ver lista abaixo).
7. Os pesos da tabela de bases (F4:F42) são cinza, não azuis. São dados de design fixos ou também ajustáveis?
8. Onde entra a incubação (temperatura, umidade, música)? A planilha não tem esta parte.

---

## 4. Treino

Calcula quantos pontos de stat um treino dá, com retorno decrescente.

*Releitura (2026-12-09, ticket #48):* Daniel mudou a aba. O "Bonus Treino" saiu, o Bônus genético passou a ser uma coluna por stat, e a tabela de treinos (agora "Modificador") entrou no cálculo. Esta seção descreve a aba nova. A regra do jogo está em `vault/llm/Treino semanal.md`.

### Parâmetros ajustáveis (azul)

| Célula | Significado | Valor atual |
|---|---|---|
| C3 | Fadiga | 40% |
| C4 | Tensão | 10% |
| C5 | Motivação | 30% |
| C6 | Fome | −20% |
| C17 | Treino Escolhido (1 a 7) | 1 |
| C20:C25 | Bonus (Bônus genético de cada stat) | 100%, 100%, 110%, 120%, 100%, 130% |
| D20:D25 | Antes (pontos atuais de cada stat) | 508, 508, 598, 281, 598, 598 |

Fórmulas (vermelho): C7, F20:G25, L3 (array até L25). Atenção: E20:E25 (Modificador do treino escolhido) está em vermelho, mas tem os números do Treino 1 digitados, não uma busca pelo C17. Cinza: tabela Modificador (C10:I15) e tabela de pontos K3:K25.

Todos os números de exemplo abaixo valem só com os valores atuais dos parâmetros.

### Fator Geral (C7)

```
FatorGeral = (1 − (Fadiga × 2/5 + Tensão × 1/2))
           × (1 + Motivação × 1/3)
           × (1 − Fome × 1/3)
```

Original: `=(1-(($C$3*2/5)+($C$4*1/2)))*(1+($C$5*1/3))*(1-($C$6*1/3))`. Com os valores de exemplo: 92,69%.

### Tabela Modificador (B9:I15, cinza)

Quanto cada treino dá a cada stat. Cada coluna soma 200%.

| Stat | T1 | T2 | T3 | T4 | T5 | T6 | T7 |
|---|---|---|---|---|---|---|---|
| Golpe | 1 | 0 | 0 | 0,333 | 0 | 0 | 0 |
| Mordida | 0 | 1 | 0 | 0,333 | 0 | 0 | 0 |
| Fogo | 0 | 0 | 1 | 0,333 | 0 | 0 | 0 |
| Velocidade | 0,667 | 0,333 | 0 | 0,333 | 1 | 0,333 | 0,667 |
| Precisão | 0 | 0,667 | 0,333 | 0,333 | 0,667 | 1 | 0,333 |
| Inteligência | 0,333 | 0 | 0,667 | 0,333 | 0,333 | 0,667 | 1 |

### Ganho por stat (B19:G25)

- `ganho(stat) = ROUND(100 × FatorGeral × Bonus(stat) / raiz_cúbica(Antes(stat)) × Modificador(stat); 0)`
- Original (F20): `=ROUND((100*$C$7*C20)/POWER(D20;1/3)*E20;0)`. Depois (G20): `=D20+F20`.
- Cada stat usa os próprios pontos e o próprio Bônus. O arredondamento acontece uma vez por stat.
- Exemplo (Treino 1): Golpe 508 → +12; Velocidade 281 → +11; Inteligência 598 → +5; os outros, +0.

### Curva (K2:L25)

- `L3 = ARRAYFORMULA(ROUND((100*C7)/POWER(K3:K25;1/3);0))`: ganho com Bônus 100% e Modificador 100%, para os pontos da tabela K (1, 10, 50, 100 … 999, 1000). Exemplo: 1 ponto → 93; 10 pontos → 43.

### Simulação de treinos seguidos (N3:O53)

- Começa com 10 pontos (O3, digitado).
- **Quebrada:** O4 em diante mostra `#REF!`. A fórmula ainda aponta para a linha do Bonus Treino apagada e para o antigo `$C$2`.

### Pontos abertos

Resolvidos no ticket #48 (ver `vault/llm/Treino semanal.md`): uso da tabela de treinos, origem do Bônus genético, Bonus Treino (saiu; sem equipamentos por enquanto), faixas e sinal dos atributos de estado, teto 999. As resistências não são treinadas (ticket #44).

1. Como Fadiga, Tensão, Motivação e Fome mudam a cada semana? A planilha só mostra o efeito delas no treino.

---

## 5. Batalha

Simula 30 rounds entre dois monstros X e Y.

### Parâmetros ajustáveis (azul)

| Célula (X / Y) | Significado | Valor atual X / Y |
|---|---|---|
| C3 / D3 | Idade (semanas) | 100 / 100 |
| C5 / D5 | Res. Golpe (multiplicador do dano recebido) | 75% / 50% |
| C6 / D6 | Res. Mordida | 100% / 75% |
| C7 / D7 | Res. Fogo | 50% / 100% |
| C8 / D8 | Golpe | 508 / 796 |
| C9 / D9 | Mordida | 508 / 366 |
| C10 / D10 | Fogo | 598 / 938 |
| C11 / D11 | Velocidade | 281 / 366 |
| C12 / D12 | Precisão | 598 / 508 |
| C13 / D13 | Inteligência | 598 / 508 |

Fórmulas (vermelho): C4:D4 (Vitalidade), C15:D15, C17:D19, C21:D23, C25:D26, G3:J32. Outras: B (cinza, rótulos), F3:F32 (cinza, nº do round).

Todos os números de exemplo abaixo (acerto 83,9%, danos 25–60, chances, Rounds2die) valem só com os valores atuais dos parâmetros.

### Entradas

Por monstro: os 10 parâmetros acima.

### Vitalidade (C4)

- `Vitalidade = média(Golpe, Mordida, Fogo, Velocidade, Precisão, Inteligência) × FatorIdade(idade)`
- As resistências não entram na média.
- FatorIdade é a mesma curva da aba Vitalidade (seção 6).
- Original (C4): `=AVERAGE(C8:C13)*IFS(C3<=0; 0; C3<=50; 1-((50-C3)/50)^2; ...)`
- Exemplo X: média 515 × 1 = 515.

### Acerto (C15)

Precisão do atacante (P) contra Velocidade do defensor (V):

- Se P ≥ V: `acerto = min(0,98; 0,594 + 0,386 × (P − V) / V)`
- Se P < V: `acerto = max(0,36; 0,594 − 0,468 × (V − P) / V)`
- Original (C15): `=IF(C12>=D11; MIN(0,98; 0,594 + 0,386 * ((C12 - D11) / D11)); MAX(0,36; 0,594 - 0,468 * ((D11 - C12) / D11)))`
- Pontos: P = V → 59,4%; P = 2V → 98% (teto); P = V/2 → 36% (piso).

### Dano por ataque (C17:C19)

- `dano_tipo = ROUND(Ataque_tipo_atacante × Res_tipo_defensor / 10)`
- Original (C17): `=ROUND(C8*D5/10)` (Golpe de X × Res. Golpe de Y / 10).
- O dano é fixo. Não há variação aleatória nem crítico.

### Escolha do ataque (C21:C23)

- O ataque de maior dano (RANK = 1) tem chance `(1 + 2 × Int/1000) / 3`.
- Os outros dois têm chance `(1 − Int/1000) / 3` cada.
- Original (C21): `=IF(RANK(C17;C$17:C$19)=1;(1+2*C$13/1000)/3;(1-C$13/1000)/3)`
- Int = 0 → 1/3 para cada. Int = 1000 → sempre o melhor ataque.

### Round (F3:J32, 30 linhas)

- Os dois atacam no mesmo round (simultâneo). Não há ordem de turno.
- Para cada atacante: `y = RAND()`. Se `y ≤ acerto`, `x = RAND()` escolhe o ataque pelas chances (faixas acumuladas Golpe, Mordida, Fogo). Se não, dano 0.
- Original (G3): `=LET(x;RAND();y;RAND();IF(y<=C$15;IFS(x<=C$21;C$17;x<=(C$21+C$22);C$18;x<=1;C$19);0))`
- I e J = dano acumulado: I = `SUM(H$3:H3)` (soma do dano **dado por Y**), J = `SUM(G$3:G3)` (soma do dano **dado por X**).

### Estimativas (C25:C26)

- Dano Médio = média ponderada dos danos pelas chances × acerto: `=AVERAGE.WEIGHTED(C17:C19;C21:C23)*C15`.
- Rounds2die = Vitalidade própria / Dano Médio do oponente: `=C4/D25`.

### Pontos abertos

1. Os rótulos I/J parecem trocados: "Dano Recebido Y" soma o dano dado por Y (que é o dano recebido por X). Verificar.
2. A simulação não para quando a Vitalidade chega a 0. Não há cálculo de vencedor nem regra de empate. Não há limite de tempo além de 30 linhas.
3. Velocidade só reduz o acerto do oponente. Ela não define quem ataca primeiro.
4. Inteligência > 1000 dá chance negativa para os outros ataques. Empate no RANK (dois ataques com o mesmo dano) dá soma de chances > 100%.
5. **Obediência** (CLAUDE.md: "a obediência depende de atributos do monstro") e **estratégia** do jogador não existem na planilha.
6. Habilidades da raça não existem na planilha. Só há 3 ataques fixos (Golpe, Mordida, Fogo).
7. A escala de stats (centenas) e a escala de resistências (25% a 100%) não têm relação explícita com o Bônus da Procriação nem com os pontos do Treino.
8. A Vitalidade usa a média dos stats atuais. Uma lesão ou doença muda a Vitalidade? Há recuperação entre lutas?

---

## 6. Vitalidade

### Parâmetros ajustáveis

Nenhum. A2 e B2 têm fundo branco (fora da convenção). A mesma curva está em Batalha!C4:D4, que é vermelha (regra fixa). As constantes da curva (50, 100, …, 300 e os coeficientes) estão dentro da fórmula.

### Curva

Tabela do fator de idade por semana (A2:B301). Ela não é um fator de crescimento de treino; é a curva usada na aba Batalha para a Vitalidade.

- A2: `=SEQUENCE(300;1;0;1)` (semanas 0 a 299).
- B2 (fórmula em array para toda a coluna):

```
=ARRAYFORMULA(IF(ISBLANK(A2:A); ""; IFS(
A2:A<=0; 0;
A2:A<=50; 1-((50-A2:A)/50)^2;
A2:A<=100; 1;
A2:A<=150; 1 - 0,05*((A2:A-100)/50)^2;
A2:A<=200; 0,95 - 0,05*((A2:A-150)/50) - 0,05*((A2:A-150)/50)^2;
A2:A<=250; 0,85 - 0,15*((A2:A-200)/50) - 0,05*((A2:A-200)/50)^2;
A2:A<=300; 0,65 - 0,25*((A2:A-250)/50) - 0,4*((A2:A-250)/50)^2;
TRUE; 0)))
```

Em linguagem simples (s = semana, u = posição dentro do trecho de 50 semanas, de 0 a 1):

| Semanas | Fator | Início → fim |
|---|---|---|
| ≤ 0 | 0 | 0 |
| 1–50 | 1 − (1 − s/50)² | 0,04 → 1 (crescimento) |
| 51–100 | 1 | 1 (auge) |
| 101–150 | 1 − 0,05u² | 1 → 0,95 |
| 151–200 | 0,95 − 0,05u − 0,05u² | 0,95 → 0,85 |
| 201–250 | 0,85 − 0,15u − 0,05u² | 0,85 → 0,65 |
| 251–300 | 0,65 − 0,25u − 0,4u² | 0,65 → 0 |
| > 300 | 0 | 0 |

A curva é contínua nos pontos de troca (50, 100, 150, 200, 250, 300).

### Pontos abertos

1. Fator 0 na semana 300: isto é a **morte** do monstro? Ou só a Vitalidade cai a 0?
2. O fator só multiplica a Vitalidade na Batalha. Ele deve também limitar o treino ou os stats (crescimento e velhice)?
3. A semana conta desde o nascimento (incubação) ou desde outro evento?

---

## Uso de aleatoriedade (precisa virar determinístico a partir da seed do save)

| Aba | Célula(s) | Função | Uso |
|---|---|---|---|
| Gerador de Ovo | E4, E5, E6 | `RAND()` | Quantos genes tier 0, 1, 2 |
| Gerador de Ovo | O4:O30 (27 células) | `RANDBETWEEN` | Letra de cada gene (sem repetição no tier) |
| Simulador de Procriação | E3 | `RAND()` | Qual filho nasce |
| Encantamento | I5 | `RANDBETWEEN(100000001;999999999)` | Seed de teste (no jogo: seed do save) |
| Encantamento | J5 | 5 × `RANDBETWEEN(65;90)` | Palavra de teste (no jogo: digitada pelo jogador) |
| Encantamento | P6, P7 (12 `RANDBETWEEN` em cada `LET`) | `RANDBETWEEN` | Letra dentro do grupo/tier quando a base não é um gene exato |
| Batalha | G3:H32 (60 células × 2) | `RAND()` | Acerto (`y`) e tipo de ataque (`x`) por round |

O hash do Encantamento (K4:K5) já é determinístico: mesma palavra + mesma seed → mesmo resultado. Treino e Vitalidade não usam aleatoriedade.

## Lista consolidada de perguntas para o Daniel

Respondidas pela convenção de cores (removidas): "tier 2 nunca sai no ovo" (depende dos parâmetros C4:D6); "Base 1/Base 2 não ligadas ao sorteio" (P3/P4 são parâmetros de teste); "genomas dos pais digitados sem ordenação" (C3/D3 são parâmetros de teste).

1. Significado do "Bônus" por stat (facilidade de treino ou multiplicador?) e por que Res. usa 1/(1+soma).
2. O genoma do ovo deve ser ordenado antes do corte α/β? (O corte depende da ordem.)
3. Palavra de 3 a 7 letras: como adaptar o hash, que hoje só aceita 5 letras A–Z?
4. A palavra só adiciona genes. Onde ficam as "penalidades"?
5. ~~Como a tabela "Bonus de Treino" entra no cálculo? Como as resistências crescem?~~ Resolvida: a aba nova usa a tabela Modificador (ticket #48); as resistências não são treinadas (ticket #44).
6. ~~De onde vêm "Bonus Genético" e "Bonus Treino"? Faixa e sinal de Fome, Fadiga e Tensão?~~ Resolvida no ticket #48. Ainda aberta: como Fadiga/Tensão/Motivação/Fome mudam a cada semana?
7. Batalha: fim da luta (Vitalidade 0, vencedor, limite de rounds), ordem de ataque, obediência, estratégia, habilidades de raça.
8. Rótulos "Dano Recebido X/Y" trocados?
9. Fator de idade 0 na semana 300 = morte?
10. Raça, incubação (temperatura, umidade, música), mutação e herança de stats ("linhagem") não existem na planilha.
11. Possível erro de intervalo em Procriação!O14 (O3:O9 em vez de O3:O11).
12. As tabelas cinza (pesos do Encantamento F4:F42, intensidades Q3:S29, tabela de treinos, hoje Modificador C10:I15) são dados fixos de design ou também ajustáveis? E as células vermelhas com número digitado (probabilidades 16/8/4% em Procriação!H3:H11, ponto inicial 10 em Treino!O3) são mesmo regra fixa?
