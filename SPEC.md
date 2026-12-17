# Triunfo OS — Especificação Funcional

PWA para aposentar o talão de papel da **Triunfo Manutenção Empilhadeira - ME.**
O técnico preenche o Relatório de Visita Técnica (Ordem de Serviço) no celular, colhe as assinaturas na tela e envia um PDF A4 limpo pelo WhatsApp.

| Dado da empresa (cabeçalho/rodapé do PDF) | Valor |
|---|---|
| Razão social | Triunfo Manutenção Empilhadeira - ME. |
| Endereço | Rua do Sol 02 - Planalto Ayrton Senna, Fortaleza - CE, CEP 60.766-540 |
| Fone/WhatsApp | (85) 99736.7373 |

## 1. Usuários e contexto de uso

| Perfil | Quem é | O que faz |
|---|---|---|
| `tecnico` | Técnico de campo (e ajudante, se tiver login) | Cria e finaliza OS, cadastra cliente/máquina na hora |
| `admin` | Dono / escritório | Tudo do técnico + corrige OS finalizada, exclui registros, ajusta numeração, gerencia usuários |
| Cliente (sem login) | Responsável pela manutenção no galpão | Só assina na tela do técnico e recebe o PDF |

Ambiente real: galpão com pouca luz ou sol forte, mão suja ou de luva, sinal de celular fraco. Logo: alvos de toque ≥ 48 px, texto grande, alto contraste, rascunho salvo a cada campo (nada se perde se o app fechar).

Cadastro público **desligado** no Supabase Auth: só o admin convida usuários.

---

## 2. Módulo 1 — Ordens de Serviço (Relatório de Visita Técnica)

### 2.1 Campos

Ordem dos campos = ordem do talão físico. **Obrigatório** = exigido para finalizar (rascunho aceita vazio).

| # | Campo (como no talão) | Tipo / regra | Obrig. |
|---|---|---|---|
| 1 | **Nº da OS** | Sequencial automático, exibido com 4 dígitos (`0207`). Primeiro número = **0207**. Editável no formulário; único. Admin pode mudar o próximo número | Sim |
| 2 | **Data do chamado** | Data; padrão = hoje | Sim |
| 3 | **Cliente** | Busca no cadastro (Módulo 2) ou "Novo cliente" sem sair da OS. Endereço e contato vêm preenchidos | Sim |
| 4 | **Equipamento** | Lista só as máquinas do cliente escolhido (Módulo 3) ou "Nova máquina". Mostra modelo, ano, nº de série | Sim |
| 5 | **Horímetro na visita** | Número (horas). Sugere o último registrado; não pode ser menor que ele sem confirmação | Não |
| 6 | **Tipo de atendimento** | Escolha única: `Preventiva` · `Corretiva` · `Inspeção` · `Garantia` | Sim |
| 7 | **Descrição do problema** | Texto longo (relato do cliente) | Sim |
| 8 | **Equipamento parado?** | Sim / Não | Sim |
| 9 | **Equipamento disponível?** | Sim / Não | Sim |
| 10 | **Equipamento necessitando manutenção preventiva?** *(novo)* | Sim / Não — sem valor padrão, o técnico tem que escolher | Sim |
| 11 | **Serviços executados** | Texto longo | Sim |
| 12 | **Peças necessárias para próxima manutenção — Motivo da troca** | Texto curto/longo | Só se houver peça |
| 13 | **Peças necessárias — tabela** | Linhas dinâmicas (adicionar/remover/reordenar): **Quant.** (número > 0) · **Descrição** · **Código/Número** · **Classificação** (`Desgaste` / `Defeito` / `Mau uso`) | Quant. e Descrição por linha |
| 14 | **Aviso fixo** | Texto não editável: **COBRANÇA MÍNIMA 1 (UMA) HORA** — sempre visível no formulário e no PDF | — |
| 15 | **Observações** | Texto longo | Não |
| 16 | **Km ida** / **Km volta** | Números ≥ 0. **Km total** calculado | Não |
| 17 | **Hora início** / **Hora término** | Hora (HH:MM). **Horas trabalhadas** calculadas; se término < início, considera virada da meia-noite | Sim |
| 18 | **Técnico responsável** | Nome (padrão = usuário logado) + assinatura na tela | Sim |
| 19 | **Ajudante** *(novo)* | Nome + assinatura, ambos opcionais | Não |
| 20 | **Responsável pela manutenção** (cliente) | Nome (sugere o contato do cliente) + assinatura na tela | Sim |

### 2.2 Cálculos automáticos

- **Horas trabalhadas** = término − início (em minutos; +24 h se passar da meia-noite). Exibir `1h35`.
- **Horas cobradas** = máximo entre horas trabalhadas e 60 min (regra da cobrança mínima). Só exibição; o app não calcula valor em R$ no MVP.
- **Km total** = Km ida + Km volta. *(Ver dúvida D1.)*

