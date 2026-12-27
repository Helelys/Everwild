# Ícones da mochila em pixel fino — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Tamanho | 32x32, mostrados em 16x16 | O dobro do detalhe, como no resto do jogo, sem mexer no tamanho das telas | — |
| Onde ficam | `art/icons/<item>.png`, um por item; `ItemData.icon_path()` monta o caminho | Um lugar só. Rejeitado: o caminho escrito em cada catálogo, como antes | — |
| Nitidez | `ItemIcon.dress()` com o shader `sharp_icon` | Em 1080p cada pixel de arte vale 1,5 pixel da tela; com o filtro comum uns saíam mais largos que outros | as telas mudarem de escala |
| Móveis, baús, bancadas, irrigadores, totem e caminhos | Reduzidos da arte do mapa | O ícone é igual ao objeto | a arte do mapa mudar: rodar `icons.mjs` de novo |
| Prata e ouro | O ícone da colheita ou do peixe com uma estrela | A quantidade fica no outro canto | — |
| Item no chão | 16 px (antes 12) | Mantém o pixel do mesmo tamanho que o resto do mapa | — |

A arte sai de `art_src/scenery/icons.mjs` (peças em `icon_parts.mjs`), depois de móveis, baús, bancadas e irrigadores.
Substitui `furniture_icons.mjs` e `tools/generate_quality_icons.gd`.

## Verificação

- `tools/validate_stage65.gd`; fotos de `tools/capture_icons.gd` em `production/qa/evidence/2026-12-26-icones-1.png`.

## Em aberto

- Molduras, abas, moeda, rubi e troféu continuam com a arte antiga (visual dos menus). Lumons também.
