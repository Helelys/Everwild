class_name CaveFloor
extends RegionBase
## Um andar da caverna (2026-12-21). A regiao "cave" e' uma cena so': cada
## entrada (RegionManager chama prepare_entry antes de posicionar o jogador)
## sorteia um andar novo com CaveLayout para GameState.get_cave_floor().
##
## Monta: chao e rocha macica (Ground e Walls, TileMapLayers com colisao na
## rocha), as pecas de parede e as pedras em Entities (Y-sort), a escada de
## chegada (volta a' entrada) e a de subida (trancada ate' achar a chave).
## Quebrar a pedra marcada com KEY_META solta a chave (main.gd chama
## reveal_key).

## O jogador desceu pela escada de chegada (volta a' entrada da caverna).
signal leave_requested
## O jogador subiu pela escada destrancada (proximo andar).
signal climb_requested
## O jogador subiu a escada do ultimo andar: chega ao topo (o vulcao).
signal summit_requested
## Aviso para a HUD (texto com marcadores de PlayerProfile.fmt).
signal message(text: String)

const GROUP: StringName = &"cave_floors"
const CONFIG := preload("res://assets/data/cave.tres")
const ROCK_SCENE := preload("res://scenes/world/props/rock.tscn")
const KEY_META: StringName = &"cave_key"
## Lumon dormindo numa pedra: {"id", "level"} (main.gd acorda ele na primeira
## picaretada).
const SLEEPER_META: StringName = &"cave_sleeper"
const ARRIVE_SPAWN: StringName = &"default"
const PLAYER_GROUP: StringName = &"player"
const SOLID_TILE := Vector2i(4, 0)
const FLOOR_VARIANTS := 4
## Quanto (px de arte) a fresta da emenda comeca abaixo do alto da parede.
const SEAM_TOP := 14.0
const LOCKED_TEXT := "A escada está trancada. Alguma pedra deste andar guarda a chave."
const KEY_TEXT := "Você achou a chave! A escada para cima foi destrancada."

var config: CaveConfig = CONFIG
var _layout: Dictionary = {}
var _up: CaveStairs
var _down: CaveStairs
var _key_found := false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group(GROUP)
	_rng.randomize()


## Antes de cada entrada: sorteia o andar atual (nunca o mesmo duas vezes).
func prepare_entry(_spawn_id: StringName) -> void:
	build(GameState.get_cave_floor(), _rng.randi())


## Monta o andar `floor_number` com a semente dada (os testes fixam a semente).
func build(floor_number: int, seed_value: int) -> void:
	floor_number = CaveRules.clamp_floor(floor_number, config)
	_layout = CaveLayout.generate(floor_number, seed_value, config)
	_key_found = false
	_clear()
	_paint_tiles()
	(get_node(^"Paint") as CaveGround).show_layout(_layout, config)
	var entities := get_entities()
	for wall: Dictionary in _layout["walls"]:
		entities.add_child(_wall_sprite(wall))
	var index := 0
	for spec: Dictionary in _layout["rocks"]:
		index += 1
		entities.add_child(_rock(spec, index))
	_down = CaveStairs.new()
	_down.name = "StairsDown"
	_down.position = _layout["down"]
	_down.setup(CaveStairs.DOWN, false)
	_down.used.connect(_on_stairs_used)
	entities.add_child(_down)
	_up = CaveStairs.new()
	_up.name = "StairsUp"
	_up.position = _layout["exit"] + Vector2(0, 1)
	_up.setup(CaveStairs.UP, true)
	_up.used.connect(_on_stairs_used)
	entities.add_child(_up)
	var marker := get_node(^"Spawns/default") as Marker2D
	marker.position = _layout["spawn"]
	marker.rotation = -PI * 0.5


func get_floor() -> int:
	return int(_layout.get("floor", 0))


func get_layout() -> Dictionary:
	return _layout


func get_up_stairs() -> CaveStairs:
	return _up


func get_down_stairs() -> CaveStairs:
	return _down


func has_key() -> bool:
	return _key_found


## Pedra que guarda a chave (ou null se ja' foi quebrada).
## Pedras com um Lumon dormindo (ainda nao acordado); `id` vazio = todos.
func get_sleeper_rocks(id: StringName = &"") -> Array[WorldRock]:
	var out: Array[WorldRock] = []
	for child in get_entities().get_children():
		if child is WorldRock and child.has_meta(SLEEPER_META) and not child.is_queued_for_deletion():
			if id == &"" or StringName(child.get_meta(SLEEPER_META)["id"]) == id:
				out.append(child)
	return out


func get_rokthar_rocks() -> Array[WorldRock]:
	return get_sleeper_rocks(MonsterCatalog.ROKTHAR_ID)


func get_key_rock() -> WorldRock:
	for child in get_entities().get_children():
		if child is WorldRock and child.has_meta(KEY_META) and not child.is_queued_for_deletion():
			return child as WorldRock
	return null


