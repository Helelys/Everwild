extends RefCounted
## Arte procedural definitiva do Varkhan (96x96, 5 animacoes, 30 quadros).
##
## Este modulo e' so' desenho + dados: nada aqui le' ou grava arquivos (quem grava
## e' tools/generate_ref_creatures.gd; quem confere e' tools/audit_varkhan_core.gd).
## Deterministico por construcao: Image + set_pixel com formas geometricas, sem
## RNG e sem antialias.
##
## Cores: as 17 de PAL sao literais de MONSTER_ART (tools/generate_pixel_art.gd,
## rampas das 14 criaturas) e cada uma ja' aparece nos PNGs das criaturas em
## assets/monsters/**, entao a auditoria V1 (criterios b e d) continua valendo
## sem cor nova. A rampa base (outline..eye) e' a mesma do Varkhan 32x32 antigo
## (mesmo personagem, agora com 96x96 e animado); as outras sao emprestadas de
## Caldrak (fogo), Draeven (orelha/lingua) e Kaedron (nucleo quente) e estao
## marcadas com a origem em cada linha.
##
## Os PNGs e o SpriteFrames ficam em res://art/varkhan/ (fora de res://assets/):
## a auditoria V1 so' varre assets/** e os numeros 36 arquivos / 251 cores /
## 131 + 120 continuam exatamente os documentados. O Varkhan do catalogo
## (assets/monsters/varkhan.png, 32x32) segue intocado.

const FRAME_SIZE := 96
const CENTER_X := 48
const BASELINE_ROW := 87            # ultima linha das patas (o contorno cai em 88)
const SHEET_COLUMNS := 8            # maior animacao (attack = 8 quadros)
const SHEET_ROWS := 5
const ART_DIR := "res://art/varkhan/"
const SHEET_PATH := "res://art/varkhan/varkhan_sheet.png"
const FRAMES_PATH := "res://art/varkhan/varkhan_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"varkhan"

## Animacoes na ordem das linhas da folha.
const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 6.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 8, "fps": 14.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 6, "fps": 8.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

## Paleta do Varkhan. Cada cor e' um literal de MONSTER_ART (ver doc acima).
const PAL := {
	"outline": Color("3a120c"),    # varkhan.outline
	"deep": Color("8f2a1c"),       # varkhan.deep
	"dark": Color("c23c1f"),       # varkhan.dark
	"mid": Color("e8632a"),        # varkhan.mid (corpo base)
	"light": Color("f79a3c"),      # varkhan.light
	"glow": Color("ffd166"),       # varkhan.highlight (brilho quente)
	"cream": Color("fff3b0"),      # varkhan.belly (focinho/barriga/nucleo)
	"cream_sh": Color("ffe9a8"),   # caldrak.belly (creme sombreado)
	"eye": Color("2b1512"),        # varkhan.eye
	"fire_rim": Color("d64a24"),   # caldrak.mid (borda da chama / iris)
	"fire_mid": Color("f07a34"),   # caldrak.light (chama media)
	"fire_hot": Color("ffc45c"),   # caldrak.highlight (chama quente)
	"ember": Color("7a1c14"),      # caldrak.deep (brasa/garganta)
	"mouth": Color("6e1e22"),      # draeven.deep (interior da boca)
	"tongue": Color("e8735a"),     # draeven.light (lingua)
	"blush": Color("ffae80"),      # draeven.highlight (orelha interna)
	"hot": Color("fff6e6"),        # kaedron.belly (nucleo mais quente)
}

# --------------------------------------------------------------------- poses
## Cada pose e' um dicionario de ajustes sobre o Varkhan neutro. Chaves:
##   lean      deslocamento horizontal do corpo/cabeca (px)
##   lift      altura acima do chao (px)
##   squash    >0 achata e alarga (aterrissagem); <0 estica (salto)
##   collapse  0..1 desmonta o corpo no chao (derrota)
##   head_dx/dy ajuste fino da cabeca
##   ear       -1 orelhas abatidas .. +1 ericadas
##   crest     -1..1 inclinacao da chama da cabeca
##   flame     escala das chamas
##   tail      -1..1 balanco da cauda; tail_tuck recolhe a cauda atras do corpo
##   aura      chamas no chao (0..1); burst bola de fogo na base (0..1)
##   sparks    numero de fagulhas soltas; smoke brasas subindo (derrota)
##   eyes      open|sparkle|angry|shut|closed|sad|x
##   mouth     smile|open|roar|grit|o|flat
##   heat      ""|half|full (flash de impacto)
##   hide_body true = so' o fogo (entrada)

const IDLE_POSES: Array[Dictionary] = [
	{},
	{"lift": 0.8, "squash": -0.12, "crest": 0.35, "tail": 0.35, "flame": 1.02},
	{"lift": 1.4, "squash": -0.20, "crest": 0.70, "tail": 0.70, "flame": 1.05, "ear": 0.15},
	{"lift": 0.9, "squash": -0.05, "crest": 0.20, "tail": 0.80, "flame": 1.00},
	{"lift": 0.2, "squash": 0.12, "crest": -0.45, "tail": 0.30, "flame": 0.97, "ear": 0.20},
	{"lift": -0.4, "squash": 0.22, "crest": -0.80, "tail": -0.25, "flame": 0.95, "ear": 0.05},
]

