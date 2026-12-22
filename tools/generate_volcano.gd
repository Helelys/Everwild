extends SceneTree
## Vulcao no topo da montanha (2026-12-22), em duas fases (os PNGs precisam
## ser importados entre elas):
##   godot --headless --path . --script res://tools/generate_volcano.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_volcano.gd -- scenes
## "art": recorta a folha de lava do usuario (art_src/volcano/lava_ref.webp:
## lagos, rios em L, montes com veios, pocas, cascatas e a erupcao), reduz e
## quantiza como a praia (tools/beach_art.gd), anima a lava trocando as cores
## quentes em ondas (3 quadros) e desenha o chao: terra preta com cinza solta,
## o calor em volta da lava, a grama cinzenta e a borda de pedregulhos. As
## cores saem da folha (os tons de rocha e de lava); nada e' inventado aqui.
## "scenes": res://scenes/world/regions/volcano.tscn.
##
## O mapa (64x40 tiles): a crista de montes no alto, com tres cascatas de lava
## caindo em pocas; a cratera no meio (lago de lava entre dois montes, com a
## erupcao animada); rios e lagos de lava pelos lados; quatro campos de grama
## cinzenta (Lumons de Fogo); a escada de volta para a caverna embaixo, no
## meio. Cinzas caem o tempo todo; brasas sobem da cratera.

const BeachArt := preload("res://tools/beach_art.gd")
const Palette := preload("res://scripts/art/palette.gd")
const FarmLayout := preload("res://tools/farm_layout_v2.gd")
const GrassOverlay := preload("res://tools/grass_overlay.gd")

const TILE := 16
const MAP: StringName = &"volcano"
const SIZE := Vector2i(64, 40)
const SEED := 20261223
const REF := "res://art_src/volcano/lava_ref.webp"
const OUT := "res://art/volcano/"
const SCENE := "res://scenes/world/regions/volcano.tscn"
const GROUND_TILESET := "res://assets/environment/ground_tileset.tres"
const REGION_SCRIPT := "res://scripts/volcano/volcano_region.gd"
const ENCOUNTER_SCRIPT := "res://scripts/world/grass_encounter.gd"
const COLORS := 18
const LAVA_FRAMES := 3
const LAVA_FPS := 3.0

## Pecas da folha (ordem de leitura de BeachArt.pieces) e a reducao de cada grupo.
const LAKES := [0, 1, 2, 3, 4]
const FLOWS := [5, 6, 7, 8, 9]
const MOUNTS := [10, 11]
const POOLS := [12, 13, 14, 15]
const DRIPS := [16, 17, 18, 19, 20, 21]
const ERUPTION := [23, 24, 25, 26, 28]
const SCALE_OF := {"lake": 0.36, "crater": 0.56, "flow": 0.4, "mount": 0.5, "pool": 0.34, "drip": 0.32, "erupt": 0.42}

## Lava no chao: [peca, grupo de escala, centro px]. A primeira e' a cratera.
const LAVA: Array = [
	[0, "crater", Vector2(512, 250)],
	[5, "flow", Vector2(124, 300)], [9, "flow", Vector2(902, 300)],
	[3, "lake", Vector2(296, 432)], [7, "flow", Vector2(752, 446)],
	[12, "pool", Vector2(176, 128)], [14, "pool", Vector2(704, 132)], [13, "pool", Vector2(884, 136)],
	[15, "pool", Vector2(420, 528)], [12, "pool", Vector2(634, 548)],
]
## Cascatas de lava que caem da crista (pe' de cada uma, px).
const FALLS: Array = [[16, Vector2(176, 112)], [20, Vector2(704, 116)], [18, Vector2(884, 120)]]
## Montes: a crista (pe' em RIDGE_Y) e os dois lados da cratera.
const RIDGE_Y := 86.0
const RIDGE_STEP := 116.0
const CONE: Array = [[10, Vector2(398, 292)], [11, Vector2(626, 292)]]
## Campos de grama cinzenta (tiles); a lava e a escada ficam de fora sozinhas.
const GRASS: Array[Rect2i] = [Rect2i(2, 28, 17, 10), Rect2i(45, 28, 17, 10), Rect2i(16, 7, 10, 6), Rect2i(38, 8, 9, 5)]
## Escada de volta (px) e a chegada logo acima dela.
const STAIRS := Vector2(512, 600)
const FROM_CAVE := Vector2(512, 574)
## Borda de pedregulhos (px de largura) nos lados e embaixo.
const EDGE := 22
const ROCK_SPOTS := 44
const ROCK_SPACING := 40.0

