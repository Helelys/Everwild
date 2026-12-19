extends RefCounted
## Lote 2 do estilo V5 "chibi": Thalassor, Nymbryalis, Zarveth e Caldrak, no
## mesmo idioma do Varkhan V5 e do Lote 1 (tools/lot1_v5_art.gd): corpo 64x64
## nativo olhando para a direita, cabeca grande, olhos do kit
## (tools/chibi_kit.gd), bochecha rosa, contorno INK_DARK, sombreado cel do V4.
##
## Identidade mantida do V2 (tools/<id>_art.gd): Thalassor = filhote de orca
## (dorso escuro, barriga e mancha brancas, nadadeira alta), Nymbryalis =
## caranguejinho d'agua de pincas grandes, Zarveth = salamandra de carvao com
## veias de lava, gola de fogo e cauda em brasa, Caldrak = roedor de fogo com
## placas de rocha e dois dentes incandescentes. Cores: o PAL de cada criatura
## no V2 + tokens da paleta. Nenhum hex novo.

const V4 := preload("res://tools/varkhan_v4_art.gd")
const Kit := preload("res://tools/chibi_kit.gd")
const Palette := preload("res://scripts/art/palette.gd")
const ThalassorArt := preload("res://tools/thalassor_art.gd")
const NymbryalisArt := preload("res://tools/nymbryalis_art.gd")
const ZarvethArt := preload("res://tools/zarveth_art.gd")
const CaldrakArt := preload("res://tools/caldrak_art.gd")
const VarkhanArt := preload("res://tools/varkhan_art.gd")
const N := 64 * 64

const SHADE_BODY := [0.35, -0.55, Vector2(0.45, 1.0)]
const SHADE_LIMB := [0.4, -2.0, Vector2(0.55, 1.0)]
const IDS: Array[StringName] = [&"thalassor", &"nymbryalis", &"zarveth", &"caldrak"]


static func draw(id: StringName, pose: Dictionary) -> Image:
	match id:
		&"thalassor":
			return draw_thalassor(pose)
		&"nymbryalis":
			return draw_nymbryalis(pose)
		&"zarveth":
			return draw_zarveth(pose)
		_:
			return draw_caldrak(pose)


# --------------------------------------------------------------- Thalassor

