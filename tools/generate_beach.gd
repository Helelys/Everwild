extends SceneTree
## Praia ao sul da vila e a leste da floresta (2026-12-22), em tres fases (os
## PNGs precisam ser importados entre "art" e "scenes"):
##   godot --headless --path . --script res://tools/generate_beach.gd -- forest
##   godot --headless --path . --script res://tools/generate_grass_overlay.gd -- art
##   godot --headless --path . --script res://tools/generate_beach.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_beach.gd -- scenes
##   godot --headless --path . --script res://tools/generate_town.gd -- scenes town
## "forest": abre a trilha leste da floresta (tira arvores, vira trilha nas
## celulas da grama guardadas no GrassOverlay, poe a saida e a chegada).
## "art": coqueiros, coco, mar animado, respingos, ondas, areia, grama, pocas
## e a placa (tools/beach_art.gd) em res://art/beach/, e o paredao da
## cidade com a passagem sul (tools/cliff_art.gd).
## "scenes": TileSet do paredao da cidade, a cena do coqueiro e o mapa da praia.
##
## A praia (70x44 tiles): faixa de grama em cima (as trilhas da vila e da
## floresta e a trilha leste fechada pela placa do cemiterio), areia com
## coqueiros e pocas d'agua no meio (os Lumons de Agua aparecem nas pocas, e o
## jogador se reflete nelas) e o mar ao sul, com espuma e respingos animados na
## beira. O mar nao deixa passar; as pocas sim.

const BeachArt := preload("res://tools/beach_art.gd")
const FisherArt := preload("res://tools/fisher_art.gd")
const TownArt := preload("res://tools/town_art.gd")
const CliffArt := preload("res://tools/cliff_art.gd")
const GrassOverlay := preload("res://tools/grass_overlay.gd")
const FarmLayout := preload("res://tools/farm_layout_v2.gd")
const Palette := preload("res://scripts/art/palette.gd")

const TILE := 16
const MAP: StringName = &"beach"
const SIZE := Vector2i(70, 44)
const SEED := 20261222
const SCENE := "res://scenes/world/regions/beach.tscn"
const PALM_SCENE := "res://scenes/world/props/palm.tscn"
const FOREST_SCENE := "res://scenes/world/regions/forest.tscn"
const GROUND_TILESET := "res://assets/environment/ground_tileset.tres"
const REGION_BASE_SCRIPT := "res://scripts/world/region_base.gd"
const PALM_SCRIPT := "res://scripts/world/coconut_palm.gd"
const SIGN_SCRIPT := "res://scripts/world/notice_sign.gd"
const SPOT_SCRIPT := "res://scripts/world/interact_spot.gd"
const NPC_SCENE := "res://scenes/characters/npc.tscn"
const PLAYER_SHEET := "res://assets/characters/player/player_sheet.png"
## Folha de animacao de um morador, so' para copiar as regioes dos quadros.
const NPC_FRAMES_TEMPLATE := "res://assets/characters/npc/dalva_frames.tres"
const ENCOUNTER_SCRIPT := "res://scripts/world/grass_encounter.gd"
const PUDDLE_SCRIPT := "res://scripts/world/puddle.gd"
const GATE_SCENE := "res://scenes/world/region_exit.tscn"
const BUSH_SCENE := "res://scenes/world/props/bush.tscn"

const OUT := BeachArt.OUT_DIR
const GRASS_PNG := OUT + "beach_grass.png"
const PUDDLE_PNG := OUT + "puddle_%d.png"
const SAND_PNG := OUT + "sand.png"
const SEA_PNG := OUT + "sea_%d.png"
const SPLASH_PNG := OUT + "splash_%d.png"
const WAVE_PNG := OUT + "wave_%d.png"
const PALM_PNG := OUT + "palm_%02d.png"
const COCONUT_PNG := OUT + "coconut.png"
const SIGN_PNG := OUT + "sign.png"
const SHACK_PNG := OUT + "fisher_shack.png"
const PIER_PNG := OUT + "pier.png"
const BOAT_PNG := OUT + "boat.png"
const ROD_PNG := OUT + "fishing_rod_%d.png"
const PEDESTAL_PNG := OUT + "tide_pedestal.png"
const FISHER_SHEET := OUT + "anselmo_sheet.png"
const FISHER_FRAMES := OUT + "anselmo_frames.tres"