var _failures := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("art"):
		_art()
	if args.has("scenes"):
		_scenes()
	quit(1 if _failures > 0 else 0)


# ------------------------------------------------------------------ arte

## Pecas reduzidas e quantizadas: {index: Image} por grupo de escala, e a paleta.
static func _sheet() -> Dictionary:
	var found := BeachArt.pieces(REF, 120)
	var wanted := {}
	for entry: Array in LAVA:
		wanted["%d_%s" % [entry[0], entry[1]]] = [entry[0], entry[1]]
	for i: int in MOUNTS:
		wanted["%d_mount" % i] = [i, "mount"]
	for entry: Array in FALLS:
		wanted["%d_drip" % entry[0]] = [entry[0], "drip"]
	for i: int in ERUPTION:
		wanted["%d_erupt" % i] = [i, "erupt"]
	var images := {}
	for key: String in wanted:
		var spec: Array = wanted[key]
		images[key] = BeachArt.shrink(found[int(spec[0])].image, float(SCALE_OF[spec[1]]))
	var pal := BeachArt.quantize(images.values(), COLORS)
	return {"images": images, "palette": pal}


## Cores quentes (lava) da paleta, da mais escura para a mais clara.
static func _hot(pal: Array[Color]) -> Array[Color]:
	var out: Array[Color] = []
	for c in pal:
		if c.s > 0.55 and c.v > 0.55 and (c.h < 0.17 or c.h > 0.95):
			out.append(c)
	out.sort_custom(func(a: Color, b: Color) -> bool: return a.get_luminance() < b.get_luminance())
	return out


## Cores de rocha (frias ou escuras), da mais escura para a mais clara.
static func _rock(pal: Array[Color]) -> Array[Color]:
	var out: Array[Color] = []
	for c in pal:
		if not _hot(pal).has(c):
			out.append(c)
	out.sort_custom(func(a: Color, b: Color) -> bool: return a.get_luminance() < b.get_luminance())
	return out


## Quadro `f` da lava: as cores quentes sobem ou descem um degrau em ondas
## diagonais que andam a cada quadro (a lava parece correr).
static func _lava_frame(src: Image, hot: Array[Color], f: int) -> Image:
	var img := src.duplicate() as Image
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var i := hot.find(c)
			if c.a < 0.5 or i < 0:
				continue
			var wave := sin(x * 0.42 + y * 0.23 - f * TAU / LAVA_FRAMES)
			var step := 1 if wave > 0.45 else (-1 if wave < -0.7 else 0)
			img.set_pixel(x, y, hot[clampi(i + step, 0, hot.size() - 1)])
	return img


func _art() -> void:
	var sheet := _sheet()
	var images: Dictionary = sheet.images
	var pal: Array[Color] = []
	pal.assign(sheet.palette)
	var hot := _hot(pal)
	var rock := _rock(pal)
	print("paleta do vulcão: %d cores (%d quentes)" % [pal.size(), hot.size()])
	for key: String in images:
		var img: Image = images[key]
		if key.ends_with("_mount") or key.ends_with("_erupt"):
			_save(img, OUT + key + ".png")
			continue
		for f in LAVA_FRAMES:
			_save(_lava_frame(img, hot, f), OUT + "%s_%d.png" % [key, f])
	_save(_ground(images, rock, hot), OUT + "ground.png")
	_save(GrassOverlay.build_tall_image(SIZE, _grass_cells(images), SEED, _tall_palette(rock)), OUT + "tall_grass.png")
	_save(Image.create(1, 1, false, Image.FORMAT_RGBA8), OUT + "blank.png")


