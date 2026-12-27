class_name VolcanoRegion
extends RegionBase
## Topo da montanha: o vulcao (2026-12-22). A cena e' gerada por
## tools/generate_volcano.gd (terra preta, grama cinzenta, lava, cratera, cinzas).
##
## Monta ao entrar: a escada que desce para o ultimo andar da caverna e as
## pedras vulcanicas (pedra comum, cobre e obsidianita), sorteadas de novo a
## cada dia entre os pontos livres que o gerador guardou em rock_spots.

## O jogador usou a escada de volta (desce para o ultimo andar da caverna).
signal leave_requested

const GROUP: StringName = &"volcano_regions"
const ROCK_SCENE := preload("res://scenes/world/props/rock.tscn")

## Pontos onde pode nascer pedra (px, pe' da pedra).
@export var rock_spots: PackedVector2Array = PackedVector2Array()
## Posicao da escada de descida (px).
@export var stairs_position: Vector2 = Vector2.ZERO
## Pedras por dia: comuns e de minerio.
@export var stone_count: int = 10
@export var ore_count: int = 8
## Minerios do vulcao.
@export var ores: Array[StringName] = [OreCatalog.COPPER, OreCatalog.OBSIDIAN]
## Pesos das linhas das pedras comuns (WorldRock.row 1..5) e das variantes das
## pedras de minerio (1..6: pequena, media, grande, gigante).
@export var stone_row_weights: PackedFloat32Array = PackedFloat32Array([0.15, 0.35, 0.3, 0.15, 0.05])
@export var ore_variant_weights: PackedFloat32Array = PackedFloat32Array([0.14, 0.14, 0.16, 0.16, 0.22, 0.18])

var _stairs: CaveStairs
var _rocks_day := -1


func _ready() -> void:
	super()
	add_to_group(GROUP)
	_stairs = CaveStairs.new()
	_stairs.name = "StairsDown"
	_stairs.position = stairs_position
	_stairs.setup(CaveStairs.DOWN, false)
	_stairs.used.connect(func(_s: CaveStairs) -> void: leave_requested.emit())
	get_entities().add_child(_stairs)


func get_stairs() -> CaveStairs:
	return _stairs


## Sorteia as pedras do dia `day` (so' uma vez por dia: quebrar e voltar no
## mesmo dia nao traz as pedras de volta).
func refresh_rocks(day: int) -> void:
	if day == _rocks_day:
		return
	_rocks_day = day
	for rock in get_rocks():
		rock.get_parent().remove_child(rock)
		rock.queue_free()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([region_id, day])
	var spots := Array(rock_spots)
	for i in range(spots.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap: Variant = spots[i]
		spots[i] = spots[j]
		spots[j] = swap
	var total := mini(spots.size(), stone_count + ore_count)
	for i in total:
		var rock := ROCK_SCENE.instantiate() as WorldRock
		if i < ore_count:
			var variant := _weighted(rng, ore_variant_weights) + 1
			rock.ore = ores[rng.randi_range(0, ores.size() - 1)]
			rock.variant = variant
			rock.row = CaveRules.row_for_variant(variant)
			rock.name = "Ore_%02d" % (i + 1)
		else:
			rock.row = _weighted(rng, stone_row_weights) + 1
			rock.col = rng.randi_range(1, WorldRock.ROW_COUNTS[rock.row - 1])
			rock.name = "Stone_%02d" % (i + 1)
		rock.position = spots[i]
		get_entities().add_child(rock)


## Pedras vulcanicas ainda inteiras.
func get_rocks() -> Array[WorldRock]:
	var out: Array[WorldRock] = []
	for child in get_entities().get_children():
		if child is WorldRock and not child.is_queued_for_deletion():
			out.append(child)
	return out


static func _weighted(rng: RandomNumberGenerator, weights: PackedFloat32Array) -> int:
	var total := 0.0
	for w in weights:
		total += w
	var roll := rng.randf() * total
	for i in weights.size():
		roll -= weights[i]
		if roll <= 0.0:
			return i
	return weights.size() - 1
