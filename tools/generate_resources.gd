extends SceneTree
## Gera os recursos derivados (SpriteFrames, TileSet) e a cena do cenario de
## demonstracao (TileMapLayer + props), depois que as imagens ja foram importadas.
## Uso: godot --headless --path . --script res://tools/generate_resources.gd

const PLAYER_FRAMES_PATH := "res://assets/characters/player/player_frames.tres"
const SwingArt := preload("res://tools/player_swing_art.gd")
const GROUND_TILESET_PATH := "res://assets/environment/ground_tileset.tres"
const WORLD_SCENE_PATH := "res://scenes/world/demo_world.tscn"
const CabinLayout := preload("res://tools/cabin_layout.gd")
const GrassOverlay := preload("res://tools/grass_overlay.gd")
const RockLayout := preload("res://tools/rock_layout.gd")

const PLAYER_SHEET_PATH := "res://assets/characters/player/player_sheet.png"
const GROUND_TEXTURE_PATH := "res://assets/environment/tileset_atlas.png"
const PLAYER_SCENE_PATH := "res://scenes/characters/player.tscn"
const WORLD_SCRIPT_PATH := "res://scripts/world/demo_world.gd"
const TREE_SCENE_PATH := "res://scenes/world/props/tree.tscn"
const ROCK_SCENE_PATH := "res://scenes/world/props/rock.tscn"
const BUSH_SCENE_PATH := "res://scenes/world/props/bush.tscn"
const PLOT_SCENE_PATH := "res://scenes/farming/plot.tscn"
const FARM_FIELD_SCRIPT_PATH := "res://scripts/farming/farming_field.gd"
const PLOT_CURSOR_TEXTURE_PATH := "res://assets/farming/plot_cursor.png"
const SELL_BOX_SCENE_PATH := "res://scenes/objects/sell_box.tscn"
const REGION_EXIT_SCENE_PATH := "res://scenes/world/region_exit.tscn"
const REGION_BASE_SCRIPT_PATH := "res://scripts/world/region_base.gd"
const FOREST_TILESET_PATH := "res://assets/environment/forest_tileset.tres"
const FOREST_SCENE_PATH := "res://scenes/world/regions/forest.tscn"
const GRASS_ENCOUNTER_SCRIPT_PATH := "res://scripts/world/grass_encounter.gd"
const FOREST_ATLAS_PATH := "res://assets/environment/forest_atlas.png"
const TREE_BIG_SCENE_PATH := "res://scenes/world/props/tree_big.tscn"
const PINE_SCENE_PATH := "res://scenes/world/props/pine.tscn"
const BUSH_FOREST_SCENE_PATH := "res://scenes/world/props/bush_forest.tscn"
const ROCK_MOSSY_SCENE_PATH := "res://scenes/world/props/rock_mossy.tscn"
const CANOPY_SHADOW_TEXTURE_PATH := "res://assets/environment/props/canopy_shadow.png"
const GATE_FOREST_TEXTURE_PATH := "res://assets/objects/gate_forest.png"

# --- Monstros (Etapa 5; catalogo ampliado na Etapa 7) ---
# Um .tres por monstro (MonsterData) em assets/monsters/, a partir dos sprites
# gerados em tools/generate_pixel_art.gd. Os pares textura/recurso precisam
# bater com MonsterCatalog.MONSTER_PATHS, e a ordem com STARTER_IDS/WILD_IDS
# (os 4 primeiros sao os iniciais; os demais, criaturas selvagens).
# `secondary_element` e' opcional (criaturas de dois elementos); `soul_chance`
# e' a chance (%) de a criatura deixar um rubi de alma ao ser derrotada.
const MONSTER_SPECS: Array[Dictionary] = [
	{
		"id": &"varkhan",
		"display_name": "Varkhan",
		"element": "fire",
		"soul_chance": 40,
		"description": "Um filhote de brasa que crepita de energia. Adora dormir perto da fornalha.",
		"texture": "res://assets/monsters/varkhan.png",
		"resource": "res://assets/monsters/varkhan.tres",
		"hp": 20,
		"attack": 5,
		"sp_attack": 10,
		"defense": 5,
		"sp_defense": 6,
		"speed": 9,
	},
	{
		"id": &"nerith",
		"display_name": "Nerith",
		"element": "water",
		"soul_chance": 40,
		"description": "Espirito da lagoa: uma água-viva que flutua entre as ondas. Curiosa, vive salpicando por onde passa.",
		"texture": "res://assets/monsters/nerith.png",
		"resource": "res://assets/monsters/nerith.tres",
		"hp": 22,
		"attack": 2,
		"sp_attack": 10,
		"defense": 6,
		"sp_defense": 9,
		"speed": 8,
	},
	{
		"id": &"sylvarn",
		"display_name": "Sylvarn",
		"element": "grass",
		"soul_chance": 45,
		"description": "Criaturinha broto que nasceu num canteiro. Calma, adora sol e chuva.",
		"texture": "res://assets/monsters/sylvarn.png",
		"resource": "res://assets/monsters/sylvarn.tres",
		"hp": 22,
		"attack": 10,
		"sp_attack": 4,
		"defense": 7,
		"sp_defense": 5,
		"speed": 9,
	},
	{
		"id": &"kaedron",
		"display_name": "Kaedron",
		"element": "normal",
		"soul_chance": 45,
		"description": "Companheiro peludo e leal da fazenda. Curioso e sempre pronto para ajudar.",
		"texture": "res://assets/monsters/kaedron.png",
		"resource": "res://assets/monsters/kaedron.tres",
		"hp": 28,
		"attack": 7,
		"sp_attack": 3,
		"defense": 11,
		"sp_defense": 9,
		"speed": 5,
	},
	{
		"id": &"thalassor",
		"display_name": "Thalassor",
		"element": "water",
		"soul_chance": 60,
		"description": "Orca brincalhona dos lagos da floresta. Salta das ondas e ergue paredes de água para proteger os amigos.",
		"texture": "res://assets/monsters/thalassor.png",
		"resource": "res://assets/monsters/thalassor.tres",
		"hp": 28,
		"attack": 9,
		"sp_attack": 7,
		"defense": 7,
		"sp_defense": 7,
		"speed": 5,
	},
	{
		"id": &"nymbryalis",
		"display_name": "Nymbryalis",
		"element": "water",
		"soul_chance": 40,
		"description": "Caranguejo elemental de água, pequeno, robusto e agitado. Grandes patas laterais e pinças expressivas.",
		"texture": "res://assets/monsters/nymbryalis.png",
		"resource": "res://assets/monsters/nymbryalis.tres",
		"hp": 22,
		"attack": 8,
		"sp_attack": 3,
		"defense": 12,
		"sp_defense": 7,
		"speed": 5,
	},
	{
		"id": &"zarveth",
		"display_name": "Zarveth",
		"element": "fire",
		"soul_chance": 55,
		"description": "Salamandra de fogo esguia e veloz. Pele escura com veias incandescentes, gola flamejante e cauda em combustao.",
		"texture": "res://assets/monsters/zarveth.png",
		"resource": "res://assets/monsters/zarveth.tres",
		"hp": 20,
		"attack": 6,
		"sp_attack": 10,
		"defense": 4,
		"sp_defense": 5,
		"speed": 10,
	},
	{
		"id": &"caldrak",
		"display_name": "Caldrak",
		"element": "fire",
		"soul_chance": 55,
		"description": "Grande roedor elemental de fogo, robusto e teimoso. Placas vulcânicas, magma sob a pele e dois dentes frontais incandescentes.",
		"texture": "res://assets/monsters/caldrak.png",
		"resource": "res://assets/monsters/caldrak.tres",
		"hp": 28,
		"attack": 10,
		"sp_attack": 6,
		"defense": 9,
		"sp_defense": 6,
		"speed": 4,
	},
	{
		"id": &"verdaryn",
		"display_name": "Verdaryn",
		"element": "grass",
		"soul_chance": 60,
		"description": "Guardião folhoso das clareiras. Onde passa, o mato cresce mais verde.",
		"texture": "res://assets/monsters/verdaryn.png",
		"resource": "res://assets/monsters/verdaryn.tres",
		"hp": 24,
		"attack": 5,
		"sp_attack": 9,
		"defense": 6,
		"sp_defense": 9,
		"speed": 6,
	},
	{
		"id": &"elarion",
		"display_name": "Elarion",
		"element": "grass",
		"soul_chance": 45,
		"description": "Espirito das flores do campo, coberto de folhas e com uma flor rosa na cabeça. Alegre, espalha pétalas por onde corre.",
		"texture": "res://assets/monsters/elarion.png",
		"resource": "res://assets/monsters/elarion.tres",
		"hp": 20,
		"attack": 5,
		"sp_attack": 9,
		"defense": 4,
		"sp_defense": 7,
		"speed": 10,
	},
	{
		"id": &"morvane",
		"display_name": "Morvane",
		"element": "normal",
		"soul_chance": 40,
		"description": "Fera de chifres e couro grosso que ronda a mata durante a noite.",
		"texture": "res://assets/monsters/morvane.png",
		"resource": "res://assets/monsters/morvane.tres",
		"hp": 22,
		"attack": 11,
		"sp_attack": 3,
		"defense": 6,
		"sp_defense": 5,
		"speed": 10,
	},
	{
		"id": &"ravok",
		"display_name": "Ravok",
		"element": "normal",
		"soul_chance": 50,
		"description": "Urso-panda robusto e brincalhao que vive entre os bambus. Forte, calmo e adora brincar com a haste.",
		"texture": "res://assets/monsters/ravok.png",
		"resource": "res://assets/monsters/ravok.tres",
		"hp": 28,
		"attack": 10,
		"sp_attack": 4,
		"defense": 8,
		"sp_defense": 7,
		"speed": 6,
	},
	{
		"id": &"myrthalis",
		"display_name": "Myrthalis",
		"element": "water",
		"secondary_element": "grass",
		"soul_chance": 45,
		"description": "Raposa dos brejos coberta de folhas, com cristais de água no corpo e uma onda na cauda. Calma, cuida das nascentes da mata.",
		"texture": "res://assets/monsters/myrthalis.png",
		"resource": "res://assets/monsters/myrthalis.tres",
		"hp": 24,
		"attack": 6,
		"sp_attack": 8,
		"defense": 6,
		"sp_defense": 8,
		"speed": 7,
	},
	{
		"id": &"draeven",
		"display_name": "Draeven",
		"element": "fire",
		"secondary_element": "normal",
		"soul_chance": 30,
		"description": "Fera de pelo escuro com uma juba de chamas e a cauda em fogo. Orgulhosa e veloz, deixa brasas por onde passa.",
		"texture": "res://assets/monsters/draeven.png",
		"resource": "res://assets/monsters/draeven.tres",
		"hp": 24,
		"attack": 10,
		"sp_attack": 7,
		"defense": 5,
		"sp_defense": 5,
		"speed": 8,
	},
]

