class_name FineFx
extends RefCounted
## Pincel dos efeitos em pixel fino (2026-12-27): particulas, projeteis e ondas
## de art/effects/, com 2 pixels de arte por pixel do mundo. Quem chama e' o
## _draw() do efeito (BattleFx, ToolFx, Fishing); aqui nao ha estado.
## Rejeitado: GPUParticles2D, que nao da' semente fixa nem os mesmos tempos de antes.

const PARTICLES := preload("res://art/effects/particles.png")
const SHOTS := preload("res://art/effects/shots.png")
const RIPPLE := preload("res://art/effects/ripple.png")
const UNIT := 0.5

## Linha de cada material em particles.png.
enum Kind { STAR, FLAME, DROP, LEAF, ROCK, GLINT, DUST, CHIP, DIRT, SPARK, SOUL, SHADE }

const CELL := 16.0
## Tamanho (px do mundo) a partir do qual cada desenho e' usado, do maior ao menor.
const STAGES := [4.5, 3.2, 2.0]
const SHOT_CELL := 48.0
const SHOT_FRAMES := 4
## Meio do projetil dentro do quadro (o rastro fica atras).
const SHOT_CENTER := Vector2(30, 24)
const SHOT_FPS := 14.0
const RIPPLE_CELL := Vector2(48, 24)
const RIPPLE_FRAMES := 6
## Trocas por segundo entre as duas variacoes: e' o que faz a peca girar no ar.
const SPIN := 9.0


## Uma particula de `size` px do mundo. GLINT e' branca: `tint` da' a cor.
static func particle(item: CanvasItem, at: Vector2, kind: Kind, size: float, age: float, tint := Color.WHITE) -> void:
	var column := STAGES.size()
	for i in STAGES.size():
		if size >= STAGES[i]:
			column = i
			break
	var cell := Rect2(Vector2(column * 2 + int(age * SPIN) % 2, kind) * CELL, Vector2.ONE * CELL)
	var half := CELL * UNIT * 0.5
	item.draw_texture_rect_region(PARTICLES, Rect2(snap(at) - Vector2.ONE * half, Vector2.ONE * half * 2.0), cell, tint)


## Projetil (linha de shots.png, ver BattleFx.SHOT_ROWS), virado para onde vai.
static func shot(item: CanvasItem, at: Vector2, row: int, age: float, to_left: bool) -> void:
	var cell := Rect2(Vector2(int(age * SHOT_FPS) % SHOT_FRAMES, row) * SHOT_CELL, Vector2.ONE * SHOT_CELL)
	item.draw_set_transform(snap(at), 0.0, Vector2(-1.0 if to_left else 1.0, 1.0))
	item.draw_texture_rect_region(SHOTS, Rect2(-SHOT_CENTER * UNIT, cell.size * UNIT), cell)
	item.draw_set_transform(Vector2.ZERO)


## Onda na agua: `t` de 0 (fechada) a 1 (aberta e sumindo).
static func ripple(item: CanvasItem, at: Vector2, t: float, alpha: float) -> void:
	var frame := clampi(int(t * RIPPLE_FRAMES), 0, RIPPLE_FRAMES - 1)
	var cell := Rect2(Vector2(frame * RIPPLE_CELL.x, 0), RIPPLE_CELL)
	item.draw_texture_rect_region(RIPPLE, Rect2(snap(at) - RIPPLE_CELL * UNIT * 0.5, RIPPLE_CELL * UNIT), cell, Color(Color.WHITE, alpha))


## Curva de pixels finos de `from` a `to`, com `sag` px de barriga; `width` em pixels de arte.
static func strand(item: CanvasItem, from: Vector2, to: Vector2, sag: float, color: Color, width := 1.0) -> void:
	var steps := maxi(1, int(maxf(absf(to.x - from.x), absf(to.y - from.y)) / UNIT) + int(absf(sag) * 2.0))
	var last := Vector2.INF
	for i in steps + 1:
		var t := float(i) / steps
		var at := snap(from.lerp(to, t) + Vector2(0, sin(t * PI) * sag))
		if at != last:
			item.draw_rect(Rect2(at, Vector2.ONE * UNIT * width), color)
		last = at


## Encaixa na grade do pixel fino.
static func snap(at: Vector2) -> Vector2:
	return at.snappedf(UNIT)
