extends RefCounted
## Kit do estilo V5 "chibi" (definido no Varkhan, tools/varkhan_v5_art.gd):
## olhos gigantes com brilho quadrado, bochecha rosa do protagonista, bocas
## expressivas e contorno INK_DARK. As primitivas de mascara e o sombreado cel
## continuam em tools/varkhan_v4_art.gd (V4.poly, V4.ellipse, V4.tube, V4.paint).
##
## Todas as criaturas do V5 usam este kit, para o rosto ser o mesmo idioma em
## todas: o que muda e' a silhueta e a rampa de cor de cada uma.

const V4 := preload("res://tools/varkhan_v4_art.gd")
const Palette := preload("res://scripts/art/palette.gd")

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
## Tracos de tinta dos olhos fechados/expressivos, relativos ao canto do olho.
const EYE_LINES := {
	"closed": [[[1, 6], [2, 5], [3, 4], [4, 4], [5, 4], [6, 5], [7, 6]], [[1, 6], [2, 5], [3, 4], [4, 5], [5, 6]]],
	"sad": [[[1, 4], [2, 5], [3, 5], [4, 5], [5, 5], [6, 5], [7, 4]], [[1, 4], [2, 5], [3, 5], [4, 5], [5, 4]]],
	"shut": [[[2, 2], [3, 3], [4, 4], [5, 5], [4, 6], [3, 7], [2, 8]], [[5, 2], [4, 3], [3, 4], [2, 5], [3, 6], [4, 7], [5, 8]]],
	"x": [[[2, 3], [6, 3], [3, 4], [5, 4], [4, 5], [3, 6], [5, 6], [2, 7], [6, 7]],
		[[1, 3], [5, 3], [2, 4], [4, 4], [3, 5], [2, 6], [4, 6], [1, 7], [5, 7]]],
}
const MOUTHS := {
	"smile": ["O........", ".OMMMMMO.", "..OTTTO..", "...OOO..."],
	"open": ["O.......", ".OMMMMO.", ".OMMMMO.", ".OMTTMO.", "..OOOO.."],
	"roar": ["OO.......", ".OMMMMMO.", ".OMMMMMO.", ".OMMMMMO.", ".OMTTTMO.", "..OOOOO.."],
	"grit": [".OOOOOO.", ".OWWWWO.", ".OOOOOO."],
	"o": ["..OO.", ".OMMO", ".OMMO", "..OO."],
	"flat": [".OOOOO"],
	"cat": ["O...O...O", ".OOO.OOO."],
}


## Olhos do kit. `near`/`far` = canto superior esquerdo de cada olho.
## colors: ink, white, eye, iris (linha colorida no pe' da iris), lid (cor da
## pele para cortar o alto no olhar bravo).
## Cantos dos olhos do ultimo desenho (usado pelo icone 32x32, tools/v5_icon.gd).
static var last_eyes: Array[Vector2i] = []


static func eyes(cv, kind: String, near: Vector2i, far: Vector2i, colors: Dictionary) -> void:
	last_eyes = [near, far]
	var ink: Color = colors["ink"]
	if EYE_LINES.has(kind):
		var lines: Array = EYE_LINES[kind]
		for k in 2:
			var o: Vector2i = near if k == 0 else far
			for pt: Array in lines[k]:
				V4.px(cv, o.x + int(pt[0]), o.y + int(pt[1]), ink)
				V4.px(cv, o.x + int(pt[0]), o.y + int(pt[1]) + 1, ink)
		return
	var ek := {"O": ink, "W": colors["white"], "E": colors["eye"], "H": colors["white"], "L": colors["iris"]}
	V4.stamp(cv, near.x, near.y, EYE_NEAR, ek)
	V4.stamp(cv, far.x, far.y, EYE_FAR, ek)
	if kind == "angry":
		var lid: Color = colors["lid"]
		for x in range(near.x - 1, near.x + 9):
			var cut: int = near.y + int(floor(float(x - near.x + 1) * 0.45))
			for y in range(near.y - 2, cut + 1):
				V4.px(cv, x, y, lid)
			V4.px(cv, x, cut + 1, ink)
		for x in range(far.x - 1, far.x + 7):
			var cut2: int = far.y + int(floor(float(far.x + 6 - x) * 0.45))
			for y in range(far.y - 2, cut2 + 1):
				V4.px(cv, x, y, lid)
			V4.px(cv, x, cut2 + 1, ink)


## Boca do kit em `at`. colors: line, mouth, tongue, white.
static func mouth(cv, kind: String, at: Vector2i, colors: Dictionary) -> void:
	var rows: Array = MOUTHS.get(kind, MOUTHS["smile"])
	V4.stamp(cv, at.x, at.y, rows,
		{"O": colors["line"], "M": colors["mouth"], "T": colors["tongue"], "W": colors["white"]})


## Bochecha rosa do protagonista (FLOWER_PINK), 3+2 px.
static func cheek(cv, at: Vector2i) -> void:
	V4.stamp(cv, at.x, at.y, ["PPP", ".PP"], {"P": Palette.FLOWER_PINK})