const TILE_SIZE := 16
const MAP_WIDTH := 60
const MAP_HEIGHT := 42
const MAP_SEED := 20240617

# --- Folha de sprites do personagem ---
const FRAME_SIZE := Vector2i(16, 24)
const SHEET_ROWS := {"down": 0, "left": 1, "right": 2, "up": 3}
const IDLE_COLUMNS: Array[int] = [0, 1]
const WALK_COLUMNS: Array[int] = [2, 3, 4, 5]
const IDLE_FPS := 2.0
const WALK_FPS := 8.0

# --- Atlas de tiles (ver tools/generate_pixel_art.gd) ---
const GRASS_VARIANTS := 4             # linha 0, colunas 0..3
const DIRT_CENTER_COLUMN := 4         # linha 0, colunas 4..7
const DIRT_CORNER_COLUMN := 8         # linha 0, colunas 8..11 (TL, TR, BR, BL)
const DIRT_EDGE_ROW := 1              # linha 1, colunas 0..15 (mascara dos vizinhos)
const DECOR_ROW := 2                  # linha 2, colunas 0..7
const DECOR_COUNT := 8

const DECOR_FLOWER_PINK := Vector2i(0, 2)
const DECOR_FLOWER_YELLOW := Vector2i(1, 2)
const DECOR_FLOWER_WHITE := Vector2i(2, 2)
const DECOR_TALL_GRASS_A := Vector2i(3, 2)
const DECOR_TALL_GRASS_B := Vector2i(4, 2)
const DECOR_PEBBLES_A := Vector2i(5, 2)
const DECOR_PEBBLES_B := Vector2i(6, 2)
const DECOR_TWIG := Vector2i(7, 2)

# --- Layout do mapa de demonstracao (em tiles) ---
# Caminhos de terra: retangulos que formam a rede de trilhas do cenario.
const PATH_RECTS: Array[Rect2i] = [
	Rect2i(6, 21, 48, 2),    # trilha principal (leste-oeste)
	Rect2i(12, 8, 2, 27),    # trilha vertical (norte-sul)
	Rect2i(13, 12, 33, 2),   # trilha superior (leste)
	Rect2i(22, 18, 8, 7),    # clareira central (inicio do jogador)
	Rect2i(48, 14, 2, 8),    # atalho vertical da direita
	Rect2i(44, 11, 9, 4),    # clareira superior direita
	Rect2i(54, 21, 4, 2),    # trilha leste: segue ate a porteira da floresta
]
const PLAYER_START_CELL := Vector2i(25, 22)
const PLAYER_START_FACING := PI * 0.5   # olhando para baixo
# --- Saida leste para a floresta (porteira) ---
# A area ao redor da porteira fica reservada (sem arvores/pedras/decoracoes) e
# os pontos de entrada da fazenda ficam no no "Spawns" (ver RegionBase).
const EXIT_CLEARING := Rect2i(54, 20, 4, 4)
const FARM_EXIT_POSITION := Vector2(57 * TILE_SIZE + 8, 23 * TILE_SIZE)  # base (920, 368)
const FARM_EXIT_TARGET_REGION := &"forest"
const FARM_EXIT_TARGET_SPAWN := &"from_farm"
const FARM_FROM_FOREST_SPAWN_CELL := Vector2i(54, 21)
const FARM_FROM_FOREST_FACING := PI     # olhando para a esquerda (saindo da porteira)

