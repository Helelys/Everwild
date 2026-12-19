extends RefCounted
## Lote 3 do estilo V5 "chibi": Verdaryn, Elarion, Morvane, Ravok, Myrthalis e
## Draeven - as seis ultimas criaturas -, no mesmo idioma dos lotes 1 e 2:
## corpo 64x64 nativo olhando para a direita, cabeca grande, olhos do kit
## (tools/chibi_kit.gd), bochecha rosa, contorno INK_DARK, sombreado cel do V4.
##
## Identidade mantida do V2 (tools/<id>_art.gd): Verdaryn = guardiao-moita com
## coroa de folhas e flor na cauda, Elarion = gota d'agua com aureola de fogo e
## maos-orbe, Morvane = fera de couro com chifres, espinhos e cauda-clava,
## Ravok = panda com a haste de bambu no ombro, Myrthalis = sapo samurai com
## chapeu de vitoria-regia e espada de bambu, Draeven = macaco robo ninja com
## fornalha no peito e cachecol de fumaca. Cores: PAL de cada criatura no V2 +
## tokens da paleta. Nenhum hex novo.

const V4 := preload("res://tools/varkhan_v4_art.gd")
const Kit := preload("res://tools/chibi_kit.gd")
const Palette := preload("res://scripts/art/palette.gd")
const VerdarynArt := preload("res://tools/verdaryn_art.gd")
const ElarionArt := preload("res://tools/elarion_art.gd")
const MorvaneArt := preload("res://tools/morvane_art.gd")
const RavokArt := preload("res://tools/ravok_art.gd")
const MyrthalisArt := preload("res://tools/myrthalis_art.gd")
const DraevenArt := preload("res://tools/draeven_art.gd")
const N := 64 * 64

const SHADE_BODY := [0.35, -0.55, Vector2(0.45, 1.0)]
const SHADE_LIMB := [0.4, -2.0, Vector2(0.55, 1.0)]
const IDS: Array[StringName] = [&"verdaryn", &"elarion", &"morvane", &"ravok", &"myrthalis", &"draeven"]


static func draw(id: StringName, pose: Dictionary) -> Image:
	match id:
		&"verdaryn":
			return draw_verdaryn(pose)
		&"elarion":
			return draw_elarion(pose)
		&"morvane":
			return draw_morvane(pose)
		&"ravok":
			return draw_ravok(pose)
		&"myrthalis":
			return draw_myrthalis(pose)
		_:
			return draw_draeven(pose)


static func _feet(cv, xs: Array, ramp: Array, w: float = 5.0, top: float = 50.0, line: bool = true) -> void:
	for x: float in xs:
		var leg: PackedByteArray = V4.union(V4.poly([Vector2(x, top), Vector2(x + w, top), Vector2(x + w + 0.5, 57), Vector2(x + 0.5, 57)]),
				V4.ellipse(Vector2(x + w * 0.5 + 0.5, 57.4), Vector2(w * 0.5 + 1.0, 1.6)))
		V4.paint(cv, leg, ramp, SHADE_LIMB, [], line)


# ---------------------------------------------------------------- Verdaryn

