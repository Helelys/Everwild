class_name ToolFx
extends Node2D
## Efeito de impacto das ferramentas (2026-12-20), um para cada uma, como nos
## jogos de fazenda de referencia:
##   - machado (KIND_WOOD): lascas de madeira saltando para os lados e caindo;
##   - picareta (KIND_STONE): faiscas claras rapidas e pedrinhas cinza;
##   - enxada (KIND_DIRT): torroes de terra e poeira baixa;
##   - foice (KIND_LEAF): folhas que sobem e caem devagar, balancando;
##   - regador (KIND_WATER): gotas que espirram em coroa e um anel de agua no chao.
## Particulas em pixel fino (FineFx, 2026-12-27) desenhadas em _draw, com gravidade,
## que somem sozinhas. Semente fixa por efeito (sempre igual).

const KIND_WOOD: StringName = &"wood"
const KIND_STONE: StringName = &"stone"
const KIND_WATER: StringName = &"water"
const KIND_DIRT: StringName = &"dirt"
const KIND_LEAF: StringName = &"leaf"
## Brasas do Lumon de Fogo no totem de batalha (2026-12-28).
const KIND_FIRE: StringName = &"fire"

const GRAVITY := 260.0
const LIFETIME := 0.45
const LEAF_GRAVITY := 90.0
const RING_TIME := 0.3
## Tamanhos das particulas (px do mundo).
const TINY := 1.0
const SMALL := 3.0
const BIG := 4.0

## Cada particula: [posicao, velocidade, desenho, tamanho, vida].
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
				_add(Vector2(rng.randf_range(-60, 60), rng.randf_range(-90, -40)), FineFx.Kind.CHIP, SMALL if i % 3 != 0 else BIG)
		KIND_STONE:
			for i in 6:
				_add(Vector2(rng.randf_range(-90, 90), rng.randf_range(-80, -20)), FineFx.Kind.SPARK, SMALL, 0.18)
			for i in 5:
				_add(Vector2(rng.randf_range(-50, 50), rng.randf_range(-70, -30)), FineFx.Kind.ROCK, SMALL if i % 2 == 0 else BIG)
		KIND_DIRT:
			for i in 10:
				_add(Vector2(rng.randf_range(-55, 55), rng.randf_range(-85, -30)), FineFx.Kind.DIRT, SMALL if i % 3 == 0 else TINY)
			for i in 4:
				_add(Vector2(rng.randf_range(-30, 30), rng.randf_range(-20, -8)), FineFx.Kind.DUST, BIG, 0.25)
		KIND_LEAF:
			for i in 9:
				_add(Vector2(rng.randf_range(-45, 45), rng.randf_range(-55, -20)), FineFx.Kind.LEAF, SMALL if i % 3 != 0 else BIG)
		KIND_FIRE:
			for i in 8:
				_add(Vector2(rng.randf_range(-40, 40), rng.randf_range(-95, -45)), FineFx.Kind.FLAME, BIG if i % 3 == 0 else SMALL)
		KIND_WATER:
			for i in 9:
				var angle := PI + PI * (float(i) + 0.5) / 9.0
				var speed := rng.randf_range(35, 60)
				_add(Vector2(cos(angle), sin(angle)) * speed + Vector2(0, -25), FineFx.Kind.DROP, SMALL if i % 3 == 0 else TINY)


func _add(velocity: Vector2, kind: FineFx.Kind, size: float, life: float = LIFETIME) -> void:
	_parts.append([Vector2.ZERO, velocity, kind, size, life])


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
		var t := _time / RING_TIME
		FineFx.ripple(self, Vector2.ZERO, t, 1.0 - t)
	for i in _parts.size():
		var p: Array = _parts[i]
		var life: float = p[4]
		if _time > life:
			continue
		# Inteira ate' a metade da vida; depois some.
		FineFx.particle(self, p[0], p[2], p[3], _time + i * 0.11, Color(Color.WHITE, minf(1.0, 2.0 - 2.0 * _time / life)))
