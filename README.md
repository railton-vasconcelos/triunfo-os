# Triunfo OS

PWA para aposentar o talão de papel da **Triunfo Manutenção Empilhadeira - ME.**

O técnico preenche o Relatório de Visita Técnica (Ordem de Serviço) no celular, colhe as assinaturas diretamente na tela e envia um PDF A4 limpo pelo WhatsApp.

## Estado Atual

Fase de **especificação funcional, modelagem de dados e protótipos de tela** (`Console Slate`).

## Estrutura

```text
├── SPEC.md                    # Especificação funcional completa
├── docs/
│   ├── DATABASE_SCHEMA.sql    # Esquema relacional do banco
│   └── DESIGN_BRIEF.md        # Direção visual e requisitos de UX
├── design/                    # Protótipos HTML das telas
└── CLAUDE.md                  # Contexto técnico do projeto
```

## Perfis Previstos

- **`tecnico`** — Cria e finaliza OS em campo, cadastra cliente/máquina na hora.
- **`admin`** — Gestão completa, correção de OS finalizada, numeração e usuários.
- **Cliente (sem login)** — Assina na tela do técnico e recebe o PDF da visita.

## Licença

Proprietário — todos os direitos reservados. Consulte o arquivo [LICENSE](LICENSE).
