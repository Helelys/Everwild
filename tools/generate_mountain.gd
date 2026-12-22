extends SceneTree
## Trilha da montanha ao norte da fazenda (2026-12-21), em duas fases (os PNGs
## precisam ser importados entre elas):
##   godot --headless --path . --script res://tools/generate_mountain.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_mountain.gd -- scenes
## "art": paredoes da fazenda (agora com a passagem norte) e da montanha, a
## grama das duas e a escada de pedra.
## "scenes": TileSets dos paredoes; na fazenda abre a trilha norte (tira as
## arvores e pedras do caminho, poe a saida e o ponto de chegada); grava o mapa
## da montanha (scenes/world/regions/mountain.tscn).
##
## A montanha (40x52 tiles) sobe em quatro patamares separados por faixas de
## pedra; a trilha faz zigue-zague e vence cada faixa por uma escada. No alto,
## a boca da caverna (esculpida no paredao) ainda esta' fechada: so' avisa.

const CliffArt := preload("res://tools/cliff_art.gd")
const MountainArt := preload("res://tools/mountain_art.gd")
const FarmLayout := preload("res://tools/farm_layout_v2.gd")
const GrassOverlay := preload("res://tools/grass_overlay.gd")
const RockLayout := preload("res://tools/rock_layout.gd")
const Palette := preload("res://scripts/art/palette.gd")

const TILE := 16
const MAP: StringName = &"mountain"
const SIZE := Vector2i(40, 52)
const SEED := 20261223
const SCENE := "res://scenes/world/regions/mountain.tscn"
const FARM_SCENE := "res://scenes/world/demo_world.tscn"
const ART_DIR := "res://assets/world/mountain/"
const STAIRS_PNG := ART_DIR + "stairs.png"
const GRASS_PNG := "res://assets/environment/grass/mountain_grass.png"
const GROUND_TILESET := "res://assets/environment/ground_tileset.tres"
const REGION_BASE_SCRIPT := "res://scripts/world/region_base.gd"
const CAVE_SCRIPT := "res://scripts/world/cave_entrance.gd"
const GATE_SCENE := "res://scenes/world/region_exit.tscn"
const PROP_SCENES := {
	"Pine": "res://scenes/world/props/pine.tscn",
	"Tree": "res://scenes/world/props/tree.tscn",
	"TreeBig": "res://scenes/world/props/tree_big.tscn",
	"Bush": "res://scenes/world/props/bush.tscn",
	"Stone": "res://scenes/world/props/rock.tscn",
}

## Trilha (tiles), de baixo para cima: chegada da fazenda, patamar 1 ate' a
## escada leste, patamar 2 ate' a escada oeste, patamar 3 ate' a escada leste,
## patamar 4 ate' a boca da caverna.
const PATHS: Array[Rect2i] = [
	Rect2i(19, 43, 2, 9),     # passagem sul (fazenda) ate' o patamar 1
	Rect2i(19, 43, 11, 2),    # patamar 1, para o leste
	Rect2i(28, 36, 2, 9),     # escada 1 (colunas 28..30, linhas 37..39)
	Rect2i(9, 30, 21, 2),     # patamar 2, para o oeste
	Rect2i(28, 30, 2, 7),
	Rect2i(9, 23, 2, 9),      # escada 2 (colunas 8..10, linhas 24..26)
	Rect2i(9, 17, 20, 2),     # patamar 3, para o leste
	Rect2i(9, 17, 2, 7),
	Rect2i(27, 10, 2, 9),     # escada 3 (colunas 27..29, linhas 11..13)
	Rect2i(19, 7, 10, 2),     # patamar 4, para o oeste
	Rect2i(17, 5, 6, 4),      # largo na frente da caverna
]
## Sem arvores nem pedras: largo da caverna e chegada.
const CLEAR_RECTS: Array[Rect2i] = [Rect2i(14, 5, 12, 5), Rect2i(16, 44, 8, 8)]
const CAVE_POSITION := Vector2(320, 84)
const GATE_POSITION := Vector2(320, 824)
const GATE_TRIGGER := Vector2(64, 16)
const FROM_FARM_SPAWN := Vector2(320, 776)
## Saindo da caverna (2026-12-21): na frente da boca, olhando para baixo.
const FROM_CAVE_SPAWN := Vector2(320, 108)
## Arvores e pedras: chance por celula livre e a mistura.
const PROP_DENSITY := 0.16
const PROP_MIX: Array = [["Pine", 0.52], ["Tree", 0.22], ["TreeBig", 0.05], ["Bush", 0.21]]
const STONE_COUNT := 16
const ROCK_QUOTA := {5: 1, 4: 2, 3: 5, 2: 5}
## Faixa da fazenda que a trilha norte atravessa (arvores e pedras saem).
const FARM_CLEAR := Rect2(472, 0, 80, 345)