## Linha (tile) onde a grama vira areia, e a beira do mar (px).
const SAND_ROW := 12
const SAND_TOP_Y := 176
const SEA_TOP_Y := 544
const SEA_FRAMES := 5
const SEA_FPS := 4.0
## Trilhas de terra na grama: da vila (norte), da floresta (oeste) e a trilha
## leste ate' a placa do cemiterio.
const PATHS: Array[Rect2i] = [
	Rect2i(51, 0, 2, 13),
	Rect2i(0, 8, 24, 2), Rect2i(22, 8, 2, 5),
	Rect2i(53, 9, 15, 2),
]
## Pocas d'agua na areia (onde aparecem os Lumons de Agua), em tiles: o
## formato e' uma elipse irregular dentro de cada retangulo.
const PUDDLES: Array[Rect2i] = [
	Rect2i(5, 17, 10, 5), Rect2i(27, 22, 11, 6), Rect2i(49, 18, 10, 5), Rect2i(14, 27, 9, 4), Rect2i(57, 27, 9, 4),
]
## Faixa de agua parada do mar onde a espuma termina (px do topo do mar): acima
## dela so' a espuma, recortada, com a areia aparecendo nos vaos.
const SEA_WATER_TOP := 7
## Sem coqueiro: chegadas, a beira do mar e o largo da placa.
const CLEAR_RECTS: Array[Rect2i] = [Rect2i(47, 11, 10, 5), Rect2i(18, 11, 9, 4), Rect2i(62, 8, 8, 5),
	Rect2i(0, 26, 14, 9)]
## Cabana do pescador (pe' no meio da parede), o pier que entra no mar (centro
## e topo, px), o pescador na ponta, a vara, o barco amarrado e a chegada de
## quem volta da gruta da ilha (2026-12-22).
const SHACK_FOOT := Vector2(84, 524)
const PIER_X := 168.0
const PIER_TOP := 520.0
const FISHER_POS := Vector2(168, 626)
const BOAT_POS := Vector2(140, 630)
const FROM_BOAT_SPAWN := Vector2(168, 596)
## Coqueiros: quantidade e mistura por tamanho (indices de BeachArt.palms()).
const PALM_COUNT := 40
const PALM_SPACING := 42.0
const PALM_MIX: Array = [[[0, 1, 2, 3], 0.34], [[4, 5, 6, 7, 8], 0.38], [[9, 10, 11, 12], 0.16], [[13], 0.12]]

## Saidas, chegadas e a placa (px).
const TOWN_GATE := Vector2(832, 8)
const TOWN_GATE_TRIGGER := Vector2(64, 16)
const FROM_TOWN_SPAWN := Vector2(832, 44)
const FOREST_GATE := Vector2(8, 144)
const FOREST_GATE_TRIGGER := Vector2(16, 64)
const FROM_FOREST_SPAWN := Vector2(40, 144)
const SIGN_POSITION := Vector2(1080, 164)
const SIGN_TEXT := "Cemitério - em breve.\nA trilha ainda está fechada."
## Respingos e ondas grandes ao longe (px).
const SPLASHES: Array[Vector2] = [Vector2(120, 556), Vector2(430, 560), Vector2(760, 554), Vector2(1010, 558)]
const BIG_WAVES: Array[Vector2] = [Vector2(250, 640), Vector2(640, 660), Vector2(930, 630)]

## Floresta: a trilha leste (tiles) e o que sai do caminho (px).
const FOREST_TRAIL := Rect2i(76, 36, 14, 2)
const FOREST_CLEAR := Rect2(1196, 548, 248, 112)
const FOREST_EXIT := Vector2(1432, 592)
const FOREST_EXIT_TRIGGER := Vector2(16, 144)
const FOREST_FROM_BEACH := Vector2(1400, 592)

var _failures := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("forest"):
		_open_forest()
	if args.has("art"):
		_art()
	if args.has("scenes"):
		_scenes()
	quit(1 if _failures > 0 else 0)


# ---------------------------------------------------------------- floresta

func _open_forest() -> void:
	var root := (load(FOREST_SCENE) as PackedScene).instantiate() as Node2D
	var removed := 0
	for group_name in ["Entities", "Shadows"]:
		for child in root.get_node(group_name).get_children():
			if child is Node2D and not String(child.name).begins_with("ExitTo") \
					and FOREST_CLEAR.has_point((child as Node2D).position):
				child.get_parent().remove_child(child)
				child.free()
				removed += 1
	# A trilha: as celulas saem da grama/musgo/folhas guardadas no GrassOverlay.
	var overlay := root.get_node(GrassOverlay.NODE_NAME)
	for kind: String in ["grass", "moss", "litter"]:
		var key := StringName(kind + "_cells")
		var kept := PackedVector2Array()
		for c: Vector2 in overlay.get_meta(key, PackedVector2Array()) as PackedVector2Array:
			if not FOREST_TRAIL.has_point(Vector2i(c)):
				kept.append(c)
		overlay.set_meta(key, kept)
	var decor := root.get_node_or_null("Decor") as TileMapLayer
	if decor != null:
		for y in range(FOREST_TRAIL.position.y, FOREST_TRAIL.end.y):
			for x in range(FOREST_TRAIL.position.x, FOREST_TRAIL.end.x):
				decor.erase_cell(Vector2i(x, y))
	var entities := root.get_node("Entities") as Node2D
	var gate := entities.get_node_or_null("ExitToBeach") as Node2D
	if gate == null:
		gate = (load(GATE_SCENE) as PackedScene).instantiate() as Node2D
		gate.name = "ExitToBeach"
		entities.add_child(gate)
		gate.owner = root
	gate.position = FOREST_EXIT
	gate.set("target_region", MAP)
	gate.set("target_spawn", &"from_forest")
	gate.set("walk_through", true)
	gate.set("trigger_size", FOREST_EXIT_TRIGGER)
	var spawns := root.get_node("Spawns") as Node2D
	var marker := spawns.get_node_or_null("from_beach") as Marker2D
	if marker == null:
		marker = Marker2D.new()
		marker.name = "from_beach"
		spawns.add_child(marker)
		marker.owner = root
	marker.position = FOREST_FROM_BEACH
	marker.rotation = PI
	print("floresta: %d árvores/sombras tiradas da trilha leste" % removed)
	_save_scene(root, FOREST_SCENE)


