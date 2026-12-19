extends Control
## Cenario da batalha (somente visual): clareira de floresta vista de cima, na
## tela inteira. Copas escuras nos cantos (uma arvore grande no alto a esquerda),
## gramado com manchas de luz no meio, moitas, tufos e florzinhas; as duas
## criaturas ficam frente a frente no centro, cada uma com sua sombra.
##
## Desenhado em _draw() com retangulos de 1 px (pixel art: sem antialias, sem
## gradiente - PX-01/PX-04). Todas as cores sao tokens de scripts/art/palette.gd
## (PAL-01). Os pontos das criaturas (ENEMY_SPOT / PLAYER_SPOT) sao lidos por
## battle_scene.gd para posicionar os sprites.

const Palette := preload("res://scripts/art/palette.gd")

## Altura do campo: a tela toda (a HUD flutua por cima).
const FIELD_HEIGHT := 360
## Centro do sprite de cada criatura: o adversario um pouco acima e a direita,
## o jogador abaixo e a esquerda, frente a frente no meio da clareira.
const ENEMY_SPOT := Vector2(404.0, 146.0)
const PLAYER_SPOT := Vector2(238.0, 212.0)
## Os pes ficam ~27 px abaixo do centro do sprite (mesma medida das folhas).
const FEET_OFFSET := 27.0
## Sombra de ator sob cada criatura (PX-08).
const SHADOW_RADIUS := Vector2(22.0, 5.0)
## Manchas de luz do gramado: [centro, raio].
const LIGHT_PATCHES: Array = [
	[Vector2(320, 190), Vector2(250, 120)],
	[Vector2(250, 250), Vector2(120, 50)],
	[Vector2(430, 160), Vector2(110, 46)],
]
## Copas escuras na borda: [centro, raio].
const CANOPIES: Array = [
	[Vector2(40, 20), Vector2(150, 96)],
	[Vector2(190, -10), Vector2(90, 38)],
	[Vector2(330, -16), Vector2(70, 30)],
	[Vector2(640, 40), Vector2(70, 80)],
	[Vector2(600, 380), Vector2(120, 60)],
	[Vector2(-10, 300), Vector2(50, 80)],
]
## Moitas redondas: [centro, raio].
const BUSHES: Array = [
	[Vector2(120, 168), 13.0], [Vector2(560, 150), 15.0], [Vector2(320, 300), 12.0],
	[Vector2(470, 262), 10.0], [Vector2(178, 300), 9.0], [Vector2(520, 70), 11.0],
]
const TUFT_COUNT := 70
const FLOWER_COUNT := 26
const SCATTER_SEED := 4127


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _draw() -> void:
	_r(0, 0, size.x, FIELD_HEIGHT, Palette.FOREST_GRASS_DARK)
	for patch: Array in LIGHT_PATCHES:
		_ellipse(patch[0], patch[1], Palette.FOREST_GRASS_BASE)
	for patch: Array in LIGHT_PATCHES:
		_ellipse(patch[0] + Vector2(-10, -6), patch[1] * Vector2(0.72, 0.62), Palette.FOREST_GRASS_LIGHT)
	_draw_scatter()
	for bush: Array in BUSHES:
		_bush(bush[0], bush[1])
	_draw_big_tree()
	for canopy: Array in CANOPIES:
		_canopy(canopy[0], canopy[1])
	for spot: Vector2 in [ENEMY_SPOT, PLAYER_SPOT]:
		_ellipse(spot + Vector2(0, FEET_OFFSET), SHADOW_RADIUS, Palette.FOREST_MOSS_DARK)


## Tufos de grama e florzinhas espalhados (semente fixa: sempre o mesmo campo).
func _draw_scatter() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SCATTER_SEED
	for i in TUFT_COUNT:
		var p := Vector2(rng.randi_range(10, int(size.x) - 10), rng.randi_range(60, FIELD_HEIGHT - 6))
		_r(p.x - 2, p.y, 5, 1, Palette.FOREST_BLADE_DARK)
		_r(p.x - 2, p.y - 2, 1, 2, Palette.FOREST_BLADE_MID)
		_r(p.x, p.y - 3, 1, 3, Palette.FOREST_BLADE_HIGHLIGHT)
		_r(p.x + 2, p.y - 2, 1, 2, Palette.FOREST_BLADE_MID)
	var petals: Array[Color] = [Palette.FLOWER_PINK, Palette.FLOWER_YELLOW, Palette.HUD_PAPER_LIGHT]
	for i in FLOWER_COUNT:
		var p := Vector2(rng.randi_range(20, int(size.x) - 20), rng.randi_range(80, FIELD_HEIGHT - 10))
		var petal: Color = petals[i % petals.size()]
		_r(p.x - 1, p.y, 3, 1, petal)
		_r(p.x, p.y - 1, 1, 3, petal)
		_r(p.x, p.y, 1, 1, Palette.FLOWER_PINK_CENTER)


