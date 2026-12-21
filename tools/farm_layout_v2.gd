extends RefCounted
## Fazenda V2 (2026-12-19): cara de "fazendinha". A borda do mapa deixa de ser
## uma muralha de arvores e vira uma parede alta de terra (camada "Cliffs",
## tools/cliff_art.gd, com colisao). O miolo ganha bosques densos a oeste e ao
## sul, clareiras abertas ao redor da casa, da roca e das trilhas, e arvores
## soltas no resto - pensando no corte de arvores que vem depois.
##
## Aplicado sobre a cena ja' gerada (demo_world.tscn) por
## tools/rebuild_farm_v2.gd. Mantem: tamanho 60x42, Cabin, FarmingField (os 12
## lotes), SellBox, ExitToForest, Player e os Spawns; e as duas props de
## referencia dos testes (pedra em 16,20 e arvore em 36,20). Tudo o mais em
## Entities (arvores, arbustos, pedras) e o Decor sao refeitos com RNG de seed
## fixa, entao rodar de novo da' o mesmo mapa.

const CliffArt := preload("res://tools/cliff_art.gd")
const GrassOverlay := preload("res://tools/grass_overlay.gd")
const TILE := 16
const SIZE := Vector2i(60, 42)
const SEED := 20261219

const TREE_SCENE := "res://scenes/world/props/tree.tscn"
const TREE_BIG_SCENE := "res://scenes/world/props/tree_big.tscn"
const PINE_SCENE := "res://scenes/world/props/pine.tscn"
const BUSH_SCENE := "res://scenes/world/props/bush.tscn"
const ROCK_SCENE := "res://scenes/world/props/rock.tscn"

## Parede de terra: linhas 0..4 em cima (plato + face de 4 tiles), colunas
## 0..1 e 58..59 dos lados, linhas 40..41 embaixo. Passagem leste para a
## porteira da floresta nas linhas 20..23 da coluna 58.
const TOP_ROWS := 5
const EXIT_GAP_ROWS := Vector2i(20, 23)
## Passagem no paredao de baixo (colunas) para a floresta, ao sul da roca.
const SOUTH_GAP_COLS := Vector2i(30, 33)
## Porteiras: a leste a cidade (2026-12-20), ao sul a floresta.
## Saidas de borda (2026-12-20): faixas invisiveis coladas na borda do mapa,
## no meio de cada passagem (leste: linhas 20..23; sul: colunas 30..33).
const TOWN_GATE := Vector2(952, 352)
const TOWN_GATE_TRIGGER := Vector2(16, 64)
const FOREST_GATE := Vector2(512, 664)
const FOREST_GATE_TRIGGER := Vector2(64, 16)
const FROM_TOWN_SPAWN := Vector2(872, 344)
const FROM_FOREST_SPAWN := Vector2(512, 616)
const GATE_SCENE := "res://scenes/world/region_exit.tscn"

## Trilhas de terra (em tiles).
const PATHS: Array[Rect2i] = [
	Rect2i(6, 21, 54, 2),     # trilha principal leste-oeste ate a borda leste (cidade)
	Rect2i(23, 9, 2, 12),     # da porta da casa ate a trilha principal
	Rect2i(20, 11, 8, 2),     # quintal na frente da casa
	Rect2i(31, 23, 2, 6),     # descida ate a roca
	Rect2i(31, 29, 2, 13),    # da roca ate a passagem da floresta (sul)
]
## Areas sem arvores (alem das trilhas): casa, roca + caixa de vendas,
## clareira da porteira, ponto inicial e as props de referencia dos testes.
const CLEAR_RECTS: Array[Rect2i] = [
	Rect2i(18, 3, 12, 10),    # casa e quintal
	Rect2i(29, 23, 13, 7),    # roca (33..36 x 25..27); a caixa de vendas fica em (28,8), na area da casa
	Rect2i(51, 18, 7, 8),     # porteira da cidade e spawn from_town
	Rect2i(27, 33, 10, 7),    # porteira da floresta (sul) e spawn from_forest
	Rect2i(21, 17, 9, 8),     # clareira do spawn default (25,22)
	Rect2i(14, 19, 5, 5),     # pedra de referencia (16,20) e acesso por baixo
	Rect2i(34, 19, 5, 5),     # arvore de referencia (36,20) e acesso por baixo
]
const REFERENCE_PROPS := {"Rock_": Vector2i(16, 20), "Tree_": Vector2i(36, 20)}
const KEEP := [&"Player", &"Cabin", &"SellBox", &"ExitToTown", &"ExitToForest"]

