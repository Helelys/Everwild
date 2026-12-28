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

## Chance de cada pilar opcional da planta existir (CaveBlueprints, letra "o").
@export_range(0.0, 1.0) var pillar_chance: float = 0.6
## Reentrancias nas paredes: tentativas por casa do mapa e comprimento (casas).
@export var bend_density: float = 0.35
@export var bend_length: Vector2i = Vector2i(3, 7)
## Chance de arredondar cada canto, uma por passada (mais passadas = mais curvo).
@export var corner_chances: PackedFloat32Array = PackedFloat32Array([0.85, 0.45])

## Pedras por celula de chao aberto: do andar vazio ao cheio (sorteado).
@export var density_range: Vector2 = Vector2(0.045, 0.075)
## Pedras comuns por monte, raio do monte (casas) e chance de cair solta.
@export var pile_size: int = 6
@export var pile_radius: int = 4
@export_range(0.0, 1.0) var loose_chance: float = 0.2
## Veios por andar e raio de cada um (casas).
@export var vein_range: Vector2i = Vector2i(2, 3)
@export var vein_radius: int = 4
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

## Nivel dos Lumons da caverna (2026-12-24): nenhum fica fora desta faixa.
@export var wild_levels: Vector2i = Vector2i(11, 20)

## Rokthar disfarcado de pedra (2026-12-21): do andar 1 ate' este, cada andar
## tem de rokthar_min a rokthar_max pedras comuns que sao um Rokthar dormindo.
@export var rokthar_until: int = 20
@export var rokthar_min: int = 1
@export var rokthar_max: int = 2
## Nivel do Rokthar no andar 1 e no andar rokthar_until (entre eles, em linha
## reta), com rokthar_level_spread para mais ou para menos.
@export var rokthar_level_bottom: int = 11
@export var rokthar_level_top: int = 15
@export var rokthar_level_spread: int = 1
## Draknid (2026-12-21): so' nos andares altos, de draknid_from ao topo, de
## draknid_min a draknid_max por andar; nivel de draknid_level_bottom (no
## andar draknid_from) ate' draknid_level_top (no topo).
@export var draknid_from: int = 31
@export var draknid_min: int = 1
@export var draknid_max: int = 2
@export var draknid_level_bottom: int = 17
@export var draknid_level_top: int = 20
## Veydrak (2026-12-21): raro, em qualquer andar; chance de um por andar.
## Nivel do andar 1 ate' o ultimo em linha reta (mesmo spread do Rokthar).
@export_range(0.0, 1.0) var veydrak_chance: float = 0.12
## De noite, chance de a pedra acordar como a versao Dark do Lumon que dormia
## nela (so' quem tem uma, ver DarkForms).
@export_range(0.0, 1.0) var dark_chance: float = 0.3
@export var veydrak_level_bottom: int = 11
@export var veydrak_level_top: int = 20

## Cor da rocha e do chao em cada bloco de minerio, e a dos andares finais.
@export var block_tints: PackedColorArray = PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])

## Cor da segunda pedra de cada bloco (CaveLayout.STONES), junto da cinza.
@export var block_stones: Array[StringName] = [&"earth", &"blue", &"lilac", &"blue"]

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
