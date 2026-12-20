extends SceneTree
## Gera a cidade a leste da fazenda em duas fases (as texturas precisam ser
## importadas entre elas):
##   godot --headless --path . --script res://tools/generate_town.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_town.gd -- scenes
## "art": PNGs de tools/town_art.gd (predios, moveis, pocao, moradores).
## "scenes": SpriteFrames dos moradores, cena base do morador, cenas dos
## predios e moveis, o mapa da cidade (town.tscn) e os 5 interiores.
##
## A cidade (48x34 tiles) tem a mesma parede de rocha da fazenda, com a
## passagem a oeste nas linhas 20..23 (de frente para a da fazenda). Na fileira
## de cima ficam a venda, o hospital e uma casa; na de baixo, duas casas e o
## poco da praca. Cada predio tem uma porta para o seu interior.

const TownArt := preload("res://tools/town_art.gd")
const CabinArt := preload("res://tools/cabin_art.gd")
const CabinLayout := preload("res://tools/cabin_layout.gd")
const CliffArt := preload("res://tools/cliff_art.gd")
const FarmLayout := preload("res://tools/farm_layout_v2.gd")
const GrassOverlay := preload("res://tools/grass_overlay.gd")
const Palette := preload("res://scripts/art/palette.gd")

const TILE := 16
const SIZE := Vector2i(48, 34)
const TOP_ROWS := 5
const WEST_GAP_ROWS := Vector2i(20, 23)
const SEED := 20261220

const ART_DIR := "res://assets/town/"
const NPC_DIR := "res://assets/characters/npc/"
const POTION_PNG := "res://assets/items/potion.png"
const PLAYER_SHEET := "res://assets/characters/player/player_sheet.png"
const PLAYER_FRAMES := "res://assets/characters/player/player_frames.tres"
const SCENE_DIR := "res://scenes/town/"
const NPC_SCENE := "res://scenes/characters/npc.tscn"
const TOWN_SCENE := "res://scenes/world/regions/town.tscn"
const GROUND_TILESET := "res://assets/environment/ground_tileset.tres"
const DOOR_SCENE := "res://scenes/world/door.tscn"
const GATE_SCENE := "res://scenes/world/region_exit.tscn"
const TREE_SCENE := "res://scenes/world/props/tree.tscn"
const TREE_BIG_SCENE := "res://scenes/world/props/tree_big.tscn"
const BUSH_SCENE := "res://scenes/world/props/bush.tscn"
const BED_SCENE := "res://scenes/world/props/bed.tscn"
const TABLE_SCENE := "res://scenes/world/props/table.tscn"
const RUG_PNG := "res://assets/objects/rug.png"
const CABIN_TILESET := "res://assets/environment/cabin_tileset.tres"

const NPC_SCRIPT := "res://scripts/npc/npc.gd"
const REGION_BASE_SCRIPT := "res://scripts/world/region_base.gd"

const TOWN_ID := &"town"
const FARM_ID := &"farm"

## Predios: id, arte, centro da base (px), deslocamento da porta, regiao do
## interior, ponto de saida na cidade, placa (texto, retangulo, cor).
const BUILDINGS: Array = [
	{"id": "Shop", "art": "shop", "base": Vector2(168, 224), "door_x": 25, "region": &"shop",
		"sign": ["VENDA", Rect2(8, -39, 38, 10)]},
	{"id": "Hospital", "art": "hospital", "base": Vector2(424, 224), "door_x": 0, "region": &"hospital",
		"sign": ["HOSPITAL", Rect2(-26, -64, 52, 11)]},
	{"id": "HouseA", "art": "house_a", "base": Vector2(632, 224), "door_x": 0, "region": &"house_a"},
	{"id": "HouseB", "art": "house_b", "base": Vector2(200, 480), "door_x": 0, "region": &"house_b"},
	# A antiga casa do Seu Bento virou o centro de pesquisa (2026-12-20); a
	# regiao continua sendo house_c.
	{"id": "HouseC", "art": "lab", "base": Vector2(600, 480), "door_x": 0, "region": &"house_c",
		"sign": ["PESQUISA", Rect2(-18, -39, 36, 10)]},
]

