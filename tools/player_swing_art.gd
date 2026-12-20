extends RefCounted
## Golpe de ferramenta do protagonista com o corpo inteiro (2026-12-20).
##
## Quadros de 32x40 (o corpo de 16x24 de tools/player_art.gd fica em (8, 8),
## com espaco para a ferramenta acima da cabeca e no chao a frente). Quatro
## tempos por golpe, como nos jogos de fazenda: prepara (agacha e leva a
## ferramenta para tras), alto (estica o corpo com a ferramenta acima da
## cabeca), golpe (inclina para a frente e a ferramenta desce ate' o alvo) e
## recupera. Machadinho e picareta: 2 ferramentas x 4 direcoes = 8 linhas.
## So' cores da paleta (as do corpo e as da ferramenta). Deterministico.

const Palette := preload("res://scripts/art/palette.gd")
const PlayerArt := preload("res://tools/player_art.gd")

const FRAME_SIZE := Vector2i(32, 40)
const BODY_AT := Vector2i(8, 8)
const FRAMES := 4
const TOOLS: Array[StringName] = [&"axe", &"pickaxe"]
const DIRECTIONS: Array[String] = ["down", "left", "right", "up"]
const SHEET_PATH := "res://assets/characters/player/player_swing_sheet.png"
## Duracao relativa de cada tempo (prepara, alto, golpe, recupera).
const FRAME_DURATIONS: Array[float] = [1.2, 0.9, 1.1, 1.3]
## Quadros por segundo base; Player ajusta speed_scale para a duracao do golpe.
const FPS := 10.0
## Quadro em que a ferramenta acerta o alvo.
const IMPACT_FRAME := 2

## Poses por direcao (frente/costas/lado esquerdo; o direito e' o espelho).
## dx/dy: deslocamento do tronco e da cabeca; hand: onde as maos seguram o
## cabo (no quadro 32x40); tip: ponta da ferramenta; over: ferramenta e
## bracos desenhados por cima da cabeca; stride: passada no perfil.
const POSES := {
	"down": [
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 7), "tip": Vector2i(18, -1), "over": true, "stride": 0},
		{"dx": 0, "dy": -1, "hand": Vector2i(16, 4), "tip": Vector2i(14, -4), "over": true, "stride": 0},
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 25), "tip": Vector2i(16, 36), "over": true, "stride": 0},
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 24), "tip": Vector2i(17, 34), "over": true, "stride": 0},
	],
	"up": [
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 7), "tip": Vector2i(14, -1), "over": true, "stride": 0},
		{"dx": 0, "dy": -1, "hand": Vector2i(16, 4), "tip": Vector2i(18, -4), "over": true, "stride": 0},
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 12), "tip": Vector2i(16, 1), "over": false, "stride": 0},
		{"dx": 0, "dy": 1, "hand": Vector2i(16, 14), "tip": Vector2i(16, 4), "over": false, "stride": 0},
	],
	"left": [
		{"dx": 1, "dy": 1, "hand": Vector2i(22, 12), "tip": Vector2i(29, 6), "over": false, "stride": 0},
		{"dx": 1, "dy": -1, "hand": Vector2i(19, 6), "tip": Vector2i(24, -1), "over": false, "stride": 0},
		{"dx": -2, "dy": 1, "hand": Vector2i(8, 24), "tip": Vector2i(1, 32), "over": true, "stride": -1},
		{"dx": -1, "dy": 1, "hand": Vector2i(9, 25), "tip": Vector2i(3, 34), "over": true, "stride": -1},
	],
}


## Machadinho de lado: o golpe e' na horizontal, na altura do tronco da
## arvore (a picareta desce ate' a pedra no chao).
const AXE_SIDE_STRIKE := [
	{"dx": -2, "dy": 1, "hand": Vector2i(9, 21), "tip": Vector2i(1, 22), "over": true, "stride": -1},
	{"dx": -1, "dy": 1, "hand": Vector2i(10, 22), "tip": Vector2i(2, 24), "over": true, "stride": -1},
]