## Mascara da lava no chao (px), a partir das pecas posicionadas.
static func _lava_mask(images: Dictionary) -> Image:
	var mask := Image.create(SIZE.x * TILE, SIZE.y * TILE, false, Image.FORMAT_L8)
	for entry: Array in LAVA:
		var img: Image = images["%d_%s" % [entry[0], entry[1]]]
		var at := Vector2i((entry[2] as Vector2) - Vector2(img.get_size()) / 2.0)
		for y in img.get_height():
			for x in img.get_width():
				var p := at + Vector2i(x, y)
				if img.get_pixel(x, y).a > 0.5 and p.x >= 0 and p.y >= 0 and p.x < mask.get_width() and p.y < mask.get_height():
					mask.set_pixel(p.x, p.y, Color.WHITE)
	return mask


## Distancia (px, ate' `limit`) de cada pixel ate' a lava, por varredura.
static func _distance(mask: Image, limit: int) -> PackedByteArray:
	var w := mask.get_width()
	var h := mask.get_height()
	var d := PackedByteArray()
	d.resize(w * h)
	d.fill(limit)
	for y in h:
		for x in w:
			if mask.get_pixel(x, y).r > 0.5:
				d[y * w + x] = 0
	for _pass in 2:
		for y in h:
			for x in w:
				var i := y * w + x
				if x > 0:
					d[i] = mini(d[i], d[i - 1] + 1)
				if y > 0:
					d[i] = mini(d[i], d[i - w] + 1)
		for y in range(h - 1, -1, -1):
			for x in range(w - 1, -1, -1):
				var i := y * w + x
				if x < w - 1:
					d[i] = mini(d[i], d[i + 1] + 1)
				if y < h - 1:
					d[i] = mini(d[i], d[i + w] + 1)
	return d


## Grama cinzenta: tres tons tirados da rocha da folha, sem cor.
static func _ash_grass(rock: Array[Color]) -> Array[Color]:
	var base := rock[rock.size() / 2]
	var out: Array[Color] = []
	for v in [0.24, 0.34, 0.46]:
		out.append(Color.from_hsv(base.h, minf(base.s, 0.07), v))
	return out


## Capim alto cinzento (mesmo desenho do capim da floresta): base e sombra
## escuras, rampas de 4 tons do escuro a' ponta clara, sem cor.
static func _tall_palette(rock: Array[Color]) -> Dictionary:
	# Mesma rampa da floresta (fundo, escuro, medio, claro, brilho), em cinza
	# levemente quente e com os degraus mais curtos: sem saturacao, o cinza
	# com o contraste do verde vira chiado.
	var hue := rock[rock.size() / 2].h
	var tone: Array[Color] = []
	for v in [0.13, 0.19, 0.27, 0.36, 0.46]:
		tone.append(Color.from_hsv(hue, 0.09, v))
	return {
		"base": tone[1], "shadow": tone[0].darkened(0.4),
		"back": [tone[0], tone[1], tone[2], tone[3]],
		"front": [tone[1], tone[2], tone[3], tone[4]],
	}


## Terra preta: os tons de rocha da folha quase sem cor (o vermelho fica so'
## perto da lava). 0 = mais escuro.
static func _soil(rock: Array[Color]) -> Array[Color]:
	var base := rock[1]
	var out: Array[Color] = []
	for v in [0.06, 0.1, 0.14, 0.19, 0.27, 0.36]:
		out.append(Color.from_hsv(base.h, base.s * 0.35, v))
	return out


static func _grass_cells(images: Dictionary) -> Dictionary:
	var mask := _lava_mask(images)
	var dist := _distance(mask, 40)
	var cells := {}
	for r: Rect2i in GRASS:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var c := Vector2i(x, y)
				var center := c * TILE + Vector2i(8, 8)
				if dist[center.y * mask.get_width() + center.x] < 14:
					continue
				if Vector2(center).distance_to(STAIRS) < 56.0:
					continue
				# Campo em elipse com a borda roida (cada casa sorteia o quanto entra).
				var half := Vector2(r.size) / 2.0
				var rel := (Vector2(c) + Vector2(0.5, 0.5) - Vector2(r.position) - half) / half
				var bite := float(FarmLayout._hash(c) % 100) / 100.0
				if rel.length_squared() > 1.0 - 0.3 * bite:
					continue
				cells[c] = true
	return cells