## Trilhas de terra (tiles): estrada leste-oeste, ramais ate as portas e a praca.
const PATHS: Array[Rect2i] = [
	Rect2i(0, 21, 44, 2),
	Rect2i(11, 14, 2, 7), Rect2i(25, 14, 2, 7), Rect2i(39, 14, 2, 7),
	Rect2i(12, 23, 2, 7), Rect2i(37, 23, 2, 7),
	Rect2i(20, 23, 8, 5),
]
const WELL_POSITION := Vector2(384, 424)
## Saida de borda oeste (2026-12-20): faixa invisivel colada na borda.
const GATE_POSITION := Vector2(8, 352)
const FROM_FARM_SPAWN := Vector2(88, 344)

## Arvores e arbustos soltos (px, pes no chao).
const TREES: Array = [
	["Tree", Vector2(40, 124)], ["TreeBig", Vector2(296, 132)], ["Tree", Vector2(536, 128)],
	["Tree", Vector2(712, 132)], ["Tree", Vector2(56, 476)], ["TreeBig", Vector2(312, 476)],
	["Tree", Vector2(712, 476)], ["Tree", Vector2(472, 412)], ["Bush", Vector2(264, 236)],
	["Bush", Vector2(584, 236)], ["Bush", Vector2(88, 236)], ["Bush", Vector2(456, 476)],
	["Bush", Vector2(272, 412)], ["Tree", Vector2(712, 300)],
]

## Moradores: id da folha, nome, regiao ("town" ou um interior), posicao,
## falas, servico e estoque.
const NPCS: Array = [
	{"id": &"lauro", "name": "Seu Lauro", "region": &"shop", "pos": Vector2(160, 76), "range": 46.0,
		"service": &"shop", "title": "Venda do Lauro", "stock": [&"carrot_seeds"],
		"lines": ["Bem-vindo a Venda do Lauro!", "Sementes fresquinhas, direto da roca. Plante, regue e colha!"]},
	{"id": &"clara", "name": "Enfermeira Clara", "region": &"hospital", "pos": Vector2(160, 76), "range": 46.0,
		"service": &"hospital", "title": "Hospital da Vila", "stock": [&"potion"],
		"lines": ["Ola! Aqui no hospital cuidamos do seu Lumon.",
			"A cura e' gratis. As pocoes ficam a venda para as suas viagens."]},
	{"id": &"rosa", "name": "Dona Rosa", "region": &"house_a", "pos": Vector2(216, 112),
		"lines": ["Bom dia! Eu cuido das flores da praca.",
			"Dizem que de noite aparecem Lumons diferentes na floresta..."]},
	{"id": &"tito", "name": "Tito", "region": &"house_b", "pos": Vector2(216, 112),
		"lines": ["Ei! Voce e' o novo fazendeiro?", "Leve sempre pocoes quando for para a floresta. Confia em mim!"]},
	# Pesquisadora: na primeira conversa entrega o Lumon inicial (servico
	# "research"); depois disso usa as falas de `lines_after`.
	{"id": &"iara", "name": "Professora Iara", "region": &"house_c", "pos": Vector2(160, 76), "range": 46.0,
		"service": &"research", "title": "Centro de Pesquisa", "stock": [],
		"lines": ["Ah, voce deve ser o novo fazendeiro! Eu sou a Professora Iara.",
			"Eu estudo os Lumons, as criaturas que vivem por aqui.",
			"Ninguem deve andar pelo capim alto sem um Lumon. Tenho quatro filhotes que precisam de um lar.",
			"Escolha um deles para ser o seu parceiro!"],
		"lines_after": ["Como vai o seu Lumon? Cuide bem dele!",
			"Lumons ficam mais fortes a cada batalha. Na floresta, ao sul da sua fazenda, voce encontra outros."]},
	{"id": &"lia", "name": "Lia", "region": &"town", "pos": Vector2(344, 424),
		"lines": ["A agua deste poco e' a mais fresca da regiao.",
			"A floresta fica ao sul da sua fazenda. Cuidado no capim alto!"]},
	{"id": &"joca", "name": "Seu Joca", "region": &"town", "pos": Vector2(680, 320),
		"lines": ["A venda e' a do telhado verde.", "E o hospital e' o de telhado rosa. Nao tem erro!"]},
]