### 2.3 Ciclo de vida

```
rascunho ──(validar + 2 assinaturas obrigatórias)──▶ finalizada ──(PDF gerado)──▶ compartilhada
```

- **Rascunho:** salvo automaticamente; aparece em "Continuar preenchendo".
- **Finalizar:** valida obrigatórios, trava a edição para o técnico, grava data/hora de finalização, atualiza na máquina o **último horímetro** e o **status operacional** (`parado` se "Equipamento parado? = Sim", senão `operando`).
- **Corrigir OS finalizada:** só admin. O PDF é regerado.
- Assinaturas salvas como PNG (fundo transparente) no Storage; a OS guarda o caminho do arquivo.

### 2.4 Assinatura na tela

- Modal em tela cheia, de preferência em paisagem; traço suave (pressão opcional), botões **Limpar** e **Confirmar assinatura**.
- Mostra o nome de quem assina e a data/hora acima da área.
- Assinatura vazia (sem traço) não é aceita.

---

## 3. Módulo 2 — Clientes

| Campo | Regra |
|---|---|
| Empresa (nome fantasia) | Obrigatório |
| Razão social / CNPJ | Opcional |
| Endereço completo + bairro + cidade/UF | Endereço obrigatório |
| Contato / gerente responsável | Nome obrigatório |
| Telefone / WhatsApp do contato | Opcional; usado como sugestão no compartilhamento |
| E-mail | Opcional |
| Observações | Ex.: horário de portaria, EPI exigido |

- **Cadastro rápido** dentro da OS: só Empresa, Endereço e Contato; o resto depois.
- Busca por nome, bairro ou contato. Tela do cliente lista as máquinas e as últimas OS.

## 4. Módulo 3 — Frota / Equipamentos por cliente

| Campo | Regra |
|---|---|
| Cliente dono | Obrigatório |
| Equipamento / tipo | Ex.: Empilhadeira a combustão, elétrica, transpaleteira, rebocador |
| Marca e modelo | Obrigatório (ex.: Hyster H50FT) |
| Ano | Opcional |
| Nº de série | Opcional, mas recomendado; único por cliente |
| Capacidade / combustível | Opcional (texto) |
| Último horímetro | Atualizado ao finalizar OS |
| Status operacional | `operando` · `parado` · `em_manutencao` · `inativo` |
| Histórico | Todas as OS da máquina, mais recente primeiro, com tipo, problema e peças |

## 5. Módulo 4 — Radar de Preventivas & Peças Pendentes

Lista de "quem ligar / onde voltar", olhando a **última OS finalizada de cada máquina**:

- Entra no radar se **necessita preventiva = Sim** **ou** tem **peças listadas para a próxima manutenção**.
- Cada item mostra: cliente, máquina, data da última visita, dias desde ela, peças pendentes (com classificação), contato + botão **Ligar** / **WhatsApp**.
- Filtros: só preventiva · só peças · por cliente. Ordem padrão: mais antigo primeiro.
- O item sai do radar sozinho quando uma OS mais nova da máquina é finalizada sem preventiva e sem peças.

## 6. Módulo 5 — Exportação & Compartilhamento

- **PDF A4 retrato**, gerado no celular (client-side), fiel ao talão:
  - Cabeçalho: logo/nome da Triunfo, endereço, fone, **Nº da OS** em destaque, data.
  - Blocos na mesma ordem da seção 2.1, em grade com linhas finas.
  - Flags Sim/Não como caixas marcadas (☒ Sim ☐ Não).
  - Tabela de peças com as 4 colunas + classificação.
  - Faixa **COBRANÇA MÍNIMA 1 (UMA) HORA**.
  - Deslocamento e horas com os totais calculados.
  - Assinaturas renderizadas sobre linha, com nome e cargo embaixo (Técnico responsável · Ajudante, se houver · Responsável pela manutenção).
  - Rodapé: dados da empresa + "Página X de Y" + data/hora de geração.
  - Fundo branco (papel), sem áreas chapadas escuras: economiza tinta.
- Nome do arquivo: `OS-0207-NomeCliente-2026-12-17.pdf`.
- **Compartilhar:** Web Share API com o arquivo (abre o WhatsApp no Android/iOS). Sem suporte → baixar o PDF + link `wa.me` com o telefone do contato.
- PDF guardado no Storage; a OS guarda o caminho e marca `compartilhada`.
- **Histórico pesquisável:** busca por nº da OS, cliente, nº de série, período e tipo de atendimento.

## 7. Requisitos não funcionais