## Guardiao-moita: bola de folhagem com borda recortada, coroa de tres folhas,
## cauda curta com um botao de flor amarela, pezinhos de terra.
static func draw_verdaryn(pose: Dictionary) -> Image:
	var P: Dictionary = VerdarynArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var sway: float = float(pose.get("sway", 0.0))
	var leaf: Array = [P["deep"], P["dark"], P["mid"], P["light"]]
	var leaf_far: Array = [P["outline"], P["deep"], P["dark"], P["mid"]]
	var face: Array = [P["dark"], P["highlight"], P["belly"], P["belly"]]
	var soil: Array = [P["soil_deep"], P["soil_dark"], P["soil"], P["soil_light"]]
	var cv = V4.Canvas.new()

	# cauda com botao de flor
	var tt := Vector2(7 + sway, 38) + b
	V4.paint(cv, V4.tube(Vector2(16, 48) + b, Vector2(6, 48) + b, tt, 6.0, 3.5), leaf_far, SHADE_LIMB)
	V4.paint(cv, V4.ellipse(tt + Vector2(0, -3), Vector2(4.0, 3.6)), [P["dry_gold"], P["flower"], Palette.FLOWER_YELLOW, Palette.PETAL_WHITE], [0.4, -0.4, Vector2(0.5, 1.0)])
	V4.stamp(cv, int(tt.x) - 1, int(tt.y) - 4, [".D.", "DOD"], {"D": P["dry_mid"], "O": P["dry_gold"]})
	_feet(cv, [17.0, 35.0], [P["soil_deep"], P["soil_deep"], P["soil_dark"], P["soil"]])
	# bola de folhagem com borda de folhas
	var body: PackedByteArray = V4.ellipse(Vector2(32, 36) + b, Vector2(19, 17))
	for k in 9:
		var ang: float = deg_to_rad(-200.0 + float(k) * 27.5)
		body = V4.union(body, V4.ellipse(Vector2(32, 36) + b + Vector2(cos(ang) * 18.5, sin(ang) * 16.0), Vector2(4.0, 3.6)))
	var low: PackedByteArray = V4.poly([Vector2(14, 34), Vector2(26, 37), Vector2(40, 35), Vector2(52, 31),
			Vector2(62, 30), Vector2(62, 60), Vector2(14, 60)], b)
	V4.paint(cv, body, leaf, SHADE_BODY, [[V4.inter(low, body), face]])
	# nervuras de folha nas costas
	for v: Array in [[Vector2(16, 30), 4], [Vector2(19, 24), 3]]:
		for i in int(v[1]):
			V4.px(cv, int(v[0].x) + i, int(v[0].y) + bob - i / 2, P["deep"])
	_feet(cv, [23.0, 41.0], soil, 5.5, 51.0, false)
	# coroa de tres folhas
	for c: Array in [[Vector2(28, 19), Vector2(21, 5), -1.0], [Vector2(33, 18), Vector2(34, 2), 0.0], [Vector2(38, 19), Vector2(46, 6), 1.0]]:
		var base: Vector2 = c[0] + b
		var tip: Vector2 = c[1] + b + Vector2(sway * 0.5, 0)
		var side: Vector2 = (tip - base).orthogonal().normalized() * 3.6
		V4.paint(cv, V4.poly([base, (base + tip) * 0.5 + side, tip, (base + tip) * 0.5 - side]), leaf, [0.4, -0.4, Vector2(0.6, 1.0)])

	_face(cv, pose, Vector2i(25, 26 + bob), Vector2i(38, 26 + bob), Vector2i(23, 37 + bob),
		Vector2i(38, 38 + bob), {"ink": Palette.INK_DARK, "white": P["belly"], "eye": P["eye"],
		"iris": P["accent"], "lid": P["mid"]}, {"line": P["deep"], "mouth": P["outline"],
		"tongue": Palette.FLOWER_PINK, "white": P["belly"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# ----------------------------------------------------------------- Elarion

## Gota de luz: corpo de gota com a ponta para cima, aureola dourada com
## chaminhas flutuando acima, duas maos-orbe soltas e aleta na base.
static func draw_elarion(pose: Dictionary) -> Image:
	var P: Dictionary = ElarionArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var sway: float = float(pose.get("sway", 0.0))
	var water: Array = [P["deep"], P["dark"], P["mid"], P["light"]]
	var bright: Array = [P["dark"], P["light"], P["highlight"], P["belly"]]
	var gold: Array = [Palette.GOLD_SHADE, P["gold"], P["gold_hi"], P["accent"]]
	var cv = V4.Canvas.new()
	var fire := {"flame": [Palette.GOLD_SHADE, P["fire"], P["gold_hi"], P["accent"]]}

	# aleta da base (atras)
	V4.paint(cv, V4.poly([Vector2(20, 50), Vector2(8, 54), Vector2(10, 47), Vector2(18, 45)], b), water, SHADE_LIMB)
	# gota: barriga redonda + ponta curva para tras
	var drop: PackedByteArray = V4.union(V4.ellipse(Vector2(32, 40) + b, Vector2(18, 15)),
			V4.poly([Vector2(16, 34), Vector2(25, 15), Vector2(30, 8), Vector2(34, 14), Vector2(46, 30)], b))
	var low: PackedByteArray = V4.poly([Vector2(12, 40), Vector2(26, 42), Vector2(40, 40), Vector2(52, 36),
			Vector2(62, 35), Vector2(62, 60), Vector2(12, 60)], b)
	V4.paint(cv, drop, water, SHADE_BODY, [[V4.inter(low, drop), bright]])
	V4.fill(cv, V4.ellipse(Vector2(21, 28) + b, Vector2(2.6, 4.0)), P["highlight"], drop)
	V4.fill(cv, V4.ellipse(Vector2(20.5, 27) + b, Vector2(1.0, 1.6)), P["belly"], drop)
	# aureola (anel) com chaminhas, um pouco a frente da ponta
	var ring_c := Vector2(37, 9) + b + Vector2(0, sway)
	var ring: PackedByteArray = V4.ellipse(ring_c, Vector2(11, 3.6))
	var hole: PackedByteArray = V4.ellipse(ring_c, Vector2(7.5, 1.6))
	for i in N:
		if hole[i] != 0:
			ring[i] = 0
	for fx: float in [-7.0, 0.0, 7.0]:
		V4.paint_flame(cv, ring_c + Vector2(fx, -2), 2.2, 6.0, 0.2, fire)
	V4.paint(cv, ring, gold, [0.5, -0.3, Vector2(0.3, 1.0)])
	# maos-orbe flutuantes
	for o: Vector2 in [Vector2(9, 40), Vector2(56, 39)]:
		V4.paint(cv, V4.ellipse(o + b + Vector2(0, -sway), Vector2(3.8, 3.8)), bright, [0.5, -0.4, Vector2(0.5, 1.0)])

	_face(cv, pose, Vector2i(25, 29 + bob), Vector2i(38, 29 + bob), Vector2i(23, 40 + bob),
		Vector2i(37, 41 + bob), {"ink": Palette.INK_DARK, "white": P["belly"], "eye": P["eye"],
		"iris": P["gold"], "lid": P["mid"]}, {"line": P["deep"], "mouth": P["outline"],
		"tongue": Palette.FLOWER_PINK, "white": P["belly"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# ----------------------------------------------------------------- Morvane

## Fera de couro filhote: cabecao com dois chifres curvos, corpo atarracado
## com espinhos nas costas, pernas de coluna com cascos e cauda com clava.
static func draw_morvane(pose: Dictionary) -> Image:
	var P: Dictionary = MorvaneArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var sway: float = float(pose.get("sway", 0.0))
	var hide: Array = [P["deep"], P["dark"], P["mid"], P["light"]]
	var hide_far: Array = [P["outline"], P["deep"], P["dark"], P["mid"]]
	var face: Array = [P["mid"], P["light"], P["highlight"], P["belly"]]
	var horn: Array = [P["dark"], P["light"], P["highlight"], P["belly"]]
	var spike: Array = [P["outline"], P["accent"], P["accent"], P["highlight"]]
	var cv = V4.Canvas.new()

	# cauda com clava
	var tt := Vector2(6 + sway, 38) + b
	V4.paint(cv, V4.tube(Vector2(16, 45) + b, Vector2(6, 48) + b, tt, 6.0, 4.0), hide_far, SHADE_LIMB)
	V4.paint(cv, V4.ellipse(tt, Vector2(4.5, 4.0)), hide_far, SHADE_LIMB)
	for s: Vector2 in [Vector2(-4, -3), Vector2(1, -5), Vector2(-5, 2)]:
		V4.stamp(cv, int(tt.x + s.x), int(tt.y + s.y), ["S"], {"S": P["accent"]})
	_feet(cv, [14.0, 31.0], [P["outline"], P["outline"], P["deep"], P["dark"]], 5.5, 47.0)
	# espinhos das costas
	for k in 4:
		var bx: float = 13.0 + k * 5.0
		var by: float = 35.0 - k * 1.5
		V4.paint(cv, V4.poly([Vector2(bx - 2.5, by + 2), Vector2(bx - 1.5, by - 6), Vector2(bx + 2.5, by + 1)], b), spike, [0.4, -0.4, Vector2(0.5, 1.0)])
	# corpo atarracado
	var body: PackedByteArray = V4.ellipse(Vector2(25, 43) + b, Vector2(15, 10))
	V4.paint(cv, body, hide, SHADE_BODY, [[V4.inter(body, V4.below(48 + bob)), face]])
	# placa de couro no flanco
	V4.fill(cv, V4.poly([Vector2(15, 41), Vector2(22, 38), Vector2(25, 42), Vector2(18, 45)], b), P["dark"], body)
	# pernas da frente com cascos
	for x: float in [20.0, 37.0]:
		var leg: PackedByteArray = V4.union(V4.poly([Vector2(x, 48), Vector2(x + 6, 48), Vector2(x + 6, 57), Vector2(x, 57)]),
				V4.ellipse(Vector2(x + 3, 57.4), Vector2(4.0, 1.6)))
		V4.paint(cv, leg, hide, SHADE_LIMB, [[V4.inter(leg, V4.below(54)), [P["outline"], P["deep"], P["accent"], P["highlight"]]]], false)
	# chifre de tras
	V4.paint(cv, V4.tube(Vector2(32, 22) + b, Vector2(24, 19) + b, Vector2(25, 11) + b, 5.5, 2.0), [P["deep"], P["mid"], P["light"], P["highlight"]], [0.45, -0.4, Vector2(0.8, 0.6)])
	# cabecao + focinho claro
	var head: PackedByteArray = V4.union(V4.ellipse(Vector2(39, 31) + b, Vector2(14, 12.5)),
			V4.ellipse(Vector2(49, 36) + b, Vector2(7, 6)))
	var low: PackedByteArray = V4.poly([Vector2(24, 32), Vector2(34, 33), Vector2(44, 30), Vector2(62, 27),
			Vector2(62, 48), Vector2(24, 48)], b)
	V4.paint(cv, head, hide, SHADE_BODY, [[V4.inter(low, head), face]])
	V4.stamp(cv, 52, 34 + bob, ["N.N"], {"N": P["deep"]})
	# chifre da frente
	V4.paint(cv, V4.tube(Vector2(45, 21) + b, Vector2(54, 19) + b, Vector2(55, 11) + b, 6.0, 2.2), horn, [0.45, -0.4, Vector2(0.8, 0.6)])
	# topete de espinhos curtos
	V4.paint(cv, V4.poly([Vector2(36, 20), Vector2(38, 14), Vector2(41, 19)], b), spike, [0.4, -0.4, Vector2(0.5, 1.0)])

	_face(cv, pose, Vector2i(30, 24 + bob), Vector2i(43, 24 + bob), Vector2i(28, 35 + bob),
		Vector2i(42, 39 + bob), {"ink": Palette.INK_DARK, "white": P["belly"], "eye": P["eye"],
		"iris": P["accent"], "lid": P["mid"]}, {"line": P["deep"], "mouth": P["outline"],
		"tongue": P["accent"], "white": P["belly"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# ------------------------------------------------------------------- Ravok

## Panda sentado: corpo redondo branco, manchas escuras nos olhos, orelhas
## redondas, bracos escuros segurando a haste de bambu atravessada no ombro.
static func draw_ravok(pose: Dictionary) -> Image:
	var P: Dictionary = RavokArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var swing: float = float(pose.get("sway", 0.0)) * 2.0
	var dark: Array = [P["outline"], P["fur_deep"], P["fur_dark"], P["fur_mid"]]
	var white: Array = [P["white_dark"], P["white_mid"], P["white"], P["white"]]
	var bamboo: Array = [P["bamboo_deep"], P["bamboo_dark"], P["bamboo_mid"], P["bamboo_light"]]
	var cv = V4.Canvas.new()

	# haste de bambu atras (do pe' esquerdo ate acima do ombro direito)
	var s0 := Vector2(6, 52) + b
	var s1 := Vector2(56, 6 - swing) + b
	V4.paint(cv, V4.tube(s0, (s0 + s1) * 0.5, s1, 4.5, 4.5), bamboo, [0.4, -0.5, Vector2(0.2, 1.0)])
	for t: float in [0.28, 0.55, 0.82]:
		var p: Vector2 = s0.lerp(s1, t)
		V4.stamp(cv, int(p.x) - 1, int(p.y) - 1, ["DD", "DD"], {"D": P["bamboo_deep"]})
	# folhinhas na ponta
	V4.paint(cv, V4.poly([s1, s1 + Vector2(7, -1), s1 + Vector2(3, 2)]), [Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_LIGHT, P["bamboo_hi"]], [0.4, -0.4, Vector2(0.5, 1.0)])
	# pes escuros com almofada rosa
	for x: float in [16.0, 37.0]:
		V4.paint(cv, V4.ellipse(Vector2(x + 4, 55.5), Vector2(6.0, 3.0)), dark, SHADE_LIMB)
		V4.stamp(cv, int(x) + 3, 55, ["PP"], {"P": P["accent"]})
	# corpo branco redondo (sentado)
	var body: PackedByteArray = V4.ellipse(Vector2(30, 44) + b, Vector2(16, 11))
	V4.paint(cv, body, white, SHADE_BODY)
	# faixa escura do ombro/bracos
	var arms: PackedByteArray = V4.inter(V4.poly([Vector2(10, 36), Vector2(50, 36), Vector2(48, 44), Vector2(12, 44)], b), body)
	V4.fill(cv, arms, P["fur_dark"])
	V4.fill(cv, V4.inter(arms, V4.below(42 + bob)), P["fur_deep"])
	# mao da frente segurando o bambu
	V4.paint(cv, V4.ellipse(s0.lerp(s1, 0.62) + Vector2(1, 2), Vector2(4.2, 3.8)), dark, SHADE_LIMB)
	# orelhas
	V4.paint(cv, V4.ellipse(Vector2(20, 12) + b, Vector2(5, 5)), dark, SHADE_LIMB)
	V4.paint(cv, V4.ellipse(Vector2(43, 12) + b, Vector2(5, 5)), dark, SHADE_LIMB)
	# cabecao branco + focinho
	var head: PackedByteArray = V4.union(V4.ellipse(Vector2(32, 25) + b, Vector2(17, 13.5)),
			V4.ellipse(Vector2(45, 31) + b, Vector2(6, 4.5)))
	V4.paint(cv, head, white, SHADE_BODY)
	# manchas escuras dos olhos (o olho do kit fica dentro)
	V4.fill(cv, V4.ellipse(Vector2(27, 23) + b, Vector2(6.5, 6.5)), P["fur_deep"], head)
	V4.fill(cv, V4.ellipse(Vector2(39.5, 23) + b, Vector2(5.0, 6.5)), P["fur_deep"], head)
	V4.stamp(cv, 48, 29 + bob, ["NNN", ".N."], {"N": P["outline"]})

	_face(cv, pose, Vector2i(23, 18 + bob), Vector2i(36, 18 + bob), Vector2i(21, 30 + bob),
		Vector2i(38, 33 + bob), {"ink": P["outline"], "white": P["white"], "eye": P["eye"],
		"iris": P["accent"], "lid": P["fur_deep"]}, {"line": P["fur_dark"], "mouth": P["outline"],
		"tongue": P["accent"], "white": P["white"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# --------------------------------------------------------------- Myrthalis

## Sapo samurai filhote: corpo largo e baixo, cabecao com chapeu de
## vitoria-regia (recorte e flor rosa), papo claro, cinto de cipo, espada de
## bambu na cintura e pes de nadadeira.
static func draw_myrthalis(pose: Dictionary) -> Image:
	var P: Dictionary = MyrthalisArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var sway: float = float(pose.get("sway", 0.0))
	var teal: Array = [P["teal_deep"], P["teal_dark"], P["teal_mid"], P["teal_light"]]
	var teal_far: Array = [P["outline"], P["teal_deep"], P["teal_dark"], P["teal_mid"]]
	var belly: Array = [P["teal_mid"], P["teal_hi"], P["belly"], P["belly"]]
	var leaf: Array = [P["leaf_deep"], P["leaf_dark"], P["leaf_mid"], P["leaf_light"]]
	var bamboo: Array = [P["leaf_deep"], P["bamboo_dark"], P["bamboo_mid"], P["leaf_hi"]]
	var cv = V4.Canvas.new()

	# espada de bambu na cintura (atras do corpo, cabo para a esquerda)
	V4.paint(cv, V4.tube(Vector2(6, 38) + b, Vector2(20, 44) + b, Vector2(40, 52) + b, 3.4, 3.0), bamboo, [0.4, -0.5, Vector2(0.2, 1.0)])
	V4.stamp(cv, 9, 38 + bob, ["GGG", "GGG"], {"G": P["gold"]})
	# pes de nadadeira de longe
	V4.paint(cv, V4.poly([Vector2(14, 52), Vector2(8, 57.5), Vector2(20, 58), Vector2(21, 52)]), teal_far, SHADE_LIMB)
	# corpo largo + papo claro
	var body: PackedByteArray = V4.ellipse(Vector2(30, 46) + b * 0.5, Vector2(18, 10))
	var papo: PackedByteArray = V4.ellipse(Vector2(36, 48) + b * 0.5, Vector2(10, 6.5))
	V4.paint(cv, body, teal, SHADE_BODY, [[V4.inter(papo, body), belly]])
	# cinto de cipo com no'
	var belt: PackedByteArray = V4.inter(V4.poly([Vector2(10, 41), Vector2(52, 41), Vector2(52, 43.5), Vector2(10, 43.5)], b * 0.5), body)
	V4.fill(cv, belt, P["bamboo_mid"])
	V4.stamp(cv, 44, 41 + bob / 2, ["KK", "KK", ".K", ".K"], {"K": P["bamboo_dark"]})
	# pes de nadadeira da frente
	V4.paint(cv, V4.poly([Vector2(36, 52), Vector2(31, 58), Vector2(46, 58.3), Vector2(44, 52)]), teal, SHADE_LIMB, [], false)
	V4.stamp(cv, 35, 57, ["D...D...D"], {"D": P["teal_deep"]})
	# cabecao de sapo
	var head: PackedByteArray = V4.ellipse(Vector2(33, 30) + b, Vector2(19, 11.5))
	var low: PackedByteArray = V4.poly([Vector2(12, 32), Vector2(26, 35), Vector2(40, 34), Vector2(54, 30),
			Vector2(62, 29), Vector2(62, 46), Vector2(12, 46)], b)
	V4.paint(cv, head, teal, SHADE_BODY, [[V4.inter(low, head), belly]])
	# chapeu de vitoria-regia (kasa) com recorte e flor
	var hat: PackedByteArray = V4.union(V4.ellipse(Vector2(31, 17) + b, Vector2(18, 4.2)),
			V4.ellipse(Vector2(31, 14) + b, Vector2(8, 4.5)))
	var notch: PackedByteArray = V4.poly([Vector2(31, 17), Vector2(14, 13), Vector2(14, 19)], b)
	for i in N:
		if notch[i] != 0:
			hat[i] = 0
	V4.paint(cv, hat, leaf, [0.45, -0.3, Vector2(0.3, 1.0)])
	for i in 6:
		V4.px(cv, 33 + i * 2, 17 + bob - (i % 2), P["leaf_dark"])
	V4.stamp(cv, 41 + int(sway), 10 + bob, [".P.", "PGP", ".P."], {"P": P["pink"], "G": P["gold"]})

	_face(cv, pose, Vector2i(24, 22 + bob), Vector2i(37, 22 + bob), Vector2i(22, 33 + bob),
		Vector2i(37, 35 + bob), {"ink": Palette.INK_DARK, "white": P["belly"], "eye": P["eye"],
		"iris": P["gold"], "lid": P["teal_mid"]}, {"line": P["teal_deep"], "mouth": P["outline"],
		"tongue": P["accent"], "white": P["belly"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# ----------------------------------------------------------------- Draeven

## Macaco robo ninja filhote: capuz de aco com pontas para tras e rosto claro,
## fornalha redonda acesa no peito, cachecol de fumaca, bracos longos com
## garras e cauda enrolada.
static func draw_draeven(pose: Dictionary) -> Image:
	var P: Dictionary = DraevenArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var sway: float = float(pose.get("sway", 0.0))
	var steel: Array = [P["steel_deep"], P["steel_dark"], P["steel_mid"], P["steel_light"]]
	var steel_far: Array = [P["outline"], P["steel_deep"], P["steel_dark"], P["steel_mid"]]
	var face: Array = [P["steel_dark"], P["smoke_mid"], P["smoke_light"], P["smoke_hi"]]
	var smoke: Array = [P["smoke_dark"], P["smoke_mid"], P["smoke_light"], P["smoke_hi"]]
	var fire: Array = [P["fire_deep"], P["fire_mid"], P["fire_light"], P["fire_core"]]
	var cv = V4.Canvas.new()

	# cauda enrolada atras
	V4.paint(cv, V4.tube(Vector2(16, 47) + b, Vector2(2, 46) + b, Vector2(6, 32) + b, 3.6, 3.0), steel_far, SHADE_LIMB)
	V4.paint(cv, V4.tube(Vector2(6, 32) + b, Vector2(9, 27) + b, Vector2(12, 31) + b, 3.0, 2.6), steel_far, SHADE_LIMB)
	# cachecol de fumaca saindo da nuca
	var sc: PackedByteArray = V4.tube(Vector2(22, 33) + b, Vector2(11, 30 + sway) + b, Vector2(3, 36 + sway * 2.0) + b, 6.0, 3.0)
	V4.paint(cv, sc, smoke, [0.45, -0.4, Vector2(0.5, 1.0)])
	# braco de tras (longo, ate o chao)
	V4.paint(cv, V4.tube(Vector2(20, 40) + b, Vector2(15, 48) + b, Vector2(16, 56.5), 4.0, 3.4), steel_far, SHADE_LIMB)
	_feet(cv, [21.0], steel_far, 4.5, 49.0)
	# corpinho com fornalha
	var body: PackedByteArray = V4.ellipse(Vector2(30, 45) + b, Vector2(12, 9.5))
	V4.paint(cv, body, steel, SHADE_BODY)
	var furnace_c := Vector2(33, 46) + b
	V4.fill(cv, V4.ellipse(furnace_c, Vector2(5.4, 5.0)), P["steel_deep"], body)
	V4.fill(cv, V4.ellipse(furnace_c, Vector2(4.2, 3.8)), fire[1], body)
	V4.fill(cv, V4.ellipse(furnace_c + Vector2(0, 0.5), Vector2(2.6, 2.4)), fire[2], body)
	V4.fill(cv, V4.ellipse(furnace_c + Vector2(0, 0.8), Vector2(1.2, 1.1)), fire[3], body)
	for gx in 3:
		V4.px(cv, int(furnace_c.x) - 2 + gx * 2, int(furnace_c.y) - 3, P["steel_deep"])
	_feet(cv, [33.0], steel, 5.0, 50.0, false)
	# braco da frente com garra de tres dedos
	var hand := Vector2(47, 53) + b * 0.5
	V4.paint(cv, V4.tube(Vector2(40, 40) + b, Vector2(46, 45) + b, hand, 4.2, 3.6), steel, SHADE_LIMB)
	V4.stamp(cv, int(hand.x) - 2, int(hand.y) + 2, ["S.S.S"], {"S": P["steel_deep"]})
	# capuz de aco com pontas varridas para tras + rosto claro
	var hood: PackedByteArray = V4.union(V4.ellipse(Vector2(34, 25) + b, Vector2(16, 13.5)),
			V4.poly([Vector2(20, 18), Vector2(6, 10), Vector2(18, 26)], b))
	hood = V4.union(hood, V4.poly([Vector2(22, 14), Vector2(12, 3), Vector2(27, 13)], b))
	V4.paint(cv, hood, steel, SHADE_BODY)
	var face_m: PackedByteArray = V4.inter(V4.ellipse(Vector2(38, 28) + b, Vector2(11.5, 9.5)), hood)
	V4.paint(cv, face_m, face, SHADE_BODY, [], false)
	# visor de brasa na testa
	V4.stamp(cv, 31, 16 + bob, ["FFFFFFFFFF", ".HHHHHHHH."], {"F": fire[1], "H": fire[2]})

	_face(cv, pose, Vector2i(29, 22 + bob), Vector2i(42, 22 + bob), Vector2i(28, 32 + bob),
		Vector2i(41, 33 + bob), {"ink": Palette.INK_DARK, "white": P["smoke_hi"], "eye": P["eye"],
		"iris": P["fire_mid"], "lid": P["smoke_light"]}, {"line": P["steel_dark"], "mouth": P["fire_deep"],
		"tongue": P["fire_light"], "white": P["smoke_hi"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# --------------------------------------------------------------- comum

static func _face(cv, pose: Dictionary, near: Vector2i, far: Vector2i, cheek_at: Vector2i,
		mouth_at: Vector2i, eye_colors: Dictionary, mouth_colors: Dictionary) -> void:
	Kit.eyes(cv, String(pose.get("eyes", "open")), near, far, eye_colors)
	Kit.cheek(cv, cheek_at)
	Kit.mouth(cv, String(pose.get("mouth", "smile")), mouth_at, mouth_colors)
