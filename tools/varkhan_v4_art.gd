extends RefCounted
## Varkhan V4 (conceito): filhote de raposa de fogo em pose 3/4, de pe nas quatro
## patas e olhando para a direita, no estilo "sprite de criatura de colecao":
## anatomia definida (pescoco, focinho projetado, quatro patas), sombreado cel
## com terminador limpo (sombra grande no lado oposto a luz, nada de "almofada"),
## olhos grandes com branco, manchas de cor recortadas (focinho e peito creme,
## meias e pontas das orelhas marrons, marca de brasa na testa) e contorno escuro.
##
## Desenho original do projeto (nao reproduz nenhum personagem existente).
## 64x64 nativo, escala 1 na batalha. Formas = poligonos com pontos escolhidos a
## mao; sombras = recorte por plano de luz (cima-esquerda) dentro de cada parte.
## Cores: VarkhanArt.PAL (ja' auditada) + tokens de scripts/art/palette.gd.

const Palette := preload("res://scripts/art/palette.gd")
const VarkhanArt := preload("res://tools/varkhan_art.gd")

const SIZE := 64
const N := SIZE * SIZE


# ------------------------------------------------------------------ cores

static func ramps() -> Dictionary:
	var P: Dictionary = VarkhanArt.PAL
	return {
		# [linha interna, sombra, base, luz]
		"fur": [P["deep"], P["dark"], P["mid"], P["light"]],
		"fur_far": [P["deep"], P["deep"], P["dark"], P["mid"]],
		"cream": [Palette.C_SKIN_SHADE, Palette.C_SKIN, P["cream"], P["hot"]],
		"sock": [Palette.C_BOOT_DARK, Palette.C_HAIR_DARK, Palette.C_HAIR, Palette.TRUNK_LIGHT],
		"sock_far": [Palette.C_BOOT_DARK, Palette.C_BOOT_DARK, Palette.C_HAIR_DARK, Palette.C_HAIR],
		"ear_in": [P["dark"], P["tongue"], P["blush"], P["blush"]],
		"flame": [P["deep"], P["fire_rim"], P["fire_hot"], P["cream"]],
		"mark": [P["fire_mid"], P["fire_mid"], P["fire_hot"], P["cream"]],
		"ink": Palette.INK_DARK,
		"eye": P["eye"],
		"white": P["hot"],
		"mouth": P["mouth"],
		"tongue": P["tongue"],
	}


# ---------------------------------------------------------------- mascaras

static func _m() -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(N)
	return m


