# Lumons antes de encolher

- `sylvanin/`: a Sylvanin em pixel fino com 200 px de altura no quadro (2026-12-27). Ficou maior que os outros
  Lumons na batalha; a atual tem 75% do tamanho.

Para voltar: copie os PNG e `.tres` para `art/sylvanin/`, `poses/` para `art_src/pxl/out_sylvanin/sprites/`,
`sylvanin.mjs` para `art_src/lumons/` e `sylvanin_ref.px.js` para `art_src/pxl/`. Em `scripts/combat/battle_scene.gd`,
o foco do retrato era `Vector2i(54, 52)`. Depois rode `godot --headless --path . --import`.