## Folha 128x320: colunas = tempos, linhas = ferramenta x direcao.
static func build_sheet() -> Image:
	var sheet := Image.create_empty(FRAME_SIZE.x * FRAMES, FRAME_SIZE.y * TOOLS.size() * DIRECTIONS.size(),
			false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for t in TOOLS.size():
		for d in DIRECTIONS.size():
			for f in FRAMES:
				var frame := build_frame(TOOLS[t], DIRECTIONS[d], f)
				sheet.blit_rect(frame, Rect2i(Vector2i.ZERO, FRAME_SIZE),
						Vector2i(f * FRAME_SIZE.x, (t * DIRECTIONS.size() + d) * FRAME_SIZE.y))
	return sheet


## Nome da animacao no SpriteFrames: "axe_down", "pickaxe_left"...
static func animation_name(tool: StringName, direction: String) -> StringName:
	return StringName("%s_%s" % [tool, direction])


## Acrescenta as 8 animacoes de golpe ao SpriteFrames do protagonista.
static func add_animations(frames: SpriteFrames, sheet: Texture2D) -> void:
	for t in TOOLS.size():
		for d in DIRECTIONS.size():
			var anim := animation_name(TOOLS[t], DIRECTIONS[d])
			if frames.has_animation(anim):
				frames.remove_animation(anim)
			frames.add_animation(anim)
			frames.set_animation_speed(anim, FPS)
			frames.set_animation_loop(anim, false)
			for f in FRAMES:
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(f * FRAME_SIZE.x, (t * DIRECTIONS.size() + d) * FRAME_SIZE.y,
					FRAME_SIZE.x, FRAME_SIZE.y)
				frames.add_frame(anim, atlas, FRAME_DURATIONS[f])


static func build_frame(tool: StringName, direction: String, index: int) -> Image:
	if direction == "right":
		var mirrored := build_frame(tool, "left", index)
		mirrored.flip_x()
		return mirrored
	var pose: Dictionary = POSES[direction][index]
	if tool == &"axe" and direction == "left" and index >= IMPACT_FRAME:
		pose = AXE_SIDE_STRIKE[index - IMPACT_FRAME]
	var img := Image.create_empty(FRAME_SIZE.x, FRAME_SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var pal := PlayerArt.colors()
	var dx: int = pose["dx"]
	var dy: int = pose["dy"]
	var hand: Vector2i = pose["hand"]
	var tip: Vector2i = pose["tip"]
	var over: bool = pose["over"]
	var body := _body_layers(direction, dx, dy, int(pose["stride"]))
	var shoulders := _shoulders(direction, dx, dy)
	# Ferramenta atras do corpo (preparando o golpe) ou na frente (golpeando).
	if not over:
		_draw_tool(img, tool, hand, tip)
		_draw_arms(img, pal, shoulders, hand)
	_paint(img, pal, body["under"])
	_paint(img, pal, body["head"])
	if over:
		_paint(img, pal, body["over_head"])
		_draw_arms(img, pal, shoulders, hand)
		_draw_tool(img, tool, hand, tip)
	_draw_hands(img, pal, hand)
	PlayerArt._outline(img, Palette.C_OUTLINE)
	return img


## Camadas do corpo como listas de [x, y, letra], ja' na posicao do quadro.
static func _body_layers(direction: String, dx: int, dy: int, stride: int) -> Dictionary:
	var under: Array = []
	var head: Array = []
	var ox := BODY_AT.x
	var oy := BODY_AT.y
	if direction == "left":
		_rows(under, PlayerArt.LEG_BACK, ox + 7 - stride, oy + PlayerArt.LEG_TOP, ox + 6 - stride)
		_rows(under, PlayerArt.LEG, ox + 4 + stride, oy + PlayerArt.LEG_TOP, ox + 3 + stride)
		_part(under, PlayerArt.TORSO_SIDE, ox + dx, oy + dy)
		_part(head, PlayerArt.HEAD_SIDE, ox + dx, oy + dy)
	else:
		var front := direction == "down"
		_rows(under, PlayerArt.LEG, ox + 4, oy + PlayerArt.LEG_TOP, ox + 3)
		_rows(under, PlayerArt.LEG, ox + 9, oy + PlayerArt.LEG_TOP, ox + 9)
		_part(under, PlayerArt.TORSO_FRONT if front else PlayerArt.TORSO_BACK, ox + dx, oy + dy)
		_part(head, PlayerArt.HEAD_FRONT if front else PlayerArt.HEAD_BACK, ox + dx, oy + dy)
	return {"under": under, "head": head, "over_head": []}


static func _shoulders(direction: String, dx: int, dy: int) -> Array[Vector2i]:
	var y := BODY_AT.y + PlayerArt.ARM_TOP + dy
	if direction == "left":
		return [Vector2i(BODY_AT.x + 7 + dx, y)]
	return [Vector2i(BODY_AT.x + 4 + dx, y), Vector2i(BODY_AT.x + 11 + dx, y)]


static func _part(out: Array, part: Array, x: int, y: int) -> void:
	var rows: Array = part[1]
	for i in rows.size():
		var line: String = rows[i]
		for j in line.length():
			if line[j] != ".":
				out.append([x + j, y + int(part[0]) + i, line[j]])


## Perna (3 colunas e a sola de 4, como em player_art._stamp_leg).
static func _rows(out: Array, leg: Array, x: int, y: int, sole_x: int) -> void:
	for i in leg.size():
		var line: String = leg[i]
		var lx: int = sole_x if line.length() == 4 else x
		for j in line.length():
			if line[j] != ".":
				out.append([lx + j, y + i, line[j]])


static func _paint(img: Image, pal: Dictionary, pixels: Array) -> void:
	for p: Array in pixels:
		_put(img, pal[p[2]], p[0], p[1])


static func _put(img: Image, color: Color, x: int, y: int) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, color)


## Linha de pixels (Bresenham) de a ate' b.
static func _line(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var points: Array[Vector2i] = []
	var d := b - a
	var steps := maxi(absi(d.x), absi(d.y))
	if steps == 0:
		points.append(a)
		return points
	for i in steps + 1:
		var t := float(i) / float(steps)
		points.append(Vector2i(roundi(lerpf(a.x, b.x, t)), roundi(lerpf(a.y, b.y, t))))
	return points


## Bracos: manga vermelha perto do ombro e pele ate' as maos, 2 px de largura.
## De frente e de costas, com as maos acima da cabeca, o braco sobe por fora
## da cabeca (cotovelo aberto) antes de fechar nas maos.
static func _draw_arms(img: Image, pal: Dictionary, shoulders: Array[Vector2i], hand: Vector2i) -> void:
	var middle := (shoulders[0].x + shoulders[-1].x) / 2.0
	for s in shoulders:
		var points: Array[Vector2i] = []
		if shoulders.size() == 2 and hand.y < s.y - 6:
			var out := -3 if s.x < middle else 3
			var elbow := Vector2i(s.x + out, hand.y + 6)
			points = _line(s, elbow)
			points.append_array(_line(elbow, hand).slice(1))
		else:
			points = _line(s, hand)
		for i in points.size():
			var key := "R" if i < 2 else ("S" if i % 3 != 2 else "s")
			var p := points[i]
			_put(img, pal[key], p.x, p.y)
			_put(img, pal["r" if key == "R" else "s"], p.x + 1, p.y)


static func _draw_hands(img: Image, pal: Dictionary, hand: Vector2i) -> void:
	for o: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		_put(img, pal["S" if o.y == 0 else "s"], hand.x + o.x, hand.y + o.y)


## Cabo de madeira da mao ate' a ponta e a cabeca de metal na ponta,
## perpendicular ao cabo (machadinho: lamina larga de um lado; picareta:
## bico dos dois lados).
static func _draw_tool(img: Image, tool: StringName, hand: Vector2i, tip: Vector2i) -> void:
	var points := _line(hand, tip)
	for i in points.size():
		var p := points[i]
		_put(img, Palette.WOOD_LIGHT if i % 2 == 0 else Palette.WOOD_MID, p.x, p.y)
	var dir := Vector2(tip - hand).normalized()
	var side := Vector2(-dir.y, dir.x)
	if tool == &"pickaxe":
		for k in range(-4, 5):
			var q := Vector2(tip) + side * k - dir * absf(k) * 0.35
			var c: Color = Palette.ROCK_LIGHT if k < 0 else Palette.ROCK_MID
			_put(img, c, roundi(q.x), roundi(q.y))
			_put(img, Palette.ROCK_DARK, roundi(q.x - dir.x), roundi(q.y - dir.y))
	else:
		for along in range(-1, 2):
			for k in range(1, 5):
				var q := Vector2(tip) + side * k - dir * along
				var c: Color = Palette.TEXT_LIGHT if k == 4 else (Palette.ROCK_LIGHT if along < 0 else Palette.ROCK_MID)
				_put(img, c, roundi(q.x), roundi(q.y))
		_put(img, Palette.ROCK_DARK, tip.x, tip.y)