static func _in(m: PackedByteArray, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < SIZE and y < SIZE and m[y * SIZE + x] != 0


static func _mark(m: PackedByteArray, x: int, y: int) -> void:
	if x >= 0 and y >= 0 and x < SIZE and y < SIZE:
		m[y * SIZE + x] = 1


static func poly(pts: Array, off: Vector2 = Vector2.ZERO) -> PackedByteArray:
	var m := _m()
	var min_y := 1e9
	var max_y := -1e9
	for p: Vector2 in pts:
		min_y = minf(min_y, p.y + off.y)
		max_y = maxf(max_y, p.y + off.y)
	for y in range(int(floor(min_y)), int(ceil(max_y)) + 1):
		var sy: float = float(y) + 0.5
		var xs: Array[float] = []
		for i in pts.size():
			var a: Vector2 = pts[i] + off
			var b: Vector2 = pts[(i + 1) % pts.size()] + off
			if (a.y <= sy and b.y > sy) or (b.y <= sy and a.y > sy):
				xs.append(a.x + (sy - a.y) / (b.y - a.y) * (b.x - a.x))
		xs.sort()
		var k := 0
		while k + 1 < xs.size():
			for x in range(int(round(xs[k])), int(round(xs[k + 1]))):
				_mark(m, x, y)
			k += 2
	return m


static func ellipse(c: Vector2, r: Vector2, off: Vector2 = Vector2.ZERO) -> PackedByteArray:
	var m := _m()
	var cc: Vector2 = c + off
	for y in range(int(floor(cc.y - r.y)) - 1, int(ceil(cc.y + r.y)) + 2):
		for x in range(int(floor(cc.x - r.x)) - 1, int(ceil(cc.x + r.x)) + 2):
			var dx: float = (float(x) + 0.5 - cc.x) / r.x
			var dy: float = (float(y) + 0.5 - cc.y) / r.y
			if dx * dx + dy * dy <= 1.0:
				_mark(m, x, y)
	return m


## Tubo ao longo de uma bezier quadratica (largura w0 -> w1).
static func tube(p0: Vector2, p1: Vector2, p2: Vector2, w0: float, w1: float, t0: float = 0.0,
		t1: float = 1.0, off: Vector2 = Vector2.ZERO) -> PackedByteArray:
	var m := _m()
	for i in 49:
		var t: float = lerpf(t0, t1, float(i) / 48.0)
		var p: Vector2 = p0.lerp(p1, t).lerp(p1.lerp(p2, t), t) + off
		var r: float = lerpf(w0, w1, t) * 0.5
		var e := ellipse(p, Vector2(r, r))
		for j in N:
			if e[j] != 0:
				m[j] = 1
	return m


static func union(a: PackedByteArray, b: PackedByteArray) -> PackedByteArray:
	var out: PackedByteArray = a.duplicate()
	for i in N:
		if b[i] != 0:
			out[i] = 1
	return out


static func inter(a: PackedByteArray, b: PackedByteArray) -> PackedByteArray:
	var out := _m()
	for i in N:
		if a[i] != 0 and b[i] != 0:
			out[i] = 1
	return out


static func below(y0: int) -> PackedByteArray:
	var m := _m()
	for i in range(y0 * SIZE, N):
		m[i] = 1
	return m


# --------------------------------------------------------------- pintura

class Canvas:
	var img: Image
	var owner: PackedInt32Array
	var deep: Array[Color] = []

	func _init() -> void:
		img = Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		owner = PackedInt32Array()
		owner.resize(64 * 64)
		owner.fill(-1)


## Sombreado cel de uma parte: projeta cada pixel no eixo da luz (vindo de
## cima-esquerda) dentro da caixa da parte; acima de `cut` = sombra, abaixo de
## `hi` = luz. Gera um terminador unico e limpo, sem faixa em toda a borda.
static func _cel(m: PackedByteArray, cut: float, hi: float, axis: Vector2) -> PackedInt32Array:
	var x0 := SIZE
	var y0 := SIZE
	var x1 := -1
	var y1 := -1
	for i in N:
		if m[i] != 0:
			x0 = mini(x0, i % SIZE)
			x1 = maxi(x1, i % SIZE)
			y0 = mini(y0, i / SIZE)
			y1 = maxi(y1, i / SIZE)
	var tones := PackedInt32Array()
	tones.resize(N)
	tones.fill(-1)
	if x1 < 0:
		return tones
	var cx: float = (x0 + x1 + 1) * 0.5
	var cy: float = (y0 + y1 + 1) * 0.5
	var hx: float = maxf(1.0, (x1 - x0 + 1) * 0.5)
	var hy: float = maxf(1.0, (y1 - y0 + 1) * 0.5)
	var ax: Vector2 = axis.normalized()
	for i in N:
		if m[i] == 0:
			continue
		var u: float = (float(i % SIZE) + 0.5 - cx) / hx
		var v: float = (float(i / SIZE) + 0.5 - cy) / hy
		var s: float = u * ax.x + v * ax.y
		tones[i] = 1 if s > cut else (3 if s < hi else 2)
	return tones


## Pinta a parte. `shade` = [cut, hi, eixo]; `zones` = [[mascara, rampa]]
## troca a rampa por regiao (manchas de cor) sem criar borda falsa.
static func paint(cv: Canvas, m: PackedByteArray, ramp: Array, shade: Array = [0.35, -0.7, Vector2(0.45, 1.0)],
		zones: Array = [], line: bool = true) -> void:
	var tones: PackedInt32Array = _cel(m, shade[0], shade[1], shade[2])
	var idx: int = cv.deep.size()
	cv.deep.append(ramp[0])
	if line:
		# Linha interna: pixel de parte de tras que encosta nesta vira o tom de
		# linha da parte de tras (separa membros sem contorno preto por dentro).
		var lines: Array[int] = []
		for i in N:
			if m[i] != 0 or cv.owner[i] < 0:
				continue
			var x: int = i % SIZE
			var y: int = i / SIZE
			if _in(m, x + 1, y) or _in(m, x - 1, y) or _in(m, x, y + 1) or _in(m, x, y - 1):
				lines.append(i)
		for i in lines:
			cv.img.set_pixel(i % SIZE, i / SIZE, cv.deep[cv.owner[i]])
	for i in N:
		if m[i] == 0:
			continue
		var r: Array = ramp
		for z: Array in zones:
			if (z[0] as PackedByteArray)[i] != 0:
				r = z[1]
		cv.img.set_pixel(i % SIZE, i / SIZE, r[tones[i]])
		cv.owner[i] = idx


## Pinta tom fixo dentro de `m` (sombra projetada, mancha, brilho).
static func fill(cv: Canvas, m: PackedByteArray, color: Color, clip: PackedByteArray = PackedByteArray()) -> void:
	for i in N:
		if m[i] != 0 and (clip.is_empty() or clip[i] != 0) and cv.owner[i] >= 0:
			cv.img.set_pixel(i % SIZE, i / SIZE, color)


static func px(cv: Canvas, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < SIZE and y < SIZE:
		cv.img.set_pixel(x, y, c)
		if cv.owner[y * SIZE + x] < 0:
			cv.owner[y * SIZE + x] = 0


static func stamp(cv: Canvas, x0: int, y0: int, rows: Array, keys: Dictionary) -> void:
	for j in rows.size():
		var line: String = rows[j]
		for i in line.length():
			var k: String = line[i]
			if keys.has(k):
				px(cv, x0 + i, y0 + j, keys[k])


static func outline(cv: Canvas, ink: Color) -> void:
	var paint_at: Array[int] = []
	for i in N:
		if cv.owner[i] >= 0:
			continue
		var x: int = i % SIZE
		var y: int = i / SIZE
		for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var nx: int = x + o.x
			var ny: int = y + o.y
			if nx >= 0 and ny >= 0 and nx < SIZE and ny < SIZE and cv.owner[ny * SIZE + nx] >= 0:
				paint_at.append(i)
				break
	for i in paint_at:
		cv.img.set_pixel(i % SIZE, i / SIZE, ink)


# ------------------------------------------------------------------ chama

## Lingua de fogo (base redonda em `base`, ponta `h` acima, curvada por `bend`).
static func flame_mask(base: Vector2, half_w: float, h: float, bend: float) -> PackedByteArray:
	var m := _m()
	for y in range(int(floor(base.y - h)), int(ceil(base.y + half_w)) + 1):
		var t: float = (base.y - (float(y) + 0.5)) / h
		var w: float
		if t < 0.0:
			var u: float = -t * h / half_w
			if u >= 1.0:
				continue
			w = half_w * sqrt(1.0 - u * u)
		else:
			w = half_w * pow(maxf(0.0, 1.0 - t), 0.9)
		if w < 0.4:
			continue
		var c: float = base.x + bend * t * t * h * 0.4
		for x in range(int(round(c - w)), int(round(c + w))):
			_mark(m, x, y)
	return m


static func paint_flame(cv: Canvas, base: Vector2, half_w: float, h: float, bend: float, r: Dictionary) -> void:
	var fl: Array = r["flame"]
	var outer := flame_mask(base, half_w, h, bend)
	outer = union(outer, flame_mask(base + Vector2(-half_w * 0.7, 1), half_w * 0.55, h * 0.55, bend - 0.8))
	outer = union(outer, flame_mask(base + Vector2(half_w * 0.75, 1), half_w * 0.5, h * 0.45, bend + 0.8))
	var mid := flame_mask(base + Vector2(0, 0.5), half_w * 0.62, h * 0.7, bend)
	var core := flame_mask(base + Vector2(0, 0.5), half_w * 0.3, h * 0.36, bend)
	var idx: int = cv.deep.size()
	cv.deep.append(fl[0])
	for layer: Array in [[outer, fl[1]], [mid, fl[2]], [core, fl[3]]]:
		var lm: PackedByteArray = layer[0]
		for i in N:
			if lm[i] != 0:
				cv.img.set_pixel(i % SIZE, i / SIZE, layer[1])
				cv.owner[i] = idx


# ------------------------------------------------------------------ desenho

## Pose parada. `bob` (0/1) sobe/desce o tronco e a cabeca 1 px (respiracao).
static func idle(bob: int = 0) -> Image:
	var r: Dictionary = ramps()
	var cv := Canvas.new()
	var b := Vector2(0, bob)            # tronco/cabeca
	var hb := Vector2(0, bob)           # cabeca acompanha

	# -- cauda: sai da garupa, sobe em S atras do corpo; ponta creme + chama
	var t0 := Vector2(16, 38)
	var t1 := Vector2(1, 40)
	var t2 := Vector2(6, 21)
	var tail := tube(t0, t1, t2, 8.0, 6.0, 0.0, 1.0, b)
	var tail_tip := inter(tube(t0, t1, t2, 8.0, 6.0, 0.82, 1.0, b), tail)
	paint(cv, tail, r["fur"], [0.25, -0.55, Vector2(1.0, 0.6)], [[tail_tip, r["cream"]]])
	paint_flame(cv, t2 + b + Vector2(0.5, -1.5), 4.6, 15.0, 0.4, r)

	# -- patas de longe (mais escuras: lado da sombra)
	var far_back := poly([Vector2(12, 45), Vector2(18, 45), Vector2(17, 57), Vector2(12, 57)])
	far_back = union(far_back, ellipse(Vector2(13.5, 57.5), Vector2(3.2, 1.6)))
	paint(cv, far_back, r["fur_far"], [0.3, -2.0, Vector2(0.4, 1.0)], [[inter(far_back, below(52)), r["sock_far"]]])
	var far_front := poly([Vector2(44, 43), Vector2(50, 43), Vector2(50.5, 57), Vector2(45.5, 57)])
	far_front = union(far_front, ellipse(Vector2(48.5, 57.5), Vector2(3.2, 1.6)))
	paint(cv, far_front, r["fur_far"], [0.3, -2.0, Vector2(0.4, 1.0)], [[inter(far_front, below(52)), r["sock_far"]]])

	# -- corpo (feijao: garupa a esquerda, peito a direita)
	var body := poly([Vector2(13, 38), Vector2(18, 33), Vector2(30, 31), Vector2(41, 31), Vector2(48, 34),
			Vector2(50, 40), Vector2(48, 46), Vector2(42, 49.5), Vector2(30, 50), Vector2(19, 49.5),
			Vector2(13, 46), Vector2(11.5, 42)], b)
	var belly := poly([Vector2(26, 46), Vector2(36, 44), Vector2(42, 38), Vector2(45, 32), Vector2(50, 36),
			Vector2(50, 40), Vector2(48, 46), Vector2(42, 49.5), Vector2(28, 50.5)], b)
	paint(cv, body, r["fur"], [0.32, -0.6, Vector2(0.2, 1.0)], [[inter(belly, body), r["cream"]]])

	# -- pata de tras de perto: coxa redonda + canela inclinada + pe
	var thigh := ellipse(Vector2(20, 43.5) + b, Vector2(7.5, 6.5))
	var shin := poly([Vector2(15, 46), Vector2(22, 47), Vector2(21.5, 57), Vector2(16, 57)])
	var foot := ellipse(Vector2(18.5, 57.5), Vector2(4.2, 1.7))
	var back_leg := union(union(thigh, shin), foot)
	paint(cv, back_leg, r["fur"], [0.42, -2.0, Vector2(0.55, 1.0)], [[inter(back_leg, below(52)), r["sock"]]], false)

	# -- pata da frente de perto
	var front_leg := poly([Vector2(37, 42), Vector2(43.5, 42), Vector2(43.5, 57), Vector2(37.5, 57)])
	front_leg = union(front_leg, ellipse(Vector2(41, 57.5), Vector2(4.4, 1.7)))
	paint(cv, front_leg, r["fur"], [0.45, -2.0, Vector2(1.0, 0.3)], [[inter(front_leg, below(52)), r["sock"]]])
	# dedos
	for x: int in [39, 42]:
		px(cv, x, 57, r["sock"][0])
	for x: int in [17, 20]:
		px(cv, x, 57, r["sock"][0])

	# -- orelhas (atras da cabeca): de tras inclinada para tras, da frente em pe
	var ear_back := poly([Vector2(30, 19), Vector2(27, 3), Vector2(29, 2), Vector2(41, 13)], hb)
	var ear_front := poly([Vector2(44, 13), Vector2(53, 1), Vector2(55, 2), Vector2(55, 17)], hb)
	var tip_back := inter(ear_back, poly([Vector2(20, 0), Vector2(40, 0), Vector2(34, 9), Vector2(20, 12)], hb))
	var tip_front := inter(ear_front, poly([Vector2(46, 0), Vector2(64, 0), Vector2(64, 8), Vector2(50, 7)], hb))
	paint(cv, ear_back, r["fur_far"], [0.4, -2.0, Vector2(1.0, 0.5)], [[tip_back, r["sock_far"]]])
	paint(cv, ear_front, r["fur"], [0.35, -0.5, Vector2(1.0, 0.2)], [[tip_front, r["sock"]]])
	fill(cv, poly([Vector2(47, 13), Vector2(52.5, 6), Vector2(53, 15)], hb), r["ear_in"][2], ear_front)
	fill(cv, poly([Vector2(50, 12), Vector2(52.5, 7), Vector2(53, 15)], hb), r["ear_in"][1], ear_front)
	fill(cv, poly([Vector2(32, 15), Vector2(30, 7), Vector2(37, 13)], hb), r["ear_in"][1], ear_back)

	# -- cabeca: cranio + bochecha de tras + focinho projetado
	var skull := ellipse(Vector2(43, 22) + hb, Vector2(13.5, 11.5))
	var cheek := poly([Vector2(34, 24), Vector2(27, 30.5), Vector2(31, 31.5), Vector2(28.5, 34.5), Vector2(37, 33)], hb)
	var snout := poly([Vector2(49, 20), Vector2(57, 23), Vector2(61, 26.5), Vector2(60.5, 30), Vector2(57, 33),
			Vector2(51, 34), Vector2(47, 31)], hb)
	var head := union(union(skull, cheek), snout)
	# mancha creme: focinho de baixo, bochecha e queixo (recorte reto, estilo cel)
	var mask_low := poly([Vector2(26, 29), Vector2(36, 31.5), Vector2(45, 30), Vector2(51, 27.5), Vector2(64, 27),
			Vector2(64, 40), Vector2(26, 40)], hb)
	paint(cv, head, r["fur"], [0.4, -0.55, Vector2(0.5, 1.0)], [[inter(mask_low, head), r["cream"]]])
	# sombra projetada da cabeca no peito/pescoco
	var body_fur := body.duplicate()
	for i in N:
		if belly[i] != 0:
			body_fur[i] = 0
	fill(cv, ellipse(Vector2(40, 34.5) + b, Vector2(8, 2.5)), r["fur"][1], body_fur)
	fill(cv, ellipse(Vector2(46, 35) + b, Vector2(5, 1.6)), r["cream"][1], inter(body, belly))
	# marca de brasa na testa
	stamp(cv, 41, 13 + bob, ["..Y..", ".YFY.", ".YFY.", "..Y.."],
			{"Y": r["mark"][2], "F": r["mark"][3]})

	# -- olhos: o de perto grande (branco + pupila olhando a frente + brilho),
	# o de longe estreito junto ao focinho
	var ey: int = 18 + bob
	var eye_keys := {"O": r["ink"], "W": r["white"], "E": r["eye"], "H": r["white"], "L": VarkhanArt.PAL["fire_rim"]}
	stamp(cv, 42, ey, [
		".OOOO.",
		"OWWEEO",
		"OWEHEO",
		"OWEEEO",
		"OWELEO",
		".OWWO.",
		"..OO..",
	], eye_keys)
	stamp(cv, 52, ey + 1, [
		".OO",
		"OWE",
		"OEE",
		"OEE",
		".OO",
	], eye_keys)
	# nariz e boca aberta sorrindo
	stamp(cv, 59, 25 + bob, ["NN.", "NNN"], {"N": r["ink"]})
	stamp(cv, 50, 30 + bob, [
		"O.......O",
		".OMMMMMO.",
		"..OTTTO..",
		"...OOO...",
	], {"O": r["fur"][0], "M": r["mouth"], "T": r["tongue"]})

	outline(cv, r["ink"])
	return cv.img