# --- Floresta (Etapa 4): regiao independente 90x70 tiles, seed fixa ---
const FOREST_WIDTH := 90
const FOREST_HEIGHT := 70
const FOREST_MAP_SEED := 20240823
const FOREST_BORDER_RINGS := 4
## Saida de borda oeste (2026-12-20): faixa invisivel nas linhas 33..36.
const FOREST_GATE_POSITION := Vector2(8, 560)
## Borda oeste aberta (sem arvores) na altura da saida.
const FOREST_EDGE_EXIT_RECT := Rect2i(0, 33, 2, 4)
const FOREST_GATE_TARGET_REGION := &"farm"
const FOREST_GATE_TARGET_SPAWN := &"from_forest"
const FOREST_ENTRY_RECT := Rect2i(2, 33, 8, 4)
const FOREST_SPAWN_CELL := Vector2i(6, 35)
const FOREST_SPAWN_FACING := 0.0        # olhando para a direita (entrando na floresta)
# Trilhas (polilinhas em tiles) que conduzem da porteira as clareiras. Cada
# trilha termina na borda da clareira (dentro do raio), deixando o miolo aberto
# em grama para exploracao.
const FOREST_TRAILS: Array = [
	[Vector2i(2, 35), Vector2i(4, 35), Vector2i(6, 35), Vector2i(9, 35), Vector2i(14, 32),
		Vector2i(20, 33), Vector2i(27, 32)],
	[Vector2i(41, 26), Vector2i(47, 22), Vector2i(53, 18)],
	[Vector2i(63, 18), Vector2i(68, 23), Vector2i(72, 30), Vector2i(74, 38), Vector2i(72, 45),
		Vector2i(66, 50)],
	[Vector2i(61, 50), Vector2i(56, 48), Vector2i(48, 43), Vector2i(41, 37), Vector2i(40, 36)],
	[Vector2i(28, 36), Vector2i(24, 42), Vector2i(22, 46)],
]
# Indices das trilhas mais largas (3 tiles); as demais tem 2 tiles de largura.
const FOREST_WIDE_TRAILS: Array[int] = [0]
# Clareiras: pelo menos tres tamanhos diferentes (grande, media, pequena) + areas abertas.
const FOREST_CLEARINGS: Array[Dictionary] = [
	{"center": Vector2i(34, 30), "radius": 9.0},   # clareira grande (principal)
	{"center": Vector2i(58, 15), "radius": 6.0},   # clareira media (norte)
	{"center": Vector2i(64, 52), "radius": 4.5},   # clareira pequena (sudeste)
	{"center": Vector2i(20, 48), "radius": 3.0},   # clareira escondida (sudoeste)
	{"center": Vector2i(7, 35), "radius": 3.5},    # entrada da floresta
]
const FOREST_NOISE_TREE_MIN := 0.05
const FOREST_NOISE_TREE_MAX := 0.30
const FOREST_BUSH_CHANCE := 0.045
const FOREST_ROCK_CHANCE := 0.03
const FOREST_SHADOW_CHANCE := 0.5
const FOREST_DECOR_PATH_CHANCE := 0.24
const FOREST_DECOR_OPEN_CHANCE := 0.045
const FOREST_DECOR_DEEP_CHANCE := 0.05
# --- Capim alto (Etapa 7) ---
# Manchas de encontro nas clareiras da floresta: cada mancha e' uma elipse de
# celulas (centro e raio em tiles) dentro de uma clareira aberta. As celulas
# viram capim fechado no Decor (linha 2, colunas 8..15 do atlas da floresta) e
# alimentam o no GrassEncounters da cena (ver scripts/world/grass_encounter.gd).
# Os raios deixam folga para o "wobble" das clareiras: nenhuma celula cai em
# cima de arvore, pedra, arbusto ou trilha.
const FOREST_GRASS_PATCHES: Array[Dictionary] = [
	{"center": Vector2i(30, 27), "radius": 2.5},   # clareira grande (oeste do miolo)
	{"center": Vector2i(38, 33), "radius": 2.3},   # clareira grande (sudeste do miolo)
	{"center": Vector2i(57, 13), "radius": 2.3},   # clareira media (norte)
	{"center": Vector2i(64, 51), "radius": 2.0},   # clareira pequena (sudeste)
	{"center": Vector2i(20, 48), "radius": 1.5},   # clareira escondida (sudoeste)
]
const FOREST_DENSE_GRASS_FIRST_COLUMN := 8       # linha 2: colunas 8..15
const FOREST_DENSE_GRASS_VARIANTS := 8
const BORDER_RINGS := 2
const INNER_RING_TREE_CHANCE := 0.9

# Bosques internos (arvores espalhadas) e obstaculos posicionados a mao.
const GROVES: Array[Rect2i] = [
	Rect2i(16, 26, 11, 7),
	Rect2i(31, 3, 13, 7),
	Rect2i(40, 24, 13, 9),
	Rect2i(4, 4, 7, 14),
]
const GROVE_TREE_CHANCE := 0.4
const FEATURE_TREES: Array[Vector2i] = [
	Vector2i(20, 19), Vector2i(31, 20), Vector2i(29, 26), Vector2i(21, 25),
	Vector2i(36, 20), Vector2i(14, 15), Vector2i(43, 14), Vector2i(54, 20),
	Vector2i(17, 30),
]
const FEATURE_ROCKS: Array[Vector2i] = [
	Vector2i(16, 20), Vector2i(20, 16), Vector2i(28, 16), Vector2i(32, 23),
	Vector2i(38, 23), Vector2i(45, 20), Vector2i(51, 16), Vector2i(43, 11),
	Vector2i(53, 12), Vector2i(15, 23), Vector2i(19, 23), Vector2i(24, 16),
	Vector2i(11, 20), Vector2i(52, 25), Vector2i(27, 27),
]
const FEATURE_BUSHES: Array[Vector2i] = [
	Vector2i(18, 23), Vector2i(26, 26), Vector2i(30, 17), Vector2i(35, 14),
	Vector2i(46, 15), Vector2i(50, 23), Vector2i(11, 18), Vector2i(41, 14),
]
const RANDOM_ROCKS := 14
const RANDOM_BUSHES := 12
const RANDOM_PROP_MARGIN := 4

const DECOR_CHANCE_PATH_SIDE := 0.18
const DECOR_CHANCE_OPEN := 0.07

# --- Canteiro de agricultura (celulas do mapa) ---
# Grade de lotes a sudeste da clareira inicial, logo abaixo da trilha principal.
const FARM_ORIGIN := Vector2i(33, 25)
const FARM_COLUMNS := 4
const FARM_ROWS := 3
const FARM_MARGIN := 1                # corredor de grama livre ao redor do canteiro
# --- Caixa de vendas (celula do mapa) ---
# Logo a leste do canteiro, na grama livre (fora do corredor e das trilhas).
const SELL_BOX_CELL := Vector2i(28, 8)  # ao lado (direita) da casa

var _rng := RandomNumberGenerator.new()
var _forest_rng := RandomNumberGenerator.new()
var _forest_paths: Dictionary = {}   # Vector2i (celula da trilha) -> true


func _initialize() -> void:
	_rng.seed = MAP_SEED
	_build_sprite_frames()
	_build_tileset()
	_build_forest_tileset()
	_build_world_scene()
	# RNG proprio da floresta: nao interfere na sequencia procedural da fazenda.
	_forest_rng.seed = FOREST_MAP_SEED
	_build_forest_scene()
	_build_monsters()
	print("Recursos e cenário gerados com sucesso.")
	quit(0)


# ---------------------------------------------------------------- recursos

func _build_sprite_frames() -> void:
	if ResourceLoader.exists(PLAYER_FRAMES_PATH) and FineSprite.is_fine(load(PLAYER_FRAMES_PATH) as SpriteFrames):
		return # pixel fino: o desenho atual vem de generate_fine_characters.gd
	var sheet: Texture2D = load(PLAYER_SHEET_PATH)
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for direction: String in SHEET_ROWS:
		var row: int = SHEET_ROWS[direction]
		var idle_name: StringName = StringName("idle_" + direction)
		frames.add_animation(idle_name)
		frames.set_animation_speed(idle_name, IDLE_FPS)
		frames.set_animation_loop(idle_name, true)
		for column in IDLE_COLUMNS:
			frames.add_frame(idle_name, _atlas_texture(sheet, column, row), 1.0)
		var walk_name: StringName = StringName("walk_" + direction)
		frames.add_animation(walk_name)
		frames.set_animation_speed(walk_name, WALK_FPS)
		frames.set_animation_loop(walk_name, true)
		for column in WALK_COLUMNS:
			frames.add_frame(walk_name, _atlas_texture(sheet, column, row), 1.0)
	# Golpes de ferramenta com o corpo inteiro (2026-12-20).
	if ResourceLoader.exists(SwingArt.SHEET_PATH):
		SwingArt.add_animations(frames, load(SwingArt.SHEET_PATH) as Texture2D)
	_save_resource(frames, PLAYER_FRAMES_PATH)