# Atlas do chao (ver generate_resources.gd / cabin_layout.gd).
const GRASS_VARIANTS := 4
const DIRT_CENTER_COLUMN := 4
const DIRT_CORNER_COLUMN := 8
const DIRT_EDGE_ROW := 1
const DECOR: Array[Vector2i] = [Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2),
	Vector2i(4, 2), Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2)]


static func apply(root: Node2D) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var entities := root.get_node("Entities") as Node2D
	var ground := root.get_node("Ground") as TileMapLayer
	var decor := root.get_node("Decor") as TileMapLayer

	_place_gates(root, entities)

	# 1) Props antigas saem (menos as de referencia e os objetos fixos).
	var kept_refs := {}
	for child in entities.get_children():
		if KEEP.has(child.name):
			continue
		var keep := false
		for prefix: String in REFERENCE_PROPS:
			var cell: Vector2i = REFERENCE_PROPS[prefix]
			if String(child.name).begins_with(prefix) and not kept_refs.has(prefix) \
					and (child as Node2D).position.distance_to(Vector2(cell * TILE) + Vector2(8, 12)) < 9.0:
				keep = true
				kept_refs[prefix] = true
		if not keep:
			entities.remove_child(child)
			child.free()

	# 2) Chao: grama + trilhas novas.
	var path := {}
	for r: Rect2i in PATHS:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				path[Vector2i(x, y)] = true
	for y in SIZE.y:
		for x in SIZE.x:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, 0, _dirt_coords(cell, path) if path.has(cell) else Vector2i(_hash(cell) % GRASS_VARIANTS, 0))

	# 3) Parede de terra.
	var cliffs := root.get_node_or_null("Cliffs") as TileMapLayer
	if cliffs == null:
		cliffs = TileMapLayer.new()
		cliffs.name = "Cliffs"
		root.add_child(cliffs)
		root.move_child(cliffs, decor.get_index() + 1)
		cliffs.owner = root
	cliffs.clear()
	cliffs.tile_set = load(CliffArt.TILESET_PATH)
	var wall := _paint_cliffs(cliffs)

	# 4) Ocupacao: parede, trilhas (+1 de folga), areas livres, objetos fixos.
	var blocked := {}
	for cell: Vector2i in wall:
		blocked[cell] = true
	for cell: Vector2i in path:
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				blocked[cell + Vector2i(dx, dy)] = true
	for r: Rect2i in CLEAR_RECTS:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				blocked[Vector2i(x, y)] = true
	# a linha logo abaixo da face de cima fica livre (a copa nao cobre a parede)
	for x in SIZE.x:
		blocked[Vector2i(x, TOP_ROWS)] = true

	# 5) Bosques e arvores soltas.
	var trees := {}
	var counts := {"Tree": 0, "TreeBig": 0, "Pine": 0, "Bush": 0, "Rock": 0}
	var scenes := {"Tree": load(TREE_SCENE), "TreeBig": load(TREE_BIG_SCENE), "Pine": load(PINE_SCENE),
		"Bush": load(BUSH_SCENE), "Rock": load(ROCK_SCENE)}
	for y in range(TOP_ROWS + 1, SIZE.y - 2):
		for x in range(2, SIZE.x - 2):
			var cell := Vector2i(x, y)
			if blocked.has(cell):
				continue
			var roll: float = rng.randf()
			var density: float = _density(cell)
			if roll < density and _free_around(trees, cell, 1):
				var kind: String = "Tree"
				var k: float = rng.randf()
				if cell.x < 20 or cell.y > 31:
					kind = "Pine" if k < 0.45 else ("TreeBig" if k < 0.6 else "Tree")
				else:
					kind = "TreeBig" if k < 0.2 else "Tree"
				if kind == "TreeBig" and not _free_around(trees, cell, 2):
					kind = "Tree"
				trees[cell] = true
				_add_prop(entities, root, scenes[kind], kind, counts, cell, rng, 12)
			elif roll < density + 0.025 and _free_around(trees, cell, 1):
				var small: String = "Bush" if rng.randf() < 0.6 else "Rock"
				trees[cell] = true
				_add_prop(entities, root, scenes[small], small, counts, cell, rng, 12 if small == "Bush" else 13)

	# 5b) Pedras para quebrar (2026-12-20): espalhadas na grama aberta.
	scatter_stones(entities, root, trees)
	# 5c) Poco da fazenda (2026-12-20): enche o regador, ao lado da casa.
	place_well(entities, root, trees)
	# 5d) Tamanho e cor de cada pedra (2026-12-21).
	assign_rocks(entities)

	# 6) Decor (flores, capim baixo, pedrinhas) so' na grama livre.
	decor.clear()
	for y in range(TOP_ROWS + 1, SIZE.y - 2):
		for x in range(2, SIZE.x - 2):
			var cell := Vector2i(x, y)
			if path.has(cell) or trees.has(cell) or _in_rects(cell, [CLEAR_RECTS[1], CLEAR_RECTS[0]]):
				continue
			var chance: float = 0.12 if _near_path(cell, path) else 0.05
			if rng.randf() < chance:
				decor.set_cell(cell, 0, DECOR[rng.randi_range(0, DECOR.size() - 1)])
	# 7) Grama V3: chao de terra + o PNG da grama por cima (tools/grass_overlay.gd;
	#    o PNG vem de tools/generate_grass_overlay.gd -- art).
	GrassOverlay.apply(root, SIZE, path, SEED, GrassOverlay.FARM_PNG)
	return counts


