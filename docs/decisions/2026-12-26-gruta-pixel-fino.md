# Gruta das Marés em pixel fino — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Paredes | As peças da caverna nova, montadas direto na cena, com o mesmo pé e a mesma largura | A gruta é um mapa fixo; não precisa de script para montar | as peças da caverna mudarem de tamanho |
| Chão | Uma imagem do mapa todo (`grotto/ground.png`): areia molhada, conchas, algas e um caminho de lajes do barco ao pedestal | O caminho mostra para onde ir. Rejeitado: `CaveGround`, feito para andares sorteados | — |
| Água | Lago e canal com 6 quadros e o contorno antigo | As colisões não mudam | — |
| Luzes | `PointLight2D` no lago, na pérola e nos cristais, como na lava do vulcão | À noite a gruta ficava quase preta | houver um sistema de luz geral |
| Barco | O mesmo desenho do barco da praia | É o mesmo barco | — |

`tools/generate_grotto.gd` gera a cena **antiga**: rodar de novo desfaz esta versão.
A arte nova sai de `art_src/scenery/grotto.mjs` (rodar `cave.mjs` antes).

## Verificação

- `tools/validate_stage62.gd`; fotos de `tools/capture_grotto_fine.gd` em
  `production/qa/evidence/2026-12-26-gruta-1.png`.

## Em aberto

- A cidade da cena de abertura (`city.tscn`) e o cenário das batalhas ainda usam a arte antiga.
