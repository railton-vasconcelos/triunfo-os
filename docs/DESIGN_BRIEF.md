# Design Brief — Triunfo OS (colar no Claude Design)

> Fonte da verdade do visual. Para pedir telas novas ao Claude Design, cole tudo abaixo da linha.

---

## 1. O produto

Crie o protótipo navegável de um **PWA mobile** (tela base 390 × 844, deve funcionar a partir de 360 px) chamado **Triunfo OS**, da **Triunfo Manutenção Empilhadeira - ME.** (Fortaleza - CE).

Quem usa: um técnico que atende galpões e centros de distribuição consertando empilhadeiras. Hoje ele preenche um **talão de papel** (Relatório de Visita Técnica). O app substitui o talão: ele preenche a Ordem de Serviço no celular, colhe a assinatura do cliente na tela e manda um **PDF A4** pelo WhatsApp.

Condições reais de uso: galpão escuro ou sol forte na doca, mão suja ou de luva, pressa, sinal fraco. Logo:
- alvos de toque com no mínimo **48 px** (botões principais 56 px);
- texto base **16 px**, nada abaixo de 14 px;
- contraste alto (texto principal ≥ 12:1 sobre o fundo);
- uma decisão por vez; o botão principal sempre no alcance do polegar (rodapé fixo).

## 2. Direção visual — Proposta 4 "Console Slate" (escolhida em 17/12/2026)

**UI do app: console de operação calmo.** Azul-ardósia escuro, cards sólidos sem caixa dentro de caixa, e uma **faixa colorida de 4 px na lateral** de cada card de máquina dizendo a situação dela. Verde-esmeralda é a cor de ação. Nada de neon, gradiente ou glassmorphism. Referência viva: canvas "Triunfo OS" no Claude Design, artboards `P4Home` e `P4Diag`.

### Tokens — UI (dark)
| Token | Hex | Uso |
|---|---|---|
| `bg` | `#131726` | Fundo das telas, rodapé fixo |
| `surface-sunken` | `#171B2E` | Campos de texto, trilho dos segmentados Sim/Não |
| `surface` | `#1E2438` | Cards, botões não selecionados, barra inferior |
| `surface-active` | `#2B3352` | Opção selecionada em controle segmentado |
| `line` | `#262D47` | Bordas 1 px, divisores, etapas não feitas |
| `rail-idle` | `#3A4363` | Faixa lateral de pergunta ainda sem resposta |
| `text` | `#E2E8F0` | Texto principal (nunca branco puro) |
| `text-strong` | `#F8FAFC` | Texto sobre `surface-active`, hover |
| `text-soft` | `#CBD5E1` | Texto secundário de leitura (série, horímetro) |
| `text-muted` | `#94A3B8` | Rótulos de seção, metadados |
| `accent` | `#10B981` | Botão principal, etapa feita, foco, aba ativa |
| `accent-ink` | `#052E22` | Texto sobre `accent` |
| `accent-soft` | `#6EE7B7` | Texto verde sobre fundo escuro (links, chip "Disponível") |

**Cores de situação** (faixa lateral + chip com fundo 12% da cor):
| Situação | Faixa | Texto do chip | Fundo do chip |
|---|---|---|---|
| Parada | `#EF4444` | `#FCA5A5` | `rgba(239,68,68,.12)` |
| Preventiva / peças pendentes | `#F59E0B` | `#FCD34D` | `rgba(245,158,11,.12)` |
| Disponível / finalizada | `#10B981` | `#6EE7B7` | `rgba(16,185,129,.12)` |
| Rascunho / aviso neutro | `#60A5FA` | `#BFDBFE` | `rgba(96,165,250,.12)` |