## A pedra da chave quebrou: a chave pula em `at`.
func reveal_key(at: Vector2) -> CaveKey:
	var key := CaveKey.new()
	key.name = "Key"
	key.position = at
	key.collected.connect(_on_key_collected)
	get_entities().add_child(key)
	return key


func _on_key_collected() -> void:
	_key_found = true
	if _up != null:
		_up.locked = false
	message.emit(KEY_TEXT)


func _on_stairs_used(stairs: CaveStairs) -> void:
	if stairs.direction == CaveStairs.DOWN:
		leave_requested.emit()
	elif stairs.locked:
		message.emit(LOCKED_TEXT)
	elif CaveRules.is_top(get_floor(), config):
		summit_requested.emit()
	else:
		climb_requested.emit()


# -------------------------------------------------------------- montagem

func _clear() -> void:
	var entities := get_entities()
	for child in entities.get_children():
		if child.is_in_group(PLAYER_GROUP):
			continue
		entities.remove_child(child)
		child.queue_free()
	(get_node(^"Ground") as TileMapLayer).clear()
	(get_node(^"Walls") as TileMapLayer).clear()


func _paint_tiles() -> void:
	var ground := get_node(^"Ground") as TileMapLayer
	var walls := get_node(^"Walls") as TileMapLayer
	var size: Vector2i = _layout["size"]
	var rng := RandomNumberGenerator.new()
	rng.seed = int(_layout["seed"]) + 1
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, 0, Vector2i(rng.randi_range(0, FLOOR_VARIANTS - 1), 0))
			if not CaveLayout.is_open(_layout, cell):
				walls.set_cell(cell, 0, SOLID_TILE)
	walls.update_internals()


## Peca de parede em pixel fino: as medidas do sorteio sao as da peca antiga, e
## o desenho novo tem o dobro de pixels. Cada lado tem o proprio desenho, para a
## luz vir sempre da esquerda e a pedra sumir para dentro da rocha.
func _wall_sprite(wall: Dictionary) -> Sprite2D:
	var texture := load(FineNature.cave_wall(wall["piece"], _wall_side(wall))) as Texture2D
	var size := Vector2((wall["region"] as Rect2i).size) / FineSprite.SCALE
	var whole := size.x >= texture.get_width()
	# Peca cortada: a ponta esquerda e a direita do desenho, para as duas
	# beiradas terminarem em pedra, e nao num corte reto.
	var left := size.x if whole else floorf(size.x * 0.5)
	var sprite := _wall_part(texture, Rect2(0, 0, left, size.y))
	sprite.scale = FineSprite.SCALE
	sprite.position = wall["pos"]
	if not whole:
		var rest := size.x - left
		var end := _wall_part(texture, Rect2(texture.get_width() - rest, 0, rest, size.y))
		end.position.x = left
		sprite.add_child(end)
		# A emenda vira uma fresta escura entre duas pedras.
		var gap := _wall_part(CaveGround.ROCK, Rect2(0, 0, 1, size.y - SEAM_TOP))
		gap.position.x = left
		sprite.add_child(gap)
	return sprite


func _wall_part(texture: Texture2D, region: Rect2) -> Sprite2D:
	var part := Sprite2D.new()
	part.texture = texture
	part.centered = false
	part.region_enabled = true
	part.region_rect = region
	part.offset = Vector2(0, -region.size.y)
	return part


## Lado do chao em que a peca fica: "right" (pilar da direita), "south" (paredao
## de baixo, na frente do jogador), "tip" (ponta de pedra que avanca no chao) ou
## "" (de cima e da esquerda).
func _wall_side(wall: Dictionary) -> String:
	var region: Rect2i = wall["region"]
	if String(wall["piece"]) in CaveLayout.PILLARS:
		# O alto do pilar passa da rocha e aparece sobre o chao: pedra inteira.
		var top := (wall["pos"] as Vector2) + Vector2(region.size.x * 0.5, 4.0 - region.size.y)
		if CaveLayout.is_open(_layout, CaveLayout.cell_of(top)):
			return "tip"
		return "right" if bool(wall["flip"]) else ""
	var below := CaveLayout.cell_of((wall["pos"] as Vector2) + Vector2(region.size.x * 0.5, 0.0))
	return "" if CaveLayout.is_open(_layout, below) else "south"


func _rock(spec: Dictionary, index: int) -> WorldRock:
	var rock := ROCK_SCENE.instantiate() as WorldRock
	var ore := StringName(spec["ore"])
	rock.name = ("Ore_%d" if ore != &"" else "Stone_%d") % index
	rock.row = int(spec["row"])
	rock.col = int(spec["col"])
	if ore != &"":
		rock.ore = ore
		rock.variant = int(spec["variant"])
	rock.position = spec["pos"]
	if bool(spec.get("key", false)):
		rock.set_meta(KEY_META, true)
	if StringName(spec.get("sleeper", &"")) != &"":
		rock.set_meta(SLEEPER_META, {"id": StringName(spec["sleeper"]), "level": int(spec["level"])})
	return rock