var _failures := 0


func _initialize() -> void:
	var phase: String = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else ""
	match phase:
		"art":
			_build_art()
		"scenes":
			_build_npc_frames()
			_build_npc_scene()
			_build_props()
			_build_town()
			for building: Dictionary in BUILDINGS:
				_build_interior(building)
		_:
			push_error("Use -- art ou -- scenes")
			_failures += 1
	quit(1 if _failures > 0 else 0)


# ---------------------------------------------------------------- arte

func _build_art() -> void:
	_save_png(TownArt.shop(), ART_DIR + "shop.png")
	_save_png(TownArt.hospital(), ART_DIR + "hospital.png")
	for i in 3:
		_save_png(TownArt.house(i), ART_DIR + "house_%s.png" % ["a", "b", "c"][i])
	_save_png(TownArt.lab(), ART_DIR + "lab.png")
	_save_png(TownArt.well(), ART_DIR + "well.png")
	_save_png(TownArt.counter(false), ART_DIR + "counter_shop.png")
	_save_png(TownArt.counter(true), ART_DIR + "counter_hospital.png")
	for kind in ["seeds", "potions", "books"]:
		_save_png(TownArt.shelf(kind), ART_DIR + "shelf_%s.png" % kind)
	_save_png(TownArt.plant(), ART_DIR + "plant.png")
	_save_png(TownArt.potion_icon(), POTION_PNG)
	var sheet := Image.load_from_file(ProjectSettings.globalize_path(PLAYER_SHEET))
	for npc_id: StringName in TownArt.NPCS:
		_save_png(TownArt.npc_sheet(sheet, npc_id), NPC_DIR + "%s_sheet.png" % npc_id)


# ---------------------------------------------------------------- moradores

## SpriteFrames de cada morador: as animacoes do jogador com a folha trocada.
func _build_npc_frames() -> void:
	var base := load(PLAYER_FRAMES) as SpriteFrames
	for npc_id: StringName in TownArt.NPCS:
		var sheet := load(NPC_DIR + "%s_sheet.png" % npc_id) as Texture2D
		var frames := SpriteFrames.new()
		frames.remove_animation(&"default")
		for anim: StringName in base.get_animation_names():
			frames.add_animation(anim)
			frames.set_animation_speed(anim, base.get_animation_speed(anim))
			frames.set_animation_loop(anim, base.get_animation_loop(anim))
			for i in base.get_frame_count(anim):
				var src := base.get_frame_texture(anim, i) as AtlasTexture
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = src.region if src != null else Rect2()
				frames.add_frame(anim, atlas, base.get_frame_duration(anim, i))
		_save_resource(frames, NPC_DIR + "%s_frames.tres" % npc_id)


## Cena base: corpo com colisao nos pes, sprite animado e o "E" de conversa.
func _build_npc_scene() -> void:
	var root := StaticBody2D.new()
	root.name = "Npc"
	root.collision_mask = 0
	root.set_script(load(NPC_SCRIPT))
	var sprite := AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.offset = Vector2(0, -12)
	sprite.sprite_frames = load(NPC_DIR + "lauro_frames.tres")
	sprite.animation = &"idle_down"
	root.add_child(sprite)
	root.add_child(_rect_shape(Vector2(10, 6), Vector2(0, -3)))
	root.add_child(_prompt(-40.0))
	_own(root, root)
	_save_scene(root, NPC_SCENE)