# ---------------------------------------------------------------- arte

func _art() -> void:
	var lost := CliffArt.build(&"town")
	print("%s: %d px de pedra fora da parede" % [CliffArt.png_path(&"town"), lost])
	var palms := BeachArt.palms()
	for i in palms.size():
		_save((palms[i] as Dictionary).image, PALM_PNG % i)
	_save(_coconut_icon((palms[0] as Dictionary).image), COCONUT_PNG)
	var rows := BeachArt.wave_rows()
	var strips: Array = rows[2]
	var foam: Array = rows[3]
	for f in SEA_FRAMES:
		_save(_sea_frame(strips, foam, f), SEA_PNG % f)
	for i in 5:
		_save(rows[4][i], SPLASH_PNG % i)
	for i in (rows[0] as Array).size():
		_save(rows[0][i], WAVE_PNG % i)
	_save(BeachArt.sand_image(Vector2i(SIZE.x * TILE, SEA_TOP_Y + 24 - SAND_TOP_Y), SEA_TOP_Y - 14 - SAND_TOP_Y, SEED), SAND_PNG)
	var sand := _sand_edge(Image.load_from_file(ProjectSettings.globalize_path(SAND_PNG)))
	for i in PUDDLES.size():
		var mask := _puddle_mask(i)
		_wet_rim(sand, mask, Vector2i(PUDDLES[i].position * TILE) - Vector2i(0, SAND_TOP_Y))
		_save(_puddle_image(mask, strips), PUDDLE_PNG % i)
	_save(sand, SAND_PNG)
	_save(GrassOverlay.build_image(SIZE, _dirt(), SEED), GRASS_PNG)
	_save(_sign_image(), SIGN_PNG)
	_save(FisherArt.shack(), SHACK_PNG)
	_save(FisherArt.pier(), PIER_PNG)
	_save(FisherArt.boat(), BOAT_PNG)
	var rods := FisherArt.rod_frames()
	for i in rods.size():
		_save(rods[i], ROD_PNG % i)
	_save(FisherArt.pedestal(), PEDESTAL_PNG)
	var sheet := Image.load_from_file(ProjectSettings.globalize_path(PLAYER_SHEET))
	_save(TownArt.npc_sheet(sheet, &"anselmo"), FISHER_SHEET)


## Animacoes do pescador: as mesmas regioes da folha de um morador, na folha
## dele (roda na fase "scenes", depois do import da folha).
func _fisher_frames() -> void:
	var frames := (load(NPC_FRAMES_TEMPLATE) as SpriteFrames).duplicate(true) as SpriteFrames
	var sheet := load(FISHER_SHEET) as Texture2D
	for anim in frames.get_animation_names():
		for i in frames.get_frame_count(anim):
			var atlas := frames.get_frame_texture(anim, i) as AtlasTexture
			if atlas != null:
				atlas.atlas = sheet
	var err := ResourceSaver.save(frames, FISHER_FRAMES)
	print("%s: %s" % [FISHER_FRAMES, error_string(err)])
	_failures += int(err != OK)


## Mar de um quadro: agua (faixas da arte de ondas em fileiras desencontradas)
## e, na beira, a espuma virada para a areia. Acima de SEA_WATER_TOP o quadro e'
## transparente fora da espuma: a borda do mar e' o recorte da propria espuma,
## sem faixa reta de cor por cima da areia.
static func _sea_frame(strips: Array, foam: Array, f: int) -> Image:
	var w := SIZE.x * TILE
	var h := SIZE.y * TILE - SEA_TOP_Y
	var img := _water(strips, Vector2i(w, h), f, 10)
	img.fill_rect(Rect2i(0, 0, w, SEA_WATER_TOP), Color(0, 0, 0, 0))
	var bob: int = [0, 1, 2, 1, 0][f]
	var x2 := -((f * 7) % 20)
	var j := 0
	while x2 < w:
		var piece := (foam[(j + f) % foam.size()] as Image).duplicate() as Image
		piece.flip_y()
		img.blend_rect(piece, Rect2i(Vector2i.ZERO, piece.get_size()), Vector2i(x2, bob - 2))
		x2 += piece.get_width() - 8
		j += 1
	return img


