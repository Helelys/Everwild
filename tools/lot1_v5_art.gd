extends RefCounted
## Lote 1 do estilo V5 "chibi": Nerith, Sylvarn e Kaedron (os outros tres
## iniciais), no mesmo idioma do Varkhan V5 - corpo 64x64 nativo, olhando
## para a direita, cabeca grande, olhos gigantes do kit (tools/chibi_kit.gd),
## bochecha rosa, contorno INK_DARK e sombreado cel do V4.
##
## Identidade mantida do V2 (tools/<id>_art.gd): Nerith = agua-viva da lagoa
## (agua + planta), Sylvarn = besourinho-broto com chifre, Kaedron = boneco de
## treino de madeira com alvo no peito. Cores: o PAL de cada criatura no V2
## (literais de MONSTER_ART) + tokens da paleta. Nenhum hex novo.
##
## Cada `draw_*` recebe a mesma pose do Varkhan V5 (bob, eyes, mouth, ...),
## para as animacoes reaproveitarem o mesmo esquema.

const V4 := preload("res://tools/varkhan_v4_art.gd")
const Kit := preload("res://tools/chibi_kit.gd")
const Palette := preload("res://scripts/art/palette.gd")
const NerithArt := preload("res://tools/nerith_art.gd")
const SylvarnArt := preload("res://tools/sylvarn_art.gd")
const KaedronArt := preload("res://tools/kaedron_art.gd")
const N := 64 * 64

const SHADE_BODY := [0.35, -0.55, Vector2(0.45, 1.0)]
const SHADE_LIMB := [0.4, -2.0, Vector2(0.55, 1.0)]


static func draw(id: StringName, pose: Dictionary) -> Image:
	match id:
		&"nerith":
			return draw_nerith(pose)
		&"sylvarn":
			return draw_sylvarn(pose)
		_:
			return draw_kaedron(pose)


# ------------------------------------------------------------------ Nerith