static func _ground(images: Dictionary, rock: Array[Color], hot: Array[Color]) -> Image:
	var w := SIZE.x * TILE
	var h := SIZE.y * TILE
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var tones := _soil(rock)
	var soil := tones[1]
	var grain := tones[2]
	var grain_light := tones[3]
	img.fill(soil)
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	# Cinza e pedrisco soltos (o chao e' granulado de verdade): poucos e pequenos.
	for i in w * h / 70:
		var x := rng.randi_range(0, w - 1)
		var y := rng.randi_range(0, h - 1)
		img.set_pixel(x, y, grain if rng.randf() < 0.8 else grain_light)
	# Rachaduras: linhas quebradas que nascem perto da lava e esfriam longe dela.
	var mask := _lava_mask(images)
	var dist := _distance(mask, 40)
	for i in 70:
		var p := Vector2(rng.randf_range(0, w), rng.randf_range(0, h))
		var dir := Vector2.RIGHT.rotated(rng.randf_range(0, TAU))
		for j in rng.randi_range(8, 22):
			var q := Vector2i(p.round())
			if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h:
				break
			var near := dist[q.y * w + q.x] < 18
			img.set_pixel(q.x, q.y, hot[0] if near and j % 3 != 0 else tones[0])
			dir = dir.rotated(rng.randf_range(-0.6, 0.6))
			p += dir
	# Calor em volta da lava: a terra avermelha em degraus (2 aneis).
	var warm := soil.lerp(hot[0], 0.32)
	var warmer := soil.lerp(hot[0], 0.55)
	for y in h:
		for x in w:
			var d := dist[y * w + x]
			if d == 0 or d > 7:
				continue
			if d <= 2:
				img.set_pixel(x, y, warmer)
			elif d <= 7 and (x + y) % 2 == 0:
				img.set_pixel(x, y, warm)
	# (A grama cinzenta fica em tall_grass.png, por cima deste chao.)
	# Borda de pedregulhos (lados e embaixo): luz de cima a' esquerda.
	var edges: Array[Rect2i] = [Rect2i(0, 0, EDGE, h), Rect2i(w - EDGE, 0, EDGE, h), Rect2i(0, h - EDGE, w, EDGE)]
	for r: Rect2i in edges:
		var count := (r.size.x * r.size.y) / 150
		for i in count:
			var c := Vector2(rng.randf_range(r.position.x, r.end.x), rng.randf_range(r.position.y, r.end.y))
			_boulder(img, c, rng.randf_range(7.0, 13.0), [tones[0], tones[2], tones[3], tones[4]])
	return img


static func _boulder(img: Image, c: Vector2, r: float, rock: Array) -> void:
	for y in range(int(c.y - r) - 1, int(c.y + r) + 2):
		for x in range(int(c.x - r) - 1, int(c.x + r) + 2):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var d := Vector2(x, y).distance_to(c)
			if d > r + 0.5:
				continue
			var lit := (Vector2(x, y) - c).dot(Vector2(-0.7, -0.7)) / r
			var col: Color = rock[0] if d > r - 1.0 else (rock[3] if lit > 0.55 else (rock[2] if lit > 0.0 else rock[1]))
			img.set_pixel(x, y, col)


# ---------------------------------------------------------------- cenas

