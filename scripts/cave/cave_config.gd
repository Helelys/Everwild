class_name CaveConfig
extends Resource
## Numeros da caverna (2026-12-21), em assets/data/cave.tres. Regras em
## CaveRules; montagem dos andares em CaveLayout.

## Andares da caverna (o ultimo e' o topo da montanha).
@export var floors: int = 50
## Paradas do elevador: o andar 1 e cada multiplo deste numero ja' visitado.
@export var elevator_step: int = 5
## Andares por mineral: cobre, esmeraldite e obsidianita, um bloco cada.
@export var block_size: int = 15
## Dentro do bloco: ate' aqui so' pedra; ate' `small_until` pequenas e medias
## do mineral; dai' ate' o fim do bloco tambem grandes e gigantes.
@export var stone_only_until: int = 5
@export var small_until: int = 9

## Tamanho do andar em celulas (sorteado; sempre par).
@export var min_size: Vector2i = Vector2i(44, 30)
@export var max_size: Vector2i = Vector2i(56, 38)
## Fracao do miolo do mapa que o caminho aberto ocupa.
@export_range(0.2, 0.8) var open_ratio: float = 0.46

## Pedras por celula de chao aberto.
@export var rock_density: float = 0.05
## Peso de cada linha de pedra comum (1 = pedrinha ... 5 = rochedo gigante).
@export var stone_row_weights: PackedFloat32Array = PackedFloat32Array([0.24, 0.32, 0.24, 0.13, 0.07])
## Pedras de minerio por andar (quando o andar tem minerio).
@export var ore_min: int = 5
@export var ore_max: int = 9
## Peso de cada pedra de minerio (1-2 pequenas, 3-4 medias, 5 grande, 6
## gigante) nos andares com grandes e gigantes.
@export var ore_variant_weights: PackedFloat32Array = PackedFloat32Array([0.12, 0.12, 0.13, 0.13, 0.27, 0.23])
## Celulas livres em volta da chegada e da saida.
@export var clear_radius: int = 3

## Luz do mundo no andar 1 (bem escuro) e no ultimo (quase dia, no topo).
## Os valores ficam no .tres.
@export var tint_bottom: Color = Color.BLACK
@export var tint_top: Color = Color.WHITE
## Halo de luz em volta do jogador.
@export var light_radius: float = 96.0
@export var light_energy: float = 1.0
@export var light_color: Color = Color.WHITE
## Duracao (s) do escurecer/clarear entre andares.
@export var fade_time: float = 0.35
