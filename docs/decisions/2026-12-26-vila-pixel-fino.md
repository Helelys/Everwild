# Vila em pixel fino: decisões

Terceira região refeita, só a parte de fora, com as regras da fazenda (`2026-12-26-fazenda-pixel-fino.md`).

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Chão e paredão | Pinturas do tamanho do mapa em `art/town/`, escala 0,5; `Cliffs` antigo oculto, só como colisão | Igual à fazenda; `farm_ground.mjs` e `farm_cliffs.mjs` ganharam o lugar como opção | As ruas mudarem: rodar de novo |
| Ruas | Só há terra perto de `road_rects`; manchas soltas foram fechadas | Pareciam defeito no gramado | |
| Praça | `plaza_floor.png` no mesmo lugar e tamanho, com a roda de pedra em volta da fonte | O som do passo lê essa pintura | |
| Prédios | Mesmos tamanhos, portas e placas; o nome continua sendo texto da cena | Colisão, portas e tradução não mudam | |
| Fonte | A cena aponta para `art/town/fountain.png`, 5 quadros | `dress_props` só troca `Sprite2D`, e a fonte é animada | |
| Projetos da vila | `VillageYard` veste as peças quando a região tem `fine_art` | O píer é da praia, que ainda não foi refeita | A praia for refeita |

## Fontes
- `art_src/scenery/`: `farm_ground.mjs`, `farm_cliffs.mjs`, `plaza.mjs`, `town_houses.mjs`, `town_props.mjs`.
- Fotos no jogo: `tools/capture_town_fine.gd`; teste: `tools/validate_stage56.gd`.

## Em aberto
- Os interiores dos prédios da vila e a sala da estufa seguem com a arte antiga.
- Desempenho: medido com outro jogo aberto (cerca de 10 ms por quadro na praça, com picos). Com e sem o chão novo, no mesmo teste, a diferença foi menor que 1 ms. Medir de novo com a máquina livre.