func _add_npc(parent: Node, npc: Dictionary) -> Node2D:
	var node := (load(NPC_SCENE) as PackedScene).instantiate() as Node2D
	node.name = "Npc_%s" % String(npc.id).capitalize()
	node.position = npc.pos
	node.set("npc_name", npc.name)
	node.set("lines", PackedStringArray(npc.lines))
	node.set("talk_range", float(npc.get("range", 26.0)))
	if npc.has("service"):
		node.set("service", npc.service)
		node.set("service_title", npc.title)
		var stock: Array[StringName] = []
		for item: StringName in npc.stock:
			stock.append(item)
		node.set("stock", stock)
	if npc.has("lines_after"):
		node.set("lines_after", PackedStringArray(npc.lines_after))
	node.set("frames", load(NPC_DIR + "%s_frames.tres" % npc.id))
	parent.add_child(node)
	return node


# ---------------------------------------------------------------- predios e moveis

func _build_props() -> void:
	for building: Dictionary in BUILDINGS:
		var tex := load(ART_DIR + "%s.png" % building.art) as Texture2D
		var root := _prop(building.id, tex, Vector2(tex.get_width() - 16, 36), Vector2(0, -18))
		var door := (load(DOOR_SCENE) as PackedScene).instantiate() as Node2D
		door.name = "Door"
		door.position = Vector2(building.door_x, 2)
		door.set("target_region", building.region)
		door.set("target_spawn", &"from_town")
		root.add_child(door)
		if building.has("sign"):
			root.add_child(_sign(building.sign[0], building.sign[1]))
		for child in root.get_children():
			child.owner = root
		_save_scene(root, SCENE_DIR + "%s.tscn" % String(building.art))
	var simple := {
		"well": [Vector2(26, 10), Vector2(0, -5)],
		"counter_shop": [Vector2(60, 10), Vector2(0, -5)],
		"counter_hospital": [Vector2(60, 10), Vector2(0, -5)],
		"shelf_seeds": [Vector2(28, 8), Vector2(0, -4)],
		"shelf_potions": [Vector2(28, 8), Vector2(0, -4)],
		"shelf_books": [Vector2(28, 8), Vector2(0, -4)],
		"plant": [Vector2(10, 6), Vector2(0, -3)],
	}
	for prop_name: String in simple:
		var tex := load(ART_DIR + "%s.png" % prop_name) as Texture2D
		var root := _prop(prop_name.capitalize().replace(" ", ""), tex, simple[prop_name][0], simple[prop_name][1])
		_own(root, root)
		_save_scene(root, SCENE_DIR + "%s.tscn" % prop_name)


## Placa com o nome do predio (texto nitido por cima da arte).
func _sign(text: String, rect: Rect2) -> Label:
	var label := Label.new()
	label.name = "SignLabel"
	label.text = text
	# O Label tem um tamanho minimo maior que a placa (margens do tema): a
	# caixa fica centrada na placa, com folga, e o texto centralizado nela.
	var center := rect.get_center()
	label.offset_left = center.x - 32.0
	label.offset_right = center.x + 32.0
	label.offset_top = center.y - 13.0
	label.offset_bottom = center.y + 13.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 6)
	label.add_theme_color_override("font_color", Palette.HUD_INK)
	return label


# ---------------------------------------------------------------- cidade