## Agua tiled: cor media das faixas e as faixas em fileiras desencontradas
## (a cada 16 px, comecando em `first_row`), deslocadas pelo quadro `f`.
static func _water(strips: Array, size: Vector2i, f: int, first_row: int) -> Image:
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(_average(strips))
	var y := first_row - 16
	var row := 0
	while y < size.y:
		var x := -((row * 23 + f * 3) % 40)
		var i := row
		while x < size.x:
			var strip: Image = strips[(i + f) % strips.size()]
			img.blend_rect(strip, Rect2i(Vector2i.ZERO, strip.get_size()), Vector2i(x, y))
			x += strip.get_width() - 6
			i += 1
		y += 16
		row += 1
	return img


## Formato da poca `i`: elipse com a borda ondulada (alpha 1 = agua).
static func _puddle_mask(i: int) -> Image:
	var r := PUDDLES[i]
	var size := r.size * TILE
	var mask := Image.create(size.x, size.y, false, Image.FORMAT_L8)
	var center := Vector2(size) / 2.0
	var radius := Vector2(size) / 2.0 - Vector2(3, 3)
	var phase := float(i) * 1.7
	for y in size.y:
		for x in size.x:
			var d := (Vector2(x, y) + Vector2(0.5, 0.5) - center) / radius
			var angle := d.angle()
			var edge := 1.0 + 0.09 * sin(angle * 3.0 + phase) + 0.06 * sin(angle * 5.0 + phase * 2.3) - 0.06
			if d.length() < edge:
				mask.set_pixel(x, y, Color.WHITE)
	return mask