Regras:
- Verde é **ação**; vermelho/âmbar/verde nas faixas são **situação**. Um só botão verde cheio por tela.
- Status nunca só por cor: a faixa sempre vem com chip de texto.
- A faixa do card da máquina muda ao vivo com as respostas do diagnóstico (parado → vermelho; precisa preventiva → âmbar; senão verde).
- Raio: 12 px em cards, campos e botões de opção; 14 px no botão principal; 6 px em chips; 2 px nas barras de progresso.
- Sem sombras; elevação = mudança de tom (`bg` → `surface` → `surface-active`).
- Espaço entre seções 20 px; margem lateral 16 px.

### Tipografia
- **Manrope** em tudo, pesos 400/600/700/800. Números com `font-variant-numeric: tabular-nums`.
- Escala no app real (sobe um pouco em relação ao mockup, pensando em galpão e luva): 14 rótulos · 16 texto base · 17 títulos de card · 20 título de tela · 28 saudação · 32 números grandes. Nada abaixo de 14 px.
- Rótulos de seção em `text-muted` 700, sentence case, sem caixa-alta.

### O elemento memorável
A **faixa de situação**. Em qualquer lista (Início, Radar, Frota do cliente), o técnico bate o olho na lateral e sabe o que está parado. No Início, a barra "Frota dos clientes" resume tudo: segmentos vermelho/âmbar/verde proporcionais + contagem embaixo.

### Componentes-chave
- **Progresso da Nova OS:** 5 barrinhas de 4 px (feitas em `accent`, resto em `line`) + "Etapa 2 de 5 · Diagnóstico".
- **Sim/Não:** controle segmentado (trilho `surface-sunken`, botões 56×40, mínimo 48 de altura no app real). "Sim" em "Equipamento parado?" acende vermelho. Pergunta sem resposta mostra "Responda para finalizar".
- **Tipo de atendimento:** 4 botões com ícone em linha (Preventiva, Corretiva, Inspeção, Garantia); selecionado com borda `accent` e fundo 12%.
- **Rodapé fixo:** "Voltar" em texto + "Salvar e continuar" verde cheio, separados do conteúdo por borda `line`.
- **Barra inferior:** Início · OS · Radar · Clientes + botão "+ Nova OS" verde à direita.

### Ícones
Lucide, traço 2 px, 20–24 px. Ex.: `House` (início), `Clipboard` (OS), `Gauge` (radar), `Smartphone`/`Building2` (clientes), `CalendarCheck` (preventiva), `Wrench` (corretiva), `Search` (inspeção), `ShieldCheck` (garantia), `PenLine` (assinatura), `FileDown` (PDF), `Share2` (compartilhar).

## 3. Navegação

Barra inferior fixa com 4 abas: **Início** · **OS** · **Radar** · **Clientes**. Botão "Nova OS" sempre acessível em Início e OS.

## 4. Telas prioritárias

### 4.1 Início (dashboard operacional)
- Saudação curta + data (`Quarta, 17/12`).
- Barra **Frota dos clientes** (paradas / preventiva / disponíveis) e **Fila de atenção** com faixas de situação; **+ Nova OS** na barra inferior.
- Card **Continuar preenchendo**: rascunhos (`Nº 0209 · Atacarejo Mucuripe CD · Etapa 3 de 5`).
- Card **Radar**: `4 máquinas pedindo preventiva` · `3 com peças pendentes` → abre o Radar.
- Card **Esta semana**: OS finalizadas, horas trabalhadas, km rodados (números grandes, tabulares).
- Lista **Últimas OS** (3 itens).

### 4.2 Lista de OS
- Busca (nº, cliente, nº de série). Chips de filtro: tipo (Preventiva, Corretiva, Inspeção, Garantia), status (Rascunho, Finalizada, Compartilhada), período.
- Item: `Nº 0207` grande à esquerda; cliente; máquina + nº de série; chip do tipo; status com ícone; data. Toque abre o detalhe (somente leitura) com ações **Ver PDF** e **Compartilhar**.
- Estado vazio: "Nenhuma OS ainda. Toque em Nova OS para preencher a primeira."

