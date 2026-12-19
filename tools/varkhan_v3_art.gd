extends RefCounted
## Varkhan V3 (piloto do estilo "cozy + criatura de colecao"): 64x64 nativo.
##
## Por que 64x64: a batalha mostra as criaturas V2 (96x96) com escala 0.6667,
## e o filtro nearest descarta 1 de cada 3 linhas/colunas de pixel - contorno,
## olhos e boca ficam serrilhados (contraria PX-09). Desenhado no tamanho em que
## aparece (escala 1.0), cada pixel planejado chega inteiro a tela.
##
## Linguagem visual (alinhada ao protagonista, tools/player_art.gd):
## - silhueta de 3 massas legiveis: cabeca grande (~45% da altura), corpo
##   sentado em pera e cauda em gancho com chama na ponta;
## - 3 tons por material (escuro / base / claro) + 1 tom "deep" so' para linha
##   de separacao entre partes do mesmo material; luz de cima-esquerda (PX-05);
## - contorno externo INK_DARK (o mesmo do protagonista, PX-03); a chama leva
##   contorno no deep do pelo para nao ficar "recortada";
## - rosto do protagonista: olho escuro com brilho no alto-esquerda, bochecha
##   FLOWER_PINK, creme sombreado com a pele dele (C_SKIN/C_SKIN_SHADE) e marrom
##   das patas/pontas das orelhas igual ao cabelo dele (C_HAIR/C_HAIR_DARK).
## Nenhuma cor nova: as cores do Varkhan vem de VarkhanArt.PAL (ja' auditadas
## na V2) e as demais sao tokens de scripts/art/palette.gd.
##
## As poses (lean, lift, squash, olhos, boca, chamas...) sao as mesmas do
## Varkhan V2 aprovado (VarkhanArt.POSES), convertidas de 96 para 64 px.
## Deterministico: sem RNG, sem antialias, alpha 0 ou 1 (PX-02).

const Palette := preload("res://scripts/art/palette.gd")
const VarkhanArt := preload("res://tools/varkhan_art.gd")

const SIZE := 64
const N := SIZE * SIZE
const CX := 31.5                     # eixo de simetria (pixels 31 e 32)
const GROUND := 58                   # ultima linha das patas
const PX := 2.0 / 3.0                # 96 -> 64
const SHEET_COLUMNS := 8
const ANIMATIONS: Array[Dictionary] = VarkhanArt.ANIMATIONS
const POSES: Array = VarkhanArt.POSES

## Grupos de material: linha de separacao so' entre partes do mesmo grupo.
const G_FUR := 0
const G_CREAM := 1
const G_BROWN := 2
const G_FLAME := 3
const G_EAR := 4

# Tons de uma rampa.
const T_DEEP := 0
const T_DARK := 1
const T_MID := 2
const T_LIGHT := 3
const T_HI := 4


# ------------------------------------------------------------------ paleta

static func _base_ramps() -> Dictionary:
	var P: Dictionary = VarkhanArt.PAL
	return {
		"fur": [P["deep"], P["dark"], P["mid"], P["light"], P["glow"]],
		"cream": [Palette.C_SKIN_SHADE, Palette.C_SKIN, P["cream"], P["hot"], P["hot"]],
		"brown": [Palette.C_BOOT_DARK, Palette.C_HAIR_DARK, Palette.C_HAIR, Palette.TRUNK_LIGHT, Palette.WOOD_LIGHT],
		"ear": [P["dark"], P["tongue"], P["blush"], P["blush"], P["blush"]],
		"flame": [P["deep"], P["fire_mid"], P["fire_hot"], P["cream"], P["hot"]],
		"outline": Palette.INK_DARK,
		"flame_outline": P["deep"],
		"eye": P["eye"],
		"eye_hi": P["hot"],
		"eye_low": P["fire_rim"],
		"nose": Palette.INK_DARK,
		"mouth_line": P["deep"],
		"mouth": P["mouth"],
		"tongue": P["tongue"],
		"tooth": P["hot"],
		"blush": Palette.FLOWER_PINK,
		"smoke": [Palette.ROCK_DARK, Palette.ROCK_MID, Palette.ROCK_LIGHT],
	}


