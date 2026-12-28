extends SceneTree
## Personagens no estilo de 76 px (2026-12-27): monta o SpriteFrames de cada
## folha desenhada em art_src/characters/novo/ (Node puro, sem dependencias).
##
## 1. FOLHAS=1 node art_src/characters/novo/vistas.mjs <pasta>        (moradores)
##    FOLHAS=1 node art_src/characters/novo/jovens_vistas.mjs <pasta> (jovens)
##    FOLHAS=1 node art_src/characters/novo/protagonista.mjs <pasta>  (protagonista)
## 2. copiar os *.png para os caminhos de CHARACTERS
## 3. godot --headless --path . --import
## 4. godot --headless --path . --script res://tools/generate_fine_characters.gd
##
## Folha: linhas baixo, esquerda, direita, cima (2 parado + 6 andando); a 5a
## linha tem sentado (baixo, esquerda, direita, cima) e o trabalho (2 quadros).

const CELL := Vector2i(64, 88)
## Do meio do quadro ate' a sola (linha 84).
const FEET := Vector2(0, -41)
const DIRECTIONS: Array[String] = ["down", "left", "right", "up"]
const NPC_DIR := "res://assets/characters/npc/"
## Folha -> quadros. "work" e' o trabalho (2 quadros), so' de quem tem um.
const CHARACTERS: Array[Dictionary] = [
	{"sheet": "res://art/beach/anselmo_sheet.png", "frames": "res://art/beach/anselmo_frames.tres", "work": &"fish_down"},
	{"sheet": "res://art/characters/lauro_sheet.png", "frames": NPC_DIR + "lauro_frames.tres"},
	{"sheet": "res://art/characters/bras_sheet.png", "frames": NPC_DIR + "bras_frames.tres"},
	{"sheet": "res://art/characters/clara_sheet.png", "frames": NPC_DIR + "clara_frames.tres"},
	{"sheet": "res://art/characters/lena_sheet.png", "frames": NPC_DIR + "lena_frames.tres"},
	{"sheet": "res://art/characters/dalva_sheet.png", "frames": NPC_DIR + "dalva_frames.tres"},
	{"sheet": "res://art/characters/rosa_sheet.png", "frames": NPC_DIR + "rosa_frames.tres"},
	{"sheet": "res://art/characters/tito_sheet.png", "frames": NPC_DIR + "tito_frames.tres"},
	{"sheet": "res://art/characters/iara_sheet.png", "frames": NPC_DIR + "iara_frames.tres"},
	{"sheet": "res://art/characters/lia_sheet.png", "frames": NPC_DIR + "lia_frames.tres"},
	{"sheet": "res://art/characters/joca_sheet.png", "frames": NPC_DIR + "joca_frames.tres"},
	{"sheet": "res://art/characters/nilo_sheet.png", "frames": "res://art/tavern/nilo_frames.tres"},
	{"sheet": "res://art/characters/tiao_sheet.png", "frames": "res://art/ranch/tiao_frames.tres"},
	{"sheet": "res://art/characters/mascate_sheet.png", "frames": "res://art/village/mascate_frames.tres"},
	{"sheet": "res://art/characters/aurora_sheet.png", "frames": "res://art/heart/aurora_frames.tres"},
	# Jovens da vila e o Valentim (2026-12-27): art_src/characters/novo/jovens_vistas.mjs.
	{"sheet": "res://art/characters/sandy_sheet.png", "frames": "res://art/village/youth/sandy_frames.tres"},
	{"sheet": "res://art/characters/emily_sheet.png", "frames": "res://art/village/youth/emily_frames.tres"},
	{"sheet": "res://art/characters/jheny_sheet.png", "frames": "res://art/village/youth/jheny_frames.tres"},
	{"sheet": "res://art/characters/jheny_desfile_sheet.png", "frames": "res://art/village/youth/jheny_desfile_frames.tres"},
	{"sheet": "res://art/characters/alana_sheet.png", "frames": "res://art/village/youth/alana_frames.tres"},
	{"sheet": "res://art/characters/martim_sheet.png", "frames": "res://art/village/youth/martim_frames.tres"},
	{"sheet": "res://art/characters/caique_sheet.png", "frames": "res://art/village/youth/caique_frames.tres"},
	{"sheet": "res://art/characters/davi_sheet.png", "frames": "res://art/village/youth/davi_frames.tres"},
	{"sheet": "res://art/characters/ravi_sheet.png", "frames": "res://art/village/youth/ravi_frames.tres"},
	{"sheet": "res://art/characters/valentim_sheet.png", "frames": "res://art/village/youth/valentim_frames.tres"},
	{"sheet": "res://art/characters/player/overall_spiky.png", "frames": "res://assets/characters/player/player_frames.tres",
		"swing": "res://art/characters/player/overall_spiky_swing.png"},
]
## Golpes do protagonista: quadro maior com os pes 41 abaixo do meio, uma linha
## por ferramenta e direcao; o impacto e' o quadro 4 (ToolSwing.IMPACT_FRAME).
const SWING_CELL := Vector2i(144, 152)
const SWING_TOOLS: Array[String] = ["axe", "pickaxe", "watering_can", "hoe", "sickle"]
const SWING_TIMES: Array[float] = [0.5, 0.7, 1.1, 0.5, 1.5, 0.9]
const SWING_FPS := 10.0


func _initialize() -> void:
	var failures := 0
	for data in CHARACTERS:
		var err := ResourceSaver.save(_build(data), data["frames"])
		print("%s: %s" % [data["frames"], error_string(err)])
		failures += int(err != OK)
	quit(failures)


func _build(data: Dictionary) -> SpriteFrames:
	var sheet := load(data["sheet"]) as Texture2D
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	frames.set_meta(FineSprite.META_OFFSET, FEET)
	for row in DIRECTIONS.size():
		_add(frames, sheet, "idle_" + DIRECTIONS[row], 1.6, row, [0, 1])
		_add(frames, sheet, "walk_" + DIRECTIONS[row], 8.0, row, [2, 3, 4, 5, 6, 7])
		_add(frames, sheet, "sit_" + DIRECTIONS[row], 1.0, 4, [row])
	if data.has("work"):
		_add(frames, sheet, data["work"], 1.2, 4, [4, 5])
	if data.has("swing"):
		_add_swings(frames, load(data["swing"]) as Texture2D)
	return frames


func _add_swings(frames: SpriteFrames, sheet: Texture2D) -> void:
	for tool in SWING_TOOLS.size():
		for side in DIRECTIONS.size():
			var anim := StringName("%s_%s" % [SWING_TOOLS[tool], DIRECTIONS[side]])
			frames.add_animation(anim)
			frames.set_animation_speed(anim, SWING_FPS)
			frames.set_animation_loop(anim, false)
			for i in SWING_TIMES.size():
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(Vector2i(i, tool * DIRECTIONS.size() + side) * SWING_CELL, SWING_CELL)
				frames.add_frame(anim, atlas, SWING_TIMES[i])


func _add(frames: SpriteFrames, sheet: Texture2D, anim: StringName, fps: float, row: int, columns: Array) -> void:
	frames.add_animation(anim)
	frames.set_animation_speed(anim, fps)
	frames.set_animation_loop(anim, true)
	for column: int in columns:
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(Vector2i(column, row) * CELL, CELL)
		frames.add_frame(anim, atlas)
