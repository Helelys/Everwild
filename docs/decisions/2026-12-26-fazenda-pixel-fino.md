# Fazenda em pixel fino: decisões

Primeira área do cenário refeita. O usuário aprova o estilo aqui antes do resto.

| Decisão | Escolha | Por quê | Rever quando |
|---|---|---|---|
| Chão | Duas pinturas do tamanho do mapa (terra e grama), em escala 0,5, sobre a camada `Ground` | O `Ground` segue como dado (tamanho do mapa, câmera) e o som do passo continua lendo a grama. Rejeitado: tileset novo de 32 px, que repete o desenho e mudaria o tamanho da grade | O mapa mudar de formato: rodar `farm_ground.mjs` de novo |
| Contorno das trilhas | Lido da grama antiga | Nada muda de lugar para quem joga | |
| Flores | Pintadas na grama, nas células da camada `Decor`, que fica oculta | Mesmos lugares, com o detalhe novo | |
| Natureza | `FineNature` troca só a imagem de árvores, pinheiros, arbustos, pedras e da árvore de pedra, quando a região tem `fine_art` e o desenho existe em `art/farm/` | Uma região de cada vez; colisão, pé e regras não mudam. Rejeitado: trocar os PNGs antigos (mudaria todas as áreas de uma vez) e cenas novas só da fazenda (duplicaria as regras de corte e quebra) | Todas as regiões estiverem refeitas |
| Objetos espelhados no mapa | O desenho não espelha; árvores e pinheiros têm uma segunda versão (`_b`) | A luz vem sempre da esquerda | |
| Construções | Casa (3 níveis), poço e caixa de venda pelo `FineNature`; o totem usa sempre o desenho novo, porque só existe na fazenda | Mesmos tamanhos, colisões e porta; a cidade segue com o poço antigo | A cidade for refeita |
| Paredão | Uma pintura do tamanho do mapa (`CliffsOverlay`); a camada `Cliffs` fica oculta e continua dando a colisão | Igual ao chão: o mapa como dado, a arte por cima. Rejeitado: trocar o atlas do tileset, que mudaria o tamanho dos tiles | O mapa mudar de formato: rodar `farm_cliffs.mjs` de novo |
| Lago | Mesma margem do antigo, 5 quadros | Colisão e lugar de pescar não mudam | |

## Plantas, muda, adubo e irrigadores
- As 12 culturas têm folhas de 3 quadros de 40x56 (semente, crescendo, madura), em escala 0,5. A planta pode passar um pouco dos lados do canteiro; o pé fica na beirada de baixo.
- Antes, 11 culturas usavam o mesmo broto. Agora cada uma tem o seu, para reconhecer o plantio antes de amadurecer.
- O campo ordena os canteiros por fileira (`FarmingField.add_plot`), para um canteiro arado depois não tapar a planta de baixo.
- `PlaceableCatalog.FINE_ART` guarda só o desenho do chão. O ícone da mochila continua o antigo, porque a interface será refeita à parte.

## Árvores das estações
- Mesmas espécies do `TreeCatalog`: carvalho e salgueiro no verão, bordo no outono, árvore de geada no inverno.
- O outono e o inverno têm uma espécie só. Para o mapa não ficar igual, o segundo desenho (`_b`, das árvores espelhadas) tem outra cor: bordo dourado e geada mais clara.
- O chão, os arbustos e os pinheiros não mudam com a estação.

## Galinheiro, celeiro e interior da casa
- Prédios e obras em `art/farm/ranch/`; salas em `art/farm/rooms/`; móveis fixos em `art/farm/home/`; móveis de arrumar em `art/farm/furniture/`; baús em `art/farm/chests/`.
- As cenas do galinheiro e do celeiro apontam direto para a arte nova (só são usadas ali). A casa usa `fine_art` na região, porque o fogão, a estante e outros móveis também aparecem nas casas da cidade, que seguem antigas.
- As três salas de noite da casa ficam em `art/night_rooms/`, onde o `NightRooms` já procura pelo nome; `generate_night_rooms.gd` não as gera mais.
- Posições, colisões e lugares dos produtos não mudaram.

## Móveis da loja e bancadas
- Os 34 móveis antigos foram refeitos e a loja ganhou 18: 8 armários, 8 mesas (com o criado-mudo e a escrivaninha), abajur de pé e vaso alto. São 52, todos em `art/farm/furniture/`.
- `FurnitureCatalog` usa só a arte fina. Os novos dizem quantas casas ocupam em `cells`; os antigos seguem a regra do tipo.
- Os móveis novos são só de enfeite: armário não guarda itens (isso é dos baús) e mesa não recebe objetos em cima.
- A vitrine da Lena mostra a arte fina e tem quatro atalhos: Camas, Cadeiras, Armários e Mesas.
- Ícones da mochila: ver `2026-12-26-icones-pixel-fino.md`.
- As 5 bancadas de trabalho ficam em `art/farm/benches/`, com a mesma colisão de antes.

## Minérios, mira e mapa
- As 18 pedras de minério (`art/farm/ores/`) trocam pela mesma regra das outras pedras (`FineNature`); a colisão segue a pedra antiga.
- A mira do canteiro mede 18 px do mundo, para abraçar a casa de 16. A estufa usa a mesma.
- As fotos do mapa guardam 2 pixels por pixel da tela (`DENSITY` em `generate_world_map.gd`), em todas as regiões.

## Fontes
- Minérios e mira: `ores.mjs`.
- Móveis da loja: `beds.mjs`, `seats.mjs`, `storage.mjs` e `workbenches.mjs`; comum: `furniture_parts.mjs`.
- Construções, salas e móveis: `ranch_houses.mjs`, `rooms.mjs` e `furniture.mjs`, em `art_src/scenery/`.
- `art_src/scenery/`: `farm_ground.mjs`, `plots.mjs`, `trees.mjs`, `nature.mjs`, `heart_tree.mjs`, `houses.mjs`, `yard_props.mjs`, `pond.mjs`, `farm_cliffs.mjs`, `crops.mjs`, `farm_tools.mjs`; comuns: `foliage.mjs`, `rocks.mjs`, `house_parts.mjs`, `tela.mjs`
- Fotos no jogo: `tools/capture_farm_fine.gd`; teste: `tools/validate_stage54.gd`

## Em aberto
- Ícones da mochila (colheitas, sementes, irrigadores): antigos até a etapa da interface.
- A loja da Lena, a taverna e as casas da cidade já mostram os móveis novos em salas ainda antigas.
- Haxe e Terrabell seguem com a arte antiga até a etapa dos Lumons.
- A arte antiga do galinheiro, do celeiro e das salas da casa ficou no projeto, sem uso.
- Floresta: refeita em seguida, ver `2026-12-26-floresta-pixel-fino.md`.
- A caverna ainda usa as pedras de minério antigas; as novas já estão prontas nos 6 tamanhos.
- O mapa da tecla M é uma foto: rodar `generate_world_map.gd -- <região>` depois de refazer cada região.
- O canteiro novo também aparece na estufa, que usa a mesma cena.