func _scenes() -> void:
	var sheet := _sheet()
	var images: Dictionary = sheet.images
	var pal: Array[Color] = []
	pal.assign(sheet.palette)
	var hot := _hot(pal)
	var rock := _rock(pal)
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var w := float(SIZE.x * TILE)
	var h := float(SIZE.y * TILE)

	var root := Node2D.new()
	root.name = "Volcano"
	root.set_script(load(REGION_SCRIPT))
	root.set("region_id", MAP)
	root.set("stairs_position", STAIRS)
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = load(GROUND_TILESET)
	root.add_child(ground)
	for y in SIZE.y:
		for x in SIZE.x:
			ground.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	var soil := Sprite2D.new()
	soil.name = "Soil"
	soil.texture = load(OUT + "ground.png")
	soil.centered = false
	root.add_child(soil)
	var tall := Sprite2D.new()
	tall.name = "TallGrass"
	tall.texture = load(OUT + "tall_grass.png")
	tall.centered = false
	root.add_child(tall)
	var lava := Node2D.new()
	lava.name = "Lava"
	root.add_child(lava)
	var entities := Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	root.add_child(entities)
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)

	var bounds := StaticBody2D.new()
	bounds.name = "Bounds"
	bounds.collision_mask = 0
	entities.add_child(bounds)
	_wall(bounds, Rect2(-16, -16, w + 32, RIDGE_Y - 22 + 16))            # crista
	_wall(bounds, Rect2(-16, 0, 16 + EDGE - 6, h))                       # oeste
	_wall(bounds, Rect2(w - EDGE + 6, 0, EDGE + 10, h))                  # leste
	_wall(bounds, Rect2(-16, h - EDGE + 8, w + 32, EDGE + 8))            # sul

	# Lava no chao (sem passagem), com luz para brilhar de noite.
	# Cores gravadas na cena: o token da paleta mais proximo (auditoria de cores).
	var glow := _token(hot[hot.size() - 2] if hot.size() > 1 else hot[0])
	var index := 0
	for entry: Array in LAVA:
		index += 1
		var key := "%d_%s" % [entry[0], entry[1]]
		var img: Image = images[key]
		var center: Vector2 = entry[2]
		var body := StaticBody2D.new()
		body.name = ("Crater" if index == 1 else "Lava_%02d" % index)
		body.collision_mask = 0
		body.position = (center - Vector2(img.get_size()) / 2.0).round()
		var sprite := AnimatedSprite2D.new()
		sprite.name = "Sprite"
		sprite.centered = false
		sprite.sprite_frames = _frames([OUT + key + "_%d.png"], LAVA_FRAMES, LAVA_FPS)
		sprite.autoplay = "default"
		sprite.frame = index % LAVA_FRAMES
		body.add_child(sprite)
		_polygons(body, img, 0.0, 3.0)
		body.add_child(_light(Vector2(img.get_size()) / 2.0, maxf(img.get_width(), img.get_height()) * 1.8, glow, 1.1))
		lava.add_child(body)
	# Erupcao sobre a cratera: os quadros da folha e uma pausa sem nada.
	var crater_img: Image = images["%d_crater" % LAVA[0][0]]
	var eruption := AnimatedSprite2D.new()
	eruption.name = "Eruption"
	var erupt_frames := SpriteFrames.new()
	erupt_frames.set_animation_speed(&"default", 6.0)
	erupt_frames.set_animation_loop(&"default", true)
	for i: int in ERUPTION:
		erupt_frames.add_frame(&"default", load(OUT + "%d_erupt.png" % i))
	erupt_frames.add_frame(&"default", load(OUT + "blank.png"), 30.0)
	eruption.sprite_frames = erupt_frames
	eruption.autoplay = "default"
	var first: Texture2D = erupt_frames.get_frame_texture(&"default", 0)
	eruption.position = (LAVA[0][2] as Vector2) + Vector2(0, crater_img.get_height() * 0.18)
	eruption.offset = Vector2(0, -first.get_height() / 2.0)
	lava.add_child(eruption)

	# Crista de montes no alto e os dois lados da cratera.
	var x := 58.0
	var ridge := 0
	while x < w - 40.0:
		ridge += 1
		var piece: int = MOUNTS[ridge % 2]
		entities.add_child(_mount("Ridge_%02d" % ridge, images, "%d_mount" % piece, Vector2(x, RIDGE_Y), ridge % 3 == 0))
		x += RIDGE_STEP
	for i in CONE.size():
		entities.add_child(_mount("CraterSide_%d" % (i + 1), images, "%d_mount" % CONE[i][0], CONE[i][1], i == 1))
	# Cascatas de lava caindo da crista nas pocas.
	for i in FALLS.size():
		var key := "%d_drip" % FALLS[i][0]
		var img: Image = images[key]
		var fall := AnimatedSprite2D.new()
		fall.name = "LavaFall_%d" % (i + 1)
		fall.position = FALLS[i][1]
		fall.centered = false
		fall.offset = Vector2(-img.get_width() / 2.0, -img.get_height())
		fall.sprite_frames = _frames([OUT + key + "_%d.png"], LAVA_FRAMES, LAVA_FPS + 1.0)
		fall.autoplay = "default"
		fall.add_child(_light(Vector2(0, -img.get_height() / 2.0), 100.0, glow, 0.9))
		entities.add_child(fall)

	# Grama cinzenta: os encontros com os Lumons de Fogo.
	var grass := _grass_cells(images)
	var gray := _ash_grass(rock)
	var encounters := Node2D.new()
	encounters.name = "GrassEncounters"
	encounters.set_script(load(ENCOUNTER_SCRIPT))
	encounters.set("region_id", MAP)
	encounters.set("fringe_light", _token(gray[1], true))
	encounters.set("fringe_mid", _token(gray[0], true))
	encounters.set("fringe_highlight", _token(gray[2], true))
	var cells := PackedVector2Array()
	for cell: Vector2i in grass:
		cells.append(Vector2(cell))
	encounters.set("patch_cells", cells)
	root.add_child(encounters)

	# Pontos das pedras vulcanicas: fora da lava, da grama, da borda e da escada.
	var mask := _lava_mask(images)
	var dist := _distance(mask, 40)
	var spots := PackedVector2Array()
	var tries := 0
	while spots.size() < ROCK_SPOTS and tries < 8000:
		tries += 1
		var at := Vector2(rng.randf_range(EDGE + 16, w - EDGE - 16), rng.randf_range(RIDGE_Y + 30, h - EDGE - 12)).round()
		var cell := Vector2i((at / TILE).floor())
		if grass.has(cell) or dist[int(at.y) * int(w) + int(at.x)] < 22:
			continue
		if at.distance_to(STAIRS) < 60.0 or at.distance_to(FROM_CAVE) < 60.0:
			continue
		if CONE.any(func(c: Array) -> bool: return (c[1] as Vector2).distance_to(at) < 70.0):
			continue
		if Array(spots).any(func(p: Vector2) -> bool: return p.distance_to(at) < ROCK_SPACING):
			continue
		spots.append(at)
	root.set("rock_spots", spots)

	# Cinzas caindo no mapa inteiro e brasas subindo da cratera.
	root.add_child(_ash(Vector2(w, h), gray[2]))
	root.add_child(_embers(LAVA[0][2], hot))

	for id in [&"default", &"from_cave"]:
		var marker := Marker2D.new()
		marker.name = String(id)
		marker.position = FROM_CAVE
		marker.rotation = -PI * 0.5
		spawns.add_child(marker)
	root.move_child(spawns, root.get_child_count() - 1)
	for child in root.get_children():
		_own_local(child, root)
	print("vulcão: %d casas de grama, %d pontos de pedra, %d montes" % [grass.size(), spots.size(), ridge + CONE.size()])
	_save_scene(root, SCENE)