## Mais denso a oeste e ao sul (bosques), medio no nordeste, ralo no centro.
static func _density(cell: Vector2i) -> float:
	if cell.x < 18:
		return 0.30
	if cell.y > 31:
		return 0.26
	if cell.x > 40 and cell.y < 17:
		return 0.18
	return 0.06


static func _paint_cliffs(cliffs: TileMapLayer) -> Dictionary:
	var wall := {}
	var face_mid: Array[int] = [CliffArt.Tile.FACE_MID_A, CliffArt.Tile.FACE_MID_B, CliffArt.Tile.FACE_MID_C]
	for x in SIZE.x:
		_put(cliffs, wall, Vector2i(x, 0), CliffArt.Tile.PLATEAU if x % 3 else CliffArt.Tile.PLATEAU_B)
		_put(cliffs, wall, Vector2i(x, 1), CliffArt.Tile.FACE_TOP)
		_put(cliffs, wall, Vector2i(x, 2), face_mid[_hash(Vector2i(x, 2)) % 3])
		_put(cliffs, wall, Vector2i(x, 3), face_mid[_hash(Vector2i(x, 3)) % 3])
		_put(cliffs, wall, Vector2i(x, 4), CliffArt.Tile.FACE_BOT)
		_put(cliffs, wall, Vector2i(x, SIZE.y - 1), CliffArt.Tile.PLATEAU if x % 4 else CliffArt.Tile.PLATEAU_B)
	for y in range(TOP_ROWS, SIZE.y - 2):
		_put(cliffs, wall, Vector2i(0, y), CliffArt.Tile.PLATEAU)
		_put(cliffs, wall, Vector2i(1, y), CliffArt.Tile.SIDE_L)
		if y >= EXIT_GAP_ROWS.x and y <= EXIT_GAP_ROWS.y:
			# Passagem aberta ate a borda (saida de borda para a cidade).
			cliffs.erase_cell(Vector2i(SIZE.x - 1, y))
			wall.erase(Vector2i(SIZE.x - 1, y))
			continue
		_put(cliffs, wall, Vector2i(SIZE.x - 1, y), CliffArt.Tile.PLATEAU)
		var right: int = CliffArt.Tile.SIDE_R
		if y == EXIT_GAP_ROWS.x - 1:
			right = CliffArt.Tile.SIDE_R_END
		elif y == EXIT_GAP_ROWS.y + 1:
			right = CliffArt.Tile.SIDE_R_START
		_put(cliffs, wall, Vector2i(SIZE.x - 2, y), right)
	var bottom := SIZE.y - 2
	_put(cliffs, wall, Vector2i(0, bottom), CliffArt.Tile.PLATEAU)
	_put(cliffs, wall, Vector2i(1, bottom), CliffArt.Tile.CORNER_BL)
	for x in range(2, SIZE.x - 2):
		if x >= SOUTH_GAP_COLS.x and x <= SOUTH_GAP_COLS.y:
			cliffs.erase_cell(Vector2i(x, SIZE.y - 1))
			wall.erase(Vector2i(x, SIZE.y - 1))
			continue
		# Pontas da passagem do sul: os cantos de baixo, como fim de parede.
		var tile: int = CliffArt.Tile.BOTTOM_LIP
		if x == SOUTH_GAP_COLS.x - 1:
			tile = CliffArt.Tile.CORNER_BR
		elif x == SOUTH_GAP_COLS.y + 1:
			tile = CliffArt.Tile.CORNER_BL
		_put(cliffs, wall, Vector2i(x, bottom), tile)
	_put(cliffs, wall, Vector2i(SIZE.x - 2, bottom), CliffArt.Tile.CORNER_BR)
	_put(cliffs, wall, Vector2i(SIZE.x - 1, bottom), CliffArt.Tile.PLATEAU)
	return wall


