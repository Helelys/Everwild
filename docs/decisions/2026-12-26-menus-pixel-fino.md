# Menus em pixel fino (2026-12-26)

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Peças | 59 PNGs em `art/ui/fine/`, feitos por `art_src/scenery/ui_pieces.mjs` | Molduras, quadrinhos, botões, abas, barras e símbolos saem do mesmo código e das mesmas madeiras | Mudar o estilo dos menus |
| Desenho | `FineBox` (StyleBox próprio, 9 cortes a meia escala) | O `StyleBoxTexture` só desenha 1:1, e a arte tem o dobro do detalhe | O Godot ganhar escala no `StyleBoxTexture` |
| Memória | `FineBox.texture()` guarda cada imagem aberta | O `RenderingServer` só guarda o RID: sem referência a imagem some e a peça sai branca | — |
| Nitidez | Material `sharp_icon` com filtro linear nas peças e símbolos | Pixels iguais em 1080p (escala 3 da tela, 1,5 da arte) | Mudar a resolução base |
| Botão desligado | Texto em `TEXT_DIM` | O cinza antigo quase não se lia na madeira escura | — |

## Fora desta etapa
- Placas da batalha e tela inicial continuam com a arte antiga.

## Conferência
- `tools/validate_stage66.gd` e `tools/capture_menus.gd -- <prefixo>`.
- Foto: `production/qa/evidence/2026-12-26-menus-1.png`.
