extends Control
## Cenario da batalha (somente visual): borda de floresta ao fundo, gramado em
## faixas que alargam para perto da camera e duas arenas de terra - a do
## adversario no alto a direita e a do jogador embaixo a esquerda.
##
## Desenhado em _draw() linha a linha (retangulos de 1 px de altura), entao as
## bordas sao pixel art de verdade: sem antialias, sem gradiente (PX-01/PX-04).
## Todas as cores sao tokens de scripts/art/palette.gd (PAL-01).
## Os pontos das criaturas (ENEMY_SPOT / PLAYER_SPOT) sao lidos por
## battle_scene.gd para posicionar sprites e sombras no centro de cada arena.

const Palette := preload("res://scripts/art/palette.gd")

## Altura da area do campo (o resto da tela e' a barra de comandos).
const FIELD_HEIGHT := 264
const TREELINE_Y := 46
## Centro de cada arena (elipse de terra) na tela 640x360.
const ENEMY_ARENA := Vector2(468.0, 122.0)
const ENEMY_ARENA_RADIUS := Vector2(76.0, 17.0)
const PLAYER_ARENA := Vector2(150.0, 238.0)
const PLAYER_ARENA_RADIUS := Vector2(94.0, 21.0)
## Centro do sprite 64x64 de cada criatura (os pes caem perto do centro da arena).
const ENEMY_SPOT := Vector2(468.0, 96.0)
const PLAYER_SPOT := Vector2(150.0, 210.0)
## Sombra de ator sob cada criatura (PX-08), em cor solida da terra.
const SHADOW_RADIUS := Vector2(22.0, 4.0)
## Faixas do gramado: alturas crescentes (perspectiva) a partir da borda da floresta.
const STRIPES: Array[int] = [8, 10, 12, 15, 18, 22, 27, 33, 40, 48]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _draw() -> void:
	_draw_meadow()
	_draw_treeline()
	_draw_arena(ENEMY_ARENA, ENEMY_ARENA_RADIUS)
	_draw_arena(PLAYER_ARENA, PLAYER_ARENA_RADIUS)
	_draw_tufts()


func _draw_meadow() -> void:
	draw_rect(Rect2(0, 0, size.x, FIELD_HEIGHT), Palette.GRASS_DARK)
	var y: int = TREELINE_Y
	var light := false
	for h in STRIPES:
		draw_rect(Rect2(0, y, size.x, h), Palette.GRASS_LIGHT if light else Palette.GRASS_BASE)
		y += h
		light = not light
	if y < FIELD_HEIGHT:
		draw_rect(Rect2(0, y, size.x, FIELD_HEIGHT - y), Palette.GRASS_LIGHT if light else Palette.GRASS_BASE)


## Mata ao fundo: faixa escura + copas redondas em duas camadas, com brilho no
## alto-esquerda de algumas copas (luz de cima-esquerda, PX-05).
func _draw_treeline() -> void:
	draw_rect(Rect2(0, 0, size.x, TREELINE_Y - 10), Palette.PINE_DEEP)
	var x := -10
	var i := 0
	while x < int(size.x) + 20:
		var r: float = 12.0 + float((i * 7) % 5) * 2.0
		_ellipse(Vector2(x, TREELINE_Y - 14 - (i % 3) * 3), Vector2(r, r * 0.9), Palette.PINE_DARK)
		x += 22 + (i * 5) % 9
		i += 1
	x = 4
	i = 0
	while x < int(size.x) + 20:
		var r2: float = 10.0 + float((i * 3) % 4) * 2.0
		var c := Vector2(x, TREELINE_Y - 6 - (i % 2) * 3)
		_ellipse(c, Vector2(r2, r2 * 0.8), Palette.PINE_MID)
		_ellipse(c + Vector2(-r2 * 0.35, -r2 * 0.35), Vector2(r2 * 0.35, r2 * 0.25), Palette.PINE_LIGHT)
		x += 26 + (i * 7) % 11
		i += 1
	# pe da mata: linha de sombra que assenta as copas no gramado
	draw_rect(Rect2(0, TREELINE_Y, size.x, 2), Palette.FOREST_GRASS_DARK)


## Arena: aro de terra escura, miolo de terra e brilho de cima-esquerda.
func _draw_arena(center: Vector2, radius: Vector2) -> void:
	_ellipse(center + Vector2(0, 2), radius + Vector2(2, 1), Palette.GRASS_DARK)
	_ellipse(center, radius, Palette.SOIL_EDGE)
	_ellipse(center, radius - Vector2(2, 2), Palette.DIRT_DARK)
	_ellipse(center + Vector2(-2, -1), radius - Vector2(8, 5), Palette.DIRT_BASE)
	_ellipse(center + Vector2(-radius.x * 0.18, -radius.y * 0.22), radius * Vector2(0.55, 0.42), Palette.DIRT_LIGHT)
	_ellipse(center + Vector2(0, 1), SHADOW_RADIUS, Palette.DIRT_SHADOW)


## Tufos de grama na borda das arenas (moldes fixos, deterministico).
func _draw_tufts() -> void:
	for arena: Array in [[ENEMY_ARENA, ENEMY_ARENA_RADIUS], [PLAYER_ARENA, PLAYER_ARENA_RADIUS]]:
		var c: Vector2 = arena[0]
		var r: Vector2 = arena[1]
		for k in 7:
			var t: float = -0.95 + float(k) * 0.32
			var x: float = c.x + r.x * t
			var y: float = c.y + r.y * sqrt(maxf(0.0, 1.0 - t * t)) - 1.0
			_tuft(Vector2(round(x), round(y)))


func _tuft(p: Vector2) -> void:
	draw_rect(Rect2(p.x - 3, p.y - 1, 7, 2), Palette.TALL_GRASS_DARK)
	draw_rect(Rect2(p.x - 2, p.y - 3, 1, 2), Palette.TALL_GRASS_MID)
	draw_rect(Rect2(p.x, p.y - 4, 1, 3), Palette.TALL_GRASS_LIGHT)
	draw_rect(Rect2(p.x + 2, p.y - 3, 1, 2), Palette.TALL_GRASS_MID)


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