## Porteira leste (cidade) e porteira sul (floresta), com os pontos de chegada.
static func _place_gates(root: Node2D, entities: Node2D) -> void:
	var east := entities.get_node_or_null(^"ExitToTown") as Node2D
	if east == null:
		east = entities.get_node_or_null(^"ExitToForest") as Node2D
		if east != null and east.position.distance_to(TOWN_GATE) > 1.0:
			east = null
	if east == null:
		east = (load(GATE_SCENE) as PackedScene).instantiate() as Node2D
		entities.add_child(east)
		east.owner = root
	east.name = "ExitToTown"
	east.position = TOWN_GATE
	east.set("target_region", &"town")
	east.set("target_spawn", &"from_farm")
	east.set("walk_through", true)
	east.set("trigger_size", TOWN_GATE_TRIGGER)
	var south := entities.get_node_or_null(^"ExitToForest") as Node2D
	if south == null:
		south = (load(GATE_SCENE) as PackedScene).instantiate() as Node2D
		south.name = "ExitToForest"
		entities.add_child(south)
		south.owner = root
	south.position = FOREST_GATE
	south.set("target_region", &"forest")
	south.set("target_spawn", &"from_farm")
	south.set("walk_through", true)
	south.set("trigger_size", FOREST_GATE_TRIGGER)
	var spawns := root.get_node("Spawns") as Node2D
	_spawn(root, spawns, &"from_town", FROM_TOWN_SPAWN, PI)
	_spawn(root, spawns, &"from_forest", FROM_FOREST_SPAWN, -PI * 0.5)


static func _spawn(root: Node2D, spawns: Node2D, id: StringName, pos: Vector2, facing: float) -> void:
	var marker := spawns.get_node_or_null(NodePath(String(id))) as Marker2D
	if marker == null:
		marker = Marker2D.new()
		marker.name = String(id)
		spawns.add_child(marker)
		marker.owner = root
	marker.position = pos
	marker.rotation = facing


static func _put(cliffs: TileMapLayer, wall: Dictionary, cell: Vector2i, tile: int) -> void:
	cliffs.set_cell(cell, 0, CliffArt.coords(tile))
	wall[cell] = true


## Pedras quebraveis (2026-12-20): STONE_COUNT pedras "Stone_NNN" em grama
## aberta, longe das trilhas, das clareiras e de outras props. `taken` sao as
## celulas ja' ocupadas; as pedras novas entram nele. Seed fixa (STONE_SEED).
const STONE_COUNT := 26
const STONE_SEED := 20261220
static func scatter_stones(entities: Node2D, root: Node2D, taken: Dictionary) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = STONE_SEED
	var scene: PackedScene = load(ROCK_SCENE)
	var path := {}
	for r: Rect2i in PATHS:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				path[Vector2i(x, y)] = true
	var counts := {"Stone": 0}
	var tries := 0
	while int(counts["Stone"]) < STONE_COUNT and tries < 4000:
		tries += 1
		var cell := Vector2i(rng.randi_range(3, SIZE.x - 4), rng.randi_range(TOP_ROWS + 2, SIZE.y - 4))
		if _in_rects(cell, CLEAR_RECTS) or not _free_around(taken, cell, 1) or not _free_around(path, cell, 1):
			continue
		taken[cell] = true
		_add_prop(entities, root, scene, "Stone", counts, cell, rng, 13)
	return int(counts["Stone"])