### 4.3 Nova OS — formulário em 5 etapas (tela mais importante)
Topo fixo: "← Nova OS 0207" (número editável pelo lápis), 5 barrinhas de progresso com as feitas em `accent`, e "Salvo agora" discreto (rascunho automático). Rodapé fixo: **Voltar** (secundário) e **Salvar e continuar** (`accent`). Erro de validação aparece no campo, em vermelho (`#FCA5A5`), dizendo o que falta.

**Etapa 1 — Cliente e máquina**
- Data do chamado (padrão hoje).
- Cliente: busca com resultados em cards; link **+ Novo cliente** abre uma sheet de cadastro rápido (Empresa, Endereço, Contato).
- Ao escolher, mostra endereço e contato preenchidos.
- Equipamento: cards só das máquinas desse cliente (modelo, ano, nº de série, último horímetro, status); **+ Nova máquina**.
- Horímetro na visita (teclado numérico; sugere o último).

**Etapa 2 — Diagnóstico**
- Tipo de atendimento: 4 botões grandes em grade 2×2: Preventiva · Corretiva · Inspeção · Garantia.
- Descrição do problema (texto longo, com botão de ditado do teclado).
- Três perguntas Sim/Não, cada uma como **dois botões grandes lado a lado** (não switch):
  - Equipamento parado? (Sim acende vermelho)
  - Equipamento disponível?
  - Equipamento necessitando manutenção preventiva? (sem valor padrão; obrigatório)

**Etapa 3 — Serviço e peças**
- Serviços executados (texto longo).
- Seção **Peças necessárias para próxima manutenção**:
  - Motivo da troca (texto).
  - Lista de peças em cards empilhados (não tabela, no celular): Quant. (stepper − / +), Descrição, Código/Número, Classificação em chips **Desgaste · Defeito · Mau uso**. Botão **+ Adicionar peça**; deslizar ou ícone de lixeira para remover.

**Etapa 4 — Deslocamento, horas e observações**
- Faixa fixa e destacada (faixa lateral âmbar, ícone de alerta): **COBRANÇA MÍNIMA 1 (UMA) HORA**.
- Km ida / Km volta → **Km total** calculado ao lado.
- Hora início / Hora término (seletor 24 h) → **Horas trabalhadas** (`2h15`) e **Horas cobradas** (mínimo 1h) calculadas.
- Observações (texto longo).

**Etapa 5 — Assinaturas e revisão**
- Resumo compacto da OS com "Editar" por bloco.
- Três blocos de assinatura:
  - **Técnico responsável** — nome preenchido, área "Toque para assinar".
  - **Ajudante (opcional)** — nome + assinatura opcionais.
  - **Responsável pela manutenção** (cliente) — nome sugerido do contato.
- Assinatura feita aparece como miniatura com "Refazer".
- Botão final: **Finalizar OS** (só habilita com obrigatórios + 2 assinaturas) → leva ao Preview do PDF.

### 4.4 Modal de assinatura (touch)
- Tela cheia, sugere girar para paisagem (ícone de rotação).
- Topo: nome e papel de quem assina (`Wellington Barros · Responsável pela manutenção`) e data/hora.
- Área de assinatura em `surface` com linha de base tracejada e traço em `text`; dica "Assine com o dedo".
- Rodapé: **Limpar** e **Confirmar assinatura** (desabilitado se vazio).

### 4.5 Clientes e equipamentos
- **Lista de clientes:** busca, card com empresa, bairro, contato, nº de máquinas, botão de ligar/WhatsApp.
- **Detalhe do cliente:** dados + **Frota** (cards de máquina com status operacional) + últimas OS.
- **Detalhe da máquina:** cabeçalho tipo plaqueta de identificação (modelo, ano, nº de série, horímetro), status operacional, peças pendentes e **histórico de OS** em linha do tempo (data, tipo, problema, peças).

