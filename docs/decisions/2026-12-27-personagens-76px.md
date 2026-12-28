# Personagens de 76 px — decisões

Substitui a parte de personagens de `2026-12-26-pixel-fino-e-retratos.md`. O estilo
em si está em `.claude/rules/estilo-personagens.md`.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Tamanho no mundo | 38 px (76 px de arte, escala 0,5) | Dois pixels finos por pixel do mundo, como o resto do cenário; a 0,4 os pixels saem desiguais | o zoom da câmera mudar |
| Entrada no jogo | Protagonista e 15 moradores juntos | Misturar as duas alturas ficaria estranho | — |
| Quadros | Andar 64x88, golpes 144x152, pés a 41 px do centro | Cabem coque, chapéus e o arco das ferramentas | uma ferramenta maior entrar |
| Cores do protagonista | 5 tons por opção, 140 tokens `HERO_*` na paleta, 20 trocas no shader | A troca é exata; o novo estilo precisa de 5 tons. Uma tabela sem nomes foi recusada: a auditoria exige um token por cor | mais opções de cor |
| Portas | Paredes 24 a 28 px de arte mais altas; telhado, base, colisão e ponto da porta iguais | Alargar o prédio mudaria ruas e colisões; aumentar a imagem inteira deixaria pixels desiguais | — |
| "E", balões e linha de pesca | Subiram para a altura nova | Ficavam em cima do rosto | — |
| Camas | Três casas de comprimento (eram duas), solteiro ainda com uma de largura; camas fixas das casas e do hospital também maiores | Tinham 27 px para personagens de 38. Duas casas de largura tomariam espaço demais na cabana | o tamanho dos personagens mudar |
| Camas em jogos salvos | Versão 2 do arquivo; ao carregar um antigo, `FurniturePlacer.refit_beds` estica a cama e, se bater em algo, leva para o lugar livre mais perto (ou para a mochila) | Sem isso a cama ficaria por cima de outros móveis ou fora da grade | — |
| Retratos de diálogo | Refeitos depois, ver `2026-12-27-retratos-pixel-art.md` | Combinar com os personagens novos | — |

## Onde está

- Arte: `art_src/characters/novo/`. Quadros: `tools/generate_fine_characters.gd`.
- Fachadas: `E` em `art_src/scenery/town_houses.mjs`, `houses.mjs` e `ranch_houses.mjs`.
- Camas: `art_src/scenery/beds.mjs` (loja) e `town_furniture.mjs` (casas e hospital).
- Para voltar atrás: `art_src/personagens_antigos/`, `art_src/construcoes_antigas/` e
  `art_src/camas_antigas/`.

## Aberto

- Lumons e cenário no estilo novo.