func _atlas_texture(sheet: Texture2D, column: int, row: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(column * FRAME_SIZE.x, row * FRAME_SIZE.y, FRAME_SIZE.x, FRAME_SIZE.y)
	return atlas


func _build_tileset() -> void:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load(GROUND_TEXTURE_PATH)
	atlas.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	# Grama.
	for column in GRASS_VARIANTS:
		atlas.create_tile(Vector2i(column, 0))
	# Terra central + cantos arredondados.
	for column in range(DIRT_CENTER_COLUMN, DIRT_CORNER_COLUMN + 4):
		atlas.create_tile(Vector2i(column, 0))
	# Terra com borda de grama (16 mascaras).
	for column in 16:
		atlas.create_tile(Vector2i(column, DIRT_EDGE_ROW))
	# Decoracoes.
	for column in DECOR_COUNT:
		atlas.create_tile(Vector2i(column, DECOR_ROW))
	tileset.add_source(atlas, 0)
	_save_resource(tileset, GROUND_TILESET_PATH)


func _build_monsters() -> void:
	for spec: Dictionary in MONSTER_SPECS:
		_build_monster(spec)


func _build_monster(spec: Dictionary) -> void:
	var texture: Texture2D = load(spec["texture"])
	if texture == null:
		push_error("Textura de monstro não encontrada: %s" % spec["texture"])
		return
	var data := MonsterData.new()
	data.id = spec["id"]
	data.display_name = spec["display_name"]
	data.element = _monster_element(spec["element"])
	# Etapa 7: elemento secundario opcional (criaturas de dois elementos).
	var secondary: String = String(spec.get("secondary_element", ""))
	var secondary_element: MonsterData.Element = _monster_element(secondary)
	data.has_secondary_element = not secondary.is_empty() and secondary_element != data.element
	data.secondary_element = secondary_element if data.has_secondary_element else data.element
	data.soul_chance = int(spec.get("soul_chance", 60))
	data.description = spec["description"]
	data.sprite = texture
	data.base_hp = spec["hp"]
	data.base_attack = spec["attack"]
	data.base_defense = spec["defense"]
	# Ataque e defesa especiais (2026-12-20): golpes especiais usam estes.
	data.base_sp_attack = int(spec.get("sp_attack", spec["attack"]))
	data.base_sp_defense = int(spec.get("sp_defense", spec["defense"]))
	data.base_speed = spec["speed"]
	_save_resource(data, spec["resource"])


func _monster_element(key: String) -> MonsterData.Element:
	match key:
		"fire":
			return MonsterData.Element.FIRE
		"grass":
			return MonsterData.Element.GRASS
		"water":
			return MonsterData.Element.WATER
	return MonsterData.Element.NORMAL


func _save_resource(resource: Resource, res_path: String) -> void:
	var absolute := ProjectSettings.globalize_path(res_path)
	DirAccess.make_dir_recursive_absolute(absolute.get_base_dir())
	var err := ResourceSaver.save(resource, res_path)
	if err != OK:
		push_error("Falha ao salvar %s (erro %d)" % [res_path, err])
	else:
		print("Gerado: ", res_path)


# ------------------------------------------------------------ cena do cenario

func _build_world_scene() -> void:
	var root := Node2D.new()
	root.name = "DemoWorld"
	root.set_script(load(WORLD_SCRIPT_PATH))

	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(GROUND_TILESET_PATH)
	root.add_child(ground)
	ground.owner = root
	_paint_ground(ground)

	var decor := TileMapLayer.new()
	decor.name = "Decor"
	decor.tile_set = load(GROUND_TILESET_PATH)
	root.add_child(decor)
	decor.owner = root

	# O canteiro entra antes de Entities para ser desenhado abaixo das props e do jogador.
	var occupied: Dictionary = {}
	_reserve_rect(occupied, EXIT_CLEARING)
	_place_farm(root, occupied)

	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	entities.owner = root

	# A caixa de vendas tambem entra antes das props para reservar a celula.
	_place_sell_box(entities, root, occupied)
	_place_farm_exit(entities, root)
	_place_props(entities, root, occupied)
	_paint_decor(decor, occupied)
	_place_player(entities, root)
	_place_farm_spawns(root)
	# Cabana no topo (2026-12-19): passo final, sem usar o RNG, para nao mudar
	# o resto do mapa. A cena da cabana vem de tools/generate_cabin.gd.
	if ResourceLoader.exists(CabinLayout.CABIN_SCENE_PATH):
		CabinLayout.apply_to_farm(root)

	var packed := PackedScene.new()
	var pack_err := packed.pack(root)
	if pack_err != OK:
		push_error("Falha ao empacotar a cena do cenário (erro %d)" % pack_err)
		root.free()
		return
	_save_resource(packed, WORLD_SCENE_PATH)
	root.free()


func _paint_ground(ground: TileMapLayer) -> void:
	for y in MAP_HEIGHT:
		for x in MAP_WIDTH:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, 0, _ground_atlas_coords(cell))


func _ground_atlas_coords(cell: Vector2i) -> Vector2i:
	if not _is_path(cell):
		return Vector2i(_cell_hash(cell) % GRASS_VARIANTS, 0)
	# bits: 1 = topo, 2 = direita, 4 = base, 8 = esquerda.
	var mask := 0
	if _is_path(cell + Vector2i.UP):
		mask |= 1
	if _is_path(cell + Vector2i.RIGHT):
		mask |= 2
	if _is_path(cell + Vector2i.DOWN):
		mask |= 4
	if _is_path(cell + Vector2i.LEFT):
		mask |= 8
	if mask != 15:
		return Vector2i(mask, DIRT_EDGE_ROW)
	# Terra cercada de terra nos quatro lados: arredonda cantos com diagonais de grama.
	if not _is_path(cell + Vector2i(-1, -1)):
		return Vector2i(DIRT_CORNER_COLUMN, 0)
	if not _is_path(cell + Vector2i(1, -1)):
		return Vector2i(DIRT_CORNER_COLUMN + 1, 0)
	if not _is_path(cell + Vector2i(1, 1)):
		return Vector2i(DIRT_CORNER_COLUMN + 2, 0)
	if not _is_path(cell + Vector2i(-1, 1)):
		return Vector2i(DIRT_CORNER_COLUMN + 3, 0)
	return Vector2i(DIRT_CENTER_COLUMN + _cell_hash(cell) % 4, 0)


func _place_player(entities: Node2D, root: Node2D) -> void:
	var player_scene: PackedScene = load(PLAYER_SCENE_PATH)
	var player := player_scene.instantiate() as Node2D
	player.name = "Player"
	player.position = _cell_center(PLAYER_START_CELL) + Vector2(0, 2)
	entities.add_child(player)
	player.owner = root


func _reserve_rect(occupied: Dictionary, rect: Rect2i) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			occupied[Vector2i(x, y)] = true


func _place_farm_exit(entities: Node2D, root: Node2D) -> void:
	# Porteira leste: leva o jogador para a floresta (regiao "forest").
	var gate_scene: PackedScene = load(REGION_EXIT_SCENE_PATH)
	var gate := gate_scene.instantiate() as Node2D
	gate.name = "ExitToForest"
	gate.position = FARM_EXIT_POSITION
	gate.set("target_region", FARM_EXIT_TARGET_REGION)
	gate.set("target_spawn", FARM_EXIT_TARGET_SPAWN)
	entities.add_child(gate)
	gate.owner = root
	print("Saída da fazenda -> %s em %s." % [FARM_EXIT_TARGET_REGION, gate.position])


func _place_farm_spawns(root: Node2D) -> void:
	# Pontos de entrada da fazenda (lidos por RegionBase/RegionManager).
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)
	spawns.owner = root
	var default_marker := _spawn_marker("default", _cell_center(PLAYER_START_CELL) + Vector2(0, 2), PLAYER_START_FACING)
	spawns.add_child(default_marker)
	default_marker.owner = root
	var from_forest := _spawn_marker("from_forest", _cell_center(FARM_FROM_FOREST_SPAWN_CELL), FARM_FROM_FOREST_FACING)
	spawns.add_child(from_forest)
	from_forest.owner = root
	print("Spawns da fazenda: default=%s, from_forest=%s." % [default_marker.position, from_forest.position])


