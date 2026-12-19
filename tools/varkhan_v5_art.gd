extends RefCounted
## Varkhan V5 (conceito "chibi", ultima tentativa de direcao): mesmo filhote de
## raposa de fogo, agora com proporcao de brinquedo - cabeca ~60% da altura,
## olhos gigantes, corpo curto e patas tocos - e o fogo como parte do corpo:
## pontas das orelhas em brasa e cauda-pincel que termina em chama.
## Desenho original do projeto; reaproveita as primitivas e o sombreado cel do
## V4 (tools/varkhan_v4_art.gd). 64x64 nativo, olhando para a direita.

const V4 := preload("res://tools/varkhan_v4_art.gd")
const VarkhanArt := preload("res://tools/varkhan_art.gd")
const Palette := preload("res://scripts/art/palette.gd")
const N := 64 * 64


## Pose parada (respiracao: `bob` desce tronco e cabeca 1 px).
static func idle(bob: int = 0) -> Image:
	return draw({"bob": bob})


## Corpo 64x64 numa pose. Chaves (todas opcionais):
##   bob    0..3  desce tronco/cabeca (agachar, respirar); os pes ficam no chao
##   droop  0..1  orelhas caidas (dano, derrota)
##   eyes   open|angry|closed|shut|sad|x
##   mouth  smile|open|grit|roar|o|flat
##   flame  escala da chama da cauda (0 = apagada)
##   sway   inclinacao extra da chama
##   tail   deslocamento horizontal da ponta da cauda (px)
static func draw(pose: Dictionary) -> Image:
	var bob: int = int(pose.get("bob", 0))
	var droop: float = float(pose.get("droop", 0.0))
	var flame: float = float(pose.get("flame", 1.0))
	var sway: float = float(pose.get("sway", 0.0))
	var r: Dictionary = V4.ramps()
	var P: Dictionary = VarkhanArt.PAL
	var ember: Array = [P["fire_rim"], P["fire_mid"], P["fire_hot"], P["cream"]]
	var cv = V4.Canvas.new()
	var b := Vector2(0, bob)

	# -- cauda-pincel: grossa, sobe atras do corpo; ponta creme vira chama
	var t0 := Vector2(19, 46)
	var t1 := Vector2(2, 46)
	var t2 := Vector2(7.0 + float(pose.get("tail", 0.0)), 29.0 + float(bob) * 0.5)
	var tail: PackedByteArray = V4.tube(t0, t1, t2, 9.0, 8.5, 0.0, 1.0, b)
	var tip: PackedByteArray = V4.inter(V4.tube(t0, t1, t2, 9.0, 8.5, 0.8, 1.0, b), tail)
	V4.paint(cv, tail, r["fur"], [0.3, -0.5, Vector2(1.0, 0.5)], [[tip, r["cream"]]])
	if flame > 0.05:
		V4.paint_flame(cv, t2 + b + Vector2(0.5, -2.5), 5.0 * minf(flame, 1.25), 14.0 * flame, 0.3 + sway, r)

	# -- patas de longe (lado da sombra)
	var far_back: PackedByteArray = V4.union(V4.poly([Vector2(15, 48), Vector2(20, 48), Vector2(20, 57), Vector2(15, 57)]),
			V4.ellipse(Vector2(17, 57.5), Vector2(3.0, 1.5)))
	V4.paint(cv, far_back, r["fur_far"], [0.3, -2.0, Vector2(0.4, 1.0)], [[V4.inter(far_back, V4.below(54)), r["sock_far"]]])
	var far_front: PackedByteArray = V4.union(V4.poly([Vector2(42, 47), Vector2(47, 47), Vector2(47.5, 57), Vector2(42.5, 57)]),
			V4.ellipse(Vector2(45.5, 57.5), Vector2(3.0, 1.5)))
	V4.paint(cv, far_front, r["fur_far"], [0.3, -2.0, Vector2(0.4, 1.0)], [[V4.inter(far_front, V4.below(54)), r["sock_far"]]])

	# -- corpo curto e redondo + barriga creme
	var body: PackedByteArray = V4.poly([Vector2(17, 43), Vector2(22, 38), Vector2(40, 37), Vector2(47, 41),
			Vector2(48.5, 48), Vector2(45, 53), Vector2(22, 53.5), Vector2(16.5, 49)], b)
	var belly: PackedByteArray = V4.ellipse(Vector2(37, 47.5) + b, Vector2(7.5, 5.5))
	V4.paint(cv, body, r["fur"], [0.3, -0.55, Vector2(0.2, 1.0)], [[V4.inter(belly, body), r["cream"]]])

	# -- patas de perto: coxa + pe; pata da frente toco
	var haunch: PackedByteArray = V4.union(V4.ellipse(Vector2(23, 48.5) + b, Vector2(6.5, 5.5)),
			V4.ellipse(Vector2(21.5, 57.3), Vector2(4.6, 1.8)))
	haunch = V4.union(haunch, V4.poly([Vector2(17.5, 51), Vector2(25, 51), Vector2(25, 57), Vector2(17.5, 57)]))
	V4.paint(cv, haunch, r["fur"], [0.4, -2.0, Vector2(0.55, 1.0)], [[V4.inter(haunch, V4.below(54)), r["sock"]]], false)
	var front: PackedByteArray = V4.union(V4.poly([Vector2(34.5, 47), Vector2(40.5, 47), Vector2(40.5, 57), Vector2(34.5, 57)]),
			V4.ellipse(Vector2(38, 57.4), Vector2(4.4, 1.8)))
	V4.paint(cv, front, r["fur"], [0.45, -2.0, Vector2(1.0, 0.3)], [[V4.inter(front, V4.below(54)), r["sock"]]])
	for x: int in [36, 39, 19, 22]:
		V4.px(cv, x, 57, r["sock"][0])

	# -- orelhas grandes com pontas em brasa
	# orelhas caidas: a ponta desce e abre para fora (droop 0..1)
	var db := Vector2(-6.0, 9.0) * droop
	var df := Vector2(6.0, 9.0) * droop
	var ear_back: PackedByteArray = V4.poly([Vector2(17, 22), Vector2(11, 2) + db, Vector2(14, 1) + db, Vector2(29, 13)], b)
	var ear_front: PackedByteArray = V4.poly([Vector2(38, 12), Vector2(50, 0) + df, Vector2(52.5, 1.5) + df, Vector2(50, 22)], b)
	var tip_back: PackedByteArray = V4.inter(ear_back, V4.poly([Vector2(-8, -8), Vector2(22, -8), Vector2(18, 8), Vector2(-8, 10)], b + db))
	var tip_front: PackedByteArray = V4.inter(ear_front, V4.poly([Vector2(42, -8), Vector2(72, -8), Vector2(72, 9), Vector2(46, 7)], b + df))
	V4.paint(cv, ear_back, r["fur_far"], [0.4, -2.0, Vector2(1.0, 0.4)], [[tip_back, ember]])
	V4.paint(cv, ear_front, r["fur"], [0.35, -0.5, Vector2(1.0, 0.2)], [[tip_front, ember]])
	V4.fill(cv, V4.poly([Vector2(41, 13), Vector2(48.5, 6) + df * 0.7, Vector2(48, 17)], b), r["ear_in"][2], ear_front)
	V4.fill(cv, V4.poly([Vector2(45, 12), Vector2(48.5, 7) + df * 0.7, Vector2(48, 17)], b), r["ear_in"][1], ear_front)
	V4.fill(cv, V4.poly([Vector2(19, 17), Vector2(15, 8) + db * 0.7, Vector2(25, 14)], b), r["ear_in"][1], ear_back)

	# -- cabecao: cranio redondo + tufo da bochecha + focinho curto
	var skull: PackedByteArray = V4.ellipse(Vector2(33, 25) + b, Vector2(17, 14))
	var tuft: PackedByteArray = V4.poly([Vector2(21, 26), Vector2(12, 32), Vector2(16, 33.5), Vector2(12.5, 38.5), Vector2(17, 42), Vector2(26, 38)], b)
	var snout: PackedByteArray = V4.ellipse(Vector2(44, 32) + b, Vector2(6.5, 4.5))
	var head: PackedByteArray = V4.union(V4.union(skull, tuft), snout)
	var low_face: PackedByteArray = V4.poly([Vector2(10, 31), Vector2(24, 32.5), Vector2(34, 30), Vector2(44, 27.5),
			Vector2(64, 27.5), Vector2(64, 44), Vector2(10, 44)], b)
	V4.paint(cv, head, r["fur"], [0.45, -0.55, Vector2(0.45, 1.0)], [[V4.inter(low_face, head), r["cream"]]])
	# sombra da cabeca no peito
	var body_fur: PackedByteArray = body.duplicate()
	for i in N:
		if belly[i] != 0:
			body_fur[i] = 0
	V4.fill(cv, V4.ellipse(Vector2(32, 38.5) + b, Vector2(12, 2)), r["fur"][1], body_fur)
	# marca de brasa na testa
	V4.stamp(cv, 31, 12 + bob, [".Y.", "YFY", ".Y."], {"Y": P["fire_hot"], "F": P["cream"]})

	# -- olhos gigantes (o de perto maior), olhando para a direita
	_draw_eyes(cv, r, P, String(pose.get("eyes", "open")), bob)
	# bochecha rosa (idioma do protagonista)
	V4.stamp(cv, 21, 30 + bob, ["PPP", ".PP"], {"P": Palette.FLOWER_PINK})
	# nariz e boca
	V4.stamp(cv, 48, 29 + bob, ["NNN", ".N."], {"N": r["ink"]})
	_draw_mouth(cv, r, String(pose.get("mouth", "smile")), bob)

	V4.outline(cv, r["ink"])
	return cv.img