const ATTACK_POSES: Array[Dictionary] = [
	{"lift": -2.0, "squash": 0.50, "ear": -0.55, "crest": -0.60, "tail": -0.60, "tail_tuck": 0.35,
		"flame": 1.10, "eyes": "angry", "mouth": "grit", "aura": 0.45},
	{"lift": -3.0, "squash": 0.75, "ear": -0.80, "crest": -0.90, "tail": -0.90, "tail_tuck": 0.55,
		"flame": 1.20, "eyes": "angry", "mouth": "grit", "aura": 0.80, "sparks": 3},
	{"lean": 5.0, "lift": 6.0, "squash": -0.45, "ear": 0.45, "crest": -1.00, "tail": -0.80, "tail_tuck": 0.70,
		"flame": 1.15, "eyes": "angry", "mouth": "open", "aura": 0.35, "sparks": 4},
	{"lean": 9.0, "lift": 10.0, "squash": -0.30, "ear": 0.60, "crest": -1.00, "tail": -0.70, "tail_tuck": 0.85,
		"flame": 1.15, "eyes": "angry", "mouth": "open", "sparks": 5},
	{"lean": 10.0, "lift": 7.0, "squash": -0.10, "ear": 0.50, "crest": -0.60, "tail": -0.30, "tail_tuck": 0.80,
		"flame": 1.15, "eyes": "angry", "mouth": "roar", "sparks": 5, "heat": "half"},
	{"lean": 6.0, "lift": 3.0, "squash": 0.10, "ear": 0.10, "crest": 0.30, "tail": 0.20, "tail_tuck": 0.50,
		"flame": 1.05, "eyes": "open", "mouth": "open", "sparks": 2},
	{"lean": 2.0, "squash": 0.45, "ear": -0.15, "crest": 0.50, "tail": 0.40, "tail_tuck": 0.20,
		"flame": 1.00, "eyes": "open", "mouth": "smile"},
	{"lean": 0.5, "squash": 0.12, "crest": 0.10, "tail": 0.10, "flame": 1.00},
]

const HIT_POSES: Array[Dictionary] = [
	{"lean": -5.0, "lift": 1.5, "squash": -0.20, "ear": -0.70, "crest": -1.00, "tail": 0.90, "tail_tuck": 0.30,
		"flame": 0.75, "eyes": "shut", "mouth": "o", "heat": "full"},
	{"lean": -8.0, "lift": 3.5, "squash": -0.15, "ear": -0.85, "crest": -1.00, "tail": 1.00, "tail_tuck": 0.30,
		"flame": 0.80, "eyes": "shut", "mouth": "o", "heat": "half"},
	{"lean": -5.0, "lift": 1.0, "squash": 0.30, "ear": -0.60, "crest": 0.40, "tail": 0.50,
		"flame": 0.85, "eyes": "closed", "mouth": "flat"},
	{"lean": -1.5, "squash": 0.32, "ear": -0.25, "crest": 0.15, "tail": 0.15,
		"flame": 0.92, "eyes": "closed", "mouth": "flat"},
]

const DEFEAT_POSES: Array[Dictionary] = [
	{"lean": -3.5, "lift": 1.0, "squash": 0.15, "ear": -0.70, "crest": -0.70, "tail": 0.60,
		"flame": 0.80, "eyes": "shut", "mouth": "o", "heat": "half"},
	{"lean": -3.0, "squash": 0.45, "collapse": 0.15, "ear": -0.90, "crest": -0.50, "tail": 0.30,
		"flame": 0.65, "eyes": "sad", "mouth": "flat"},
	{"lean": -2.0, "squash": 0.60, "collapse": 0.40, "ear": -1.00, "crest": -0.20, "tail": 0.10,
		"flame": 0.50, "eyes": "closed", "mouth": "flat"},
	{"lean": -1.0, "squash": 0.50, "collapse": 0.62, "ear": -1.00, "crest": 0.00, "tail": 0.00,
		"tail_tuck": 0.45, "flame": 0.45, "eyes": "x", "mouth": "flat", "smoke": 0.25},
	{"collapse": 0.78, "squash": 0.35, "ear": -1.00, "tail_tuck": 0.65, "flame": 0.36,
		"eyes": "x", "mouth": "flat", "smoke": 0.60},
	{"collapse": 0.86, "squash": 0.30, "ear": -1.00, "tail_tuck": 0.80, "flame": 0.30,
		"eyes": "x", "mouth": "flat", "smoke": 1.00},
]

const ENTRANCE_POSES: Array[Dictionary] = [
	{"hide_body": true, "burst": 1.00, "sparks": 6, "aura": 0.80},
	{"hide_body": true, "burst": 1.18, "sparks": 7, "aura": 0.60},
	{"lift": 3.0, "squash": -0.30, "burst": 0.55, "flame": 1.15, "crest": 0.90, "ear": 0.50,
		"eyes": "sparkle", "mouth": "open", "aura": 0.50, "sparks": 6},
	{"squash": 0.60, "flame": 1.15, "crest": -0.60, "ear": -0.20,
		"eyes": "closed", "mouth": "smile", "aura": 0.55, "sparks": 4},
	{"lift": 4.0, "squash": -0.15, "flame": 1.10, "crest": 0.60, "ear": 0.35,
		"eyes": "open", "mouth": "open", "aura": 0.25, "sparks": 3},
	{"squash": 0.20, "flame": 1.05, "crest": 0.10, "ear": 0.05,
		"eyes": "open", "mouth": "smile", "aura": 0.10},
]