func _spawn_marker(marker_name: String, marker_position: Vector2, facing_rotation: float) -> Marker2D:
	var marker := Marker2D.new()
	marker.name = marker_name
	marker.position = marker_position
	marker.rotation = facing_rotation
	return marker


func _place_farm(root: Node2D, occupied: Dictionary) -> void:
	# Canteiro (FarmingField): indicador de selecao + grade de lotes de plantio.
	var field := Node2D.new()
	field.name = "FarmingField"
	field.set_script(load(FARM_FIELD_SCRIPT_PATH))
	root.add_child(field)
	field.owner = root

	var cursor := Sprite2D.new()
	cursor.name = "Cursor"
	cursor.texture = load(PLOT_CURSOR_TEXTURE_PATH)
	cursor.z_index = 5
	cursor.visible = false
	field.add_child(cursor)
	cursor.owner = root

	var plot_scene: PackedScene = load(PLOT_SCENE_PATH)
	var count := 0
	for row in FARM_ROWS:
		for column in FARM_COLUMNS:
			var cell := FARM_ORIGIN + Vector2i(column, row)
			if _is_path(cell) or occupied.has(cell):
				push_warning("Lote de plantio ignorado em %s (célula ocupada ou trilha)." % cell)
				continue
			occupied[cell] = true
			count += 1
			var plot := plot_scene.instantiate() as Node2D
			plot.name = "Plot_%03d" % count
			plot.position = _cell_center(cell)
			field.add_child(plot)
			plot.owner = root

	# Corredor de grama ao redor do canteiro: sem props nem decoracoes.
	for y in range(FARM_ORIGIN.y - FARM_MARGIN, FARM_ORIGIN.y + FARM_ROWS + FARM_MARGIN):
		for x in range(FARM_ORIGIN.x - FARM_MARGIN, FARM_ORIGIN.x + FARM_COLUMNS + FARM_MARGIN):
			var cell := Vector2i(x, y)
			if not _is_path(cell):
				occupied[cell] = true
	print("Canteiro: %d lotes (%dx%d) a partir de %s." % [count, FARM_COLUMNS, FARM_ROWS, FARM_ORIGIN])


func _place_sell_box(entities: Node2D, root: Node2D, occupied: Dictionary) -> void:
	# Ponto de venda da fazenda: o jogador interage com E para vender produtos.
	if _is_path(SELL_BOX_CELL) or occupied.has(SELL_BOX_CELL):
		push_warning("Caixa de vendas ignorada em %s (célula ocupada ou trilha)." % SELL_BOX_CELL)
		return
	occupied[SELL_BOX_CELL] = true
	var box_scene: PackedScene = load(SELL_BOX_SCENE_PATH)
	var box := box_scene.instantiate() as Node2D
	box.name = "SellBox"
	# Posicao fixa (sem jitter): base apoiada na parte de baixo da celula.
	box.position = _cell_center(SELL_BOX_CELL) + Vector2(0, 5)
	entities.add_child(box)
	box.owner = root
	print("Caixa de vendas em %s (%s)." % [SELL_BOX_CELL, box.position])


func _place_props(entities: Node2D, root: Node2D, occupied: Dictionary) -> void:
	var tree_scene: PackedScene = load(TREE_SCENE_PATH)
	var rock_scene: PackedScene = load(ROCK_SCENE_PATH)
	var bush_scene: PackedScene = load(BUSH_SCENE_PATH)
	var placements: Array[Dictionary] = []

	# 1) Cercado de arvores nas bordas do mapa (limite natural do cenario).
	for y in MAP_HEIGHT:
		for x in MAP_WIDTH:
			var cell := Vector2i(x, y)
			var ring: int = mini(mini(x, MAP_WIDTH - 1 - x), mini(y, MAP_HEIGHT - 1 - y))
			if ring >= BORDER_RINGS:
				continue
			if ring == 1 and _rng.randf() > INNER_RING_TREE_CHANCE:
				continue
			occupied[cell] = true
			placements.append(_placement(tree_scene, "Tree", _tree_position(cell), _rng.randf() < 0.5))

	# 2) Arvores marcadas a mao (proximas as trilhas/clareiras).
	for cell in FEATURE_TREES:
		_add_feature(placements, occupied, tree_scene, "Tree", cell, _tree_position(cell), _rng.randf() < 0.5)

	# 3) Bosques internos.
	for rect in GROVES:
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				var cell := Vector2i(x, y)
				if _is_path(cell) or occupied.has(cell):
					continue
				if _rng.randf() > GROVE_TREE_CHANCE:
					continue
				occupied[cell] = true
				placements.append(_placement(tree_scene, "Tree", _tree_position(cell), _rng.randf() < 0.5))

	# 4) Pedras e arbustos marcados a mao.
	for cell in FEATURE_ROCKS:
		_add_feature(placements, occupied, rock_scene, "Rock", cell, _small_prop_position(cell), false)
	for cell in FEATURE_BUSHES:
		_add_feature(placements, occupied, bush_scene, "Bush", cell, _small_prop_position(cell), _rng.randf() < 0.5)

	# 5) Pedras e arbustos espalhados.
	for i in RANDOM_ROCKS:
		var cell := _random_open_cell(occupied)
		if cell.x < 0:
			break
		occupied[cell] = true
		placements.append(_placement(rock_scene, "Rock", _small_prop_position(cell), false))
	for i in RANDOM_BUSHES:
		var cell := _random_open_cell(occupied)
		if cell.x < 0:
			break
		occupied[cell] = true
		placements.append(_placement(bush_scene, "Bush", _small_prop_position(cell), _rng.randf() < 0.5))

	# Instancia as props na camada com Y-sort.
	var counters := {"Tree": 0, "Rock": 0, "Bush": 0}
	for placement in placements:
		var kind: String = placement["kind"]
		counters[kind] += 1
		var node := (placement["scene"] as PackedScene).instantiate() as Node2D
		node.name = "%s_%03d" % [kind, counters[kind]]
		node.position = placement["position"]
		if placement["flip"]:
			node.scale = Vector2(-1, 1)
		entities.add_child(node)
		node.owner = root
	print("Props: %d árvores, %d pedras, %d arbustos." % [counters["Tree"], counters["Rock"], counters["Bush"]])


func _add_feature(placements: Array[Dictionary], occupied: Dictionary, scene: PackedScene,
		kind: String, cell: Vector2i, position: Vector2, flip: bool) -> void:
	if _is_path(cell):
		push_warning("%s marcada sobre o caminho em %s - ignorada." % [kind, cell])
		return
	if occupied.has(cell):
		return
	occupied[cell] = true
	placements.append(_placement(scene, kind, position, flip))


func _placement(scene: PackedScene, kind: String, position: Vector2, flip: bool) -> Dictionary:
	return {"scene": scene, "kind": kind, "position": position, "flip": flip}


func _tree_position(cell: Vector2i) -> Vector2:
	# Base do tronco fica perto da parte de baixo do tile, com pequeno jitter.
	return Vector2(
		cell.x * TILE_SIZE + 8 + _rng.randi_range(-2, 2),
		cell.y * TILE_SIZE + 12 + _rng.randi_range(-2, 2))


func _small_prop_position(cell: Vector2i) -> Vector2:
	return Vector2(
		cell.x * TILE_SIZE + 8 + _rng.randi_range(-2, 2),
		cell.y * TILE_SIZE + 13 + _rng.randi_range(-1, 1))


func _random_open_cell(occupied: Dictionary) -> Vector2i:
	for attempt in 200:
		var cell := Vector2i(
			_rng.randi_range(RANDOM_PROP_MARGIN, MAP_WIDTH - 1 - RANDOM_PROP_MARGIN),
			_rng.randi_range(RANDOM_PROP_MARGIN, MAP_HEIGHT - 1 - RANDOM_PROP_MARGIN))
		if _is_path(cell) or occupied.has(cell):
			continue
		return cell
	return Vector2i(-1, -1)