## Flash de impacto: `half` sobe cada rampa um tom; `full` deixa tudo claro.
static func _ramps(heat: String) -> Dictionary:
	var r: Dictionary = _base_ramps()
	if heat == "":
		return r
	var P: Dictionary = VarkhanArt.PAL
	if heat == "half":
		for key in ["fur", "cream", "brown", "flame"]:
			var ramp: Array = r[key]
			r[key] = [ramp[1], ramp[2], ramp[3], ramp[4], ramp[4]]
		r["eye_low"] = P["fire_hot"]
		return r
	# full
	r["fur"] = [P["glow"], P["fire_hot"], P["cream"], P["hot"], P["hot"]]
	r["cream"] = [P["cream"], P["hot"], P["hot"], P["hot"], P["hot"]]
	r["brown"] = [P["light"], P["glow"], P["fire_hot"], P["cream"], P["hot"]]
	r["ear"] = [P["glow"], P["cream"], P["hot"], P["hot"], P["hot"]]
	r["flame"] = [P["glow"], P["fire_hot"], P["cream"], P["hot"], P["hot"]]
	r["outline"] = P["fire_mid"]
	r["flame_outline"] = P["fire_mid"]
	r["eye"] = P["dark"]
	r["eye_low"] = P["light"]
	r["nose"] = P["dark"]
	r["mouth_line"] = P["light"]
	r["mouth"] = P["light"]
	r["tongue"] = P["glow"]
	r["blush"] = P["blush"]
	return r


# --------------------------------------------------------------- consulta

static func frame_count(index: int) -> int:
	return int((ANIMATIONS[clampi(index, 0, ANIMATIONS.size() - 1)] as Dictionary)["frames"])


static func frame(index: int, frame_index: int) -> Image:
	var poses: Array = POSES[clampi(index, 0, POSES.size() - 1)]
	var pose: Dictionary = poses[clampi(frame_index, 0, poses.size() - 1)]
	return draw_pose(pose, index * 100 + frame_index)