## Alinhado com ANIMATIONS (mesma ordem das linhas da folha).
const POSES: Array = [IDLE_POSES, ATTACK_POSES, HIT_POSES, DEFEAT_POSES, ENTRANCE_POSES]


# ------------------------------------------------------------------- consulta

static func anim_index(anim_name: StringName) -> int:
	for i in ANIMATIONS.size():
		if ANIMATIONS[i]["name"] == anim_name:
			return i
	return 0


static func frame_count(index: int) -> int:
	return int((ANIMATIONS[clampi(index, 0, ANIMATIONS.size() - 1)] as Dictionary)["frames"])


## Quadro `frame_index` da animacao `index` (Image 96x96 RGBA8, fundo transparente).
static func frame(index: int, frame_index: int) -> Image:
	var poses: Array = POSES[clampi(index, 0, POSES.size() - 1)]
	var pose: Dictionary = poses[clampi(frame_index, 0, poses.size() - 1)]
	return _draw_pose(pose, index * 100 + frame_index)


## Folha completa: SHEET_COLUMNS x SHEET_ROWS quadros de 96x96 (768x480),
## linha = animacao (ordem de ANIMATIONS), coluna = quadro.
static func sheet() -> Image:
	var out := Image.create_empty(FRAME_SIZE * SHEET_COLUMNS, FRAME_SIZE * SHEET_ROWS, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for a in ANIMATIONS.size():
		for f in frame_count(a):
			var img: Image = frame(a, f)
			out.blit_rect(img, Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, a * FRAME_SIZE))
	return out