func _build_town() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var root := Node2D.new()
	root.name = "Town"
	root.set_script(load(REGION_BASE_SCRIPT))
	root.set("region_id", TOWN_ID)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(GROUND_TILESET)
	root.add_child(ground)
	var decor := TileMapLayer.new()
	decor.name = "Decor"
	decor.tile_set = load(GROUND_TILESET)
	root.add_child(decor)
	var cliffs := TileMapLayer.new()
	cliffs.name = "Cliffs"
	cliffs.tile_set = load(CliffArt.TILESET_PATH)
	root.add_child(cliffs)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)

	# Chao: grama + trilhas.
	var path := {}
	for r: Rect2i in PATHS:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				path[Vector2i(x, y)] = true
	for y in SIZE.y:
		for x in SIZE.x:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, 0, FarmLayout._dirt_coords(cell, path) if path.has(cell)
				else Vector2i(FarmLayout._hash(cell) % FarmLayout.GRASS_VARIANTS, 0))
	var wall := _paint_cliffs(cliffs)

	# Predios, poco, arvores, moradores da rua.
	var blocked := {}
	for cell: Vector2i in wall:
		blocked[cell] = true
	for cell: Vector2i in path:
		blocked[cell] = true
	for building: Dictionary in BUILDINGS:
		var node := (load(SCENE_DIR + "%s.tscn" % String(building.art)) as PackedScene).instantiate() as Node2D
		node.name = building.id
		node.position = building.base
		entities.add_child(node)
		var tex_w: int = 112 if building.art in ["shop", "hospital"] else 96
		_block(blocked, Rect2(building.base - Vector2(tex_w / 2.0, 100), Vector2(tex_w, 104)))
		var door_spawn := Marker2D.new()
		door_spawn.name = "from_%s" % String(building.region)
		door_spawn.position = building.base + Vector2(building.door_x, 18)
		door_spawn.rotation = PI * 0.5
		spawns.add_child(door_spawn)
	var well := (load(SCENE_DIR + "well.tscn") as PackedScene).instantiate() as Node2D
	well.name = "Well"
	well.position = WELL_POSITION
	entities.add_child(well)
	_block(blocked, Rect2(WELL_POSITION - Vector2(24, 44), Vector2(48, 52)))
	var counts := {}
	for entry: Array in TREES:
		var kind: String = entry[0]
		var scene_path: String = {"Tree": TREE_SCENE, "TreeBig": TREE_BIG_SCENE, "Bush": BUSH_SCENE}[kind]
		var prop := (load(scene_path) as PackedScene).instantiate() as Node2D
		counts[kind] = int(counts.get(kind, 0)) + 1
		prop.name = "%s_%02d" % [kind, counts[kind]]
		prop.position = entry[1]
		if rng.randf() < 0.5:
			prop.scale = Vector2(-1, 1)
		entities.add_child(prop)
		_block(blocked, Rect2(entry[1] - Vector2(16, 24), Vector2(32, 28)))
	for npc: Dictionary in NPCS:
		if npc.region == TOWN_ID:
			_add_npc(entities, npc)
	var gate := (load(GATE_SCENE) as PackedScene).instantiate() as Node2D
	gate.name = "ExitToFarm"
	gate.position = GATE_POSITION
	gate.set("target_region", FARM_ID)
	gate.set("target_spawn", &"from_town")
	gate.set("walk_through", true)
	gate.set("trigger_size", Vector2(16, 64))
	entities.add_child(gate)
	for id in [&"default", &"from_farm"]:
		var marker := Marker2D.new()
		marker.name = String(id)
		marker.position = FROM_FARM_SPAWN
		marker.rotation = 0.0
		spawns.add_child(marker)
	# Flores e capim baixo na grama livre.
	for y in range(TOP_ROWS + 1, SIZE.y - 2):
		for x in range(2, SIZE.x - 2):
			var cell := Vector2i(x, y)
			if blocked.has(cell):
				continue
			if rng.randf() < (0.14 if FarmLayout._near_path(cell, path) else 0.06):
				decor.set_cell(cell, 0, FarmLayout.DECOR[rng.randi_range(0, FarmLayout.DECOR.size() - 1)])
	# Grama V3: chao de terra + o PNG da grama (tools/grass_overlay.gd).
	GrassOverlay.apply(root, SIZE, path, SEED, GrassOverlay.TOWN_PNG)
	for child in root.get_children():
		_own_local(child, root)
	_save_scene(root, TOWN_SCENE)