static func sheet() -> Image:
	var out := Image.create_empty(SIZE * SHEET_COLUMNS, SIZE * ANIMATIONS.size(), false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for a in ANIMATIONS.size():
		for f in frame_count(a):
			out.blit_rect(frame(a, f), Rect2i(0, 0, SIZE, SIZE), Vector2i(f * SIZE, a * SIZE))
	return out


static func strip(index: int) -> Image:
	var count: int = frame_count(index)
	var out := Image.create_empty(SIZE * count, SIZE, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for f in count:
		out.blit_rect(frame(index, f), Rect2i(0, 0, SIZE, SIZE), Vector2i(f * SIZE, 0))
	return out


# ------------------------------------------------------------------ mascaras

static func _m() -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(N)
	return m


static func _in(m: PackedByteArray, x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= SIZE or y >= SIZE:
		return false
	return m[y * SIZE + x] != 0


static func _mset(m: PackedByteArray, x: int, y: int) -> void:
	if x < 0 or y < 0 or x >= SIZE or y >= SIZE:
		return
	m[y * SIZE + x] = 1


static func _ellipse(m: PackedByteArray, cx: float, cy: float, rx: float, ry: float) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	for y in range(int(floor(cy - ry)) - 1, int(ceil(cy + ry)) + 2):
		for x in range(int(floor(cx - rx)) - 1, int(ceil(cx + rx)) + 2):
			var dx: float = (float(x) + 0.5 - (cx + 0.5)) / rx
			var dy: float = (float(y) + 0.5 - (cy + 0.5)) / ry
			if dx * dx + dy * dy <= 1.0:
				_mset(m, x, y)


static func _rect(m: PackedByteArray, x0: int, y0: int, x1: int, y1: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			_mset(m, x, y)


## Poligono simples (par-impar por varredura no centro do pixel).
static func _poly(m: PackedByteArray, pts: Array) -> void:
	var min_y: float = 1e9
	var max_y: float = -1e9
	for p: Vector2 in pts:
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	for y in range(int(floor(min_y)), int(ceil(max_y)) + 1):
		var sy: float = float(y) + 0.5
		var xs: Array[float] = []
		for i in pts.size():
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[(i + 1) % pts.size()]
			if (a.y <= sy and b.y > sy) or (b.y <= sy and a.y > sy):
				xs.append(a.x + (sy - a.y) / (b.y - a.y) * (b.x - a.x))
		xs.sort()
		var i2 := 0
		while i2 + 1 < xs.size():
			for x in range(int(ceil(xs[i2] - 0.5)), int(floor(xs[i2 + 1] - 0.5)) + 1):
				_mset(m, x, y)
			i2 += 2


static func _bez(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	return p0.lerp(p1, t).lerp(p1.lerp(p2, t), t)


## Tubo ao longo de uma bezier quadratica (espessura w0 -> w1).
static func _tube(m: PackedByteArray, p0: Vector2, p1: Vector2, p2: Vector2, w0: float, w1: float,
		t0: float = 0.0, t1: float = 1.0) -> void:
	var steps := 40
	for i in steps + 1:
		var t: float = lerpf(t0, t1, float(i) / float(steps))
		var p: Vector2 = _bez(p0, p1, p2, t)
		var r: float = lerpf(w0, w1, t) * 0.5
		_ellipse(m, p.x - 0.5, p.y - 0.5, r, r)


## Lingua de fogo: base redonda em (cx, base_y), ponta em base_y - h.
static func _tongue(m: PackedByteArray, cx: float, base_y: float, half_w: float, h: float, sway: float) -> void:
	if h <= 0.5 or half_w <= 0.3:
		return
	var top: int = int(floor(base_y - h))
	var bottom: int = int(ceil(base_y + half_w * 0.6))
	for y in range(top, bottom + 1):
		var t: float = (base_y - (float(y) + 0.5)) / h      # 0 na base, 1 na ponta
		var w: float
		if t < 0.0:
			var u: float = -t * h / maxf(0.5, half_w * 0.6)
			if u >= 1.0:
				continue
			w = half_w * sqrt(1.0 - u * u)
		elif t < 0.3:
			w = half_w
		else:
			w = half_w * pow(maxf(0.0, 1.0 - (t - 0.3) / 0.7), 1.1)
		if w < 0.35:
			continue
		var c: float = cx + sway * maxf(0.0, t) * maxf(0.0, t) * h * 0.35
		for x in range(int(ceil(c - w - 0.5)), int(floor(c + w - 0.5)) + 1):
			_mset(m, x, y)


static func _union(a: PackedByteArray, b: PackedByteArray) -> PackedByteArray:
	var out: PackedByteArray = a.duplicate()
	for i in N:
		if b[i] != 0:
			out[i] = 1
	return out


static func _intersect(a: PackedByteArray, b: PackedByteArray) -> PackedByteArray:
	var out := _m()
	for i in N:
		if a[i] != 0 and b[i] != 0:
			out[i] = 1
	return out


static func _mirror_pts(pts: Array) -> Array:
	var out: Array = []
	for p: Vector2 in pts:
		out.append(Vector2(2.0 * CX + 1.0 - p.x, p.y))
	return out


# ------------------------------------------------------------- sombreamento

## Tom por pixel (luz de cima-esquerda). Ate' `dw` px da borda de baixo/direita
## = escuro; ate' `lw` px da borda de cima/esquerda = claro; resto = base.
static func _shade(m: PackedByteArray, lw: int, dw: int) -> PackedInt32Array:
	var tones := PackedInt32Array()
	tones.resize(N)
	tones.fill(-1)
	for y in SIZE:
		for x in SIZE:
			if not _in(m, x, y):
				continue
			var kd: int = 99
			for s in range(1, dw + 1):
				if not _in(m, x + s, y + s) or not _in(m, x + s, y):
					kd = s
					break
			var kl: int = 99
			for s in range(1, lw + 1):
				if not _in(m, x - s, y - s) or not _in(m, x, y - s):
					kl = s
					break
			var tone: int = T_MID
			if kd <= dw and kd < kl:
				tone = T_DARK
			elif kl <= lw:
				tone = T_LIGHT
			tones[y * SIZE + x] = tone
	# PX-07: tira pixel orfao (tom diferente de 4 vizinhos iguais entre si).
	var cleaned: PackedInt32Array = tones.duplicate()
	for y in range(1, SIZE - 1):
		for x in range(1, SIZE - 1):
			var i: int = y * SIZE + x
			if tones[i] < 0:
				continue
			var n0: int = tones[i - 1]
			if n0 >= 0 and n0 != tones[i] and n0 == tones[i + 1] and n0 == tones[i - SIZE] and n0 == tones[i + SIZE]:
				cleaned[i] = n0
	return cleaned


# --------------------------------------------------------------- composicao

class Canvas:
	var color: Image
	var part: PackedInt32Array        # indice da parte por pixel (-1 vazio)
	var groups: Array[int] = []
	var deeps: Array[Color] = []

	func _init() -> void:
		color = Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
		color.fill(Color(0, 0, 0, 0))
		part = PackedInt32Array()
		part.resize(64 * 64)
		part.fill(-1)


## Pinta uma parte sombreada. `subs` = [[mascara, rampa], ...] troca a rampa
## dentro de cada submascara, sem criar borda falsa no sombreamento.
static func _paint(cv: Canvas, m: PackedByteArray, ramp: Array, group: int, lw: int, dw: int,
		subs: Array = [], separate: bool = true) -> void:
	var tones: PackedInt32Array = _shade(m, lw, dw)
	var idx: int = cv.groups.size()
	cv.groups.append(group)
	cv.deeps.append(ramp[T_DEEP])
	# Linha de separacao: pixels de parte anterior do mesmo grupo que encostam
	# nesta parte viram o deep da parte de tras.
	if separate:
		var lines: Array[Vector2i] = []
		for y in SIZE:
			for x in SIZE:
				var i: int = y * SIZE + x
				if m[i] != 0 or cv.part[i] < 0:
					continue
				var back: int = cv.part[i]
				if cv.groups[back] != group:
					continue
				for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if _in(m, x + o.x, y + o.y):
						lines.append(Vector2i(x, y))
						break
		for p in lines:
			cv.color.set_pixel(p.x, p.y, cv.deeps[cv.part[p.y * SIZE + p.x]])
	for y in SIZE:
		for x in SIZE:
			var i: int = y * SIZE + x
			if m[i] == 0:
				continue
			var r: Array = ramp
			for sub: Array in subs:
				if (sub[0] as PackedByteArray)[i] != 0:
					r = sub[1]
			cv.color.set_pixel(x, y, r[tones[i]])
			cv.part[i] = idx


## Chama em 3 camadas concentricas (borda, meio, nucleo) + linha externa.
static func _paint_flame(cv: Canvas, cx: float, base_y: float, half_w: float, h: float, sway: float,
		ramp: Array, seed_value: int, sides: bool = true) -> void:
	var layers: Array = [[1.0, 1.0, T_DARK], [0.62, 0.66, T_MID], [0.3, 0.34, T_LIGHT]]
	var outer := _m()
	var idx: int = cv.groups.size()
	cv.groups.append(G_FLAME)
	cv.deeps.append(ramp[T_DEEP])
	var jitter: float = float(_hash(seed_value, 7) % 5) * 0.25 - 0.5
	for li in layers.size():
		var L: Array = layers[li]
		var mm := _m()
		_tongue(mm, cx, base_y, half_w * L[0], h * L[1], sway)
		if sides and li == 0:
			_tongue(mm, cx - half_w * 0.75, base_y + 0.5, half_w * 0.55, h * (0.55 + jitter * 0.2), sway - 0.6)
			_tongue(mm, cx + half_w * 0.75, base_y + 0.5, half_w * 0.55, h * (0.62 - jitter * 0.2), sway + 0.6)
		if li == 0:
			outer = mm
		for i in N:
			if mm[i] != 0:
				cv.color.set_pixel(i % SIZE, i / SIZE, ramp[L[2]])
				cv.part[i] = idx


static func _add_outline(cv: Canvas, ink: Color, flame_ink: Color) -> void:
	var paint: Array = []
	for y in SIZE:
		for x in SIZE:
			if cv.part[y * SIZE + x] >= 0:
				continue
			var any := false
			var only_flame := true
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + o.x
				var ny: int = y + o.y
				if nx < 0 or ny < 0 or nx >= SIZE or ny >= SIZE:
					continue
				var p: int = cv.part[ny * SIZE + nx]
				if p >= 0:
					any = true
					if cv.groups[p] != G_FLAME:
						only_flame = false
			if any:
				paint.append([x, y, flame_ink if only_flame else ink])
	for e: Array in paint:
		cv.color.set_pixel(e[0], e[1], e[2])


static func _px(cv: Canvas, x: int, y: int, c: Color) -> void:
	if x < 0 or y < 0 or x >= SIZE or y >= SIZE:
		return
	cv.color.set_pixel(x, y, c)


## Molde de texto: cada letra vira uma cor de `keys`; "." = nada.
static func _stamp(cv: Canvas, x0: int, y0: int, rows: Array, keys: Dictionary) -> void:
	for j in rows.size():
		var line: String = rows[j]
		for i in line.length():
			var k: String = line[i]
			if k == "." or not keys.has(k):
				continue
			_px(cv, x0 + i, y0 + j, keys[k])


static func _hash(a: int, b: int) -> int:
	var v: int = a * 374761393 + b * 668265263
	v = (v ^ (v >> 13)) * 1274126177
	v = v ^ (v >> 16)
	return absi(v)


# ----------------------------------------------------------------- rosto

const EYES := {
	"open": [".EE.", "EWEE", "EWEE", "EEEE", "ELLE", ".EE."],
	"sparkle": [".EE.", "EWWE", "EWEE", "EEEE", "ELLW", ".EE."],
	"angry": ["....", "EWEE", "EEEE", "EEEE", "ELLE", ".EE."],
	"shut": ["E...", ".EE.", "..EE", ".EE.", "E..."],
	"closed": ["....", "....", ".EE.", "E..E", "...."],
	"sad": ["....", "....", "E..E", ".EE.", "...."],
	"x": ["....", "E..E", ".EE.", ".EE.", "E..E"],
}

const MOUTHS := {
	"smile": ["...NN...", "..M..M..", "...MM..."],
	"open": ["...NN...", "..MMMM..", "..MOTM..", "...MM..."],
	"roar": ["...NN...", ".MMMMMM.", ".MWOOWM.", ".MOTTOM.", "..MMMM.."],
	"grit": ["...NN...", ".MMMMMM.", ".MWWWWM.", "..MMMM.."],
	"o": ["...NN...", "...MM...", "..MOOM..", "...MM..."],
	"flat": ["...NN...", "........", "..MMMM.."],
}


static func _mirror_rows(rows: Array) -> Array:
	var out: Array = []
	for line: String in rows:
		out.append(line.reverse())
	return out


static func _draw_face(cv: Canvas, r: Dictionary, hx: float, hy: float, eyes: String, mouth: String) -> void:
	var ex: int = int(round(hx - 31.5))
	var ey: int = int(round(hy - 25.0))
	var keys := {"E": r["eye"], "W": r["eye_hi"], "L": r["eye_low"]}
	var shape: Array = EYES.get(eyes, EYES["open"])
	var left: Array = shape
	var right: Array = shape
	# Expressoes sem brilho sao simetricas; o brilho fica sempre no alto-esquerda.
	if eyes in ["shut", "closed", "sad", "x"]:
		right = _mirror_rows(shape)
	_stamp(cv, 23 + ex, 20 + ey, left, keys)
	_stamp(cv, 37 + ex, 20 + ey, right, keys)
	if eyes == "angry":
		var brow: Color = r["fur"][T_DEEP]
		_stamp(cv, 22 + ex, 19 + ey, ["BB....", "..BBB."], {"B": brow})
		_stamp(cv, 36 + ex, 19 + ey, ["....BB", ".BBB.."], {"B": brow})
	elif eyes == "sad":
		var brow2: Color = r["fur"][T_DEEP]
		_stamp(cv, 23 + ex, 20 + ey, ["..BB", "BB.."], {"B": brow2})
		_stamp(cv, 37 + ex, 20 + ey, ["BB..", "..BB"], {"B": brow2})
	# Bochechas do protagonista (FLOWER_PINK), so' quando o rosto nao esta' em dor.
	if eyes in ["open", "sparkle", "closed"]:
		_stamp(cv, 19 + ex, 28 + ey, ["PPP", ".PP"], {"P": r["blush"]})
		_stamp(cv, 42 + ex, 28 + ey, ["PPP", "PP."], {"P": r["blush"]})
	var mk := {"N": r["nose"], "M": r["mouth_line"], "O": r["mouth"], "T": r["tongue"], "W": r["tooth"]}
	_stamp(cv, 28 + ex, 28 + ey, MOUTHS.get(mouth, MOUTHS["smile"]), mk)


# ------------------------------------------------------------------ desenho

static func draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var r: Dictionary = _ramps(String(pose.get("heat", "")))
	var cv := Canvas.new()
	var lean: float = float(pose.get("lean", 0.0)) * PX
	var lift: float = float(pose.get("lift", 0.0)) * PX
	var squash: float = float(pose.get("squash", 0.0))
	var collapse: float = float(pose.get("collapse", 0.0))
	var ear: float = float(pose.get("ear", 0.0))
	var crest: float = float(pose.get("crest", 0.0))
	var flame: float = float(pose.get("flame", 1.0))
	var tail: float = float(pose.get("tail", 0.0))
	var tuck: float = float(pose.get("tail_tuck", 0.0))
	var aura: float = float(pose.get("aura", 0.0))
	var burst: float = float(pose.get("burst", 0.0))
	var eyes: String = String(pose.get("eyes", "open"))
	var mouth: String = String(pose.get("mouth", "smile"))
	var hide_body: bool = bool(pose.get("hide_body", false))

	if not hide_body:
		_draw_body(cv, r, lean, lift, squash, collapse, ear, crest, flame, tail, tuck, eyes, mouth, seed_value)
	if aura > 0.0:
		for side: float in [-1.0, 1.0]:
			var ax: float = CX + side * (17.0 + aura * 2.0)
			_paint_flame(cv, ax, float(GROUND) - 1.0, 2.5 + aura * 1.5, 5.0 + aura * 6.0,
					side * 0.4, r["flame"], seed_value + int(side * 3.0), false)
	if burst > 0.0:
		_paint_flame(cv, CX, float(GROUND) - 3.0, 9.0 * burst, 26.0 * burst, 0.0, r["flame"], seed_value)
	_add_outline(cv, r["outline"], r["flame_outline"])
	_draw_sparks(cv, r, int(pose.get("sparks", 0)), seed_value, lean)
	_draw_smoke(cv, r, float(pose.get("smoke", 0.0)), seed_value)
	return cv.color


static func _draw_body(cv: Canvas, r: Dictionary, lean: float, lift: float, squash: float, collapse: float,
		ear: float, crest: float, flame: float, tail: float, tuck: float, eyes: String, mouth: String,
		seed_value: int) -> void:
	var c: float = clampf(collapse, 0.0, 1.0)
	var bx: float = CX + lean
	var g: float = float(GROUND) - lift
	# Corpo sentado: base sempre no chao (g); squash achata e alarga.
	var b_rx: float = 11.0 * (1.0 + 0.10 * squash + 0.30 * c)
	var b_ry: float = 10.5 * (1.0 - 0.10 * squash - 0.45 * c)
	var b_cy: float = g - 0.5 - b_ry
	# Cabeca: desce com o squash e com o colapso; inclina para a esquerda.
	var hx: float = bx + lean * 0.35 - c * 3.0
	var hy: float = 25.0 - lift + squash * 2.0 + c * 17.0
	var ear_droop: float = clampf(-ear, 0.0, 1.0) * 0.8 + c * 0.3
	var ear_perk: float = clampf(ear, 0.0, 1.0)

	# -- cauda (atras de tudo) --------------------------------------------
	var sway: float = tail * 2.5
	var t0 := Vector2(bx + 6.0, g - 6.0)
	var t1 := Vector2(bx + 24.0 - tuck * 8.0 + sway, g - 7.0 + c * 4.0)
	var t2 := Vector2(bx + 23.0 - tuck * 6.0 + sway * 1.6, g - 25.0 + absf(tail) * 1.5 + c * 17.0 + tuck * 4.0)
	var tail_m := _m()
	_tube(tail_m, t0, t1, t2, 7.0, 5.0)
	var tip_m := _m()
	_tube(tip_m, t0, t1, t2, 7.0, 5.0, 0.84, 1.0)
	tip_m = _intersect(tip_m, tail_m)
	_paint(cv, tail_m, r["fur"], G_FUR, 1, 2, [[tip_m, r["cream"]]])
	# chama da cauda: antes do corpo e da cabeca, que ficam sempre na frente
	var tf: float = 12.0 * flame * (1.0 - 0.6 * c)
	_paint_flame(cv, t2.x - 0.5, t2.y - 1.0, 4.4 * (1.0 - 0.3 * c), tf, tail * 0.6, r["flame"], seed_value + 11)

	# -- patas de tras + coxas --------------------------------------------
	var hind_l := _m()
	var hind_r := _m()
	_ellipse(hind_l, bx - 13.0 - c * 2.0, g - 1.5, 4.5 + c, 2.0)
	_ellipse(hind_r, bx + 13.0 + c * 2.0, g - 1.5, 4.5 + c, 2.0)
	_paint(cv, hind_l, r["brown"], G_BROWN, 1, 1)
	_paint(cv, hind_r, r["brown"], G_BROWN, 1, 1)
	var haunch_l := _m()
	var haunch_r := _m()
	var hr_y: float = 5.5 * (1.0 - 0.4 * c)
	_ellipse(haunch_l, bx - 10.0 - c * 2.0, g - 1.5 - hr_y, 6.0, hr_y)
	_ellipse(haunch_r, bx + 10.0 + c * 2.0, g - 1.5 - hr_y, 6.0, hr_y)
	_paint(cv, haunch_l, r["fur"], G_FUR, 1, 2)
	_paint(cv, haunch_r, r["fur"], G_FUR, 1, 2)

	# -- corpo + barriga ----------------------------------------------------
	var body := _m()
	_ellipse(body, bx, b_cy, b_rx, b_ry)
	var belly := _m()
	_ellipse(belly, bx, b_cy + 2.5, b_rx * 0.58, b_ry * 0.72)
	# Tufo do peito: tres pontas creme subindo para o pescoco.
	var tuft_y: float = b_cy - b_ry * 0.45
	for k in 3:
		var tx: float = bx - 3.5 + float(k) * 3.5
		_poly(belly, [Vector2(tx - 2.2, tuft_y + 3.0), Vector2(tx + 0.5, tuft_y - 2.5 + float(k % 2)), Vector2(tx + 2.8, tuft_y + 3.0)])
	belly = _intersect(belly, body)
	_paint(cv, body, r["fur"], G_FUR, 2, 2, [[belly, r["cream"]]])

	# -- pernas da frente + patas --------------------------------------------
	if c < 0.6:
		var leg_top: int = int(round(b_cy + 1.0))
		for side: float in [-1.0, 1.0]:
			var lx: float = bx + side * 5.0
			var leg := _m()
			_ellipse(leg, lx, g - 4.5, 2.8, 4.0)
			var paw := _m()
			_ellipse(paw, lx, g - 1.5, 3.5, 2.0)
			var both := _union(leg, paw)
			_paint(cv, both, r["fur"], G_FUR, 1, 1, [[paw, r["brown"]]], false)
			# dedinhos: dois tracos escuros na pata
			_px(cv, int(round(lx - 1.5)), int(g) - 1, r["brown"][T_DEEP])
			_px(cv, int(round(lx + 1.5)), int(g) - 1, r["brown"][T_DEEP])

	# -- orelhas (antes da cabeca, que cobre a base) ------------------------------
	for side: float in [-1.0, 1.0]:
		var base_a := Vector2(hx - side * 14.5, hy - 2.0)
		var base_b := Vector2(hx - side * 3.5, hy - 11.0)
		var tip := Vector2(hx - side * 16.0, hy - 21.0)
		tip = tip.lerp(Vector2(hx - side * 25.0, hy - 7.0), ear_droop)
		tip += Vector2(0.0, -1.5 * ear_perk)
		# ponta arredondada: quadrilatero com a ponta cortada + disco
		var dir_a: Vector2 = (base_a - tip).normalized()
		var dir_b: Vector2 = (base_b - tip).normalized()
		var ear_m := _m()
		_poly(ear_m, [base_a, tip + dir_a * 2.2, tip + dir_b * 2.2, base_b])
		var tip_c: Vector2 = tip + (dir_a + dir_b) * 1.4
		_ellipse(ear_m, tip_c.x - 0.5, tip_c.y - 0.5, 1.9, 1.9)
		var tip_zone := _m()
		_ellipse(tip_zone, tip.x - 0.5, tip.y - 0.5, 6.5, 6.5)
		tip_zone = _intersect(tip_zone, ear_m)
		_paint(cv, ear_m, r["fur"], G_EAR, 1, 2, [[tip_zone, r["brown"]]], false)
		# parte de dentro (pessego), recuada da borda
		var cen: Vector2 = (base_a + base_b + tip) / 3.0
		var inner := _m()
		_poly(inner, [base_a.lerp(cen, 0.45) + Vector2(0, -0.5), tip.lerp(cen, 0.42), base_b.lerp(cen, 0.45)])
		inner = _intersect(inner, ear_m)
		for i in N:
			if inner[i] != 0 and tip_zone[i] == 0:
				var y: int = i / SIZE
				var x: int = i % SIZE
				var tone: int = T_MID if _intersect_any(inner, x + 1, y + 1) else T_DARK
				cv.color.set_pixel(x, y, r["ear"][tone])

	# -- cabeca -------------------------------------------------------------
	var head := _m()
	_ellipse(head, hx, hy, 15.0, 12.0)
	_paint(cv, head, r["fur"], G_FUR, 2, 2)
	# juba das bochechas (creme), duas pontas por lado
	for side: float in [-1.0, 1.0]:
		var ruff := _m()
		var a: Array = [Vector2(hx - 13.5, hy + 1.0), Vector2(hx - 12.5, hy + 8.0), Vector2(hx - 18.5, hy + 6.0)]
		var b: Array = [Vector2(hx - 12.5, hy + 5.5), Vector2(hx - 9.5, hy + 11.0), Vector2(hx - 16.0, hy + 10.0)]
		if side > 0.0:
			a = _mirror_about(a, hx)
			b = _mirror_about(b, hx)
		_poly(ruff, a)
		_poly(ruff, b)
		_paint(cv, ruff, r["cream"], G_CREAM, 1, 1)
	# focinho
	var muzzle := _m()
	_ellipse(muzzle, hx, hy + 6.0, 7.0, 4.5)
	_paint(cv, muzzle, r["cream"], G_CREAM, 1, 1, [], false)

	# -- chama da testa -----------------------------------------------------
	var fh: float = 9.0 * flame * (1.0 - 0.5 * c)
	_paint_flame(cv, hx + crest * 0.5, hy - 10.5, 3.6, fh, crest * 0.8, r["flame"], seed_value)

	# -- rosto ----------------------------------------------------------------
	_draw_face(cv, r, hx, hy, eyes, mouth)



static func _intersect_any(m: PackedByteArray, x: int, y: int) -> bool:
	return _in(m, x, y)


static func _mirror_about(pts: Array, axis: float) -> Array:
	var out: Array = []
	for p: Vector2 in pts:
		out.append(Vector2(2.0 * axis + 1.0 - p.x, p.y))
	return out


# ---------------------------------------------------------------- efeitos

static func _draw_sparks(cv: Canvas, r: Dictionary, count: int, seed_value: int, lean: float) -> void:
	var fl: Array = r["flame"]
	for k in count:
		var h1: int = _hash(seed_value, k * 3 + 1)
		var h2: int = _hash(seed_value, k * 3 + 2)
		var x: int = int(CX + lean) - 22 + h1 % 45
		var y: int = 4 + h2 % 26
		if cv.part[y * SIZE + x] >= 0:
			continue
		_px(cv, x, y, fl[T_MID])
		if k % 2 == 0:
			_px(cv, x + 1, y, fl[T_LIGHT])
			_px(cv, x, y + 1, fl[T_DARK])


static func _draw_smoke(cv: Canvas, r: Dictionary, amount: float, seed_value: int) -> void:
	if amount <= 0.0:
		return
	var sm: Array = r["smoke"]
	var puffs: int = int(round(1.0 + amount * 3.0))
	for k in puffs:
		var x: float = CX - 7.0 + float(k) * 5.0 + float(_hash(seed_value, k) % 3)
		var y: float = 22.0 - amount * 8.0 - float(k % 2) * 4.0 - float(k) * 1.5
		var m := _m()
		var rr: float = 1.6 + amount * 0.8 + float(k % 2) * 0.5
		_ellipse(m, x, y, rr, rr * 0.85)
		var tones: PackedInt32Array = _shade(m, 1, 1)
		for i in N:
			if m[i] != 0 and cv.part[i] < 0:
				cv.color.set_pixel(i % SIZE, i / SIZE, sm[clampi(tones[i] - 1, 0, 2)])
