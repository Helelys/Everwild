# Cavernas refeitas do zero (2026-12-28)

Pedido: "a geração procedural tá toda defeituosa, analise como é no Stardew
Valley e refaça tudo do 0". Troca o gerador de `2026-12-21-cavernas.md`; as
regras do jogo de lá (50 andares subindo, chave, elevador, minérios, Lumons)
continuam valendo.

## O que se aprendeu

As minas de Stardew Valley não são escavadas por sorteio: a forma dos andares é
desenhada à mão e reaproveitada, e o que muda é o recheio (pedras, minério em
grupos, monstros). Daqui só veio a ideia; as plantas são todas nossas.

## Decisões

| Decisão | Escolha | Recusado e por quê | Rever quando |
|---|---|---|---|
| Forma | 17 plantas próprias em `CaveBlueprints`, espelhadas, com pilares e curvas sorteados | Passeio aleatório (o antigo), autômato celular e BSP: não têm intenção de sala e criam frestas e tocos | faltar variedade: é só somar plantas |
| Repetição | A planta do andar anterior nunca sai em seguida | Sorteio livre | — |
| Contorno | Cada curva só fica se a forma em volta continuar boa (chão ≥ 3 casas, rocha ≥ 3 de altura) | Consertar depois de pronto | — |
| Paredes | Pilha de pedras inteiras, altas e pontudas, em ardósia arroxeada, como escamas (`CaveWalls`, `rim.png`), no estilo das imagens que o usuário mandou; desenho próprio | Peças cortadas e empilhadas (emendas e tocos); textura contínua com fila de pedras (1ª versão do dia, guardada em `art_src/paredes_antigas/`) | — |
| Pedras | Montes de uma cor só, rochedos perto das paredes, caminho principal só com pedra de 1 golpe | Espalhar por igual | — |
| Minério | 2 ou 3 veios, na metade do andar mais longe da chegada | Solto pelo andar | mineração fácil ou difícil demais |
| Clima | Cor da rocha por bloco: terra, verde, roxo e cinza no fim | Uma cor só | — |

Números em `assets/data/cave.tres` (`CaveConfig`). A Gruta das Marés usa
as mesmas pedras (`CaveRim`, que segue a camada Walls da cena); as peças antigas e a
cena anterior estão em `art_src/paredes_antigas/`.

## Provas

`tools/validate_stage86.gd`: 408 andares (cada planta, nos dois lados) sem chão
preso, passagem estreita, parede fina ou saída ruim. Também as etapas 28, 49 e 60.
Fotos em `production/qa/evidence/caverna_nova_*.png`.
`tools/capture_cave_map.gd` fotografa andares inteiros.

## Em aberto

- Andar calmo com baú a cada 10 andares, como ideia para depois.