static func _in_mask(mask: Image, p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < mask.get_width() and p.y < mask.get_height() \
		and mask.get_pixel(p.x, p.y).r > 0.5


## Agua da poca: a mesma agua do mar, mais clara (rasa), so' dentro do formato;
## uma linha de brilho na borda de cima (a luz vem do alto) e uma mais escura
## embaixo.
static func _puddle_image(mask: Image, strips: Array) -> Image:
	var size := mask.get_size()
	var water := _water(strips, size, 2, 3)
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var p := Vector2i(x, y)
			if not _in_mask(mask, p):
				continue
			var c := water.get_pixel(x, y).lightened(0.18)
			if not _in_mask(mask, p + Vector2i.UP):
				c = c.lightened(0.45)
			elif not _in_mask(mask, p + Vector2i.DOWN) or not _in_mask(mask, p + Vector2i.DOWN * 2):
				c = c.darkened(0.2)
			img.set_pixel(x, y, c)
	return img


## Areia molhada em volta da poca: 3 px escurecidos na areia (pintado na
## propria areia, para o reflexo nao vazar para a borda).
static func _wet_rim(sand: Image, mask: Image, at: Vector2i) -> void:
	for y in range(-3, mask.get_height() + 3):
		for x in range(-3, mask.get_width() + 3):
			var p := Vector2i(x, y)
			if _in_mask(mask, p):
				continue
			var near := 99
			for dy in range(-3, 4):
				for dx in range(-3, 4):
					if _in_mask(mask, p + Vector2i(dx, dy)):
						near = mini(near, maxi(absi(dx), absi(dy)))
			var s := at + p
			if near > 3 or s.x < 0 or s.y < 0 or s.x >= sand.get_width() or s.y >= sand.get_height():
				continue
			var c := sand.get_pixel(s.x, s.y)
			if c.a > 0.5:
				sand.set_pixel(s.x, s.y, c.darkened(0.22 if near <= 1 else 0.12))


## Celulas (tiles) cobertas de agua: o centro do tile cai dentro de uma poca.
static func _puddle_cells() -> Dictionary:
	var cells := {}
	for i in PUDDLES.size():
		var mask := _puddle_mask(i)
		var r := PUDDLES[i]
		for y in r.size.y:
			for x in r.size.x:
				if _in_mask(mask, Vector2i(x * TILE + 8, y * TILE + 8)):
					cells[r.position + Vector2i(x, y)] = true
	return cells


static func _average(images: Array) -> Color:
	var acc := Vector3.ZERO
	var n := 0
	for img: Image in images:
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a > 0.5:
					acc += Vector3(c.r, c.g, c.b)
					n += 1
	acc /= maxi(1, n)
	return Color(acc.x, acc.y, acc.z, 1.0)


## Borda de cima da areia: ondulada, com uma linha mais escura onde a grama
## acaba (a areia invade a grama em linguas).
static func _sand_edge(img: Image) -> Image:
	for x in img.get_width():
		var edge := 16 + int(3.0 * sin(x * 0.07) + 2.0 * sin(x * 0.19 + 0.8))
		for y in mini(edge + 1, img.get_height()):
			if y < edge:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			else:
				img.set_pixel(x, y, Palette.DIRT_LIGHT)
	return img


## Icone 16x16 do coco: um coco redondo, luz do alto a' esquerda, os tres
## "olhos" em cima e contorno escuro (como os outros icones).
static func _coconut_icon(_palm: Image) -> Image:
	var icon := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var center := Vector2(7.5, 8.5)
	for y in 16:
		for x in 16:
			var d := Vector2(x, y) - center
			if d.length() > 6.4:
				continue
			var light := -(d.x + d.y) / 9.0
			var c := Palette.WOOD_MID
			if light > 0.35:
				c = Palette.WOOD_LIGHT
			elif light < -0.35:
				c = Palette.WOOD_SHADE
			icon.set_pixel(x, y, c)
	# Fibras: dois tracos curtos seguindo a curva do coco.
	for p: Vector2i in [Vector2i(5, 10), Vector2i(6, 11), Vector2i(9, 12), Vector2i(10, 11)]:
		icon.set_pixel(p.x, p.y, Palette.WOOD_SHADE)
	for p: Vector2i in [Vector2i(6, 4), Vector2i(8, 3), Vector2i(9, 5)]:
		icon.set_pixel(p.x, p.y, Palette.WOOD_DEEP)
	var copy := icon.duplicate() as Image
	for y in 16:
		for x in 16:
			if copy.get_pixel(x, y).a > 0.5:
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n := Vector2i(x, y) + d
				if n.x >= 0 and n.y >= 0 and n.x < 16 and n.y < 16 and copy.get_pixel(n.x, n.y).a > 0.5:
					icon.set_pixel(x, y, Palette.WOOD_DEEP)
					break
	return icon


## Placa de madeira (20x24): tabua com pregos sobre um poste.
static func _sign_image() -> Image:
	var img := Image.create(20, 24, false, Image.FORMAT_RGBA8)
	for y in range(10, 24):
		for x in range(9, 11):
			img.set_pixel(x, y, Palette.WOOD_SHADE if x == 10 else Palette.WOOD_MID)
	for y in range(1, 12):
		for x in range(1, 19):
			var c := Palette.WOOD_LIGHT if y < 4 else Palette.WOOD_MID
			if y == 6 or y == 9:
				c = Palette.WOOD_SHADE      # junta entre as tabuas
			img.set_pixel(x, y, c)
	for x in range(0, 20):
		img.set_pixel(x, 0, Palette.WOOD_DEEP)
		img.set_pixel(x, 12, Palette.WOOD_DEEP)
	for y in range(0, 13):
		img.set_pixel(0, y, Palette.WOOD_DEEP)
		img.set_pixel(19, y, Palette.WOOD_DEEP)
	for p: Vector2i in [Vector2i(3, 3), Vector2i(16, 3), Vector2i(3, 9), Vector2i(16, 9)]:
		img.set_pixel(p.x, p.y, Palette.WOOD_DEEP)
	# Uma cruz pintada (o cemiterio) no meio da tabua.
	for y in range(3, 11):
		img.set_pixel(10, y, Palette.WOOD_DEEP)
	for x in range(7, 14):
		img.set_pixel(x, 5, Palette.WOOD_DEEP)
	return img


static func _dirt() -> Dictionary:
	var dirt := GrassOverlay.dirt_from_rects(PATHS)
	for y in range(SAND_ROW, SIZE.y):
		for x in SIZE.x:
			dirt[Vector2i(x, y)] = true
	return dirt



# ---------------------------------------------------------------- cenas

func _scenes() -> void:
	_fisher_frames()
	var err := CliffArt.build_tileset(&"town")
	print("%s: %s" % [CliffArt.tileset_path(&"town"), error_string(err)])
	_failures += int(err != OK)
	_build_palm_scene()
	_build_beach()


## Cena base do coqueiro: corpo com o tronco solido; textura e cocos sao
## trocados em cada copia no mapa.
func _build_palm_scene() -> void:
	var palm := StaticBody2D.new()
	palm.name = "Palm"
	palm.collision_mask = 0
	palm.set_script(load(PALM_SCRIPT))
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(PALM_PNG % 0)
	sprite.centered = true
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + 3.0)
	palm.add_child(sprite)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 6)
	shape.shape = rect
	shape.position = Vector2(0, -2)
	palm.add_child(shape)
	for child in palm.get_children():
		child.owner = palm
	_save_scene(palm, PALM_SCENE)