## Monte de pedra com veios de lava (fica de pe': Y-sort pelo pe').
func _mount(node_name: String, images: Dictionary, key: String, foot: Vector2, flip: bool) -> StaticBody2D:
	var img: Image = images[key]
	var body := StaticBody2D.new()
	body.name = node_name
	body.collision_mask = 0
	body.position = foot
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(OUT + key + ".png")
	sprite.centered = false
	sprite.offset = Vector2(-img.get_width() / 2.0, -img.get_height())
	sprite.flip_h = flip
	body.add_child(sprite)
	var base := img.get_region(Rect2i(0, int(img.get_height() * 0.55), img.get_width(), img.get_height() - int(img.get_height() * 0.55)))
	if flip:
		base.flip_x()
	var holder := Node2D.new()
	holder.name = "Base"
	holder.position = Vector2(-img.get_width() / 2.0, -base.get_height())
	body.add_child(holder)
	_polygons(holder, base, 0.0, 3.0, body)
	return body


## Poligonos de colisao a partir do alpha da imagem (`owner_body` recebe as
## formas; por padrao o proprio `parent`).
func _polygons(parent: Node2D, img: Image, _grow: float, epsilon: float, owner_body: Node = null) -> void:
	var bits := BitMap.new()
	bits.create_from_image_alpha(img, 0.5)
	var polys := bits.opaque_to_polygons(Rect2i(Vector2i.ZERO, img.get_size()), epsilon)
	var i := 0
	for poly: PackedVector2Array in polys:
		if poly.size() < 3:
			continue
		i += 1
		var shape := CollisionPolygon2D.new()
		shape.name = "Shape_%d" % i
		shape.polygon = poly
		if owner_body != null:
			shape.position = parent.position
			owner_body.add_child(shape)
		else:
			parent.add_child(shape)


