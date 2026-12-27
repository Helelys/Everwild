# Placas da batalha e tela inicial em pixel fino (2026-12-27)

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Placas da batalha | Peças do `FineBox` (`BattleHudArt.Plate` e `Ring`) | Mesma madeira e latão dos menus; o chanfro desenhado linha a linha era pixel grosso | Mudar o estilo dos menus |
| Comandos | Tábuas com símbolo, no lugar do texto solto | Mostra o que é botão, e o clique tem área visível | Entrar um quinto comando |
| Tela inicial | Camadas de 1280x720 mostradas pela metade (`art_src/scenery/title.mjs`) | Mantém a composição e o movimento que já existiam, com o dobro do detalhe | Mudar a resolução base |
| Medidas compartilhadas | O chão segue `title_layout.gd`; cachoeira, rubi e lanterna seguem `menu_backdrop.gd` | Os Lumons pisam na grama desenhada | — |
| Arte antiga | `assets/ui/title/` e os dois geradores saíram | Sem uso; estão no histórico do Git | — |

## Fora desta etapa
- Os Lumons (na batalha, nos retratos e na tela inicial) ainda têm a arte antiga.

## Conferência
- `tools/validate_stage67.gd`, `tools/capture_battle_ui.gd` e `tools/capture_title.gd`.
