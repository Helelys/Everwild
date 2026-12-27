# Vulcão em pixel fino — decisões

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Mapa | As peças novas têm o dobro de pixels e a silhueta das antigas (`art/volcano/`) | Colisões da lava, capim e pontos de pedra não mudam | as peças mudarem de lugar |
| Lava | Quadros desenhados (6 por peça, volta fechada). Rejeitado: shader, que borraria a grade do pixel e mudaria a cara da arte | O nó continua `AnimatedSprite2D`, com as mesmas luzes | a memória das texturas pesar |
| Montes | Pedras facetadas com veios de lava; par `_b` para os que eram espelhados | A luz vem sempre da esquerda | — |
| Crista | Um nono monte (`Ridge_09`) no canto direito | A crista acabava antes do fim do mapa | — |
| Capim | Cinzento, nas mesmas células de encontro; as pontas perto da lava ficam em brasa | — | — |
| Chão | Uma imagem de 2048 × 1280 com rachaduras que saem da lava, cinza e pedrisco | Sem quadradinhos repetidos | — |

`tools/generate_volcano.gd` gera a cena **antiga**: rodar de novo desfaz esta versão.
A arte nova sai de `art_src/scenery/volcano.mjs`.

## Verificação

- `tools/validate_stage61.gd`; fotos de `tools/capture_volcano_fine.gd` em
  `production/qa/evidence/2026-12-26-vulcao-*.png`.
- Sem limite de quadros, na máquina de desenvolvimento: 321 a 326 FPS.

## Em aberto

- Gruta das marés e cenário das batalhas ainda usam a arte antiga.
- O altar é o mesmo de todas as regiões e tem tufos verdes no pé, também no vulcão.