### 4.6 Radar de preventivas e peças pendentes
- Filtros: Todos · Preventiva · Peças.
- Card por máquina: cliente, modelo + série, "Última visita há 23 dias (OS 0207)", selo "Precisa preventiva", lista curta de peças com classificação, botões **Ligar** e **WhatsApp**.
- Ordenado do mais antigo para o mais recente.

### 4.7 Preview do PDF A4 + compartilhar
- Mostra a folha A4 em escala, sobre o fundo escuro do app (a folha como papel sobre a mesa), com zoom por pinça.
- Rodapé: **Compartilhar no WhatsApp** (`accent`) e **Baixar PDF**.
- Depois de compartilhar: confirmação "OS 0207 compartilhada".

## 5. PDF A4 (tema de impressão, separado do app)

Fundo do papel sem preenchimento (o branco é o próprio papel), tinta econômica, grade profissional.

| Token | Hex | Uso |
|---|---|---|
| `ink` | `#1C2026` | Texto |
| `ink-muted` | `#4B5560` | Rótulos dos campos |
| `rule` | `#8C96A1` | Linhas de grade 0,5 pt |
| `section-fill` | `#E6F4EE` | Faixa leve no título de cada seção |
| `accent-print` | `#047857` | Nº da OS e filete à esquerda dos títulos de seção |

- Margens 12 mm; Manrope 9,5 pt no corpo, títulos de seção Manrope 700 10,5 pt; Nº da OS em Manrope 800 22 pt.
- **Cabeçalho:** logo/nome "Triunfo Manutenção Empilhadeira - ME." · Rua do Sol 02 - Planalto Ayrton Senna, Fortaleza - CE, CEP 60.766-540 · Fone (85) 99736.7373 · à direita "Relatório de Visita Técnica", **Nº 0207** e data.
- **Blocos em ordem:** Cliente (empresa, endereço, contato) → Equipamento (modelo, ano, nº série, horímetro) → Tipo de atendimento (☒/☐ nas 4 opções) → Descrição do problema → Situação (☒ Sim ☐ Não para parado, disponível, necessita preventiva) → Serviços executados → Peças necessárias para próxima manutenção (motivo da troca + tabela Quant. | Descrição | Código/Número | Desgaste | Defeito | Mau uso, com ☒ na coluna certa) → faixa **COBRANÇA MÍNIMA 1 (UMA) HORA** → Observações → Deslocamento e horas (Km ida, Km volta, Km total, Hora início, Hora término, Horas trabalhadas, Horas cobradas) → Assinaturas.
- **Assinaturas:** 3 colunas (Técnico responsável · Ajudante, só se houver · Responsável pela manutenção), imagem da assinatura sobre a linha, nome e papel embaixo.
- **Rodapé:** dados da empresa · "Página 1 de 1" · "Gerado em 17/12/2026 10:31".
- Tudo cabe em 1 página no caso comum; textos longos quebram para a página 2 sem cortar bloco ao meio.

## 6. Dados mockados (use em todas as telas)

**Técnico:** Francisco Alves · **Ajudante:** Davi Sousa

**Clientes**
| Empresa | Bairro / cidade | Contato |
|---|---|---|
| Distribuidora Litoral Alimentos | Distrito Industrial, Maracanaú - CE | Wellington Barros (gerente de manutenção) · (85) 90000-0001 |
| Frigorífico Serra Azul | Messejana, Fortaleza - CE | Juliana Matos (supervisora de logística) · (85) 90000-0002 |
| Atacarejo Mucuripe CD | Cais do Porto, Fortaleza - CE | Rogério Pinheiro (encarregado) · (85) 90000-0003 |
| Têxtil Jangada | Pacajus - CE | Ana Cláudia Lima (PCP) · (85) 90000-0004 |