func _paint_decor(decor: TileMapLayer, occupied: Dictionary) -> void:
	for y in range(BORDER_RINGS, MAP_HEIGHT - BORDER_RINGS):
		for x in range(BORDER_RINGS, MAP_WIDTH - BORDER_RINGS):
			var cell := Vector2i(x, y)
			if _is_path(cell) or occupied.has(cell):
				continue
			var near_path := false
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if dx == 0 and dy == 0:
						continue
					if _is_path(cell + Vector2i(dx, dy)):
						near_path = true
			var chance := DECOR_CHANCE_PATH_SIDE if near_path else DECOR_CHANCE_OPEN
			if _rng.randf() > chance:
				continue
			decor.set_cell(cell, 0, _decor_atlas_coords(near_path))


func _decor_atlas_coords(near_path: bool) -> Vector2i:
	var roll := _rng.randf()
	if near_path:
		# Perto das trilhas predominam flores e tufos de grama alta.
		if roll < 0.4:
			return DECOR_FLOWER_PINK
		if roll < 0.7:
			return DECOR_FLOWER_YELLOW
		if roll < 0.9:
			return DECOR_FLOWER_WHITE
		return DECOR_TALL_GRASS_A
	if roll < 0.25:
		return DECOR_TALL_GRASS_A
	if roll < 0.5:
		return DECOR_TALL_GRASS_B
	if roll < 0.68:
		return DECOR_FLOWER_WHITE
	if roll < 0.8:
		return DECOR_PEBBLES_A
	if roll < 0.9:
		return DECOR_PEBBLES_B
	return DECOR_TWIG


func _is_path(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= MAP_WIDTH or cell.y >= MAP_HEIGHT:
		return false
	for rect in PATH_RECTS:
		if rect.has_point(cell):
			return true
	return false


func _cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * TILE_SIZE + TILE_SIZE * 0.5, cell.y * TILE_SIZE + TILE_SIZE * 0.5)


func _cell_hash(cell: Vector2i) -> int:
	var value: int = cell.x * 73856093 ^ cell.y * 19349663
	return absi(value ^ (value >> 7))


# ------------------------------------------------------------ floresta (Etapa 4)

func _build_forest_tileset() -> void:
	# TileSet proprio da floresta: grama/musgo/folhagem, terra com franja de
	# grama escura e decoracoes (ver forest_atlas.png em generate_pixel_art.gd).
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load(FOREST_ATLAS_PATH)
	atlas.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	# Linha 0: grama (0..3), musgo (4..5), folhagem seca (6..7), terra e cantos (8..15).
	for column in 16:
		atlas.create_tile(Vector2i(column, 0))
	# Linha 1: terra com borda de grama da floresta (16 mascaras de vizinhanca).
	for column in 16:
		atlas.create_tile(Vector2i(column, 1))
	# Linha 2: decoracoes da floresta (0..7) e capim alto das manchas de encontro
	# (8..15, Etapa 7).
	for column in 16:
		atlas.create_tile(Vector2i(column, 2))
	tileset.add_source(atlas, 0)
	_save_resource(tileset, FOREST_TILESET_PATH)


func _build_forest_scene() -> void:
	_forest_paths.clear()
	for i in FOREST_TRAILS.size():
		_carve_forest_trail(FOREST_TRAILS[i], i in FOREST_WIDE_TRAILS)
	var root := Node2D.new()
	root.name = "Forest"
	root.set_script(load(REGION_BASE_SCRIPT_PATH))
	root.set("region_id", &"forest")

	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(FOREST_TILESET_PATH)
	root.add_child(ground)
	ground.owner = root
	_paint_forest_ground(ground)

	var decor := TileMapLayer.new()
	decor.name = "Decor"
	decor.tile_set = load(FOREST_TILESET_PATH)
	root.add_child(decor)
	decor.owner = root

	# Sombras de copa: camada sem Y-sort, desenhada sobre o chao e sob as props.
	var shadows := Node2D.new()
	shadows.name = "Shadows"
	root.add_child(shadows)
	shadows.owner = root

	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	entities.owner = root

	_place_forest_gate(entities, root)
	var placed: Dictionary = {}
	_place_forest_props(entities, shadows, root, placed)
	_paint_forest_decor(decor, placed)
	# Etapa 7: manchas de capim alto (encontros selvagens) por cima do decor.
	_place_forest_grass_encounter(root, _paint_forest_grass_patches(decor))
	_place_forest_spawns(root)
	# Grama V3 (2026-12-20): chao vira terra, grama/musgo/folhas e o capim alto
	# viram PNGs por cima (tools/grass_overlay.gd; os PNGs vem de
	# tools/generate_grass_overlay.gd -- art, que le' estas celulas da cena).
	GrassOverlay.apply_forest(root, Vector2i(FOREST_WIDTH, FOREST_HEIGHT), GrassOverlay.forest_cells(root), 20261221)
	# Tamanho e cor de cada pedra (2026-12-21); usa as celulas da grama acima.
	RockLayout.assign(entities, RockLayout.FOREST_QUOTA, RockLayout.FOREST_SEED,
		RockLayout.forest_paths(root.get_node("GrassOverlay"), Vector2i(FOREST_WIDTH, FOREST_HEIGHT)))

	var packed := PackedScene.new()
	var pack_err := packed.pack(root)
	if pack_err != OK:
		push_error("Falha ao empacotar a cena da floresta (erro %d)" % pack_err)
		root.free()
		return
	_save_resource(packed, FOREST_SCENE_PATH)
	root.free()


func _carve_forest_trail(points: Array, wide: bool) -> void:
	for i in range(points.size() - 1):
		var from: Vector2i = points[i]
		var to: Vector2i = points[i + 1]
		var delta := to - from
		var steps := maxi(absi(delta.x), absi(delta.y)) * 2
		if steps <= 0:
			continue
		var dir := Vector2(delta).normalized()
		var perp := Vector2(-dir.y, dir.x)
		for s in range(steps + 1):
			var t := float(s) / float(steps)
			var pos := Vector2(from) + Vector2(delta) * t
			# Desvio organico perpendicular: o caminho serpenteia em vez de ser reto.
			var wobble := float(_forest_hash(int(pos.x * 0.8), int(pos.y * 0.8), 31) % 3) - 1.0
			pos += perp * wobble * 0.28
			_forest_carve_cell(Vector2i(roundi(pos.x), roundi(pos.y)))
			# Largura variavel: 3 tiles nas trilhas principais, 2 nas secundarias.
			var flip := 1.0 if (_forest_hash(i, floori(float(s) / 7.0), 53) % 2) == 0 else -1.0
			if wide:
				_forest_carve_cell(Vector2i(roundi(pos.x + perp.x), roundi(pos.y + perp.y)))
				_forest_carve_cell(Vector2i(roundi(pos.x - perp.x), roundi(pos.y - perp.y)))
			else:
				_forest_carve_cell(Vector2i(roundi(pos.x + perp.x * flip), roundi(pos.y + perp.y * flip)))


func _forest_carve_cell(cell: Vector2i) -> void:
	if not _forest_in_bounds(cell):
		return
	_forest_paths[cell] = true


func _forest_in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < FOREST_WIDTH and cell.y < FOREST_HEIGHT


func _is_forest_path(cell: Vector2i) -> bool:
	return _forest_paths.has(cell)


func _is_forest_clearing(cell: Vector2i) -> bool:
	if not _forest_in_bounds(cell):
		return false
	for clearing in FOREST_CLEARINGS:
		var center: Vector2i = clearing["center"]
		var radius: float = clearing["radius"]
		var wobble := float((_forest_hash(cell.x, cell.y, 71) % 3) - 1) * 0.55
		if Vector2(cell - center).length() <= radius + wobble:
			return true
	return false