## Moita: massa escura, miolo medio e brilho no alto a esquerda (luz de cima-esquerda).
func _bush(center: Vector2, radius: float) -> void:
	_ellipse(center + Vector2(1, 3), Vector2(radius + 1, radius * 0.6), Palette.FOREST_MOSS_DARK)
	_ellipse(center, Vector2(radius + 1, radius * 0.85 + 1), Palette.FOREST_LEAF_OUTLINE)
	_ellipse(center, Vector2(radius, radius * 0.85), Palette.FOREST_LEAF_DARK)
	_ellipse(center + Vector2(-2, -2), Vector2(radius * 0.7, radius * 0.6), Palette.FOREST_LEAF_MID)
	_ellipse(center + Vector2(-radius * 0.35, -radius * 0.35), Vector2(radius * 0.3, radius * 0.22), Palette.FOREST_LEAF_LIGHT)


## Copa escura de borda: varias bolas sobrepostas, com o contorno escuro por baixo.
func _canopy(center: Vector2, radius: Vector2) -> void:
	_ellipse(center + Vector2(0, 6), radius + Vector2(4, 4), Palette.FOREST_MOSS_DARK)
	_ellipse(center, radius + Vector2(2, 2), Palette.FOREST_LEAF_OUTLINE)
	_ellipse(center, radius, Palette.FOREST_LEAF_DEEP)
	for k in 5:
		var a: float = -2.6 + float(k) * 0.9
		var c: Vector2 = center + Vector2(cos(a) * radius.x * 0.55, sin(a) * radius.y * 0.5)
		_ellipse(c, radius * 0.38, Palette.FOREST_LEAF_DARK)
		_ellipse(c + Vector2(-3, -3), radius * 0.2, Palette.FOREST_LEAF_MID)


## Arvore grande no alto a esquerda: tronco e raizes saindo da copa.
func _draw_big_tree() -> void:
	var base := Vector2(96, 92)
	_ellipse(base + Vector2(10, 14), Vector2(46, 12), Palette.FOREST_MOSS_DARK)
	for root: Array in [[-30, 10], [-14, 16], [18, 15], [34, 8]]:
		var tip: Vector2 = base + Vector2(root[0], root[1])
		for t in 12:
			var f: float = float(t) / 11.0
			var p: Vector2 = base.lerp(tip, f)
			var half: float = lerpf(5.0, 1.0, f)
			_r(round(p.x - half), round(p.y), round(half * 2.0), 2, Palette.FOREST_TRUNK_DARK)
			_r(round(p.x - half + 1), round(p.y), maxf(1.0, round(half)), 1, Palette.FOREST_TRUNK)
	_r(base.x - 9, base.y - 40, 18, 44, Palette.FOREST_TRUNK_DARK)
	_r(base.x - 8, base.y - 40, 12, 44, Palette.FOREST_TRUNK)
	_r(base.x - 6, base.y - 40, 3, 44, Palette.FOREST_TRUNK_LIGHT)


func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
	if w > 0 and h > 0:
		draw_rect(Rect2(x, y, w, h), color)


## Elipse cheia rasterizada por linhas de 1 px (centro do pixel), sem antialias.
func _ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	if radius.x <= 0.0 or radius.y <= 0.0:
		return
	var y0: int = int(floor(center.y - radius.y))
	var y1: int = int(ceil(center.y + radius.y))
	for y in range(y0, y1 + 1):
		var dy: float = (float(y) + 0.5 - center.y) / radius.y
		if absf(dy) > 1.0:
			continue
		var half: float = radius.x * sqrt(1.0 - dy * dy)
		var x0: int = int(round(center.x - half))
		var x1: int = int(round(center.x + half))
		if x1 > x0:
			draw_rect(Rect2(x0, y, x1 - x0, 1), color)
