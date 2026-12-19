extends RefCounted
## Animacoes do Varkhan V5 (chibi): 5 animacoes / 30 quadros com os mesmos
## nomes, quadros, fps e loop do Varkhan anterior (VarkhanArt.ANIMATIONS), para
## a cena de batalha nao mudar nada alem do encaixe.
##
## Cada quadro e' 80x80: o corpo de 64x64 (tools/varkhan_v5_art.gd) entra com
## folga de 8 px dos lados e 14 px no alto, para saltos e recuos nao cortarem
## as orelhas. Os pes ficam na linha 72. Efeitos (labareda de entrada, fagulhas,
## faisca do golpe, fumaca da derrota) sao desenhados por cima, so' com cores
## da paleta e do PAL do Varkhan. Desenho original; olha para a direita.

const V5 := preload("res://tools/varkhan_v5_art.gd")
const V4 := preload("res://tools/varkhan_v4_art.gd")
const VarkhanArt := preload("res://tools/varkhan_art.gd")
const Palette := preload("res://scripts/art/palette.gd")

const FRAME_SIZE := 80
const BODY_OFFSET := Vector2i(8, 14)
## Linha dos pes dentro do quadro (corpo: linha 58 + 14).
const FEET_ROW := 72
const SHEET_COLUMNS := 8
const SHEET_ROWS := 5
const ART_DIR := "res://art/varkhan/"
const SHEET_PATH := "res://art/varkhan/varkhan_sheet.png"
const FRAMES_PATH := "res://art/varkhan/varkhan_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"varkhan"
const ANIMATIONS: Array[Dictionary] = VarkhanArt.ANIMATIONS

## Chaves do quadro, alem das do corpo (ver V5.draw):
##   dx, dy   deslocamento do corpo (dy > 0 = sobe)
##   heat     ""|half|full  flash de impacto
##   hide     true = so' efeitos (entrada)
##   burst    labareda de entrada (escala); impact faisca na frente (golpe)
##   sparks   fagulhas soltas; smoke 0..1 fumaca subindo (derrota)
const IDLE_POSES: Array[Dictionary] = [
	{},
	{"sway": 0.3, "flame": 1.06},
	{"bob": 1, "sway": 0.5, "flame": 1.1, "tail": 0.5},
	{"bob": 1, "sway": 0.2, "flame": 1.04, "tail": 1.0},
	{"bob": 1, "sway": -0.2, "flame": 0.98, "tail": 0.5},
	{"sway": -0.3, "flame": 0.96},
]
const ATTACK_POSES: Array[Dictionary] = [
	{"bob": 2, "eyes": "angry", "mouth": "grit", "flame": 1.2, "sway": -0.3, "tail": -1.0},
	{"bob": 3, "eyes": "angry", "mouth": "grit", "flame": 1.32, "sway": -0.5, "tail": -1.5, "sparks": 3},
	{"dx": 4, "dy": 4, "eyes": "angry", "mouth": "open", "flame": 1.25, "sway": -0.8, "sparks": 4},
	{"dx": 8, "dy": 6, "eyes": "angry", "mouth": "roar", "flame": 1.25, "sway": -1.0, "sparks": 5},
	{"dx": 9, "dy": 2, "eyes": "angry", "mouth": "roar", "flame": 1.2, "sway": -0.6, "sparks": 5,
		"heat": "half", "impact": 1.0},
	{"dx": 5, "bob": 1, "eyes": "open", "mouth": "open", "flame": 1.1, "sway": -0.2, "sparks": 2,
		"impact": 0.6},
	{"dx": 2, "bob": 2, "eyes": "closed", "mouth": "smile", "flame": 1.05},
	{"dx": 0, "bob": 0, "flame": 1.0},
]
const HIT_POSES: Array[Dictionary] = [
	{"dx": -4, "dy": 1, "eyes": "shut", "mouth": "o", "heat": "full", "droop": 0.5, "flame": 0.8, "sway": 0.6},
	{"dx": -6, "dy": 2, "eyes": "shut", "mouth": "o", "heat": "half", "droop": 0.6, "flame": 0.8, "sway": 0.8},
	{"dx": -3, "bob": 2, "eyes": "closed", "mouth": "flat", "droop": 0.4, "flame": 0.9, "sway": 0.4},
	{"dx": -1, "bob": 1, "eyes": "closed", "mouth": "flat", "droop": 0.2, "flame": 0.95, "sway": 0.2},
]
const DEFEAT_POSES: Array[Dictionary] = [
	{"dx": -2, "dy": 1, "eyes": "shut", "mouth": "o", "heat": "half", "droop": 0.4, "flame": 0.85},
	{"bob": 2, "eyes": "sad", "mouth": "flat", "droop": 0.65, "flame": 0.75, "sway": 0.3},
	{"bob": 3, "eyes": "closed", "mouth": "flat", "droop": 0.9, "flame": 0.55, "sway": 0.5},
	{"bob": 3, "eyes": "x", "mouth": "flat", "droop": 1.0, "flame": 0.4, "sway": 0.6, "smoke": 0.35},
	{"bob": 3, "eyes": "x", "mouth": "flat", "droop": 1.0, "flame": 0.25, "sway": 0.7, "smoke": 0.65},
	{"bob": 3, "eyes": "x", "mouth": "flat", "droop": 1.0, "flame": 0.0, "smoke": 1.0},
]
const ENTRANCE_POSES: Array[Dictionary] = [
	{"hide": true, "burst": 0.7, "sparks": 5},
	{"hide": true, "burst": 1.0, "sparks": 7},
	{"dy": 5, "eyes": "open", "mouth": "open", "flame": 1.2, "burst": 0.45, "sparks": 6},
	{"bob": 3, "eyes": "closed", "mouth": "smile", "flame": 1.15, "sparks": 4},
	{"dy": 2, "eyes": "open", "mouth": "open", "flame": 1.1, "sparks": 2},
	{"eyes": "open", "mouth": "smile", "flame": 1.0},
]
const POSES: Array = [IDLE_POSES, ATTACK_POSES, HIT_POSES, DEFEAT_POSES, ENTRANCE_POSES]