func _is_forest_open(cell: Vector2i) -> bool:
	if _is_forest_path(cell) or FOREST_ENTRY_RECT.has_point(cell) or FOREST_EDGE_EXIT_RECT.has_point(cell):
		return true
	return _is_forest_clearing(cell)


func _is_forest_shoulder(cell: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			if _is_forest_open(cell + Vector2i(dx, dy)):
				return true
	return false


func _paint_forest_ground(ground: TileMapLayer) -> void:
	for y in FOREST_HEIGHT:
		for x in FOREST_WIDTH:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, 0, _forest_ground_coords(cell))


func _forest_ground_coords(cell: Vector2i) -> Vector2i:
	if _is_forest_path(cell):
		return _forest_path_coords(cell)
	if _is_forest_clearing(cell) or FOREST_ENTRY_RECT.has_point(cell):
		# Chao das clareiras: grama rasteira da floresta.
		return Vector2i(_forest_hash(cell.x, cell.y, 11) % 4, 0)
	var moss := _forest_value_noise(float(cell.x) / 4.5 + 60.0, float(cell.y) / 4.5 + 30.0, 601)
	if moss > 0.63:
		return Vector2i(4 + _forest_hash(cell.x, cell.y, 13) % 2, 0)
	var litter := _forest_value_noise(float(cell.x) / 5.5 + 140.0, float(cell.y) / 5.5 + 31.0, 617)
	if litter > 0.64:
		return Vector2i(6 + _forest_hash(cell.x, cell.y, 17) % 2, 0)
	return Vector2i(_forest_hash(cell.x, cell.y, 11) % 4, 0)


func _forest_path_coords(cell: Vector2i) -> Vector2i:
	# bits: 1 = topo, 2 = direita, 4 = base, 8 = esquerda.
	var mask := 0
	if _is_forest_path(cell + Vector2i.UP):
		mask |= 1
	if _is_forest_path(cell + Vector2i.RIGHT):
		mask |= 2
	if _is_forest_path(cell + Vector2i.DOWN):
		mask |= 4
	if _is_forest_path(cell + Vector2i.LEFT):
		mask |= 8
	if mask != 15:
		return Vector2i(mask, 1)
	if not _is_forest_path(cell + Vector2i(-1, -1)):
		return Vector2i(12, 0)
	if not _is_forest_path(cell + Vector2i(1, -1)):
		return Vector2i(13, 0)
	if not _is_forest_path(cell + Vector2i(1, 1)):
		return Vector2i(14, 0)
	if not _is_forest_path(cell + Vector2i(-1, 1)):
		return Vector2i(15, 0)
	return Vector2i(8 + _forest_hash(cell.x, cell.y, 19) % 4, 0)


func _forest_hash(x: int, y: int, seed: int) -> int:
	var value: int = (x * 73856093) ^ (y * 19349663) ^ (seed * 83492791)
	return absi(value ^ (value >> 7))


func _forest_value_noise(x: float, y: float, seed: int) -> float:
	# Ruido de valor (lattice com interpolacao suave): bosques e clareiras organicos.
	var x0 := floori(x)
	var y0 := floori(y)
	var tx := x - float(x0)
	var ty := y - float(y0)
	tx = tx * tx * (3.0 - 2.0 * tx)
	ty = ty * ty * (3.0 - 2.0 * ty)
	var v00 := float(_forest_hash(x0, y0, seed) % 1000) / 999.0
	var v10 := float(_forest_hash(x0 + 1, y0, seed) % 1000) / 999.0
	var v01 := float(_forest_hash(x0, y0 + 1, seed) % 1000) / 999.0
	var v11 := float(_forest_hash(x0 + 1, y0 + 1, seed) % 1000) / 999.0
	return lerpf(lerpf(v00, v10, tx), lerpf(v01, v11, tx), ty)


func _place_forest_gate(entities: Node2D, root: Node2D) -> void:
	# Porteira oeste da floresta: volta para a fazenda (regiao "farm").
	var gate_scene: PackedScene = load(REGION_EXIT_SCENE_PATH)
	var gate := gate_scene.instantiate() as Node2D
	gate.name = "ExitToFarm"
	gate.position = FOREST_GATE_POSITION
	gate.set("target_region", FOREST_GATE_TARGET_REGION)
	gate.set("target_spawn", FOREST_GATE_TARGET_SPAWN)
	gate.set("sprite_texture", load(GATE_FOREST_TEXTURE_PATH))
	gate.set("walk_through", true)
	gate.set("trigger_size", Vector2(16, 64))
	entities.add_child(gate)
	gate.owner = root
	print("Saída da floresta -> %s em %s." % [FOREST_GATE_TARGET_REGION, gate.position])


func _place_forest_props(entities: Node2D, shadows: Node2D, root: Node2D, placed: Dictionary) -> void:
	var scenes := {
		"TreeBig": load(TREE_BIG_SCENE_PATH) as PackedScene,
		"Pine": load(PINE_SCENE_PATH) as PackedScene,
		"Tree": load(TREE_SCENE_PATH) as PackedScene,
		"Bush": load(BUSH_SCENE_PATH) as PackedScene,
		"BushForest": load(BUSH_FOREST_SCENE_PATH) as PackedScene,
		"Rock": load(ROCK_SCENE_PATH) as PackedScene,
		"RockMossy": load(ROCK_MOSSY_SCENE_PATH) as PackedScene,
	}
	var placements: Array[Dictionary] = []
	# 1) Muralha de arvores nas bordas (limite natural e selado do mapa).
	for y in FOREST_HEIGHT:
		for x in FOREST_WIDTH:
			var cell := Vector2i(x, y)
			var ring := mini(mini(x, FOREST_WIDTH - 1 - x), mini(y, FOREST_HEIGHT - 1 - y))
			if ring >= FOREST_BORDER_RINGS or _is_forest_open(cell):
				continue
			# Fileiras externas da muralha (ring 2/3) nao invadem a vizinhanca
			# imediata de clareiras/trilhas (mantem a entrada da floresta limpa).
			if ring >= 2 and _is_forest_shoulder(cell):
				continue
			var chance := 1.0 if ring < 2 else (0.58 if ring == 2 else 0.30)
			if _forest_rng.randf() > chance:
				continue
			placed[cell] = true
			var kind := _forest_species_for(cell, 30)
			placements.append(_forest_placement(scenes[kind], kind, _forest_tree_position(cell),
				_forest_rng.randf() < 0.5, _forest_rng.randf() < 0.30, _forest_shadow_scale(kind)))
	# 2) Interior: bosques por ruido + arbustos e pedras espalhados.
	for y in FOREST_HEIGHT:
		for x in FOREST_WIDTH:
			var cell := Vector2i(x, y)
			if placed.has(cell) or _is_forest_open(cell) or _is_forest_shoulder(cell):
				continue
			var density := _forest_value_noise(float(x) / 7.5 + 13.0, float(y) / 7.5 + 7.0, 401)
			var tree_chance := FOREST_NOISE_TREE_MIN + (FOREST_NOISE_TREE_MAX - FOREST_NOISE_TREE_MIN) * pow(density, 1.35)
			if _forest_rng.randf() < tree_chance:
				placed[cell] = true
				var pine_bias := 20 + int(45.0 * _forest_value_noise(float(x) / 12.0 + 51.0, float(y) / 12.0 + 23.0, 433))
				var tree_kind := _forest_species_for(cell, pine_bias)
				placements.append(_forest_placement(scenes[tree_kind], tree_kind, _forest_tree_position(cell),
					_forest_rng.randf() < 0.5, _forest_rng.randf() < FOREST_SHADOW_CHANCE, _forest_shadow_scale(tree_kind)))
				continue
			var roll := _forest_rng.randf()
			if roll < FOREST_BUSH_CHANCE:
				placed[cell] = true
				var bush_kind := "BushForest" if _forest_rng.randf() < 0.55 else "Bush"
				placements.append(_forest_placement(scenes[bush_kind], bush_kind,
					_forest_small_prop_position(cell), _forest_rng.randf() < 0.5, false, 0.0))
			elif roll < FOREST_BUSH_CHANCE + FOREST_ROCK_CHANCE:
				placed[cell] = true
				var rock_kind := "RockMossy" if _forest_rng.randf() < 0.6 else "Rock"
				placements.append(_forest_placement(scenes[rock_kind], rock_kind,
					_forest_small_prop_position(cell), false, false, 0.0))
	# Instancia props (Y-sort) e sombras de copa (camada propria, abaixo de Entities).
	var counters := {}
	var shadow_count := 0
	for placement in placements:
		var kind: String = placement["kind"]
		counters[kind] = int(counters.get(kind, 0)) + 1
		var node := (placement["scene"] as PackedScene).instantiate() as Node2D
		node.name = "%s_%03d" % [kind, counters[kind]]
		node.position = placement["position"]
		if placement["flip"]:
			node.scale = Vector2(-1, 1)
		entities.add_child(node)
		node.owner = root
		if placement["shadow"]:
			shadow_count += 1
			var shadow := Sprite2D.new()
			shadow.name = "Shadow_%03d" % shadow_count
			shadow.texture = load(CANOPY_SHADOW_TEXTURE_PATH)
			var shadow_scale: float = placement["shadow_scale"]
			shadow.scale = Vector2(shadow_scale, shadow_scale)
			shadow.position = (placement["position"] as Vector2) + Vector2(-2, 0)
			shadows.add_child(shadow)
			shadow.owner = root
	print("Floresta: %d props (%s), %d sombras." % [placements.size(), str(counters), shadow_count])