const EYE_NEAR: Array = [
	"..OOOO..",
	".OWEEEO.",
	"OWEEEEEO",
	"OWEHHEEO",
	"OWEHHEEO",
	"OWEEEEEO",
	"OWEEEHEO",
	"OWELLLEO",
	".OWEEEO.",
	"..OOOO..",
]
const EYE_FAR: Array = [
	"..OOO.",
	".OWEEO",
	"OWEEEO",
	"OWHHEO",
	"OWHHEO",
	"OWEEEO",
	"OWEEHO",
	"OWLLEO",
	".OWEO.",
	"..OO..",
]
## Olhos fechados/expressivos: tracos de tinta sobre o pelo (x, y relativos ao
## canto do olho de perto em (23, 18) e do de longe em (36, 18)).
const EYE_LINES := {
	"closed": [[[1, 6], [2, 5], [3, 4], [4, 4], [5, 4], [6, 5], [7, 6]], [[1, 6], [2, 5], [3, 4], [4, 5], [5, 6]]],
	"sad": [[[1, 4], [2, 5], [3, 5], [4, 5], [5, 5], [6, 5], [7, 4]], [[1, 4], [2, 5], [3, 5], [4, 5], [5, 4]]],
	"shut": [[[2, 2], [3, 3], [4, 4], [5, 5], [4, 6], [3, 7], [2, 8]], [[5, 2], [4, 3], [3, 4], [2, 5], [3, 6], [4, 7], [5, 8]]],
	"x": [[[2, 3], [6, 3], [3, 4], [5, 4], [4, 5], [3, 6], [5, 6], [2, 7], [6, 7]],
		[[1, 3], [5, 3], [2, 4], [4, 4], [3, 5], [2, 6], [4, 6], [1, 7], [5, 7]]],
}