- PWA instalável (ícone na tela inicial, abre sem barra do navegador).
- Funciona bem em Android médio (3–4 GB RAM) e tela de 360 px.
- Primeira tela útil em < 3 s em 4G.
- Segurança: RLS em todas as tabelas, buckets privados, URLs assinadas e temporárias para arquivos.
- Idioma pt-BR, datas `dd/mm/aaaa`, horas 24 h.

---

## 8. Roadmap

### Fase 1 — Protótipo visual (Claude Design)
- Colar `docs/DESIGN_BRIEF.md` no Claude Design e gerar as 6 telas prioritárias.
- Validar com o técnico, de verdade, num celular: tamanho dos botões, ordem dos campos, PDF.
- **Pronto quando:** técnico aprova o fluxo de Nova OS e o layout do PDF.

### Fase 2 — MVP funcional
- Setup: Vite + React + TS + Tailwind + PWA, deploy no Cloudflare Pages.
- Supabase: aplicar `docs/DATABASE_SCHEMA.sql`, Auth por e-mail (convite), buckets.
- Módulos 1, 2, 3, 5 completos; Módulo 4 como lista simples.
- **Pronto quando:** uma OS real é preenchida no galpão, assinada pelos dois e o PDF chega no WhatsApp do cliente.

### Fase 3 — Offline e fotos
- Rascunhos e cadastros guardados no aparelho (IndexedDB) e sincronizados quando o sinal voltar; fila de envio com status visível.
- Numeração offline sem conflito (ver dúvida D2).
- Anexos de foto na OS (antes/depois, plaqueta da máquina), comprimidos no aparelho, com miniaturas no PDF.
- **Pronto quando:** OS feita em modo avião sincroniza sem perder nada nem duplicar número.

---

## 9. Rastreabilidade (talão → banco → telas)

| Campo | Coluna em `docs/DATABASE_SCHEMA.sql` | Tela no `docs/DESIGN_BRIEF.md` |
|---|---|---|
| Nº da OS (inicia 0207) | `service_orders.number` + `service_order_number_seq` | Nova OS · Etapa 1; Lista de OS; PDF |
| Data do chamado | `service_orders.call_date` | Nova OS · Etapa 1 |
| Cliente | `service_orders.client_id` → `clients` | Nova OS · Etapa 1; Clientes |
| Equipamento | `service_orders.equipment_id` → `equipments` | Nova OS · Etapa 1; Equipamentos |
| Horímetro | `service_orders.hourmeter_reading`, `equipments.last_hourmeter` | Nova OS · Etapa 1 |
| Tipo de atendimento | `service_orders.service_type` (`service_type`) | Nova OS · Etapa 2 |
| Descrição do problema | `service_orders.problem_description` | Nova OS · Etapa 2 |
| Equipamento parado? | `service_orders.equipment_stopped` | Nova OS · Etapa 2 |
| Equipamento disponível? | `service_orders.equipment_available` | Nova OS · Etapa 2 |
| Necessita preventiva? | `service_orders.needs_preventive` | Nova OS · Etapa 2; Radar |
| Serviços executados | `service_orders.services_performed` | Nova OS · Etapa 3 |
| Motivo da troca | `service_orders.parts_change_reason` | Nova OS · Etapa 3 |
| Peças (Quant., Descrição, Código, Classificação) | `service_order_parts.*` (`part_cause`) | Nova OS · Etapa 3; Radar |
| COBRANÇA MÍNIMA 1 (UMA) HORA | constante do app / PDF | Nova OS · Etapa 4; PDF |
| Observações | `service_orders.observations` | Nova OS · Etapa 4 |
| Km ida / volta / total | `km_out`, `km_return`, `km_total` | Nova OS · Etapa 4 |
| Hora início / término / trabalhadas | `started_at`, `finished_at`, `worked_minutes` | Nova OS · Etapa 4 |
| Técnico responsável + assinatura | `technician_name`, `technician_signature_path` | Etapa 5; Modal de assinatura |
| Ajudante + assinatura (opcional) | `helper_name`, `helper_signature_path` | Etapa 5; Modal de assinatura |
| Responsável pela manutenção + assinatura | `client_signer_name`, `client_signature_path` | Etapa 5; Modal de assinatura |
| PDF | `service_orders.pdf_path`, bucket `reports` | Preview do PDF |

## 10. Dúvidas em aberto (confirmar com o técnico)

- **D1 — Km ida/volta:** são distâncias (somar) ou leituras do odômetro (volta − ida)? O rascunho assume distâncias.
- **D2 — Numeração offline (Fase 3):** reservar um bloco de números por aparelho ou numerar só ao sincronizar?
- **D3 — Valor da hora/km:** o PDF deve mostrar valores em R$ ou só horas e km?
- **D4 — Logo:** existe arquivo da logo da Triunfo em boa resolução?