## Parede de rocha da cidade: cima (plato + face), lados e baixo, com a
## passagem a oeste (linhas 20..23) para a fazenda.
func _paint_cliffs(cliffs: TileMapLayer) -> Dictionary:
	var wall := {}
	var face_mid: Array[int] = [CliffArt.Tile.FACE_MID_A, CliffArt.Tile.FACE_MID_B, CliffArt.Tile.FACE_MID_C]
	for x in SIZE.x:
		_put(cliffs, wall, Vector2i(x, 0), CliffArt.Tile.PLATEAU if x % 3 else CliffArt.Tile.PLATEAU_B)
		_put(cliffs, wall, Vector2i(x, 1), CliffArt.Tile.FACE_TOP)
		_put(cliffs, wall, Vector2i(x, 2), face_mid[FarmLayout._hash(Vector2i(x, 2)) % 3])
		_put(cliffs, wall, Vector2i(x, 3), face_mid[FarmLayout._hash(Vector2i(x, 3)) % 3])
		_put(cliffs, wall, Vector2i(x, 4), CliffArt.Tile.FACE_BOT)
		_put(cliffs, wall, Vector2i(x, SIZE.y - 1), CliffArt.Tile.PLATEAU if x % 4 else CliffArt.Tile.PLATEAU_B)
	for y in range(TOP_ROWS, SIZE.y - 2):
		_put(cliffs, wall, Vector2i(SIZE.x - 1, y), CliffArt.Tile.PLATEAU)
		_put(cliffs, wall, Vector2i(SIZE.x - 2, y), CliffArt.Tile.SIDE_R)
		if y >= WEST_GAP_ROWS.x and y <= WEST_GAP_ROWS.y:
			continue
		_put(cliffs, wall, Vector2i(0, y), CliffArt.Tile.PLATEAU)
		# Pontas da passagem: as pontas da parede direita, espelhadas.
		if y == WEST_GAP_ROWS.x - 1:
			_put(cliffs, wall, Vector2i(1, y), CliffArt.Tile.SIDE_R_END, true)
		elif y == WEST_GAP_ROWS.y + 1:
			_put(cliffs, wall, Vector2i(1, y), CliffArt.Tile.SIDE_R_START, true)
		else:
			_put(cliffs, wall, Vector2i(1, y), CliffArt.Tile.SIDE_L)
	var bottom := SIZE.y - 2
	_put(cliffs, wall, Vector2i(0, bottom), CliffArt.Tile.PLATEAU)
	_put(cliffs, wall, Vector2i(1, bottom), CliffArt.Tile.CORNER_BL)
	for x in range(2, SIZE.x - 2):
		_put(cliffs, wall, Vector2i(x, bottom), CliffArt.Tile.BOTTOM_LIP)
	_put(cliffs, wall, Vector2i(SIZE.x - 2, bottom), CliffArt.Tile.CORNER_BR)
	_put(cliffs, wall, Vector2i(SIZE.x - 1, bottom), CliffArt.Tile.PLATEAU)
	return wall


func _put(cliffs: TileMapLayer, wall: Dictionary, cell: Vector2i, tile: int, flip: bool = false) -> void:
	cliffs.set_cell(cell, 0, CliffArt.coords(tile), TileSetAtlasSource.TRANSFORM_FLIP_H if flip else 0)
	wall[cell] = true


func _block(blocked: Dictionary, rect: Rect2) -> void:
	for y in range(int(floor(rect.position.y / TILE)), int(ceil(rect.end.y / TILE))):
		for x in range(int(floor(rect.position.x / TILE)), int(ceil(rect.end.x / TILE))):
			blocked[Vector2i(x, y)] = true


# ---------------------------------------------------------------- interiores