func _build_beach() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var root := Node2D.new()
	root.name = "Beach"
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
	var sand := Sprite2D.new()
	sand.name = "Sand"
	sand.texture = load(SAND_PNG)
	sand.centered = false
	sand.position = Vector2(0, SAND_TOP_Y)
	root.add_child(sand)
	var sea := AnimatedSprite2D.new()
	sea.name = "Sea"
	sea.centered = false
	sea.position = Vector2(0, SEA_TOP_Y)
	sea.sprite_frames = _frames(SEA_PNG, SEA_FRAMES, SEA_FPS)
	sea.autoplay = "default"
	root.add_child(sea)
	var surf := Node2D.new()
	surf.name = "Surf"
	root.add_child(surf)
	for i in SPLASHES.size():
		var splash := AnimatedSprite2D.new()
		splash.name = "Splash_%d" % (i + 1)
		splash.position = SPLASHES[i]
		splash.sprite_frames = _frames(SPLASH_PNG, 5, 6.0)
		splash.autoplay = "default"
		splash.frame = i % 5
		surf.add_child(splash)
	for i in BIG_WAVES.size():
		var wave := AnimatedSprite2D.new()
		wave.name = "Wave_%d" % (i + 1)
		wave.position = BIG_WAVES[i]
		wave.sprite_frames = _frames(WAVE_PNG, 6, 5.0)
		wave.autoplay = "default"
		wave.frame = (i * 2) % 6
		surf.add_child(wave)
	var dock := Sprite2D.new()
	dock.name = "Pier"
	# Onde da' para pescar: o mar todo, menos o pier (2026-12-23).
	var fishing := FishingWater.new()
	fishing.name = "FishingWater"
	var side := FisherArt.PIER_SIZE.x / 2.0
	var top := SEA_TOP_Y + 12.0
	var end := PIER_TOP + FisherArt.PIER_SIZE.y
	fishing.shore = PackedVector2Array([Vector2(0, top), Vector2(PIER_X - side, top), Vector2(PIER_X - side, end),
		Vector2(PIER_X + side, end), Vector2(PIER_X + side, top), Vector2(SIZE.x * TILE, top),
		Vector2(SIZE) * TILE, Vector2(0, SIZE.y * TILE)])
	root.add_child(fishing)
	dock.texture = load(PIER_PNG)
	dock.centered = false
	dock.position = Vector2(PIER_X - FisherArt.PIER_SIZE.x / 2.0, PIER_TOP)
	root.add_child(dock)
	# Pocas d'agua: por cima da areia e por baixo de quem anda (reflexo em puddle.gd).
	var puddles := Node2D.new()
	puddles.name = "Puddles"
	root.add_child(puddles)
	for i in PUDDLES.size():
		var puddle := Sprite2D.new()
		puddle.name = "Puddle_%d" % (i + 1)
		puddle.set_script(load(PUDDLE_SCRIPT))
		puddle.texture = load(PUDDLE_PNG % i)
		puddle.centered = false
		puddle.position = Vector2(PUDDLES[i].position * TILE)
		puddles.add_child(puddle)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)

	for y in SIZE.y:
		for x in SIZE.x:
			ground.set_cell(Vector2i(x, y), 0, Vector2i(FarmLayout._hash(Vector2i(x, y)) % FarmLayout.GRASS_VARIANTS, 0))
	var path := GrassOverlay.dirt_from_rects(PATHS)
	var patch := _puddle_cells()

	# Bordas e o mar: corpo solido com as aberturas da vila e da floresta.
	var bounds := StaticBody2D.new()
	bounds.name = "Bounds"
	bounds.collision_mask = 0
	entities.add_child(bounds)
	var w := float(SIZE.x * TILE)
	var h := float(SIZE.y * TILE)
	_wall(bounds, Rect2(-16, -16, 50 * TILE + 16, 16))                       # norte, oeste da passagem
	_wall(bounds, Rect2(54 * TILE, -16, w - 54 * TILE + 16, 16))             # norte, leste da passagem
	_wall(bounds, Rect2(-16, 0, 16, 7 * TILE))                               # oeste, acima da passagem
	_wall(bounds, Rect2(-16, 11 * TILE, 16, h - 11 * TILE))                  # oeste, abaixo
	_wall(bounds, Rect2(w, -16, 16, h + 32))                                 # leste
	# O mar, com a passagem do pier (o jogador anda por cima das tabuas).
	_wall(bounds, Rect2(-16, SEA_TOP_Y + 14, PIER_X - 12.0 + 16.0, h - SEA_TOP_Y))
	_wall(bounds, Rect2(PIER_X + 12.0, SEA_TOP_Y + 14, w - PIER_X - 12.0 + 16.0, h - SEA_TOP_Y))
	_wall(bounds, Rect2(PIER_X - 12.0, PIER_TOP + FisherArt.PIER_SIZE.y - 4.0, 24.0, h))

	# Coqueiros espalhados pela areia (e alguns na beira da grama).
	var blocked := {}
	for cell: Vector2i in path:
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				blocked[cell + Vector2i(dx, dy)] = true
	for r: Rect2i in CLEAR_RECTS:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				blocked[Vector2i(x, y)] = true
	for r: Rect2i in PUDDLES:
		for y in range(r.position.y - 1, r.end.y + 1):
			for x in range(r.position.x - 1, r.end.x + 1):
				blocked[Vector2i(x, y)] = true
	var placed: Array[Vector2] = []
	var tries := 0
	var palm_scene := load(PALM_SCENE) as PackedScene
	var palms := BeachArt.PALM_HAS_COCONUTS
	while placed.size() < PALM_COUNT and tries < 6000:
		tries += 1
		var at := Vector2(rng.randf_range(24, w - 24), rng.randf_range((SAND_ROW - 1) * TILE, SEA_TOP_Y - 24))
		var cell := Vector2i((at / TILE).floor())
		if blocked.has(cell) or placed.any(func(p: Vector2) -> bool: return p.distance_to(at) < PALM_SPACING):
			continue
		placed.append(at)
		var variant := _pick_variant(rng)
		var palm := palm_scene.instantiate() as Node2D
		palm.name = "Palm_%03d" % placed.size()
		palm.position = at.round()
		palm.set("palm_id", StringName("beach_%03d" % placed.size()))
		palm.set("has_coconuts", palms[variant])
		(palm.get_node("Sprite") as Sprite2D).texture = load(PALM_PNG % variant)
		var tex_h := (palm.get_node("Sprite") as Sprite2D).texture.get_height()
		(palm.get_node("Sprite") as Sprite2D).offset = Vector2(0, -tex_h / 2.0 + 3.0)
		if rng.randf() < 0.5:
			(palm.get_node("Sprite") as Sprite2D).flip_h = true
		entities.add_child(palm)
	# Arbustos na grama.
	var bushes := 0
	tries = 0
	while bushes < 10 and tries < 2000:
		tries += 1
		var cell := Vector2i(rng.randi_range(2, SIZE.x - 3), rng.randi_range(1, SAND_ROW - 2))
		if blocked.has(cell):
			continue
		var bush := (load(BUSH_SCENE) as PackedScene).instantiate() as Node2D
		bushes += 1
		bush.name = "Bush_%02d" % bushes
		bush.position = Vector2(cell.x * TILE + 8, cell.y * TILE + 12)
		entities.add_child(bush)
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				blocked[cell + Vector2i(dx, dy)] = true

	# Placa do cemiterio (fim da trilha leste).
	var sign_body := StaticBody2D.new()
	sign_body.name = "CemeterySign"
	sign_body.collision_mask = 0
	sign_body.set_script(load(SIGN_SCRIPT))
	sign_body.set("text", SIGN_TEXT)
	sign_body.position = SIGN_POSITION
	var sign_sprite := Sprite2D.new()
	sign_sprite.name = "Sprite"
	sign_sprite.texture = load(SIGN_PNG)
	sign_sprite.offset = Vector2(0, -11)
	sign_body.add_child(sign_sprite)
	var sign_shape := CollisionShape2D.new()
	sign_shape.name = "CollisionShape2D"
	var sign_rect := RectangleShape2D.new()
	sign_rect.size = Vector2(18, 8)
	sign_shape.shape = sign_rect
	sign_shape.position = Vector2(0, -2)
	sign_body.add_child(sign_shape)
	sign_body.add_child(_prompt(-34.0))
	entities.add_child(sign_body)
	# Cerca invisivel atras da placa (a trilha continua, mas ainda nao abre).
	_wall(bounds, Rect2(SIGN_POSITION.x + 10, 8 * TILE, w - SIGN_POSITION.x - 10, 5 * TILE))

	# Cabana do pescador, o pescador na ponta do pier e o barco dele.
	var shack := StaticBody2D.new()
	shack.name = "FisherShack"
	shack.collision_mask = 0
	shack.position = SHACK_FOOT
	var shack_sprite := Sprite2D.new()
	shack_sprite.name = "Sprite"
	shack_sprite.texture = load(SHACK_PNG)
	shack_sprite.offset = Vector2(0, -FisherArt.SHACK_SIZE.y / 2.0)
	shack.add_child(shack_sprite)
	var shack_shape := CollisionShape2D.new()
	shack_shape.name = "CollisionShape2D"
	var shack_rect := RectangleShape2D.new()
	shack_rect.size = Vector2(FisherArt.SHACK_SIZE.x - 6, 22)
	shack_shape.shape = shack_rect
	shack_shape.position = Vector2(0, -11)
	shack.add_child(shack_shape)
	entities.add_child(shack)
	var fisher := (load(NPC_SCENE) as PackedScene).instantiate() as Node2D
	fisher.name = "Npc_Anselmo"
	fisher.position = FISHER_POS
	fisher.set("npc_name", "Pescador Anselmo")
	fisher.set("lines", PackedStringArray(["Hmpf."]))
	fisher.set("service", &"fisher")
	fisher.set("talk_range", 30.0)
	fisher.set("frames", load(FISHER_FRAMES))
	entities.add_child(fisher)
	var rod := AnimatedSprite2D.new()
	rod.name = "FishingRod"
	rod.position = FISHER_POS + Vector2(0, 1)
	rod.centered = false
	rod.offset = Vector2(3, -14)
	var rod_frames := SpriteFrames.new()
	rod_frames.set_animation_speed(&"default", 1.6)
	for i in 2:
		rod_frames.add_frame(&"default", load(ROD_PNG % i))
	rod.sprite_frames = rod_frames
	rod.autoplay = "default"
	entities.add_child(rod)
	entities.add_child(_boat(BOAT_POS, RegionCatalog.TIDAL_GROTTO_ID, &"from_boat"))
	_spawn(spawns, "from_boat", FROM_BOAT_SPAWN, -PI * 0.5)

	# Saidas e chegadas.
	_gate(entities, "ExitToTown", TOWN_GATE, TOWN_GATE_TRIGGER, &"town", &"from_beach")
	_gate(entities, "ExitToForest", FOREST_GATE, FOREST_GATE_TRIGGER, &"forest", &"from_beach")
	for id in [&"default", &"from_town"]:
		_spawn(spawns, String(id), FROM_TOWN_SPAWN, PI * 0.5)
	_spawn(spawns, "from_forest", FROM_FOREST_SPAWN, 0.0)

	# Encontros com os Lumons de Agua: andando dentro das pocas (sem a franja de
	# folhas e sem o farfalhar do capim).
	var encounters := Node2D.new()
	encounters.name = "GrassEncounters"
	encounters.set_script(load(ENCOUNTER_SCRIPT))
	encounters.set("region_id", MAP)
	encounters.set("draw_front_fringe", false)
	encounters.set("rustle_sounds", [] as Array[AudioStream])
	var cells := PackedVector2Array()
	for cell: Vector2i in patch:
		cells.append(Vector2(cell))
	encounters.set("patch_cells", cells)
	root.add_child(encounters)
	root.move_child(spawns, root.get_child_count() - 1)

	# Flores e capim baixo na grama livre.
	for y in range(1, SAND_ROW - 1):
		for x in range(1, SIZE.x - 1):
			var cell := Vector2i(x, y)
			if blocked.has(cell) or path.has(cell):
				continue
			if rng.randf() < 0.08:
				decor.set_cell(cell, 0, FarmLayout.DECOR[rng.randi_range(0, FarmLayout.DECOR.size() - 1)])
	GrassOverlay.apply(root, SIZE, _dirt(), SEED, GRASS_PNG)
	for child in root.get_children():
		_own_local(child, root)
	print("praia: %d coqueiros, %d arbustos, %d células de poça" % [placed.size(), bushes, patch.size()])
	_save_scene(root, SCENE)