**Frota**
| Cliente | Máquina | Ano | Nº série | Horímetro | Status |
|---|---|---|---|---|---|
| Distribuidora Litoral | Hyster H50FT (GLP, 2,5 t) | 2016 | H177B23411P | 8.742,5 h | Parado |
| Distribuidora Litoral | Toyota 8FGU25 (GLP, 2,5 t) | 2018 | 8FGU25-71234 | 6.115,0 h | Operando |
| Frigorífico Serra Azul | Still RX20-16 (elétrica, 1,6 t) | 2020 | 516212004587 | 3.980,2 h | Operando |
| Atacarejo Mucuripe CD | Yale GLP050VX (GLP, 2,5 t) | 2014 | C875V08872K | 12.301,7 h | Em manutenção |
| Atacarejo Mucuripe CD | Paletrans TM2220 (transpaleteira elétrica) | 2019 | TM2220-1906-338 | 2.104,0 h | Operando |
| Têxtil Jangada | Clark C25 (diesel, 2,5 t) | 2012 | C232L-0473-9611 | 15.520,3 h | Operando |

**OS de exemplo — Nº 0207** (use no formulário preenchido, no detalhe e no PDF)
- Data do chamado: 17/12/2026 · Cliente: Distribuidora Litoral Alimentos · Máquina: Hyster H50FT, série H177B23411P · Horímetro: 8.742,5 h
- Tipo: Corretiva
- Problema: "Empilhadeira perdendo força na subida da torre e vazamento de óleo no cilindro de elevação."
- Parado? **Sim** · Disponível? **Não** · Necessita preventiva? **Sim**
- Serviços executados: "Troca do reparo do cilindro de elevação, completado óleo hidráulico ISO 68 (8 L), regulada a válvula de alívio, teste com carga de 2.000 kg sem vazamento."
- Motivo da troca: "Retentores ressecados e correntes de elevação com alongamento acima do limite."
- Peças para próxima manutenção:

| Quant. | Descrição | Código/Número | Classificação |
|---|---|---|---|
| 2 | Corrente de elevação da torre | LH1234 | Desgaste |
| 1 | Filtro de óleo hidráulico | 1375321 | Desgaste |
| 2 | Pneu dianteiro maciço 6.50-10 | PM-650-10 | Mau uso |
| 1 | Sensor de pressão do óleo do motor | 2046915 | Defeito |

- Observações: "Operador relatou batidas frequentes em porta-palete. Recomendado treinamento."
- Km ida 32 · Km volta 32 · Km total 64
- Hora início 08:10 · Hora término 10:25 · Trabalhadas 2h15 · Cobradas 2h15
- Assinaturas: Francisco Alves (técnico) · Davi Sousa (ajudante) · Wellington Barros (responsável pela manutenção)

**Outras OS para listas:** 0208 Frigorífico Serra Azul · Still RX20-16 · Preventiva · Finalizada · 16/12 — 0209 Atacarejo Mucuripe CD · Yale GLP050VX · Corretiva · Rascunho (etapa 3) · 17/12 — 0206 Têxtil Jangada · Clark C25 · Inspeção · Compartilhada · 12/12.

## 7. Estados para mostrar
- Rascunho salvo / salvando.
- Campo obrigatório faltando ao tentar avançar.
- Lista vazia (OS, clientes, radar: "Nenhuma máquina pedindo retorno agora").
- Sem conexão: faixa discreta azul (cor de "Rascunho / aviso neutro") "Sem sinal. O rascunho está salvo no aparelho."

## 8. Entregáveis do protótipo
1. Início · 2. Lista de OS · 3. Nova OS (5 etapas, com a 0207 preenchida) · 4. Modal de assinatura · 5. Clientes → Cliente → Máquina · 6. Radar · 7. Preview do PDF A4 (página inteira, tema claro).
Tudo clicável na ordem do fluxo: Início → Nova OS → etapas 1–5 → assinatura → Finalizar → Preview do PDF → Compartilhar.