## Interior de um predio: a mesma sala da cabana (piso, paredes, porta embaixo)
## com os moveis e o morador de cada um.
func _build_interior(building: Dictionary) -> void:
	var region: StringName = building.region
	var root := Node2D.new()
	root.name = "%sInterior" % String(building.id)
	root.set_script(load(REGION_BASE_SCRIPT))
	root.set("region_id", region)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(CABIN_TILESET)
	root.add_child(ground)
	_paint_room(ground)
	var floor_decor := Node2D.new()
	floor_decor.name = "FloorDecor"
	root.add_child(floor_decor)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	match region:
		&"shop":
			_instance(entities, SCENE_DIR + "shelf_seeds.tscn", "ShelfLeft", Vector2(96, 64))
			_instance(entities, SCENE_DIR + "shelf_seeds.tscn", "ShelfRight", Vector2(224, 64))
			_instance(entities, SCENE_DIR + "counter_shop.tscn", "Counter", Vector2(160, 100))
		&"hospital":
			_instance(entities, BED_SCENE, "BedA", Vector2(80, 82))
			_instance(entities, BED_SCENE, "BedB", Vector2(104, 82))
			_instance(entities, SCENE_DIR + "shelf_potions.tscn", "Shelf", Vector2(232, 64))
			_instance(entities, SCENE_DIR + "counter_hospital.tscn", "Counter", Vector2(160, 100))
		&"house_c":
			# Centro de pesquisa: estantes de livros e a bancada da pesquisadora.
			_instance(entities, SCENE_DIR + "shelf_books.tscn", "ShelfLeft", Vector2(96, 64))
			_instance(entities, SCENE_DIR + "shelf_books.tscn", "ShelfRight", Vector2(224, 64))
			_instance(entities, SCENE_DIR + "counter_shop.tscn", "Counter", Vector2(160, 100))
		_:
			var rug := Sprite2D.new()
			rug.name = "Rug"
			rug.texture = load(RUG_PNG)
			rug.position = Vector2(160, 104)
			floor_decor.add_child(rug)
			_instance(entities, BED_SCENE, "Bed", Vector2(72, 82))
			_instance(entities, TABLE_SCENE, "Table", Vector2(160, 112))
			_instance(entities, SCENE_DIR + "shelf_books.tscn", "Shelf", Vector2(232, 64))
	_instance(entities, SCENE_DIR + "plant.tscn", "PlantLeft", Vector2(72, 150))
	_instance(entities, SCENE_DIR + "plant.tscn", "PlantRight", Vector2(248, 150))
	for npc: Dictionary in NPCS:
		if npc.region == region:
			_add_npc(entities, npc)
	var exit := _instance(entities, DOOR_SCENE, "ExitToTown", CabinLayout.INTERIOR_EXIT)
	exit.set("target_region", TOWN_ID)
	exit.set("target_spawn", StringName("from_%s" % String(region)))
	root.add_child(_walls())
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)
	for id in [&"default", &"from_town"]:
		var marker := Marker2D.new()
		marker.name = String(id)
		marker.position = CabinLayout.INTERIOR_SPAWN
		marker.rotation = CabinLayout.INTERIOR_SPAWN_FACING
		spawns.add_child(marker)
	for child in root.get_children():
		_own_local(child, root)
	_save_scene(root, "res://scenes/world/regions/%s_interior.tscn" % String(region))


func _paint_room(ground: TileMapLayer) -> void:
	var room := CabinLayout.ROOM_RECT
	for y in CabinLayout.INTERIOR_SIZE.y:
		for x in CabinLayout.INTERIOR_SIZE.x:
			var cell := Vector2i(x, y)
			var column := CabinArt.TILE_VOID
			if room.has_point(cell):
				var edge := x == room.position.x or x == room.end.x - 1 \
					or y == room.position.y or y == room.end.y - 1
				if CabinLayout.DOOR_CELLS.has(cell):
					column = CabinArt.TILE_DOOR
				elif edge:
					column = CabinArt.TILE_BEAM
				elif y == room.position.y + 1:
					column = CabinArt.TILE_WALL_WINDOW if CabinLayout.WINDOW_COLUMNS.has(x) else CabinArt.TILE_WALL
				else:
					column = CabinArt.TILE_FLOOR_A if (x + y * 3) % 5 != 0 else CabinArt.TILE_FLOOR_B
			ground.set_cell(cell, 0, Vector2i(column, 0))


