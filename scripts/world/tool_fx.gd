class_name ToolFx
extends Node2D
## Efeito de impacto das ferramentas (2026-12-20), um para cada uma, como nos
## jogos de fazenda de referencia:
##   - machado (KIND_WOOD): lascas de madeira saltando para os lados e caindo;
##   - picareta (KIND_STONE): faiscas claras rapidas e pedrinhas cinza;
##   - enxada (KIND_DIRT): torroes de terra e poeira baixa;
##   - foice (KIND_LEAF): folhas que sobem e caem devagar, balancando;
##   - regador (KIND_WATER): gotas que espirram em coroa e um anel de agua no chao.
## Particulas de 1 px desenhadas em _draw, com gravidade, que somem sozinhas.
## So' cores da paleta. Semente fixa por efeito (sempre igual).

const Palette := preload("res://scripts/art/palette.gd")

const KIND_WOOD: StringName = &"wood"
const KIND_STONE: StringName = &"stone"
const KIND_WATER: StringName = &"water"
const KIND_DIRT: StringName = &"dirt"
const KIND_LEAF: StringName = &"leaf"

const GRAVITY := 260.0
const LIFETIME := 0.45
const LEAF_GRAVITY := 90.0
const RING_TIME := 0.3

## Cada particula: [posicao, velocidade, cor, tamanho, vida].
var _parts: Array = []
var _time: float = 0.0
var _kind: StringName = KIND_WOOD


## Cria o efeito em `position` (coordenadas globais) dentro de `parent`.
static func spawn(parent: Node, at: Vector2, kind: StringName) -> ToolFx:
	if parent == null:
		return null
	var fx := ToolFx.new()
	fx.name = "ToolFx_%s" % kind
	fx._kind = kind
	fx.z_index = 5
	parent.add_child(fx)
	fx.global_position = at
	fx._emit()
	return fx


func get_kind() -> StringName:
	return _kind


func _emit() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(_kind)
	match _kind:
		KIND_WOOD:
			for i in 7:
				var col: Color = [Palette.WOOD_LIGHT, Palette.TRUNK, Palette.TRUNK_LIGHT][i % 3]
				_add(Vector2(rng.randf_range(-60, 60), rng.randf_range(-90, -40)), col, Vector2(2, 1) if i % 2 == 0 else Vector2(1, 2))
		KIND_STONE:
			for i in 6:
				_add(Vector2(rng.randf_range(-90, 90), rng.randf_range(-80, -20)),
					Palette.GOLD_BRIGHT if i % 2 == 0 else Palette.PETAL_WHITE, Vector2.ONE, 0.18)
			for i in 5:
				_add(Vector2(rng.randf_range(-50, 50), rng.randf_range(-70, -30)),
					[Palette.ROCK_LIGHT, Palette.ROCK_MID, Palette.ROCK_DARK][i % 3], Vector2(2, 2))
		KIND_DIRT:
			for i in 10:
				_add(Vector2(rng.randf_range(-55, 55), rng.randf_range(-85, -30)),
					[Palette.SOIL_DRY, Palette.SOIL_DRY_RIDGE, Palette.SOIL_WET][i % 3],
					Vector2(2, 2) if i % 3 == 0 else Vector2.ONE)
			for i in 4:
				_add(Vector2(rng.randf_range(-30, 30), rng.randf_range(-20, -8)), Palette.DIRT_LIGHT, Vector2(2, 1), 0.25)
		KIND_LEAF:
			for i in 9:
				_add(Vector2(rng.randf_range(-45, 45), rng.randf_range(-55, -20)),
					[Palette.LEAF_DARK, Palette.LEAF_MID, Palette.LEAF_LIGHT][i % 3],
					Vector2(2, 1) if i % 2 == 0 else Vector2(1, 2))
		KIND_WATER:
			for i in 9:
				var angle := PI + PI * (float(i) + 0.5) / 9.0
				var speed := rng.randf_range(35, 60)
				_add(Vector2(cos(angle), sin(angle)) * speed + Vector2(0, -25),
					Palette.ELEM_WATER if i % 3 != 0 else Palette.WET_GLINT, Vector2.ONE)


func _add(velocity: Vector2, color: Color, size: Vector2, life: float = LIFETIME) -> void:
	_parts.append([Vector2.ZERO, velocity, color, size, life])


func _process(delta: float) -> void:
	_time += delta
	for p: Array in _parts:
		p[1] = (p[1] as Vector2) + Vector2(0, (LEAF_GRAVITY if _kind == KIND_LEAF else GRAVITY) * delta)
		p[0] = (p[0] as Vector2) + (p[1] as Vector2) * delta
	queue_redraw()
	if _time >= LIFETIME:
		queue_free()


func _draw() -> void:
	if _kind == KIND_WATER and _time < RING_TIME:
		# Anel de agua se abrindo no chao.
		var r := 2.0 + 10.0 * (_time / RING_TIME)
		var ring: Color = Palette.WET_GLINT
		ring.a = 1.0 - _time / RING_TIME
		for k in 12:
			var a := TAU * float(k) / 12.0
			draw_rect(Rect2((Vector2(cos(a) * r, sin(a) * r * 0.5)).round(), Vector2.ONE), ring)
	for p: Array in _parts:
		var life: float = p[4]
		if _time > life:
			continue
		var col: Color = p[2]
		col.a = 1.0 - _time / life
		draw_rect(Rect2((p[0] as Vector2).round(), p[3]), col)