static func _pick_variant(rng: RandomNumberGenerator) -> int:
	var roll := rng.randf()
	var acc := 0.0
	for entry: Array in PALM_MIX:
		acc += float(entry[1])
		if roll < acc:
			var group: Array = entry[0]
			return group[rng.randi_range(0, group.size() - 1)]
	return 0


static func _frames(pattern: String, count: int, fps: float) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", fps)
	frames.set_animation_loop(&"default", true)
	for i in count:
		frames.add_frame(&"default", load(pattern % i))
	return frames


## Barco do pescador (InteractSpot): E ou botao direito perto dele leva para
## `region`/`spawn` (main.gd decide se ja' pode, pela missao).
func _boat(at: Vector2, region: StringName, spawn: StringName) -> StaticBody2D:
	var boat := StaticBody2D.new()
	boat.name = "Boat"
	boat.collision_mask = 0
	boat.set_script(load(SPOT_SCRIPT))
	boat.set("kind", &"boat")
	boat.set("target_region", region)
	boat.set("target_spawn", spawn)
	boat.set("interact_range", 40.0)
	boat.position = at
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(BOAT_PNG)
	sprite.offset = Vector2(0, -FisherArt.BOAT_SIZE.y / 2.0 + 6.0)
	boat.add_child(sprite)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 30)
	shape.shape = rect
	shape.position = Vector2(0, -10)
	boat.add_child(shape)
	boat.add_child(_prompt(-46.0))
	return boat


static func _wall(body: StaticBody2D, rect: Rect2) -> void:
	var shape := CollisionShape2D.new()
	shape.name = "Wall_%d" % body.get_child_count()
	var r := RectangleShape2D.new()
	r.size = rect.size
	shape.shape = r
	shape.position = rect.get_center()
	body.add_child(shape)


static func _gate(parent: Node2D, gate_name: String, at: Vector2, trigger: Vector2, region: StringName,
		spawn: StringName) -> void:
	var gate := (load(GATE_SCENE) as PackedScene).instantiate() as Node2D
	gate.name = gate_name
	gate.position = at
	gate.set("target_region", region)
	gate.set("target_spawn", spawn)
	gate.set("walk_through", true)
	gate.set("trigger_size", trigger)
	parent.add_child(gate)


static func _spawn(parent: Node2D, spawn_name: String, at: Vector2, rotation: float) -> void:
	var marker := Marker2D.new()
	marker.name = spawn_name
	marker.position = at
	marker.rotation = rotation
	parent.add_child(marker)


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


func _save(img: Image, path: String) -> void:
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