static func _draw_eyes(cv, r: Dictionary, P: Dictionary, kind: String, bob: int) -> void:
	var ek := {"O": r["ink"], "W": r["white"], "E": r["eye"], "H": r["white"], "L": P["fire_rim"]}
	if EYE_LINES.has(kind):
		var lines: Array = EYE_LINES[kind]
		for k in 2:
			var ox: int = 23 if k == 0 else 36
			for pt: Array in lines[k]:
				V4.px(cv, ox + int(pt[0]), 18 + bob + int(pt[1]), r["ink"])
				V4.px(cv, ox + int(pt[0]), 18 + bob + int(pt[1]) + 1, r["ink"])
		return
	V4.stamp(cv, 23, 18 + bob, EYE_NEAR, ek)
	V4.stamp(cv, 36, 18 + bob, EYE_FAR, ek)
	if kind == "angry":
		# sobrancelha em V: corta o alto dos olhos na diagonal, descendo para o nariz
		for x in range(22, 32):
			var cut: int = 18 + bob + int(floor(float(x - 22) * 0.45))
			for y in range(16 + bob, cut + 1):
				V4.px(cv, x, y, r["fur"][2])
			V4.px(cv, x, cut + 1, r["ink"])
		for x in range(35, 43):
			var cut2: int = 18 + bob + int(floor(float(42 - x) * 0.45))
			for y in range(16 + bob, cut2 + 1):
				V4.px(cv, x, y, r["fur"][2])
			V4.px(cv, x, cut2 + 1, r["ink"])


const MOUTHS := {
	"smile": [[39, 33], ["O........", ".OMMMMMO.", "..OTTTO..", "...OOO..."]],
	"open": [[39, 33], ["O.......", ".OMMMMO.", ".OMMMMO.", ".OMTTMO.", "..OOOO.."]],
	"roar": [[38, 32], ["OO.......", ".OMMMMMO.", ".OMMMMMO.", ".OMMMMMO.", ".OMTTTMO.", "..OOOOO.."]],
	"grit": [[39, 33], [".OOOOOO.", ".OWWWWO.", ".OOOOOO."]],
	"o": [[41, 33], [".OO.", "OMMO", "OMMO", ".OO."]],
	"flat": [[40, 34], ["OOOOO"]],
}


static func _draw_mouth(cv, r: Dictionary, kind: String, bob: int) -> void:
	var m: Array = MOUTHS.get(kind, MOUTHS["smile"])
	var at: Array = m[0]
	V4.stamp(cv, int(at[0]), int(at[1]) + bob, m[1],
		{"O": r["fur"][0], "M": r["mouth"], "T": r["tongue"], "W": r["white"]})