static func _add_prop(entities: Node2D, root: Node2D, scene: PackedScene, kind: String, counts: Dictionary,
		cell: Vector2i, rng: RandomNumberGenerator, base_y: int) -> void:
	var prop := scene.instantiate() as Node2D
	counts[kind] = int(counts[kind]) + 1
	prop.name = "%s_%03d" % [kind, counts[kind]]
	prop.position = Vector2(cell.x * TILE + 8 + rng.randi_range(-3, 3), cell.y * TILE + base_y + rng.randi_range(-2, 2))
	if rng.randf() < 0.5:
		prop.scale = Vector2(-1, 1)
	entities.add_child(prop)
	prop.owner = root


static func _free_around(taken: Dictionary, cell: Vector2i, radius: int) -> bool:
	for dy in range(-radius, radius + 1):
		for dx in range(-radius, radius + 1):
			if taken.has(cell + Vector2i(dx, dy)):
				return false
	return true


static func _near_path(cell: Vector2i, path: Dictionary) -> bool:
	for d: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		if path.has(cell + d):
			return true
	return false


static func _in_rects(cell: Vector2i, rects: Array) -> bool:
	for r: Rect2i in rects:
		if r.has_point(cell):
			return true
	return false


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
	return Vector2i(DIRT_CENTER_COLUMN + _hash(cell) % 4, 0)


static func _hash(cell: Vector2i) -> int:
	var value: int = cell.x * 73856093 ^ cell.y * 19349663
	return absi(value ^ (value >> 7))


## Poco da fazenda (2026-12-20): o regador enche nele. Fica perto da casa, na
## primeira celula livre (com folga em volta) da lista de candidatas.
const WELL_SCENE := "res://scenes/town/well.tscn"
const WELL_CANDIDATES: Array[Vector2i] = [Vector2i(20, 10), Vector2i(19, 11), Vector2i(21, 12),
	Vector2i(31, 11), Vector2i(32, 12), Vector2i(18, 13), Vector2i(33, 14)]
static func place_well(entities: Node2D, root: Node2D, taken: Dictionary) -> Vector2i:
	if entities.get_node_or_null("Well") != null:
		return Vector2i(-1, -1)
	for cell in WELL_CANDIDATES:
		var free := true
		for dy in range(-2, 2):
			for dx in range(-2, 3):
				if taken.has(cell + Vector2i(dx, dy)):
					free = false
		if not free:
			continue
		var well := (load(WELL_SCENE) as PackedScene).instantiate() as Node2D
		well.name = "Well"
		well.position = Vector2(cell * 16) + Vector2(8, 14)
		entities.add_child(well)
		well.owner = root
		for dy in range(-1, 1):
			for dx in range(-1, 2):
				taken[cell + Vector2i(dx, dy)] = true
		return cell
	push_warning("place_well: nenhuma celula livre perto da casa.")
	return Vector2i(-1, -1)


## Escolhe o tamanho e a cor das pedras da fazenda (tools/rock_layout.gd). A
## pedra de referencia dos testes (REFERENCE_PROPS) fica pequena.
const RockLayout := preload("res://tools/rock_layout.gd")
static func assign_rocks(entities: Node2D) -> Dictionary:
	var blocked := RockLayout.cells_of(PATHS)
	blocked.merge(RockLayout.cells_of(CLEAR_RECTS))
	var fixed := {}
	var cell: Vector2i = REFERENCE_PROPS["Rock_"]
	var reference := Vector2(cell * TILE) + Vector2(8, 13)
	for child in entities.get_children():
		if child is WorldRock and (child as Node2D).position.distance_to(reference) < 8.0:
			fixed[String(child.name)] = 2
	return RockLayout.assign(entities, RockLayout.FARM_QUOTA, RockLayout.FARM_SEED, blocked, fixed)
