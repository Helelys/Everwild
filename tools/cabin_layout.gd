extends RefCounted
## Coloca a cabana no topo da fazenda (demo_world.tscn) e monta o interior.
##
## Usado por tools/generate_cabin.gd (na cena ja' gerada) e por
## tools/generate_resources.gd (ao gerar a fazenda do zero), sempre como passo
## final: tira props e decoracoes da area da casa, abre um caminho de terra da
## porta ate a trilha de cima, poe a cabana e o ponto de entrada "from_cabin".
## Nao usa o RNG do gerador, entao o resto do mapa nao muda.

const TILE := 16
const CABIN_SCENE_PATH := "res://scenes/world/props/cabin.tscn"
const INTERIOR_SCENE_PATH := "res://scenes/world/regions/cabin_interior.tscn"

# --- Fazenda ---
## Base da cabana (meio da porta), entre as celulas 23 e 24, linha 9.
const CABIN_BASE := Vector2(384, 144)
## Area livre ao redor da casa (sem arvores, pedras ou decoracoes).
const CABIN_CLEAR_RECT := Rect2i(20, 3, 8, 9)
## Caminho de terra da porta ate a trilha superior (linha 12).
const CABIN_PATH_RECT := Rect2i(23, 9, 2, 3)
const FROM_CABIN_SPAWN := Vector2(384, 160)
const FROM_CABIN_FACING := PI * 0.5      # saindo da casa, olhando para baixo
const FARM_REGION := &"farm"
const FROM_CABIN_SPAWN_ID := &"from_cabin"

# Atlas do chao da fazenda (ver generate_resources.gd).
const GRASS_VARIANTS := 4
const DIRT_CENTER_COLUMN := 4
const DIRT_CORNER_COLUMN := 8
const DIRT_EDGE_ROW := 1

# --- Interior ---
const CABIN_REGION := &"cabin"
const FROM_FARM_SPAWN_ID := &"from_farm"
const INTERIOR_SIZE := Vector2i(20, 12)
## Sala cabe na tela (320x180 com o zoom 2): piso em x 4..15, y 3..9 (12x7
## casas da grade); porta na linha 10. O desenho e' CabinArt.room().
const ROOM_RECT := Rect2i(3, 1, 14, 10)
## Sala de azulejos das casas da cidade (generate_town.gd, _paint_room): porta
## e colunas das janelas.
const DOOR_CELLS: Array[Vector2i] = [Vector2i(9, 10), Vector2i(10, 10)]
const WINDOW_COLUMNS: Array[int] = [6, 13]
const INTERIOR_SPAWN := Vector2(160, 152)
const INTERIOR_SPAWN_FACING := -PI * 0.5  # entrando, olhando para cima
const INTERIOR_EXIT := Vector2(160, 166)
## Faixa da porta de dentro: encostar nela (andando para baixo) sai da casa.
const INTERIOR_EXIT_TRIGGER := Vector2(28, 18)
const BED_POSITION := Vector2(72, 80)
const BED_PIECE := &"bed_blue_diamond"
## Cadeiras da mesa: [posicao, movel, direcao] (ver furniture_catalog.gd).
const CHAIRS: Array = [[Vector2(136, 112), &"chair_wood", 3], [Vector2(184, 112), &"chair_wood", 1]]
## Piso onde o jogador pode arrumar os moveis (furniture_placer.gd).
const FURNITURE_AREA := Rect2(64, 48, 192, 112)
const TABLE_POSITION := Vector2(160, 112)
## Onde o jogador acorda, ao lado da cama do comeco.
const WAKE_SPAWN := Vector2(90, 76)
const WAKE_FACING := PI * 0.5
## Bau de madeira com as ferramentas do comeco.
const CHEST_POSITION := Vector2(248, 64)
const CHEST_ITEM := &"chest_wood"
const CHEST_ITEMS := {&"axe": 1, &"pickaxe": 1, &"watering_can": 1, &"hoe": 1, &"sickle": 1}
## Itens em cima da mesa (um pouco a frente dela, para o desenho ficar por cima).
const PICKUP_POSITION := Vector2(160, 113)
## Enfeites fixos: [nome, cena, posicao].
const DECOR: Array = [["Stove", "res://scenes/town/cooking_stove.tscn", Vector2(112, 62)],
	["Bookcase", "res://scenes/town/home_bookcase.tscn", Vector2(208, 60)],
	["LumonComputer", "res://scenes/town/lumon_computer.tscn", Vector2(160, 60)],
	["PlantRight", "res://scenes/town/plant.tscn", Vector2(248, 157)]]


