# Floresta em pixel fino: decisões

Segunda região refeita, com as mesmas regras da fazenda (`2026-12-26-fazenda-pixel-fino.md`).

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Chão | Pinturas do tamanho do mapa: terra, grama e mato alto, em `art/forest/`, escala 0,5 | Trilhas no mesmo lugar e som do passo lendo a grama, como na fazenda | O mapa mudar de formato: rodar `forest_ground.mjs` de novo |
| Musgo e folhas secas | Pintados na própria grama, nas células já guardadas no `GrassOverlay` | Mesmos lugares de antes, com borda irregular | |
| Mato alto | Pintado nas células de `GrassEncounters.patch_cells` | O que se vê é onde os Lumons aparecem. A franja na frente dos pés também ficou fina nas regiões com `fine_art` | |
| Enfeites | Samambaias, cogumelos, flores e gravetos pintados na grama; a camada `Decor` fica oculta | Igual às flores da fazenda | |
| Buracos de terra | Os menores que uma casa e meia foram fechados | Pareciam defeito no gramado | |
| Lago | `pond.mjs` ganhou o lugar como opção; mesma margem, água mais escura | Colisão e pesca não mudam. O lago da fazenda saiu idêntico | |
| Plantas, sombras das copas, altares e página | `FineNature`, em `art/farm/` | Servem a todas as regiões refeitas; os altares de pedra e de fogo já estão prontos | |
| Sítio do Tião | A cena aponta direto para `art/forest/` | Só existe na floresta | |

## Fontes
- `art_src/scenery/`: `forest_ground.mjs`, `forest_props.mjs`, `pond.mjs`; comum às próximas regiões: `ground.mjs`.
- Fotos no jogo: `tools/capture_forest_fine.gd`; teste: `tools/validate_stage55.gd`.

## Em aberto
- O chão não muda com a estação (as árvores mudam).
- Os Lumons do cercado e do mato seguem com a arte antiga.
- A arte antiga da floresta ficou no projeto: o teste compara as trilhas com ela.