var _failures := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("art"):
		_art()
	if args.has("scenes"):
		_scenes()
	quit(1 if _failures > 0 else 0)


func _art() -> void:
	for map: StringName in [&"farm", MAP]:
		var lost := CliffArt.build(map)
		print("%s: %d px de pedra fora da parede" % [CliffArt.png_path(map), lost])
	_save_png(GrassOverlay.build_image(FarmLayout.SIZE, GrassOverlay.dirt_from_rects(FarmLayout.PATHS), FarmLayout.SEED),
		GrassOverlay.FARM_PNG)
	_save_png(GrassOverlay.build_image(SIZE, _dirt(), SEED), GRASS_PNG)
	_save_png(MountainArt.stairs(), STAIRS_PNG)


func _scenes() -> void:
	for map: StringName in [&"farm", MAP]:
		var err := CliffArt.build_tileset(map)
		print("%s: %s" % [CliffArt.tileset_path(map), error_string(err)])
		_failures += int(err != OK)
	_open_farm()
	_build_mountain()


## Chao de terra: trilha, aberturas das escadas.
static func _dirt() -> Dictionary:
	var dirt := GrassOverlay.dirt_from_rects(PATHS)
	for ridge: Dictionary in CliffArt.MAPS[MAP]["ridges"]:
		var open: Vector2i = ridge["open"]
		for y in range(ridge["row"], ridge["row"] + ridge["rows"]):
			for x in range(open.x, open.y + 1):
				dirt[Vector2i(x, y)] = true
	return dirt


# ---------------------------------------------------------------- fazenda

func _open_farm() -> void:
	var farm := (load(FARM_SCENE) as PackedScene).instantiate() as Node2D
	var entities := farm.get_node("Entities") as Node2D
	var removed := 0
	for child in entities.get_children():
		var kind := String(child.name).get_slice("_", 0)
		if kind in ["Tree", "TreeBig", "Pine", "Bush", "Rock", "RockMossy", "Stone"] \
				and FARM_CLEAR.has_point((child as Node2D).position):
			entities.remove_child(child)
			child.free()
			removed += 1
	FarmLayout.place_mountain_gate(farm, entities)
	CliffArt.paint(farm.get_node("Cliffs") as TileMapLayer, &"farm")
	GrassOverlay.apply(farm, FarmLayout.SIZE, GrassOverlay.dirt_from_rects(FarmLayout.PATHS), FarmLayout.SEED,
		GrassOverlay.FARM_PNG)
	print("fazenda: %d props tirados do caminho da montanha" % removed)
	_save_scene(farm, FARM_SCENE)


# ---------------------------------------------------------------- montanha

