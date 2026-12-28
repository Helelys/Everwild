# Retratos de diálogo em pixel art: decisões

Substitui os retratos pintados de `2026-12-26-pixel-fino-e-retratos.md`. Aprovado pelo usuário em 2026-12-27.

| Decisão | Escolha | Motivo e alternativa rejeitada | Rever quando |
|---|---|---|---|
| Estilo | Pixel art, com as cores e a luz dos personagens de 76 px | Retrato e personagem parecem a mesma pessoa. Rejeitado: manter a pintura, que destoava do resto | o estilo dos personagens mudar |
| Tamanho | 120x144, um pixel de arte por pixel da interface | O pixel do retrato fica do tamanho do pixel do personagem no mundo. Rejeitado: 240x288, mais fino que o personagem | a caixa de diálogo mudar de tamanho |
| Filtro | `TEXTURE_FILTER_NEAREST`, sem mipmaps | Pixels nítidos. A suavização só servia para reduzir a pintura | — |
| Como desenhar | Partes comuns em `pessoa.mjs` (rosto, corpo, barba, chapéu) e uma receita por morador em `todos.mjs` | Rosto, luz e fundo iguais em todos. Rejeitado: um arquivo solto por pessoa | — |

## Onde está

- Fontes: `art_src/portraits/novo/` (`anselmo.mjs` é o modelo aprovado).
- Gerar: `node art_src/portraits/novo/todos.mjs art/portraits` e `node art_src/portraits/novo/anselmo.mjs art/portraits/anselmo.png`.
- Pinturas antigas e como voltar: `art_src/retratos_antigos/`. A volta também pede o filtro e os mipmaps antigos.

## Em aberto

- Retrato do protagonista e expressões (bravo, contente).