## Agua-viva da lagoa: sino grande (a cabeca e' o corpo), saia ondulada,
## quatro tentaculos curtos que enrolam na ponta, folha de vitoria-regia no
## alto e manchinhas verdes luminosas.
static func draw_nerith(pose: Dictionary) -> Image:
	var P: Dictionary = NerithArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var wave: float = float(pose.get("sway", 0.0))
	var water: Array = [P["deep"], P["dark"], P["mid"], P["light"]]
	var water_far: Array = [P["deep"], P["deep"], P["dark"], P["mid"]]
	var bright: Array = [P["dark"], P["light"], P["highlight"], P["belly"]]
	var leaf: Array = [Palette.LEAF_DARK, Palette.MOSS, Palette.MOSS_LIGHT, P["accent"]]
	var cv = V4.Canvas.new()

	# tentaculos de tras (mais escuros), depois os da frente
	var tips: Array = [[20.0, -1.0, true], [41.0, 1.0, true], [26.0, -1.0, false], [36.0, 1.0, false]]
	for t: Array in tips:
		var x0: float = t[0]
		var dir: float = t[1]
		var sway: float = wave * dir
		var p0 := Vector2(x0, 40) + b
		var p1 := Vector2(x0 + dir * 2.0 + sway, 49) + b * 0.6
		var p2 := Vector2(x0 + dir * 5.5 + sway * 1.5, 54) + b * 0.3
		var ten: PackedByteArray = V4.tube(p0, p1, p2, 4.5, 2.6)
		ten = V4.union(ten, V4.ellipse(p2 + Vector2(dir * 1.0, -1.5), Vector2(2.2, 2.0)))
		V4.paint(cv, ten, water_far if t[2] else water, SHADE_LIMB, [], not t[2])

	# sino: domo + saia de ondas
	var dome: PackedByteArray = V4.inter(V4.ellipse(Vector2(32, 27) + b, Vector2(20, 17.5)),
			V4.poly([Vector2(0, 0), Vector2(64, 0), Vector2(64, 39), Vector2(0, 39)], b))
	for k in 7:
		dome = V4.union(dome, V4.ellipse(Vector2(14.5 + k * 5.8, 39) + b, Vector2(3.4, 3.0)))
	var low: PackedByteArray = V4.poly([Vector2(8, 30), Vector2(22, 33), Vector2(36, 32), Vector2(50, 29),
			Vector2(60, 28), Vector2(60, 46), Vector2(4, 46)], b)
	V4.paint(cv, dome, water, SHADE_BODY, [[V4.inter(low, dome), bright]])
	# janela de brilho no alto (agua translucida)
	V4.fill(cv, V4.ellipse(Vector2(20, 17) + b, Vector2(4.5, 3.2)), P["highlight"], dome)
	V4.fill(cv, V4.ellipse(Vector2(19, 16) + b, Vector2(2.0, 1.4)), P["white"], dome)
	# manchas verdes luminosas
	for s: Vector2 in [Vector2(46, 18), Vector2(50, 25), Vector2(14, 27)]:
		V4.stamp(cv, int(s.x), int(s.y) + bob, [".A.", "AGA", ".A."], {"A": P["accent_sh"], "G": P["accent"]})

	# folha de vitoria-regia no alto, com o recorte virado para a frente
	var pad: PackedByteArray = V4.ellipse(Vector2(34, 10.5) + b, Vector2(10, 3.4))
	var notch: PackedByteArray = V4.poly([Vector2(34, 10.5), Vector2(46, 8), Vector2(46, 13)], b)
	for i in N:
		if notch[i] != 0:
			pad[i] = 0
	V4.paint(cv, pad, leaf, [0.5, -0.3, Vector2(0.2, 1.0)])
	V4.fill(cv, V4.poly([Vector2(26, 10), Vector2(33, 9), Vector2(33, 10)], b), Palette.LEAF_HIGHLIGHT, pad)
	# gotinha que pinga da folha
	V4.paint(cv, V4.union(V4.ellipse(Vector2(25, 6) + b, Vector2(2.2, 2.2)),
			V4.poly([Vector2(23.5, 5.5), Vector2(25, 1.5), Vector2(26.5, 5.5)], b)), bright, [0.5, -0.5, Vector2(0.5, 1.0)])

	_face(cv, pose, Vector2i(22, 19 + bob), Vector2i(36, 19 + bob), Vector2i(20, 30 + bob),
		Vector2i(35, 32 + bob), {"ink": Palette.INK_DARK, "white": P["white"], "eye": P["eye"],
		"iris": P["glow"], "lid": P["mid"]}, {"line": P["deep"], "mouth": P["outline"],
		"tongue": Palette.FLOWER_PINK, "white": P["white"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# ----------------------------------------------------------------- Sylvarn

## Besourinho-broto: cabecao redondo com rosto claro, chifre que enrola como
## um broto e termina em folha, carapaca de joaninha com
## sutura, florzinha e folhas nas costas, perninhas tocos.
static func draw_sylvarn(pose: Dictionary) -> Image:
	var P: Dictionary = SylvarnArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var sway: float = float(pose.get("sway", 0.0))
	var shell: Array = [P["outline"], P["deep"], P["dark"], P["mid"]]
	var skin: Array = [P["deep"], P["dark"], P["mid"], P["light"]]
	var skin_far: Array = [P["outline"], P["deep"], P["dark"], P["mid"]]
	var face: Array = [P["dark"], P["light"], P["highlight"], P["belly"]]
	var leaf: Array = [Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT]
	var cv = V4.Canvas.new()

	# perninhas de longe
	for x: float in [14.0, 31.0]:
		var leg: PackedByteArray = V4.union(V4.poly([Vector2(x, 48), Vector2(x + 4, 48), Vector2(x + 4.5, 57), Vector2(x + 0.5, 57)]),
				V4.ellipse(Vector2(x + 2.5, 57.5), Vector2(3.0, 1.4)))
		V4.paint(cv, leg, skin_far, SHADE_LIMB)
	# carapaca (de tras, em cima do abdomen)
	var body: PackedByteArray = V4.ellipse(Vector2(23, 42) + b, Vector2(15, 12))
	V4.paint(cv, body, shell, SHADE_BODY)
	# sutura e brilho da carapaca
	for i in 9:
		V4.px(cv, 25 - i, 31 + bob + i, P["outline"])
	V4.fill(cv, V4.poly([Vector2(12, 39), Vector2(15, 34), Vector2(18, 33), Vector2(14, 40)], b), P["light"], body)
	V4.fill(cv, V4.ellipse(Vector2(15, 35.5) + b, Vector2(1.2, 1.0)), P["highlight"], body)
	# florzinha na carapaca
	V4.stamp(cv, 26, 42 + bob, [".A.", "AYA", ".A."], {"A": P["accent"], "Y": P["petal"]})
	# folhas nas costas (broto)
	V4.paint(cv, V4.poly([Vector2(17, 31), Vector2(7, 25), Vector2(10, 22), Vector2(19, 29)], b), leaf, SHADE_BODY)
	V4.paint(cv, V4.poly([Vector2(19, 30), Vector2(17, 20), Vector2(21, 19), Vector2(22, 29)], b), leaf, SHADE_BODY)
	# perninhas de perto
	for x: float in [20.0, 35.0]:
		var leg2: PackedByteArray = V4.union(V4.poly([Vector2(x, 47), Vector2(x + 5, 47), Vector2(x + 5.5, 57), Vector2(x + 0.5, 57)]),
				V4.ellipse(Vector2(x + 3, 57.4), Vector2(3.6, 1.6)))
		V4.paint(cv, leg2, skin, SHADE_LIMB, [[V4.inter(leg2, V4.below(55)), skin_far]], false)

	# cabecao + rosto claro
	var head: PackedByteArray = V4.ellipse(Vector2(40, 31) + b, Vector2(14, 12.5))
	var low: PackedByteArray = V4.poly([Vector2(24, 29), Vector2(33, 30), Vector2(44, 27), Vector2(60, 24),
			Vector2(60, 46), Vector2(24, 46)], b)
	V4.paint(cv, head, skin, SHADE_BODY, [[V4.inter(low, head), face]])
	# chifre-broto: sobe da testa, enrola para tras e termina em folha
	var horn: PackedByteArray = V4.tube(Vector2(45, 21) + b, Vector2(52, 10) + b, Vector2(45, 6) + b, 5.5, 2.5)
	V4.paint(cv, horn, skin, [0.45, -0.4, Vector2(0.9, 0.6)])
	var horn_leaf: PackedByteArray = V4.poly([Vector2(45, 6), Vector2(37, 1), Vector2(34, 3), Vector2(39, 7.5)], b + Vector2(sway, 0))
	V4.paint(cv, horn_leaf, leaf, SHADE_BODY)
	_face(cv, pose, Vector2i(32, 24 + bob), Vector2i(45, 24 + bob), Vector2i(30, 35 + bob),
		Vector2i(43, 35 + bob), {"ink": Palette.INK_DARK, "white": P["belly"], "eye": P["eye"],
		"iris": P["mid"], "lid": P["mid"]}, {"line": P["deep"], "mouth": P["outline"],
		"tongue": P["accent"], "white": P["belly"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# ----------------------------------------------------------------- Kaedron

## Boneco de treino de madeira em versao filhote: cabeca de tora redonda com
## veios e um brotinho no alto, poste curto com o alvo pintado no peito,
## travessa de bracos com corda e base de toco.
static func draw_kaedron(pose: Dictionary) -> Image:
	var P: Dictionary = KaedronArt.PAL
	var bob: int = int(pose.get("bob", 0))
	var b := Vector2(0, bob)
	var arm: float = float(pose.get("arm", 0.0))
	var wood: Array = [P["deep"], P["dark"], P["mid"], P["light"]]
	var wood_far: Array = [P["outline"], P["deep"], P["dark"], P["mid"]]
	var face: Array = [P["dark"], P["light"], P["highlight"], P["belly"]]
	var rope: Array = [P["outline"], P["rope"], P["deep"], P["dark"]]
	var leaf: Array = [Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_LIGHT, Palette.LEAF_HIGHLIGHT]
	var cv = V4.Canvas.new()

	# base de toco
	var stump: PackedByteArray = V4.union(V4.ellipse(Vector2(32, 55.5), Vector2(14, 3.2)),
			V4.poly([Vector2(19, 52), Vector2(45, 52), Vector2(46, 55.5), Vector2(18, 55.5)]))
	V4.paint(cv, stump, wood_far, [0.3, -2.0, Vector2(0.4, 1.0)])
	V4.fill(cv, V4.ellipse(Vector2(32, 52.5), Vector2(12, 1.6)), P["dark"], stump)
	# poste (corpo curto) com o alvo
	var post: PackedByteArray = V4.poly([Vector2(23, 36), Vector2(41, 36), Vector2(42, 53), Vector2(22, 53)], b * 0.5)
	V4.paint(cv, post, wood, SHADE_BODY)
	var tc := Vector2(33, 45) + b * 0.5
	V4.fill(cv, V4.ellipse(tc, Vector2(6.2, 5.6)), P["target"], post)
	V4.fill(cv, V4.ellipse(tc, Vector2(4.4, 3.9)), P["belly"], post)
	V4.fill(cv, V4.ellipse(tc, Vector2(2.6, 2.3)), P["target"], post)
	V4.fill(cv, V4.ellipse(tc + Vector2(-0.4, -0.4), Vector2(1.0, 1.0)), P["target_hi"], post)
	V4.fill(cv, V4.poly([tc + Vector2(1, 3), tc + Vector2(6.5, 1), tc + Vector2(5, 5), tc + Vector2(1, 6)]), P["target_sh"], post)

	# travessa dos bracos com nos nas pontas (gira um pouco com `arm`)
	var l := Vector2(10, 39 - arm) + b
	var r := Vector2(54, 38 + arm) + b
	var bar: PackedByteArray = V4.union(V4.tube(l, (l + r) * 0.5, r, 5.0, 5.0),
			V4.union(V4.ellipse(l, Vector2(3.6, 3.6)), V4.ellipse(r, Vector2(3.6, 3.6))))
	V4.paint(cv, bar, wood, [0.4, -0.6, Vector2(0.3, 1.0)])
	# amarracao de corda em X no meio
	V4.stamp(cv, 29, 35 + bob, ["RR...RR", ".RR.RR.", "..RRR..", ".RR.RR.", "RR...RR"],
		{"R": rope[1]})
	V4.stamp(cv, 29, 35 + bob, ["D......", "...D...", "......D"], {"D": rope[2]})

	# cabeca de tora + rosto claro + veios
	var head: PackedByteArray = V4.ellipse(Vector2(32, 23) + b, Vector2(17, 14))
	var low: PackedByteArray = V4.poly([Vector2(10, 28), Vector2(24, 30.5), Vector2(36, 29), Vector2(50, 26),
			Vector2(60, 25), Vector2(60, 44), Vector2(10, 44)], b)
	V4.paint(cv, head, wood, SHADE_BODY, [[V4.inter(low, head), face]])
	for g: Array in [[18, 13, 3], [16, 19, 4], [44, 13, 3]]:
		for i in int(g[2]):
			V4.px(cv, int(g[0]) + i, int(g[1]) + bob + (i % 2), P["dark"])
	# brotinho no alto da cabeca
	V4.paint(cv, V4.tube(Vector2(31, 10) + b, Vector2(31, 6) + b, Vector2(33, 3) + b, 1.8, 1.6), leaf, SHADE_LIMB, [], false)
	V4.paint(cv, V4.poly([Vector2(32, 5), Vector2(40, 1), Vector2(42, 3), Vector2(35, 7)], b), leaf, SHADE_BODY)
	V4.paint(cv, V4.poly([Vector2(31, 6), Vector2(24, 3), Vector2(23, 5), Vector2(29, 8)], b), leaf, SHADE_BODY)

	_face(cv, pose, Vector2i(23, 17 + bob), Vector2i(36, 17 + bob), Vector2i(21, 28 + bob),
		Vector2i(35, 30 + bob), {"ink": Palette.INK_DARK, "white": P["belly"], "eye": P["eye"],
		"iris": P["target"], "lid": P["mid"]}, {"line": P["deep"], "mouth": P["eye"],
		"tongue": P["target_hi"], "white": P["belly"]})
	V4.outline(cv, Palette.INK_DARK)
	return cv.img


# --------------------------------------------------------------- comum

static func _face(cv, pose: Dictionary, near: Vector2i, far: Vector2i, cheek_at: Vector2i,
		mouth_at: Vector2i, eye_colors: Dictionary, mouth_colors: Dictionary) -> void:
	Kit.eyes(cv, String(pose.get("eyes", "open")), near, far, eye_colors)
	Kit.cheek(cv, cheek_at)
	Kit.mouth(cv, String(pose.get("mouth", "smile")), mouth_at, mouth_colors)