func _walls() -> StaticBody2D:
	var walls := StaticBody2D.new()
	walls.name = "Walls"
	walls.collision_mask = 0
	var room := CabinLayout.ROOM_RECT
	var left := room.position.x * TILE
	var right := room.end.x * TILE
	var top := room.position.y * TILE
	var bottom := room.end.y * TILE
	var width := right - left
	var specs := [
		[Vector2(width, 2 * TILE), Vector2(left + width * 0.5, top + TILE)],
		[Vector2(TILE, bottom - top), Vector2(left + TILE * 0.5, (top + bottom) * 0.5)],
		[Vector2(TILE, bottom - top), Vector2(right - TILE * 0.5, (top + bottom) * 0.5)],
		[Vector2(width, TILE), Vector2(left + width * 0.5, bottom - TILE * 0.5)],
	]
	for i in specs.size():
		var shape := _rect_shape(specs[i][0], specs[i][1])
		shape.name = "Wall%d" % i
		walls.add_child(shape)
	return walls


# ---------------------------------------------------------------- helpers

func _prop(prop_name: String, texture: Texture2D, shape_size: Vector2, shape_pos: Vector2) -> StaticBody2D:
	var root := StaticBody2D.new()
	root.name = prop_name
	root.collision_mask = 0
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = texture
	sprite.offset = Vector2(0, -texture.get_height() * 0.5)
	root.add_child(sprite)
	root.add_child(_rect_shape(shape_size, shape_pos))
	return root


func _prompt(top: float) -> Label:
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.visible = false
	prompt.offset_left = -20.0
	prompt.offset_top = top
	prompt.offset_right = 20.0
	prompt.offset_bottom = top + 14.0
	prompt.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	prompt.add_theme_color_override("font_outline_color", Palette.TEXT_OUTLINE)
	prompt.add_theme_constant_override("outline_size", 2)
	prompt.add_theme_font_size_override("font_size", 8)
	prompt.text = "E"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return prompt


func _rect_shape(shape_size: Vector2, shape_pos: Vector2) -> CollisionShape2D:
	var shape := RectangleShape2D.new()
	shape.size = shape_size
	var node := CollisionShape2D.new()
	node.name = "CollisionShape2D"
	node.shape = shape
	node.position = shape_pos
	return node


func _instance(parent: Node, path: String, node_name: String, position: Vector2) -> Node2D:
	var node := (load(path) as PackedScene).instantiate() as Node2D
	node.name = node_name
	node.position = position
	parent.add_child(node)
	return node


func _own(node: Node, root: Node) -> void:
	for child in node.get_children():
		child.owner = root
		_own(child, root)


func _own_local(node: Node, root: Node) -> void:
	node.owner = root
	if not node.scene_file_path.is_empty():
		return
	for child in node.get_children():
		_own_local(child, root)


func _save_png(img: Image, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var err := img.save_png(ProjectSettings.globalize_path(path))
	print("%s: %s" % [path, error_string(err)])
	if err != OK:
		_failures += 1


func _save_resource(res: Resource, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var err := ResourceSaver.save(res, path)
	if err != OK:
		print("%s: %s" % [path, error_string(err)])
		_failures += 1


func _save_scene(root: Node, path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err == OK:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
		err = ResourceSaver.save(packed, path)
	print("%s: %s" % [path, error_string(err)])
	if err != OK:
		_failures += 1
	root.free()