func _light(at: Vector2, size: float, color: Color, energy: float) -> PointLight2D:
	var light := PointLight2D.new()
	light.name = "Glow"
	light.position = at
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = int(size)
	texture.height = int(size)
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	light.texture = texture
	light.color = color
	light.energy = energy
	return light


## Token da paleta do jogo mais perto de `c` (`neutral`: so' tons quase sem cor).
static func _token(c: Color, neutral: bool = false) -> Color:
	var best := Color.WHITE
	var best_d := INF
	for value: Variant in Palette.tokens().values():
		var t: Color = value
		if t.a < 1.0 or (neutral and t.s > 0.12):
			continue
		var d := Vector3(t.r - c.r, t.g - c.g, t.b - c.b).length_squared()
		if d < best_d:
			best_d = d
			best = t
	return best


static func _ash(map_size: Vector2, color: Color) -> CPUParticles2D:
	var ash := CPUParticles2D.new()
	ash.name = "Ash"
	ash.position = map_size / 2.0
	ash.amount = 180
	ash.lifetime = 9.0
	ash.preprocess = 9.0
	ash.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	ash.emission_rect_extents = map_size / 2.0
	ash.direction = Vector2(0.5, 1.0)
	ash.spread = 30.0
	ash.gravity = Vector2(4, 3)
	ash.initial_velocity_min = 6.0
	ash.initial_velocity_max = 14.0
	ash.scale_amount_min = 1.0
	ash.scale_amount_max = 2.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(color, 0.0))
	ramp.set_color(1, Color(color, 0.0))
	ramp.add_point(0.15, Color(color, 0.85))
	ramp.add_point(0.8, Color(color, 0.7))
	ash.color_ramp = ramp
	ash.z_index = 5
	return ash


static func _embers(at: Vector2, hot: Array[Color]) -> CPUParticles2D:
	var embers := CPUParticles2D.new()
	embers.name = "Embers"
	embers.position = at
	embers.amount = 28
	embers.lifetime = 2.6
	embers.preprocess = 3.0
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(60, 18)
	embers.direction = Vector2(0, -1)
	embers.spread = 25.0
	embers.gravity = Vector2(0, -6)
	embers.initial_velocity_min = 14.0
	embers.initial_velocity_max = 30.0
	embers.scale_amount_min = 1.0
	embers.scale_amount_max = 2.0
	var top: Color = hot.back()
	var ramp := Gradient.new()
	ramp.set_color(0, top)
	ramp.set_color(1, Color(hot[0], 0.0))
	embers.color_ramp = ramp
	embers.z_index = 4
	return embers


static func _frames(pattern: Array, count: int, fps: float) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", fps)
	frames.set_animation_loop(&"default", true)
	for i in count:
		frames.add_frame(&"default", load(String(pattern[0]) % i))
	return frames


static func _wall(body: StaticBody2D, rect: Rect2) -> void:
	var shape := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = rect.size
	shape.shape = r
	shape.position = rect.get_center()
	body.add_child(shape)


func _own_local(node: Node, root: Node) -> void:
	node.owner = root
	if not node.scene_file_path.is_empty():
		return
	for child in node.get_children():
		_own_local(child, root)


func _save(img: Image, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var err := img.save_png(ProjectSettings.globalize_path(path))
	_failures += int(err != OK)
	if err != OK:
		print("%s: %s" % [path, error_string(err)])


func _save_scene(root: Node, path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err == OK:
		err = ResourceSaver.save(packed, path)
	print("%s: %s" % [path, error_string(err)])
	_failures += int(err != OK)
	root.free()