## Aplica a cabana na raiz da fazenda (DemoWorld). Idempotente.
static func apply_to_farm(root: Node2D) -> void:
	var entities := root.get_node("Entities") as Node2D
	var old := entities.get_node_or_null("Cabin")
	if old != null:
		entities.remove_child(old)
		old.free()
	# 1) Props dentro da area da casa saem.
	for child in entities.get_children():
		if child.name == &"Player":
			continue
		var cell := Vector2i((child as Node2D).position / TILE)
		if CABIN_CLEAR_RECT.has_point(cell):
			entities.remove_child(child)
			child.free()
	# 2) Decoracoes da area somem; caminho de terra ate a trilha.
	var decor := root.get_node("Decor") as TileMapLayer
	for y in range(CABIN_CLEAR_RECT.position.y, CABIN_CLEAR_RECT.end.y + 1):
		for x in range(CABIN_CLEAR_RECT.position.x, CABIN_CLEAR_RECT.end.x):
			decor.erase_cell(Vector2i(x, y))
	_paint_path(root.get_node("Ground") as TileMapLayer, CABIN_PATH_RECT)
	# 3) A cabana (com a porta para o interior).
	var cabin := (load(CABIN_SCENE_PATH) as PackedScene).instantiate() as Node2D
	cabin.name = "Cabin"
	cabin.position = CABIN_BASE
	entities.add_child(cabin)
	cabin.owner = root
	# 4) Ponto de entrada ao sair da casa.
	var spawns := root.get_node("Spawns")
	var marker := spawns.get_node_or_null(NodePath(String(FROM_CABIN_SPAWN_ID))) as Marker2D
	if marker == null:
		marker = Marker2D.new()
		marker.name = String(FROM_CABIN_SPAWN_ID)
		spawns.add_child(marker)
		marker.owner = root
	marker.position = FROM_CABIN_SPAWN
	marker.rotation = FROM_CABIN_FACING


## Pinta a terra nas celulas e recalcula as bordas (mesma regra do gerador).
static func _paint_path(ground: TileMapLayer, rect: Rect2i) -> void:
	var path := {}
	for cell in ground.get_used_cells():
		if _is_dirt_tile(ground.get_cell_atlas_coords(cell)):
			path[cell] = true
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			path[Vector2i(x, y)] = true
	for y in range(rect.position.y - 1, rect.end.y + 1):
		for x in range(rect.position.x - 1, rect.end.x + 1):
			var cell := Vector2i(x, y)
			if path.has(cell):
				ground.set_cell(cell, 0, _dirt_coords(cell, path))


static func _is_dirt_tile(coords: Vector2i) -> bool:
	if coords.y == DIRT_EDGE_ROW:
		return true
	return coords.y == 0 and coords.x >= DIRT_CENTER_COLUMN and coords.x < DIRT_CORNER_COLUMN + 4


static func _dirt_coords(cell: Vector2i, path: Dictionary) -> Vector2i:
	var mask := 0
	if path.has(cell + Vector2i.UP):
		mask |= 1
	if path.has(cell + Vector2i.RIGHT):
		mask |= 2
	if path.has(cell + Vector2i.DOWN):
		mask |= 4
	if path.has(cell + Vector2i.LEFT):
		mask |= 8
	if mask != 15:
		return Vector2i(mask, DIRT_EDGE_ROW)
	if not path.has(cell + Vector2i(-1, -1)):
		return Vector2i(DIRT_CORNER_COLUMN, 0)
	if not path.has(cell + Vector2i(1, -1)):
		return Vector2i(DIRT_CORNER_COLUMN + 1, 0)
	if not path.has(cell + Vector2i(1, 1)):
		return Vector2i(DIRT_CORNER_COLUMN + 2, 0)
	if not path.has(cell + Vector2i(-1, 1)):
		return Vector2i(DIRT_CORNER_COLUMN + 3, 0)
	return Vector2i(DIRT_CENTER_COLUMN + _cell_hash(cell) % 4, 0)


static func _cell_hash(cell: Vector2i) -> int:
	var value: int = cell.x * 73856093 ^ cell.y * 19349663
	return absi(value ^ (value >> 7))