## Faixa horizontal de uma animacao (frames x 96), para previas e capturas.
static func strip(index: int) -> Image:
	var count: int = frame_count(index)
	var out := Image.create_empty(FRAME_SIZE * count, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for f in count:
		out.blit_rect(frame(index, f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, 0))
	return out


# ------------------------------------------------------------ paleta do quadro

## Flash de impacto: `half` clareia a rampa, `full` deixa a silhueta quase toda
## branca-quente (os olhos continuam legiveis em fire_hot).
static func _palette(heat: String) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if heat == "half":
		pal["deep"] = PAL["dark"]
		pal["dark"] = PAL["mid"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["fire_hot"]
		pal["glow"] = PAL["cream"]
		pal["cream"] = PAL["hot"]
		pal["cream_sh"] = PAL["cream"]
		pal["fire_rim"] = PAL["fire_mid"]
		pal["fire_mid"] = PAL["fire_hot"]
		pal["fire_hot"] = PAL["cream"]
		pal["ember"] = PAL["fire_rim"]
		pal["tongue"] = PAL["blush"]
	elif heat == "full":
		pal["outline"] = PAL["fire_hot"]
		pal["deep"] = PAL["glow"]
		pal["dark"] = PAL["fire_hot"]
		pal["mid"] = PAL["cream"]
		pal["light"] = PAL["hot"]
		pal["glow"] = PAL["hot"]
		pal["cream"] = PAL["hot"]
		pal["cream_sh"] = PAL["cream"]
		pal["fire_rim"] = PAL["glow"]
		pal["fire_mid"] = PAL["fire_hot"]
		pal["fire_hot"] = PAL["cream"]
		pal["ember"] = PAL["fire_mid"]
		pal["mouth"] = PAL["glow"]
		pal["tongue"] = PAL["cream"]
		pal["blush"] = PAL["cream"]
	return pal


# --------------------------------------------------------------- primitivas

static func _f(pose: Dictionary, key: String, fallback: float) -> float:
	return float(pose.get(key, fallback))


static func _new_frame() -> Image:
	var img := Image.create_empty(FRAME_SIZE, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _plot(img: Image, x: int, y: int, color: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, y, color)


static func _rect(img: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for yy in range(y, y + height):
		for xx in range(x, x + width):
			_plot(img, xx, yy, color)


static func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, color: Color) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var min_x: int = int(floor(cx - rx))
	var max_x: int = int(ceil(cx + rx))
	var min_y: int = int(floor(cy - ry))
	var max_y: int = int(ceil(cy + ry))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx: float = (float(x) - cx) / rx
			var dy: float = (float(y) - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				_plot(img, x, y, color)


## Mascara branca (canal alfa) de uma elipse: usada como recorte de sombreamento.
static func _mask_ellipse(cx: float, cy: float, rx: float, ry: float) -> Image:
	var mask := _new_frame()
	_ellipse(mask, cx, cy, rx, ry, Color(1, 1, 1, 1))
	return mask


static func _paint_in(img: Image, clip: Image, color: Color) -> void:
	for y in FRAME_SIZE:
		for x in FRAME_SIZE:
			if clip.get_pixel(x, y).a > 0.0:
				img.set_pixel(x, y, color)


## Pinta `color` dentro de `clip`, deixando de fora `hole` (recorte vazado).
static func _paint_except(img: Image, clip: Image, hole: Image, color: Color) -> void:
	for y in FRAME_SIZE:
		for x in FRAME_SIZE:
			if clip.get_pixel(x, y).a > 0.0 and hole.get_pixel(x, y).a <= 0.0:
				img.set_pixel(x, y, color)


## Elipse pintada apenas dentro de `clip` (luz/sombra que nao vaza da silhueta).
static func _ellipse_in(img: Image, clip: Image, cx: float, cy: float, rx: float, ry: float, color: Color) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var min_x: int = maxi(0, int(floor(cx - rx)))
	var max_x: int = mini(FRAME_SIZE - 1, int(ceil(cx + rx)))
	var min_y: int = maxi(0, int(floor(cy - ry)))
	var max_y: int = mini(FRAME_SIZE - 1, int(ceil(cy + ry)))
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var dx: float = (float(x) - cx) / rx
			var dy: float = (float(y) - cy) / ry
			if dx * dx + dy * dy <= 1.0 and clip.get_pixel(x, y).a > 0.0:
				img.set_pixel(x, y, color)


## Triangulo cheio (rasterizado por varredura horizontal, sem antialias).
static func _tri(img: Image, a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	var min_y: int = int(floor(minf(a.y, minf(b.y, c.y))))
	var max_y: int = int(ceil(maxf(a.y, maxf(b.y, c.y))))
	var pts: Array[Vector2] = [a, b, c]
	for y in range(min_y, max_y + 1):
		var xs: Array[float] = []
		for i in 3:
			var p0: Vector2 = pts[i]
			var p1: Vector2 = pts[(i + 1) % 3]
			var y0: float = minf(p0.y, p1.y)
			var y1: float = maxf(p0.y, p1.y)
			if float(y) < y0 - 0.0 or float(y) > y1:
				continue
			if is_equal_approx(p0.y, p1.y):
				xs.append(p0.x)
				xs.append(p1.x)
				continue
			var t: float = (float(y) - p0.y) / (p1.y - p0.y)
			xs.append(p0.x + (p1.x - p0.x) * t)
		if xs.size() < 2:
			continue
		xs.sort()
		var x0: int = int(ceil(xs[0]))
		var x1: int = int(floor(xs[xs.size() - 1]))
		for x in range(x0, x1 + 1):
			_plot(img, x, y, color)


## Segmento de reta com espessura em pixels (discos ao longo da reta).
static func _line(img: Image, a: Vector2, b: Vector2, color: Color, thickness: float = 1.0) -> void:
	var length: float = maxf(1.0, a.distance_to(b))
	var steps: int = int(ceil(length * 2.0))
	var r: float = maxf(0.5, thickness * 0.5)
	for i in steps + 1:
		var p: Vector2 = a.lerp(b, float(i) / float(steps))
		_ellipse(img, p.x, p.y, r, r, color)


## Arco de elipse (angulos em graus, sentido horario na tela: 0=direita, 90=baixo).
static func _arc(img: Image, cx: float, cy: float, rx: float, ry: float, deg0: float, deg1: float,
		color: Color, thickness: float = 1.4) -> void:
	var r: float = maxf(0.5, thickness * 0.5)
	var steps: int = int(maxf(2.0, absf(deg1 - deg0) * 0.5))
	for i in steps + 1:
		var deg: float = deg0 + (deg1 - deg0) * float(i) / float(steps)
		var rad: float = deg_to_rad(deg)
		_ellipse(img, cx + cos(rad) * rx, cy + sin(rad) * ry, r, r, color)


static func _bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	return p0.lerp(p1, t).lerp(p1.lerp(p2, t), t)


## Contorno de 1 px em volta de tudo que esta' opaco (mesma regra do gerador).
static func _add_outline(img: Image, color: Color) -> void:
	var width: int = img.get_width()
	var height: int = img.get_height()
	var to_paint: Array[Vector2i] = []
	for y in height:
		for x in width:
			if img.get_pixel(x, y).a > 0.0:
				continue
			var has_neighbour := false
			for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + offset.x
				var ny: int = y + offset.y
				if nx < 0 or ny < 0 or nx >= width or ny >= height:
					continue
				if img.get_pixel(nx, ny).a > 0.0:
					has_neighbour = true
					break
			if has_neighbour:
				to_paint.append(Vector2i(x, y))
	for p in to_paint:
		img.set_pixel(p.x, p.y, color)


static func _hash(x: int, y: int, seed_value: int) -> int:
	var value: int = x * 374761393 + y * 668265263 + seed_value * 1274126177
	value = (value ^ (value >> 13)) * 1274126177
	value = value ^ (value >> 16)
	return absi(value)


# ------------------------------------------------------------------ chamas

## Gota de fogo: camadas concentricas (borda quente -> nucleo claro), base em
## (cx, base_y) e ponta em base_y - height, entortada por `sway`.
static func _flame(img: Image, cx: float, base_y: float, half_w: float, height: float, sway: float,
		pal: Dictionary) -> void:
	var layers: Array[Dictionary] = [
		{"scale": 1.00, "height": 1.00, "color": pal["dark"]},
		{"scale": 0.88, "height": 0.90, "color": pal["fire_rim"]},
		{"scale": 0.74, "height": 0.76, "color": pal["fire_mid"]},
		{"scale": 0.58, "height": 0.58, "color": pal["fire_hot"]},
		{"scale": 0.40, "height": 0.38, "color": pal["cream"]},
	]
	for layer: Dictionary in layers:
		var s: float = float(layer["scale"])
		var h: float = height * float(layer["height"])
		if h < 1.6 or half_w * s < 0.55:
			continue
		_flame_shape(img, cx, base_y + (1.0 - s) * 1.8, half_w * s, h, sway * s, layer["color"])


## Silhueta de uma gota de fogo em linhas horizontais (sem contorno).
static func _flame_shape(img: Image, cx: float, base_y: float, half_w: float, height: float,
		sway: float, color: Color) -> void:
	var rows: int = maxi(2, int(round(height)))
	for j in rows:
		var t: float = float(j) / float(rows - 1)
		var profile: float = pow(maxf(0.0, 1.0 - t), 0.58)
		var offset: float = sway * t * t
		var hw: float = half_w * profile
		var y: int = int(round(base_y)) - j
		var x0: int = int(floor(cx + offset - hw))
		var x1: int = int(ceil(cx + offset + hw))
		if x1 < x0:
			x1 = x0
		for x in range(x0, x1 + 1):
			_plot(img, x, y, color)


static func _ground_flames(img: Image, cx: float, aura: float, seed_value: int, pal: Dictionary) -> void:
	var offsets: Array[float] = [-19.0, 1.0, 20.0]
	for i in 3:
		var fx: float = cx + offsets[i] * (0.75 + 0.35 * aura)
		var h: float = (12.0 + 4.0 * float(i % 2)) * aura
		var sway: float = (float((seed_value + i) % 3) - 1.0) * 1.5
		_flame(img, fx, float(BASELINE_ROW), 5.4 * aura, h, sway, pal)


## Bola de fogo da entrada: monte de chamas na base (ocupa o corpo inteiro).
static func _draw_burst(img: Image, cx: float, radius: float, seed_value: int, pal: Dictionary) -> void:
	var rx: float = 21.0 * radius
	var ry: float = 15.0 * radius
	var cy: float = float(BASELINE_ROW) - ry + 1.0
	_ellipse(img, cx, cy, rx, ry, pal["dark"])
	_ellipse(img, cx, cy - 0.6, rx - 2.6, ry - 2.2, pal["fire_rim"])
	_ellipse(img, cx, cy - 1.2, rx - 6.0, ry - 4.4, pal["fire_mid"])
	_ellipse(img, cx, cy - 1.8, rx - 9.6, ry - 6.8, pal["fire_hot"])
	_ellipse(img, cx, cy - 2.2, rx - 13.4, ry - 9.4, pal["cream"])
	if rx - 16.4 > 1.0 and ry - 11.6 > 1.0:
		_ellipse(img, cx, cy - 2.4, rx - 16.4, ry - 11.6, pal["hot"])
	var swing: float = float((seed_value % 3) - 1)
	_flame(img, cx - rx * 0.48, cy - ry * 0.45, rx * 0.38, 20.0 * radius, -0.9 + swing * 0.4, pal)
	_flame(img, cx + rx * 0.46, cy - ry * 0.50, rx * 0.36, 17.0 * radius, 1.1 - swing * 0.4, pal)
	_flame(img, cx, cy - ry * 0.30, rx * 0.50, 25.0 * radius, swing * 1.4, pal)


## Fagulhas soltas na parte de cima do quadro (sempre longe do rosto).
static func _draw_sparks(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = _hash(i + 1, 17, seed_value)
		var hy: int = _hash(i + 1, 41, seed_value)
		var x: int = 12 + hx % 72
		var y: int = 5 + hy % 22
		var color: Color = pal["glow"] if i % 2 == 0 else pal["fire_hot"]
		_rect(img, x, y, 2, 2, color)
		_plot(img, x, y, pal["hot"])


## Brasas do corpo derrotado subindo devagar (fogo que apaga).
static func _draw_embers(img: Image, cx: float, top_y: float, smoke: float, pal: Dictionary) -> void:
	var count: int = 1 + int(round(smoke * 2.0))
	var offsets: Array[float] = [-9.0, 5.0, 14.0]
	for i in count:
		var ex: int = int(round(cx + offsets[i % 3]))
		var ey: int = int(round(top_y - 5.0 - float(i) * 5.0 - smoke * 5.0))
		_rect(img, ex, ey, 2, 2, pal["fire_rim"])
		_plot(img, ex, ey, pal["fire_hot"])


# --------------------------------------------------------------- corpo

## Cauda: haste curva atras do quadril direito com chama na ponta.
static func _draw_tail(img: Image, body_cx: float, body_cy: float, body_rx: float, body_ry: float,
		tail: float, tail_tuck: float, flame: float, pal: Dictionary) -> void:
	var root := Vector2(body_cx + body_rx * 0.80, body_cy + body_ry * 0.34)
	var ctrl := Vector2(body_cx + body_rx * 1.28 - tail_tuck * 5.0, body_cy - body_ry * 0.36)
	var tip := Vector2(body_cx + body_rx * 1.56 - tail_tuck * 10.0 + tail * 2.2,
		body_cy - body_ry * 1.33 - absf(tail) * 2.0)
	var steps: int = 16
	for i in steps + 1:
		var t: float = float(i) / float(steps)
		var p: Vector2 = _bezier(root, ctrl, tip, t)
		var r: float = 3.4 - 1.1 * t
		_ellipse(img, p.x, p.y, r, r, pal["dark"])
		_ellipse(img, p.x - 0.5, p.y - 0.9, r - 1.3, r - 1.3, pal["mid"])
	var tuck: float = 1.0 - 0.45 * clampf(tail_tuck, 0.0, 1.0)
	var fire: float = minf(flame, 1.2) * tuck
	_flame(img, tip.x, tip.y + 4.0 + tail_tuck * 6.0, 7.8 * fire, 18.0 * fire, tail * 2.4, pal)


## Crista de fogo no topo da cabeca: tres bicos atras da cabeca.
static func _draw_crest(img: Image, head_cx: float, head_cy: float, head_ry: float, crest: float,
		flame: float, pal: Dictionary) -> void:
	var scale: float = minf(flame, 1.15)
	var base_y: float = head_cy - head_ry + 5.0
	_flame(img, head_cx - 10.5, base_y + 2.0, 3.8 * scale, 13.0 * scale, crest * 1.8 - 1.2, pal)
	_flame(img, head_cx + 10.0, base_y + 2.0, 3.6 * scale, 12.0 * scale, crest * 1.6 + 1.0, pal)
	_flame(img, head_cx, base_y, 7.2 * scale, 17.0 * scale, crest * 2.8, pal)


## Orelhas triangulares atras da cabeca (base no topo/lado, ponta gira com `ear`).
static func _draw_ears(img: Image, head_cx: float, head_cy: float, head_rx: float, head_ry: float,
		ear: float, pal: Dictionary) -> void:
	var dir_neutral := Vector2(0.42, -0.91)
	var dir_droop := Vector2(0.94, 0.30)
	var dir_perk := Vector2(0.20, -0.98)
	var t_ear: float = clampf(ear, -1.0, 1.0)
	var dir: Vector2 = dir_neutral.lerp(dir_droop, -t_ear) if t_ear < 0.0 else dir_neutral.lerp(dir_perk, t_ear)
	dir = dir.normalized()
	var length: float = 19.0 * (1.0 - 0.16 * maxf(0.0, -t_ear))
	for side in 2:
		var flip: float = 1.0 if side == 0 else -1.0
		var d := Vector2(dir.x * flip, dir.y)
		var base_inner := Vector2(head_cx + flip * head_rx * 0.40, head_cy - head_ry * 0.92)
		var base_outer := Vector2(head_cx + flip * head_rx * 0.96, head_cy - head_ry * 0.30)
		var mid: Vector2 = (base_inner + base_outer) * 0.5
		var tip: Vector2 = mid + d * length
		_tri(img, base_inner, base_outer, tip, pal["mid"])
		_tri(img, base_inner.lerp(base_outer, 0.24), base_inner.lerp(base_outer, 0.76),
			mid.lerp(tip, 0.74), pal["deep"])
		var glow_p: Vector2 = mid + d * (length * 0.20)
		_ellipse(img, glow_p.x, glow_p.y, 2.3, 1.9, pal["fire_rim"])
		_ellipse(img, glow_p.x, glow_p.y + 0.4, 1.3, 1.0, pal["blush"])
		_line(img, base_inner.lerp(tip, 0.10), tip.lerp(base_inner, 0.16), pal["light"], 1.0)


## Patas de tras: so' as pontas aparecem atras do corpo, sempre no chao.
static func _draw_hind_feet(img: Image, body_cx: float, lift: float, pal: Dictionary) -> void:
	var feet_lift: float = maxf(0.0, lift - 2.0) * 0.75
	for side in 2:
		var flip: float = -1.0 if side == 0 else 1.0
		var px: float = body_cx + flip * 26.0
		var py: float = float(BASELINE_ROW - 3) - feet_lift
		_ellipse(img, px, py, 5.8, 4.0, pal["dark"])
		_ellipse(img, px - 0.4, py - 0.9, 4.9, 3.0, pal["mid"])
		_ellipse(img, px - 1.4, py - 1.8, 3.0, 1.5, pal["light"])


## Tronco arredondado com barriga/peito creme e luz vinda de cima-esquerda.
static func _draw_torso(img: Image, cx: float, cy: float, rx: float, ry: float, pal: Dictionary) -> void:
	var clip := _mask_ellipse(cx, cy, rx, ry)
	_paint_in(img, clip, pal["mid"])
	_paint_except(img, clip, _mask_ellipse(cx + 2.6, cy + 3.2, rx - 3.4, ry - 3.6), pal["light"])
	_paint_except(img, clip, _mask_ellipse(cx - 1.8, cy - 3.4, rx - 3.0, ry - 3.4), pal["dark"])
	var belly_ry: float = maxf(2.0, ry * 0.64)
	var belly_cy: float = cy + ry * 0.30
	_ellipse_in(img, clip, cx, belly_cy, rx * 0.52, belly_ry, pal["cream_sh"])
	_ellipse_in(img, clip, cx, belly_cy - ry * 0.10, rx * 0.44, belly_ry - ry * 0.10, pal["cream"])
	_ellipse_in(img, clip, cx - rx * 0.10, belly_cy - ry * 0.24, rx * 0.22, belly_ry * 0.34, pal["hot"])


## Patas da frente: duas almofadas com dois cortes de dedo.
static func _draw_front_paws(img: Image, body_cx: float, lift: float, pal: Dictionary) -> void:
	var feet_lift: float = maxf(0.0, lift - 2.0) * 0.75
	for side in 2:
		var flip: float = -1.0 if side == 0 else 1.0
		var px: float = body_cx + flip * 12.0
		var py: float = float(BASELINE_ROW - 4) - feet_lift
		_ellipse(img, px, py, 8.6, 4.8, pal["dark"])
		_ellipse(img, px - 0.4, py - 1.1, 7.4, 3.5, pal["mid"])
		_ellipse(img, px - 1.6, py - 2.1, 4.6, 1.8, pal["light"])
		_rect(img, int(px) - 3, int(py) + 1, 1, 3, pal["deep"])
		_rect(img, int(px) + 2, int(py) + 1, 1, 3, pal["deep"])


## Cabeca: elipse com luz/sombra, luz quente da crista batendo no topo e brilho.
static func _draw_head(img: Image, cx: float, cy: float, rx: float, ry: float, pal: Dictionary) -> void:
	var clip := _mask_ellipse(cx, cy, rx, ry)
	_paint_in(img, clip, pal["mid"])
	_paint_except(img, clip, _mask_ellipse(cx + 2.8, cy + 3.6, rx - 3.6, ry - 3.6), pal["light"])
	_paint_except(img, clip, _mask_ellipse(cx - 1.6, cy - 3.8, rx - 3.2, ry - 3.6), pal["dark"])
	# luz quente da crista no topo da cabeca
	_ellipse_in(img, clip, cx, cy - ry * 0.84, rx * 0.40, ry * 0.15, pal["glow"])
	# brilho superior-esquerdo
	_ellipse_in(img, clip, cx - rx * 0.44, cy - ry * 0.44, rx * 0.22, ry * 0.13, pal["glow"])


## Focinho, nariz, olhos e boca. `eyes` e `mouth` vem da pose.
static func _draw_face(img: Image, cx: float, cy: float, eyes: String, mouth: String, pal: Dictionary) -> void:
	var muz_cy: float = cy + 12.5
	_ellipse(img, cx, muz_cy, 10.6, 8.6, pal["cream_sh"])
	_ellipse(img, cx, muz_cy - 1.0, 9.8, 7.4, pal["cream"])
	_ellipse(img, cx - 3.2, muz_cy - 3.2, 4.2, 2.8, pal["hot"])
	# nariz
	_ellipse(img, cx, cy + 8.6, 2.7, 2.1, pal["eye"])
	_ellipse(img, cx - 0.9, cy + 7.8, 1.0, 0.8, pal["fire_hot"])
	for side in 2:
		var flip: float = -1.0 if side == 0 else 1.0
		_draw_eye(img, cx + flip * 12.0, cy + 2.0, flip, eyes, pal)
	_draw_mouth(img, cx, cy, mouth, pal)


static func _draw_eye(img: Image, ex: float, ey: float, flip: float, eyes: String, pal: Dictionary) -> void:
	match eyes:
		"shut":
			_line(img, Vector2(ex - flip * 4.0, ey - 3.2), Vector2(ex + flip * 1.2, ey), pal["eye"], 1.6)
			_line(img, Vector2(ex - flip * 4.0, ey + 3.2), Vector2(ex + flip * 1.2, ey), pal["eye"], 1.6)
		"closed":
			_arc(img, ex, ey + 1.2, 4.6, 3.4, 200.0, 340.0, pal["eye"], 1.8)
		"x":
			_line(img, Vector2(ex - 4.2, ey - 4.2), Vector2(ex + 4.2, ey + 4.2), pal["eye"], 1.8)
			_line(img, Vector2(ex + 4.2, ey - 4.2), Vector2(ex - 4.2, ey + 4.2), pal["eye"], 1.8)
		_:
			_ellipse(img, ex, ey, 4.7, 6.0, pal["eye"])
			_ellipse(img, ex, ey + 2.2, 3.0, 2.7, pal["fire_rim"])
			_ellipse(img, ex, ey + 2.8, 1.7, 1.5, pal["glow"])
			_rect(img, int(ex - 2.6), int(ey - 4.2), 2, 2, pal["hot"])
			if eyes == "sparkle":
				_rect(img, int(ex + 1.4), int(ey - 0.6), 2, 2, pal["cream"])
			elif eyes == "angry":
				# piscada franzida: cobre o canto interno de cima
				_tri(img, Vector2(ex - flip * 6.4, ey - 7.4), Vector2(ex + flip * 6.4, ey - 4.2),
					Vector2(ex - flip * 6.4, ey - 0.2), pal["dark"])
				_line(img, Vector2(ex - flip * 6.4, ey - 0.2), Vector2(ex + flip * 5.4, ey - 4.0), pal["deep"], 1.4)
			elif eyes == "sad":
				_tri(img, Vector2(ex + flip * 6.4, ey - 7.6), Vector2(ex + flip * 6.6, ey - 0.6),
					Vector2(ex - flip * 4.6, ey - 5.2), pal["dark"])
				_line(img, Vector2(ex - flip * 4.6, ey - 5.2), Vector2(ex + flip * 6.4, ey - 0.8), pal["deep"], 1.4)


static func _draw_mouth(img: Image, cx: float, cy: float, mouth: String, pal: Dictionary) -> void:
	var my: float = cy + 13.4
	match mouth:
		"open", "roar":
			var wide: float = 5.2 if mouth == "open" else 6.8
			var tall: float = 4.4 if mouth == "open" else 5.8
			_ellipse(img, cx, my + 1.8, wide, tall, pal["mouth"])
			_ellipse(img, cx, my + 0.8, wide - 2.6, tall - 2.4, pal["ember"])
			_ellipse(img, cx, my + tall - 1.2, wide - 2.2, tall * 0.42, pal["tongue"])
			_rect(img, int(cx - wide) + 1, int(my + 1.8 - tall), 2, 3, pal["hot"])
			_rect(img, int(cx + wide) - 2, int(my + 1.8 - tall), 2, 3, pal["hot"])
		"grit":
			_rect(img, int(cx) - 6, int(my) - 1, 12, 5, pal["deep"])
			_rect(img, int(cx) - 5, int(my), 10, 3, pal["hot"])
			for i in 3:
				_plot(img, int(cx) - 4 + i * 3 + 1, int(my), pal["deep"])
				_plot(img, int(cx) - 4 + i * 3 + 1, int(my) + 1, pal["deep"])
				_plot(img, int(cx) - 4 + i * 3 + 1, int(my) + 2, pal["deep"])
		"o":
			_ellipse(img, cx, my + 1.6, 2.8, 2.6, pal["mouth"])
			_ellipse(img, cx, my + 2.4, 1.5, 1.2, pal["tongue"])
		"flat":
			_rect(img, int(cx) - 3, int(my) + 1, 6, 2, pal["deep"])
		_:
			# sorriso "w": duas curvas saindo do centro
			_arc(img, cx - 3.0, my - 0.6, 3.0, 2.8, 0.0, 175.0, pal["deep"], 1.2)
			_arc(img, cx + 3.0, my - 0.6, 3.0, 2.8, 5.0, 180.0, pal["deep"], 1.2)
			_plot(img, int(cx), int(my) - 2, pal["deep"])
			_plot(img, int(cx), int(my) - 1, pal["deep"])


# ------------------------------------------------------------ quadro inteiro

## Monta um quadro: fogo no chao -> cauda -> orelhas -> crista -> patas -> corpo
## -> cabeca -> rosto -> explosao/fagulhas/brasas -> contorno.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("heat", "")))
	var img := _new_frame()
	var lean: float = _f(pose, "lean", 0.0)
	var lift: float = _f(pose, "lift", 0.0)
	var squash: float = _f(pose, "squash", 0.0)
	var collapse: float = _f(pose, "collapse", 0.0)
	var ear: float = _f(pose, "ear", 0.0)
	var flame: float = _f(pose, "flame", 1.0)
	var crest: float = _f(pose, "crest", 0.0)
	var tail: float = _f(pose, "tail", 0.0)
	var tail_tuck: float = _f(pose, "tail_tuck", 0.0)
	var aura: float = _f(pose, "aura", 0.0)
	var burst: float = _f(pose, "burst", 0.0)
	var smoke: float = _f(pose, "smoke", 0.0)
	var head_dx: float = _f(pose, "head_dx", 0.0)
	var head_dy: float = _f(pose, "head_dy", 0.0)
	var hide_body: bool = bool(pose.get("hide_body", false))
	var eyes: String = String(pose.get("eyes", "open"))
	var mouth: String = String(pose.get("mouth", "smile"))
	var sparks: int = int(pose.get("sparks", 0))

	# Geometria: tudo sai do centro do corpo/cabeca. `squash` achata ou estica;
	# `collapse` (derrota) desmonta o corpo no chao, com a cabeca descendo.
	var body_rx: float = 21.0 + 2.0 * squash + 3.5 * collapse
	var body_ry: float = 17.0 - 3.5 * squash - 6.0 * collapse
	var body_cx: float = float(CENTER_X) + lean
	var body_cy: float = float(BASELINE_ROW - 1) - body_ry - lift
	var head_rx: float = 25.0 + 1.5 * squash + 2.0 * collapse
	var head_ry: float = 22.0 - 1.5 * squash - 4.0 * collapse
	var head_cx: float = float(CENTER_X) + lean + head_dx - 7.0 * collapse
	var head_cy: float = 39.0 + lift + head_dy + 30.0 * collapse

	if aura > 0.01:
		_ground_flames(img, body_cx, aura, seed_value, pal)
	if burst > 0.01:
		_draw_burst(img, body_cx, burst, seed_value, pal)
	if not hide_body:
		_draw_tail(img, body_cx, body_cy, body_rx, body_ry, tail, tail_tuck, flame, pal)
		_draw_ears(img, head_cx, head_cy, head_rx, head_ry, ear, pal)
		_draw_crest(img, head_cx, head_cy, head_ry, crest, flame, pal)
		_draw_hind_feet(img, body_cx, lift, pal)
		_draw_torso(img, body_cx, body_cy, body_rx, body_ry, pal)
		_draw_front_paws(img, body_cx, lift, pal)
		_draw_head(img, head_cx, head_cy, head_rx, head_ry, pal)
		_draw_face(img, head_cx, head_cy, eyes, mouth, pal)
	if smoke > 0.01:
		_draw_embers(img, head_cx, head_cy - head_ry, smoke, pal)
	if sparks > 0:
		_draw_sparks(img, sparks, seed_value, pal)
	_add_outline(img, pal["outline"])
	return img