func _forest_species_for(cell: Vector2i, pine_percent: int) -> String:
	var h := _forest_hash(cell.x, cell.y, 211) % 100
	if h < pine_percent:
		return "Pine"
	if h < pine_percent + 52:
		return "TreeBig"
	return "Tree"


func _forest_shadow_scale(kind: String) -> float:
	if kind == "TreeBig":
		return 1.0
	if kind == "Pine":
		return 0.82
	return 0.72


func _forest_placement(scene: PackedScene, kind: String, position: Vector2, flip: bool,
		shadow: bool, shadow_scale: float) -> Dictionary:
	return {
		"scene": scene,
		"kind": kind,
		"position": position,
		"flip": flip,
		"shadow": shadow,
		"shadow_scale": shadow_scale,
	}


func _forest_tree_position(cell: Vector2i) -> Vector2:
	return Vector2(
		cell.x * TILE_SIZE + 8 + _forest_rng.randi_range(-2, 2),
		cell.y * TILE_SIZE + 12 + _forest_rng.randi_range(-2, 2))


func _forest_small_prop_position(cell: Vector2i) -> Vector2:
	return Vector2(
		cell.x * TILE_SIZE + 8 + _forest_rng.randi_range(-2, 2),
		cell.y * TILE_SIZE + 13 + _forest_rng.randi_range(-1, 1))


func _paint_forest_decor(decor: TileMapLayer, placed: Dictionary) -> void:
	for y in FOREST_HEIGHT:
		for x in FOREST_WIDTH:
			var cell := Vector2i(x, y)
			if _is_forest_path(cell) or placed.has(cell):
				continue
			var near_path := false
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if dx == 0 and dy == 0:
						continue
					if _is_forest_path(cell + Vector2i(dx, dy)):
						near_path = true
			var open := _is_forest_clearing(cell) or FOREST_ENTRY_RECT.has_point(cell)
			var chance := FOREST_DECOR_DEEP_CHANCE
			if near_path:
				chance = FOREST_DECOR_PATH_CHANCE
			elif open:
				chance = FOREST_DECOR_OPEN_CHANCE
			if _forest_rng.randf() > chance:
				continue
			var roll := _forest_rng.randf()
			var coords: Vector2i
			if near_path:
				# Bordas das trilhas: samambaias, capim, campainhas e folhas.
				coords = _forest_decor_pick(roll, [0, 1, 4, 5, 6, 7, 0, 1])
			elif open:
				# Clareiras: campainhas e samambaias espalhadas.
				coords = _forest_decor_pick(roll, [6, 0, 4, 7, 1, 6])
			else:
				# Interior da mata: folhas caidas, cogumelos e samambaias.
				coords = _forest_decor_pick(roll, [7, 2, 3, 0, 7, 2])
			decor.set_cell(cell, 0, coords)


func _forest_decor_pick(roll: float, choices: Array) -> Vector2i:
	var index: int = mini(int(roll * float(choices.size())), choices.size() - 1)
	return Vector2i(int(choices[index]), 2)


## Celulas das manchas de capim alto (Etapa 7), em tiles. Deterministico (sem
## RNG): cada mancha e' uma elipse com borda organica dentro de uma clareira,
## nunca em cima de trilha, porteira ou celula com prop.
func _forest_grass_patch_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var seen: Dictionary = {}
	for patch: Dictionary in FOREST_GRASS_PATCHES:
		var center: Vector2i = patch["center"]
		var radius: float = patch["radius"]
		var reach: int = int(ceil(radius)) + 1
		for dy in range(-reach, reach + 1):
			for dx in range(-reach, reach + 1):
				var cell := center + Vector2i(dx, dy)
				if seen.has(cell) or not _forest_in_bounds(cell):
					continue
				if _is_forest_path(cell) or FOREST_ENTRY_RECT.has_point(cell):
					continue
				# So' em clareira aberta: garante que nenhuma prop obstrui o capim.
				if not _is_forest_clearing(cell):
					continue
				var wobble := float((_forest_hash(cell.x, cell.y, 97) % 3) - 1) * 0.35
				if Vector2(cell - center).length() > radius + wobble:
					continue
				seen[cell] = true
				cells.append(cell)
	return cells


## Pinta as celulas de capim alto no Decor com os tiles fechados (linha 2,
## colunas 8..15) e devolve as celulas em PackedVector2Array para o no de
## encontros da cena.
func _paint_forest_grass_patches(decor: TileMapLayer) -> PackedVector2Array:
	var packed := PackedVector2Array()
	var cells: Array[Vector2i] = _forest_grass_patch_cells()
	for cell: Vector2i in cells:
		var variant: int = _forest_hash(cell.x, cell.y, 109) % FOREST_DENSE_GRASS_VARIANTS
		decor.set_cell(cell, 0, Vector2i(FOREST_DENSE_GRASS_FIRST_COLUMN + variant, 2))
		packed.append(Vector2(cell.x, cell.y))
	print("Floresta: %d células de capim alto em %d manchas." % [packed.size(), FOREST_GRASS_PATCHES.size()])
	return packed


## No GrassEncounters (Etapa 7): observa o jogador no capim alto e sorteia
## criaturas selvagens. Nao entra no grupo "encounters", nao tem monstro fixo
## nem sprite no mundo: apenas as celulas das manchas e a regiao.
func _place_forest_grass_encounter(root: Node2D, cells: PackedVector2Array) -> void:
	var node := Node2D.new()
	node.name = "GrassEncounters"
	node.set_script(load(GRASS_ENCOUNTER_SCRIPT_PATH))
	node.set("region_id", &"forest")
	node.set("patch_cells", cells)
	root.add_child(node)
	node.owner = root
	# O no so' entra na arvore quando a cena e' instanciada: aqui o _ready ainda
	# nao rodou, entao o total vem das celulas passadas para o patch_cells.
	print("GrassEncounters: %d células de capim alto na floresta." % cells.size())


func _place_forest_spawns(root: Node2D) -> void:
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)
	spawns.owner = root
	var spawn_position := _cell_center(FOREST_SPAWN_CELL)
	for marker_name: String in ["default", "from_farm"]:
		var marker := _spawn_marker(marker_name, spawn_position, FOREST_SPAWN_FACING)
		spawns.add_child(marker)
		marker.owner = root
	print("Spawns da floresta em %s." % spawn_position)