## Filhote de orca deitado na barriga: corpo-cabeca redondo, nadadeira dorsal
## alta, cauda que sobe atras com duas pontas, nadadeira peitoral no chao,
## barriga e mancha atras do olho brancas.
static func draw_thalassor(pose: Dictionary) -> Image:
	var P: Dictionary = ThalassorArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var sway: float = float(pose.get("sway", 0.0))
	var dark: Array = [P["outline"], P["deep"], P["dark"], P["mid"]]
	var dark_far: Array = [P["outline"], P["outline"], P["deep"], P["dark"]]
	var white: Array = [P["mid"], P["highlight"], P["belly"], P["belly"]]
	var cv = V4.Canvas.new()

	# cauda: sobe atras do corpo e abre em duas pontas
	var tip := Vector2(8 + sway * 2.0, 23) + b
	var tail: PackedByteArray = V4.tube(Vector2(16, 47) + b, Vector2(3, 42) + b, tip, 9.0, 4.5)
	tail = V4.union(tail, V4.poly([tip + Vector2(-1, 1), tip + Vector2(-8, -5), tip + Vector2(-5, -7), tip + Vector2(1, -2)]))
	tail = V4.union(tail, V4.poly([tip + Vector2(0, 1), tip + Vector2(6, -6), tip + Vector2(8, -3), tip + Vector2(2, 2)]))
	V4.paint(cv, tail, dark_far, SHADE_BODY)
	# nadadeira peitoral de tras
	V4.paint(cv, V4.poly([Vector2(22, 50), Vector2(14, 57), Vector2(20, 58), Vector2(27, 53)], b * 0.5), dark_far, SHADE_LIMB)
	# corpo-cabeca + barriga branca
	var body: PackedByteArray = V4.union(V4.ellipse(Vector2(32, 38) + b, Vector2(21, 17)),
			V4.ellipse(Vector2(30, 50) + b * 0.5, Vector2(19, 7.5)))
	var belly: PackedByteArray = V4.poly([Vector2(8, 46), Vector2(22, 47), Vector2(36, 43), Vector2(48, 38),
			Vector2(60, 36), Vector2(60, 60), Vector2(8, 60)], b)
	V4.paint(cv, body, dark, SHADE_BODY, [[V4.inter(belly, body), white]])
	# mancha branca atras do olho (orca)
	V4.fill(cv, V4.ellipse(Vector2(19, 29) + b, Vector2(5.5, 3.4)), P["belly"], body)
	V4.fill(cv, V4.poly([Vector2(14, 31), Vector2(24, 31), Vector2(23, 32.5), Vector2(15, 32.5)], b), P["highlight"], body)
	# brilho molhado no alto da cabeca
	V4.fill(cv, V4.poly([Vector2(36, 23), Vector2(44, 25), Vector2(43, 26), Vector2(36, 24.5)], b), P["light"], body)
	# nadadeira dorsal
	V4.paint(cv, V4.poly([Vector2(26, 24), Vector2(31, 6), Vector2(35, 7), Vector2(36, 24)], b), dark, [0.4, -0.4, Vector2(1.0, 0.3)])
	# nadadeira peitoral da frente
	V4.paint(cv, V4.poly([Vector2(36, 49), Vector2(46, 57), Vector2(40, 58.5), Vector2(31, 53)], b * 0.5), dark, SHADE_LIMB)
	# respiradouro com gotinha
	V4.stamp(cv, 38, 21 + bob, ["O.O", ".O."], {"O": P["outline"]})

	_face(cv, pose, Vector2i(27, 28 + bob), Vector2i(40, 28 + bob), Vector2i(26, 39 + bob),
		Vector2i(41, 40 + bob), {"ink": Palette.INK_DARK, "white": P["belly"], "eye": P["eye"],
		"iris": P["accent"], "lid": P["dark"]}, {"line": P["deep"], "mouth": P["outline"],
		"tongue": Palette.FLOWER_PINK, "white": P["belly"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# -------------------------------------------------------------- Nymbryalis

## Caranguejinho d'agua: carapaca redonda com o rosto, duas pincas grandes
## erguidas (a da frente maior), perninhas tocos dos lados e bolhas.
static func draw_nymbryalis(pose: Dictionary) -> Image:
	var P: Dictionary = NymbryalisArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var claw: float = float(pose.get("sway", 0.0)) * 2.0
	var shell: Array = [P["deep"], P["dark"], P["mid"], P["light"]]
	var shell_far: Array = [P["outline"], P["deep"], P["dark"], P["mid"]]
	var face: Array = [P["dark"], P["light"], P["highlight"], P["belly"]]
	var cv = V4.Canvas.new()

	# perninhas de tras
	for x: float in [12.0, 18.0, 41.0]:
		V4.paint(cv, V4.tube(Vector2(x + 4, 46) + b, Vector2(x, 50), Vector2(x - 1, 57.5), 3.6, 2.6), shell_far, SHADE_LIMB)
	# pinca de tras (esquerda), no alto
	var bc := Vector2(9, 22 - claw) + b
	V4.paint(cv, V4.tube(Vector2(16, 38) + b, Vector2(10, 33) + b, bc + Vector2(1, 6), 4.0, 3.5), shell_far, SHADE_LIMB)
	_claw(cv, bc, 6.5, shell_far, P["outline"])
	# carapaca + rosto claro embaixo
	var body: PackedByteArray = V4.union(V4.ellipse(Vector2(32, 38) + b, Vector2(19, 13)),
			V4.ellipse(Vector2(32, 46) + b, Vector2(16, 6)))
	var low: PackedByteArray = V4.poly([Vector2(10, 40), Vector2(24, 42), Vector2(40, 41), Vector2(56, 37),
			Vector2(56, 60), Vector2(10, 60)], b)
	V4.paint(cv, body, shell, SHADE_BODY, [[V4.inter(low, body), face]])
	# crista e sulcos da carapaca
	for i in 7:
		V4.px(cv, 25 + i * 2, 27 + bob + absi(3 - i) / 2, P["deep"])
	V4.fill(cv, V4.poly([Vector2(17, 32), Vector2(22, 28), Vector2(25, 28), Vector2(19, 33)], b), P["highlight"], body)
	# perninhas da frente
	for x: float in [24.0, 34.0, 47.0]:
		V4.paint(cv, V4.tube(Vector2(x - 2, 47) + b, Vector2(x + 1, 52), Vector2(x + 2, 57.5), 4.2, 3.0), shell, SHADE_LIMB)
	# pinca da frente (direita), maior
	var fc := Vector2(53, 23 + claw) + b
	V4.paint(cv, V4.tube(Vector2(46, 38) + b, Vector2(53, 35) + b, fc + Vector2(-1, 7), 5.0, 4.5), shell, SHADE_LIMB)
	_claw(cv, fc, 8.0, shell, P["outline"])
	# bolhas
	for s: Array in [[Vector2(24, 18), 2.2], [Vector2(29, 13), 1.6], [Vector2(43, 17), 1.4]]:
		var c: Vector2 = s[0] + b
		V4.paint(cv, V4.ellipse(c, Vector2(s[1], s[1])), [P["dark"], P["light"], P["highlight"], P["belly"]], [0.5, -0.4, Vector2(0.5, 1.0)])

	_face(cv, pose, Vector2i(24, 31 + bob), Vector2i(37, 31 + bob), Vector2i(22, 42 + bob),
		Vector2i(35, 43 + bob), {"ink": Palette.INK_DARK, "white": P["belly"], "eye": P["eye"],
		"iris": P["water"], "lid": P["mid"]}, {"line": P["deep"], "mouth": P["outline"],
		"tongue": Palette.FLOWER_PINK, "white": P["belly"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


## Pinca: bola com um recorte em V virado para cima (as duas garras).
static func _claw(cv, c: Vector2, r: float, ramp: Array, notch_color: Color) -> void:
	var m: PackedByteArray = V4.ellipse(c, Vector2(r, r * 0.9))
	var notch: PackedByteArray = V4.poly([c + Vector2(-r * 0.15, 0.5), c + Vector2(-r * 0.55, -r - 1),
			c + Vector2(r * 0.45, -r - 1)])
	for i in N:
		if notch[i] != 0:
			m[i] = 0
	V4.paint(cv, m, ramp, [0.4, -0.5, Vector2(0.6, 1.0)])


# ----------------------------------------------------------------- Zarveth

## Salamandra de carvao: cabecao com gola de fogo em leque atras, corpo baixo
## com veias de lava, patinhas tocos e cauda comprida no chao com a ponta em
## chama.
static func draw_zarveth(pose: Dictionary) -> Image:
	var P: Dictionary = ZarvethArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var flame: float = float(pose.get("flame", 1.0))
	var sway: float = float(pose.get("sway", 0.0))
	var skin: Array = [P["deep"], P["dark"], P["mid"], P["light"]]
	var skin_far: Array = [P["outline"], P["deep"], P["dark"], P["mid"]]
	var face: Array = [P["mid"], P["light"], P["highlight"], P["ash_hi"]]
	var fire: Array = [P["ember_red"], P["vein"], P["flame"], P["hot"]]
	var cv = V4.Canvas.new()
	var r := {"flame": [P["ember_red"], P["vein"], P["hot"], P["core"]]}

	# cauda no chao, ponta sobe em brasa
	var tt := Vector2(3 + sway, 36) + b * 0.5
	V4.paint(cv, V4.tube(Vector2(18, 48) + b, Vector2(2, 55), tt, 8.0, 3.5), skin_far, SHADE_BODY)
	if flame > 0.05:
		V4.paint_flame(cv, tt + Vector2(0.5, -1.0), 4.0 * minf(flame, 1.25), 12.0 * flame, 0.3 + sway, r)
	# patas de tras
	for x: float in [15.0, 33.0]:
		var leg: PackedByteArray = V4.union(V4.poly([Vector2(x, 48), Vector2(x + 4, 48), Vector2(x + 4.5, 57), Vector2(x + 0.5, 57)]),
				V4.ellipse(Vector2(x + 2.5, 57.5), Vector2(3.0, 1.4)))
		V4.paint(cv, leg, skin_far, SHADE_LIMB)
	# corpo baixo + veias de lava
	var body: PackedByteArray = V4.ellipse(Vector2(26, 46) + b, Vector2(15, 8.5))
	V4.paint(cv, body, skin, SHADE_BODY, [[V4.inter(body, V4.below(50 + bob)), face]])
	for v: Array in [[Vector2(17, 41), Vector2(23, 43)], [Vector2(25, 40), Vector2(31, 42)]]:
		_vein(cv, v[0] + b, v[1] + b, P["vein"], P["hot"])
	# patas da frente
	for x: float in [21.0, 38.0]:
		var leg2: PackedByteArray = V4.union(V4.poly([Vector2(x, 48), Vector2(x + 5, 48), Vector2(x + 5.5, 57), Vector2(x + 0.5, 57)]),
				V4.ellipse(Vector2(x + 3, 57.4), Vector2(3.6, 1.6)))
		V4.paint(cv, leg2, skin, SHADE_LIMB, [[V4.inter(leg2, V4.below(55)), fire]], false)
	# gola de fogo em leque, atras da cabeca
	var frill := V4._m()
	for k in 5:
		var ang: float = deg_to_rad(-150.0 + float(k) * 30.0)
		var dirv := Vector2(cos(ang), sin(ang))
		var base := Vector2(36, 28) + b
		frill = V4.union(frill, V4.poly([base + dirv.orthogonal() * 4.5, base + dirv * 18.5, base - dirv.orthogonal() * 4.5]))
	V4.paint(cv, frill, fire, [0.4, -0.4, Vector2(0.5, 1.0)])
	# cabecao + rosto cinza claro
	var head: PackedByteArray = V4.ellipse(Vector2(40, 31) + b, Vector2(15, 12.5))
	var low: PackedByteArray = V4.poly([Vector2(24, 31), Vector2(34, 32), Vector2(46, 29), Vector2(62, 27),
			Vector2(62, 46), Vector2(24, 46)], b)
	V4.paint(cv, head, skin, SHADE_BODY, [[V4.inter(low, head), face]])
	# marca de lava na testa
	V4.stamp(cv, 39, 20 + bob, [".V.", "VHV"], {"V": P["vein"], "H": P["hot"]})

	_face(cv, pose, Vector2i(32, 24 + bob), Vector2i(45, 24 + bob), Vector2i(30, 35 + bob),
		Vector2i(44, 35 + bob), {"ink": Palette.INK_DARK, "white": P["core"], "eye": P["outline"],
		"iris": P["vein"], "lid": P["mid"]}, {"line": P["outline"], "mouth": P["deep"],
		"tongue": P["vein"], "white": P["core"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


static func _vein(cv, a: Vector2, b: Vector2, color: Color, hot: Color) -> void:
	var steps: int = int(ceil(a.distance_to(b)))
	for i in steps + 1:
		var p: Vector2 = a.lerp(b, float(i) / float(maxi(1, steps)))
		V4.px(cv, int(p.x), int(p.y), hot if i == steps / 2 else color)


# ----------------------------------------------------------------- Caldrak

## Roedor de fogo bochechudo: corpo redondo de hamster, focinho claro, dois
## dentoes incandescentes, orelhinhas redondas, placas de rocha nas costas,
## barriga de magma e cauda grossa no chao com a ponta em brasa.
static func draw_caldrak(pose: Dictionary) -> Image:
	var P: Dictionary = CaldrakArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var flame: float = float(pose.get("flame", 1.0))
	var sway: float = float(pose.get("sway", 0.0))
	var fur: Array = [P["deep"], P["dark"], P["mid"], P["light"]]
	var fur_far: Array = [P["outline"], P["deep"], P["dark"], P["mid"]]
	var muzzle: Array = [Palette.DIRT_SHADOW, Palette.DIRT_DARK, Palette.DIRT_BASE, Palette.DIRT_LIGHT]
	var magma: Array = [P["dull"], P["vein"], P["flame"], P["hot"]]
	var rock: Array = [P["rock_deep"], P["rock_dark"], P["rock_mid"], P["rock_light"]]
	var cv = V4.Canvas.new()
	var r := {"flame": [P["dull"], P["vein"], P["hot"], P["core"]]}

	# cauda grossa no chao com brasa na ponta
	var tt := Vector2(4 + sway, 46)
	V4.paint(cv, V4.tube(Vector2(16, 52) + b * 0.5, Vector2(6, 56), tt, 7.0, 4.0), fur_far, SHADE_BODY)
	if flame > 0.05:
		V4.paint_flame(cv, tt + Vector2(0, -1.5), 3.5 * minf(flame, 1.25), 9.0 * flame, 0.2 + sway, r)
	# patas de tras
	for x: float in [16.0, 34.0]:
		V4.paint(cv, V4.union(V4.poly([Vector2(x, 50), Vector2(x + 5, 50), Vector2(x + 5, 57), Vector2(x, 57)]),
				V4.ellipse(Vector2(x + 2.5, 57.5), Vector2(3.4, 1.5))), fur_far, SHADE_LIMB)
	# orelha de tras
	V4.paint(cv, V4.ellipse(Vector2(22, 13) + b, Vector2(4.5, 4.5)), fur_far, SHADE_LIMB)
	# corpo-cabeca redondo + barriga de magma + focinho claro
	var body: PackedByteArray = V4.union(V4.ellipse(Vector2(31, 33) + b, Vector2(19, 17)),
			V4.ellipse(Vector2(30, 47) + b, Vector2(17, 9)))
	var belly: PackedByteArray = V4.ellipse(Vector2(33, 48) + b, Vector2(10, 6.5))
	var snout: PackedByteArray = V4.ellipse(Vector2(44, 34) + b, Vector2(8, 6))
	body = V4.union(body, snout)
	V4.paint(cv, body, fur, SHADE_BODY, [[V4.inter(belly, body), magma], [V4.inter(snout, body), muzzle]])
	# placas de rocha nas costas
	for pl: Array in [[Vector2(14, 28), Vector2(5, 4)], [Vector2(18, 20), Vector2(5, 4)], [Vector2(25, 15.5), Vector2(4.5, 3.5)]]:
		V4.paint(cv, V4.ellipse(pl[0] + b, pl[1]), rock, [0.45, -0.4, Vector2(0.5, 1.0)])
	# orelha da frente
	V4.paint(cv, V4.ellipse(Vector2(37, 14) + b, Vector2(5, 5)), fur, SHADE_LIMB, [[V4.ellipse(Vector2(37.5, 14.5) + b, Vector2(2.5, 2.5)), magma]])
	# patas da frente
	for x: float in [22.0, 39.0]:
		var leg: PackedByteArray = V4.union(V4.poly([Vector2(x, 51), Vector2(x + 6, 51), Vector2(x + 6, 57), Vector2(x, 57)]),
				V4.ellipse(Vector2(x + 3, 57.4), Vector2(4.0, 1.7)))
		V4.paint(cv, leg, fur, SHADE_LIMB, [], false)
	# nariz e dentoes incandescentes
	V4.stamp(cv, 50, 31 + bob, ["NN", "NN"], {"N": Palette.INK_DARK})

	_face(cv, pose, Vector2i(27, 22 + bob), Vector2i(40, 22 + bob), Vector2i(26, 33 + bob),
		Vector2i(41, 37 + bob), {"ink": Palette.INK_DARK, "white": P["core"], "eye": P["deep"],
		"iris": P["vein"], "lid": P["mid"]}, {"line": P["outline"], "mouth": P["deep"],
		"tongue": P["vein"], "white": P["core"]})
	if String(pose.get("mouth", "smile")) != "grit":
		V4.stamp(cv, 44, 40 + bob, ["OOOOO", "OCOCO", "OCOHO", "OOOOO"],
			{"O": Palette.INK_DARK, "C": P["core"], "H": P["hot"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# --------------------------------------------------------------- comum

static func _face(cv, pose: Dictionary, near: Vector2i, far: Vector2i, cheek_at: Vector2i,
		mouth_at: Vector2i, eye_colors: Dictionary, mouth_colors: Dictionary) -> void:
	Kit.eyes(cv, String(pose.get("eyes", "open")), near, far, eye_colors)
	Kit.cheek(cv, cheek_at)
	Kit.mouth(cv, String(pose.get("mouth", "smile")), mouth_at, mouth_colors)