func _build_mountain() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var root := Node2D.new()
	root.name = "Mountain"
	root.set_script(load(REGION_BASE_SCRIPT))
	root.set("region_id", MAP)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(GROUND_TILESET)
	root.add_child(ground)
	var decor := TileMapLayer.new()
	decor.name = "Decor"
	decor.tile_set = load(GROUND_TILESET)
	root.add_child(decor)
	var stairs := Node2D.new()
	stairs.name = "Stairs"
	root.add_child(stairs)
	var cliffs := TileMapLayer.new()
	cliffs.name = "Cliffs"
	root.add_child(cliffs)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)

	var wall := CliffArt.paint(cliffs, MAP)
	var ridges: Array = CliffArt.MAPS[MAP]["ridges"]
	for i in ridges.size():
		var open: Vector2i = ridges[i]["open"]
		var step := Sprite2D.new()
		step.name = "Stairs_%d" % (i + 1)
		step.texture = load(STAIRS_PNG)
		step.centered = false
		step.position = Vector2(open.x * TILE, int(ridges[i]["row"]) * TILE)
		stairs.add_child(step)

	# Ocupacao: parede, trilha (+1 de folga), escadas, largos.
	var path := GrassOverlay.dirt_from_rects(PATHS)
	var dirt := _dirt()
	var blocked := {}
	for cell: Vector2i in wall:
		blocked[cell] = true
	for cell: Vector2i in dirt:
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				blocked[cell + Vector2i(dx, dy)] = true
	for r: Rect2i in CLEAR_RECTS:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				blocked[Vector2i(x, y)] = true
	# A celula logo abaixo de uma faixa fica livre: as copas tapariam a pedra.
	for cell: Vector2i in CliffArt.ridge_cells(MAP):
		blocked[cell + Vector2i(0, 1)] = true

	var counts := {}
	var taken := {}
	for y in range(CliffArt.TOP_ROWS + 1, SIZE.y - CliffArt.BOTTOM_ROWS):
		for x in range(CliffArt.SIDE_COLS, SIZE.x - CliffArt.SIDE_COLS):
			var cell := Vector2i(x, y)
			if blocked.has(cell) or not _free_around(taken, cell) or rng.randf() >= PROP_DENSITY:
				continue
			var kind := _pick_kind(rng.randf())
			taken[cell] = true
			_add_prop(entities, kind, counts, cell, rng)
	var stones := 0
	var tries := 0
	while stones < STONE_COUNT and tries < 4000:
		tries += 1
		var cell := Vector2i(rng.randi_range(3, SIZE.x - 4), rng.randi_range(CliffArt.TOP_ROWS + 2, SIZE.y - 4))
		if blocked.has(cell) or not _free_around(taken, cell):
			continue
		taken[cell] = true
		_add_prop(entities, "Stone", counts, cell, rng)
		stones += 1
	var rock_blocked := RockLayout.cells_of(PATHS)
	rock_blocked.merge(RockLayout.cells_of(CLEAR_RECTS))
	RockLayout.assign(entities, ROCK_QUOTA, SEED, rock_blocked, {})

	# Boca da caverna (fechada) e a saida para a fazenda.
	var cave := Node2D.new()
	cave.name = "CaveEntrance"
	cave.set_script(load(CAVE_SCRIPT))
	cave.position = CAVE_POSITION
	cave.add_child(_prompt(-44.0))
	entities.add_child(cave)
	var gate := (load(GATE_SCENE) as PackedScene).instantiate() as Node2D
	gate.name = "ExitToFarm"
	gate.position = GATE_POSITION
	gate.set("target_region", &"farm")
	gate.set("target_spawn", &"from_mountain")
	gate.set("walk_through", true)
	gate.set("trigger_size", GATE_TRIGGER)
	entities.add_child(gate)
	for id in [&"default", &"from_farm"]:
		var marker := Marker2D.new()
		marker.name = String(id)
		marker.position = FROM_FARM_SPAWN
		marker.rotation = -PI * 0.5
		spawns.add_child(marker)
	var from_cave := Marker2D.new()
	from_cave.name = "from_cave"
	from_cave.position = FROM_CAVE_SPAWN
	from_cave.rotation = PI * 0.5
	spawns.add_child(from_cave)

	# Flores e capim baixo na grama livre; grama V3 por cima do chao de terra.
	for y in range(CliffArt.TOP_ROWS + 1, SIZE.y - 2):
		for x in range(2, SIZE.x - 2):
			var cell := Vector2i(x, y)
			if blocked.has(cell) or taken.has(cell):
				continue
			if rng.randf() < 0.07:
				decor.set_cell(cell, 0, FarmLayout.DECOR[rng.randi_range(0, FarmLayout.DECOR.size() - 1)])
	GrassOverlay.apply(root, SIZE, dirt, SEED, GRASS_PNG)
	for child in root.get_children():
		_own_local(child, root)
	print("montanha: %s" % str(counts))
	_save_scene(root, SCENE)


static func _pick_kind(roll: float) -> String:
	var acc := 0.0
	for entry: Array in PROP_MIX:
		acc += float(entry[1])
		if roll < acc:
			return entry[0]
	return "Pine"


static func _free_around(taken: Dictionary, cell: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if taken.has(cell + Vector2i(dx, dy)):
				return false
	return true


func _add_prop(entities: Node2D, kind: String, counts: Dictionary, cell: Vector2i, rng: RandomNumberGenerator) -> void:
	var prop := (load(PROP_SCENES[kind]) as PackedScene).instantiate() as Node2D
	counts[kind] = int(counts.get(kind, 0)) + 1
	prop.name = "%s_%03d" % [kind, counts[kind]]
	var base_y := 13 if kind == "Stone" else 12
	prop.position = Vector2(cell.x * TILE + 8 + rng.randi_range(-3, 3), cell.y * TILE + base_y + rng.randi_range(-2, 2))
	if kind != "Stone" and rng.randf() < 0.5:
		prop.scale = Vector2(-1, 1)
	entities.add_child(prop)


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
	_failures += int(err != OK)


func _save_scene(root: Node, path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err == OK:
		err = ResourceSaver.save(packed, path)
	print("%s: %s" % [path, error_string(err)])
	_failures += int(err != OK)
	root.free()