static func anim_index(anim_name: StringName) -> int:
	for i in ANIMATIONS.size():
		if ANIMATIONS[i]["name"] == anim_name:
			return i
	return 0


static func frame_count(index: int) -> int:
	return int((ANIMATIONS[clampi(index, 0, ANIMATIONS.size() - 1)] as Dictionary)["frames"])


## Quadro `frame_index` da animacao `index` (Image 80x80 RGBA8, fundo transparente).
static func frame(index: int, frame_index: int) -> Image:
	var poses: Array = POSES[clampi(index, 0, POSES.size() - 1)]
	var pose: Dictionary = poses[clampi(frame_index, 0, poses.size() - 1)]
	return draw_frame(pose, index * 100 + frame_index)


## Folha completa: 8 colunas x 5 linhas de quadros 80x80 (640x400).
static func sheet() -> Image:
	var out := Image.create_empty(FRAME_SIZE * SHEET_COLUMNS, FRAME_SIZE * SHEET_ROWS, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for a in ANIMATIONS.size():
		for f in frame_count(a):
			out.blit_rect(frame(a, f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, a * FRAME_SIZE))
	return out


## Faixa horizontal de uma animacao, para previas.
static func strip(index: int) -> Image:
	var count: int = frame_count(index)
	var out := Image.create_empty(FRAME_SIZE * count, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for f in count:
		out.blit_rect(frame(index, f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, 0))
	return out


static func draw_frame(pose: Dictionary, seed_value: int) -> Image:
	var out := Image.create_empty(FRAME_SIZE, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	var dx: int = int(pose.get("dx", 0))
	var dy: int = int(pose.get("dy", 0))
	var burst: float = float(pose.get("burst", 0.0))
	if burst > 0.0:
		_blend(out, _flame_image(Vector2(32, 58), 13.0 * burst, 46.0 * burst, 0.0), BODY_OFFSET)
	if not bool(pose.get("hide", false)):
		var body: Image = V5.draw(pose)
		_flash(body, String(pose.get("heat", "")))
		_blend(out, body, BODY_OFFSET + Vector2i(dx, -dy))
	var impact: float = float(pose.get("impact", 0.0))
	if impact > 0.0:
		# faisca do golpe na frente do focinho (lado do adversario)
		_blend(out, _flame_image(Vector2(32, 40), 7.0 * impact, 16.0 * impact, 1.6),
			Vector2i(BODY_OFFSET.x + dx + 28, BODY_OFFSET.y - dy - 6))
	_draw_sparks(out, int(pose.get("sparks", 0)), seed_value, dx)
	_draw_smoke(out, float(pose.get("smoke", 0.0)), dx)
	return out


static func _blend(dst: Image, src: Image, at: Vector2i) -> void:
	dst.blend_rect(src, Rect2i(0, 0, src.get_width(), src.get_height()), at)


## Labareda solta (num quadro 64x64 proprio), com contorno escuro da chama.
static func _flame_image(base: Vector2, half_w: float, h: float, bend: float) -> Image:
	var r: Dictionary = V4.ramps()
	var cv = V4.Canvas.new()
	V4.paint_flame(cv, base, half_w, h, bend, r)
	V4.outline(cv, VarkhanArt.PAL["ember"])
	return cv.img


## Flash do impacto: `half` sobe cada cor um degrau na sua rampa; `full` deixa a
## silhueta branca-quente. Contorno e olhos continuam escuros.
static func _flash(img: Image, heat: String) -> void:
	if heat == "":
		return
	var P: Dictionary = VarkhanArt.PAL
	var keep := {Palette.INK_DARK: true, P["eye"]: true, P["mouth"]: true}
	var step := {}
	var r: Dictionary = V4.ramps()
	for key: String in ["fur", "fur_far", "cream", "sock", "sock_far", "ear_in", "flame"]:
		var ramp: Array = r[key]
		for i in ramp.size() - 1:
			if not step.has(ramp[i]):
				step[ramp[i]] = ramp[i + 1]
	for y in img.get_height():
		for x in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.5 or keep.has(c):
				continue
			if heat == "full":
				img.set_pixel(x, y, P["hot"])
			elif step.has(c):
				img.set_pixel(x, y, step[c])


## Fagulhas: cruzinhas de fogo espalhadas em volta do corpo (posicao fixa por quadro).
static func _draw_sparks(img: Image, count: int, seed_value: int, dx: int) -> void:
	var P: Dictionary = VarkhanArt.PAL
	for i in count:
		var hx: int = _hash(i, seed_value, 31)
		var hy: int = _hash(i, seed_value, 57)
		var x: int = 4 + (hx % 72)
		var y: int = 6 + (hy % 40)
		# evita o miolo do rosto
		if x > 24 + dx and x < 62 + dx and y > 22 and y < 52:
			y = 6 + (hy % 12)
		_px(img, x, y, P["fire_hot"])
		if (hx / 7) % 2 == 0:
			_px(img, x - 1, y, P["fire_mid"])
			_px(img, x + 1, y, P["fire_mid"])
			_px(img, x, y - 1, P["fire_mid"])
			_px(img, x, y + 1, P["fire_mid"])


## Fumaca da derrota: bolinhas cinzas subindo da cauda e da cabeca.
static func _draw_smoke(img: Image, amount: float, dx: int) -> void:
	if amount <= 0.0:
		return
	var puffs: Array = [
		[Vector2(16, 40), 3.5], [Vector2(13, 31), 2.8], [Vector2(18, 22), 2.2],
		[Vector2(44, 22), 3.0], [Vector2(50, 13), 2.4], [Vector2(46, 6), 1.8],
	]
	var count: int = clampi(int(ceil(amount * float(puffs.size()))), 1, puffs.size())
	for i in count:
		var c: Vector2 = puffs[i][0] + Vector2(dx, -6.0 * amount)
		_puff(img, c, float(puffs[i][1]))


static func _puff(img: Image, c: Vector2, radius: float) -> void:
	var r2: float = radius * radius
	var inner: float = (radius - 1.0) * (radius - 1.0)
	for y in range(int(c.y - radius) - 1, int(c.y + radius) + 2):
		for x in range(int(c.x - radius) - 1, int(c.x + radius) + 2):
			var d := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			var dd: float = d.length_squared()
			if dd > r2:
				continue
			var color: Color = Palette.ROCK_OUTLINE
			if dd <= inner:
				color = Palette.ROCK_LIGHT if d.x + d.y < -radius * 0.4 else Palette.ROCK_MID
			_px(img, x, y, color)


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func _hash(a: int, b: int, salt: int) -> int:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (salt * 83492791)
	h = (h ^ (h >> 13)) * 1274126177
	return absi(h ^ (h >> 16))
