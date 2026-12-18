# Telas do Triunfo OS: Console Slate

Protótipo das telas do app no estilo escolhido, a Proposta 4 "Console Slate".

- **Canvas ao vivo (Claude Design):** https://claude.ai/artifact/Cs7gGMGFvFMRqQrDhSbK9J
- **Cópia dos arquivos do canvas:** `canvas/`. É a versão `1797596873-c70e`, de 18/12/2026.
- **PDF das propostas iniciais:** `../Triunfo-OS-propostas-para-Railson.pdf`

## Telas (`canvas/P4*.dc.html`)

Elas seguem a ordem do fluxo:

1. Início
2. Etapas da OS:
   - Etapa 1: cliente e máquina
   - Etapa 2: diagnóstico
   - Etapa 3: serviço e peças
   - Etapa 4: deslocamento e horas
   - Etapa 5: revisão e assinaturas
3. Modal de assinatura
4. PDF (tela do celular e folha A4)
5. Lista de OS
6. Radar
7. Clientes
8. Cliente
9. Máquina

`Main`, `P1`, `P2`, `P3` e `P5` são as propostas descartadas, que ficam na página "Arquivo" do canvas.

## Decisões de visual

- **Tokens:**
  - Fundo `#131726`, superfície `#1E2438`, acento `#10B981`.
  - Fonte Manrope.
  - Texto com no mínimo 14 px, toque com no mínimo 48 px.
- **Telas fluidas:** de 360 a 480 px de largura.
- **Menu inferior:** é um dock flutuante de vidro, com o "+" (Nova OS) no centro.
  - Estilo "Sóbrio": o "+" é cinza-ardósia com o ícone verde, e a aba ativa fica branca com um tracinho verde.
  - **Sem neon:** sem brilho e sem verde vivo em botões grandes.
- **Cards:** têm um leve volume (gradiente sutil e uma linha de luz no topo). A situação aparece num filete de 3 px por dentro do card.
- **Pendente:**
  - O `docs/DESIGN_BRIEF.md` ainda diz "sem sombras, sem glassmorphism". Falta decidir se o brief passa a aceitar o vidro e a sombra leve.
  - O card "Frota dos clientes" no Início confundiu na revisão: ele soma as máquinas de todos os clientes. Falta decidir se fica, muda ou sai.

## Como ver

Abra o link do canvas. Os arquivos `.dc.html` só rodam dentro do Claude Design.
