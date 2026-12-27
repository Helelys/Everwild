class_name BattleFx
extends Node2D
## Efeitos da batalha (2026-12-24), so' visuais: particulas de pixel por
## elemento, projetil dos golpes especiais, poeira, aneis e numeros de dano.
## Desenhados em _draw com a arte de FineFx (pixel fino, 2026-12-27); nada aqui
## altera regra ou turno.

## Emitido a cada efeito criado (usado pelos testes).
signal spawned(kind: StringName)

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")

## Por elemento: desenho, gravidade (negativa sobe), velocidade e tamanho maximo.
const KITS := {
	MonsterData.Element.NORMAL: {"kind": FineFx.Kind.STAR,
		"gravity": 0.0, "speed": 260.0, "size": 5},
	MonsterData.Element.FIRE: {"kind": FineFx.Kind.FLAME,
		"gravity": -190.0, "speed": 190.0, "size": 7},
	MonsterData.Element.WATER: {"kind": FineFx.Kind.DROP,
		"gravity": 380.0, "speed": 240.0, "size": 5},
	MonsterData.Element.GRASS: {"kind": FineFx.Kind.LEAF,
		"gravity": 70.0, "speed": 200.0, "size": 6},
	MonsterData.Element.STONE: {"kind": FineFx.Kind.ROCK,
		"gravity": 480.0, "speed": 220.0, "size": 7},
	MonsterData.Element.GHOST: {"kind": FineFx.Kind.SOUL,
		"gravity": -120.0, "speed": 150.0, "size": 7},
	MonsterData.Element.DARK: {"kind": FineFx.Kind.SHADE,
		"gravity": 0.0, "speed": 280.0, "size": 7},
}
## Linha de cada elemento em art/effects/shots.png.
const SHOT_ROWS := {MonsterData.Element.NORMAL: 0, MonsterData.Element.FIRE: 1, MonsterData.Element.WATER: 2,
	MonsterData.Element.GRASS: 3, MonsterData.Element.STONE: 4,
	MonsterData.Element.GHOST: 5, MonsterData.Element.DARK: 6}
const RING_TIME := 0.35
const NUMBER_TIME := 0.85

## Cada particula: posicao, velocidade, desenho, cor, tamanho, idade, vida, gravidade.
var _parts: Array[Dictionary] = []
## Cada anel: centro, cor, raio final, idade.
var _rings: Array[Dictionary] = []
## Projetil: origem, destino, elemento, idade, duracao.
var _shots: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	FineBox.dress(self)


## Chama `action` depois de `delay` segundos (some junto com a batalha).
func after(delay: float, action: Callable) -> void:
	var tween := create_tween()
	tween.tween_interval(maxf(0.001, delay))
	tween.tween_callback(action)


## Estouro de particulas do elemento em `at`.
func burst(at: Vector2, element: MonsterData.Element, amount: int = 18, strength: float = 1.0) -> void:
	var kit: Dictionary = KITS.get(element, KITS[MonsterData.Element.NORMAL])
	for i in amount:
		var angle := _rng.randf_range(0.0, TAU)
		var speed: float = float(kit["speed"]) * strength * _rng.randf_range(0.35, 1.0)
		_add(at + Vector2.from_angle(angle) * _rng.randf_range(4.0, 16.0), Vector2.from_angle(angle) * speed, kit["kind"], Color.WHITE,
			_rng.randi_range(3, int(kit["size"])), _rng.randf_range(0.35, 0.7), kit["gravity"])
	spawned.emit(&"burst")


## Projetil do elemento: um nucleo com rastro que chega em `time` segundos.
func shoot(from: Vector2, to: Vector2, element: MonsterData.Element, time: float) -> void:
	_shots.append({"from": from, "to": to, "element": element, "age": 0.0, "time": maxf(0.01, time)})
	spawned.emit(&"shot")


## Poeira baixa que se espalha para os lados (pouso e queda).
func dust(at: Vector2, amount: int = 12) -> void:
	for i in amount:
		var side := -1.0 if i % 2 == 0 else 1.0
		_add(at + Vector2(side * _rng.randf_range(2.0, 14.0), _rng.randf_range(-2.0, 2.0)),
			Vector2(side * _rng.randf_range(20.0, 75.0), _rng.randf_range(-34.0, -6.0)),
			FineFx.Kind.DUST, Color.WHITE, _rng.randi_range(3, 6), _rng.randf_range(0.3, 0.55), 30.0)
	spawned.emit(&"dust")


## Brilhos que sobem (cura) ou descem (fraqueza) em volta de `at`.
func aura(at: Vector2, colors: Array, rising: bool = true) -> void:
	for i in 16:
		_add(at + Vector2(_rng.randf_range(-24.0, 24.0), _rng.randf_range(-22.0, 24.0)),
			Vector2(0.0, _rng.randf_range(-60.0, -25.0) * (1.0 if rising else -1.0)),
			FineFx.Kind.GLINT, colors[i % colors.size()], _rng.randi_range(3, 5), _rng.randf_range(0.4, 0.8), 0.0)
	spawned.emit(&"aura")


## Anel que se abre (guarda, pancada forte).
func ring(at: Vector2, color: Color, radius: float = 36.0) -> void:
	_rings.append({"at": at, "color": color, "radius": radius, "age": 0.0})
	spawned.emit(&"ring")


## Numero (ou palavra) que salta e some.
func number(at: Vector2, text: String, color: Color, big: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(120, 20)
	label.position = (at - Vector2(60, 10)).round()
	label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_DISPLAY if big else UiTheme.FONT_SIZE_TITLE)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Palette.INK_DARK)
	label.add_theme_constant_override("outline_size", 4)
	add_child(label)
	var top := label.position.y - 18.0
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", top, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "position:y", top + 5.0, 0.1)
	tween.tween_interval(NUMBER_TIME - 0.46)
	tween.tween_property(label, "modulate:a", 0.0, 0.2)
	tween.tween_callback(label.queue_free)
	spawned.emit(&"number")
	return label


## True sem nada na tela.
func is_idle() -> bool:
	return _parts.is_empty() and _rings.is_empty() and _shots.is_empty()


func _add(at: Vector2, velocity: Vector2, kind: FineFx.Kind, color: Color, size: int, life: float, gravity: float) -> void:
	_parts.append({"at": at, "vel": velocity, "kind": kind, "color": color, "size": size, "age": 0.0, "life": life, "g": gravity})


func _process(delta: float) -> void:
	if is_idle():
		return
	for part in _parts:
		part["age"] += delta
		part["vel"] = (part["vel"] as Vector2) * maxf(0.0, 1.0 - 3.0 * delta) + Vector2(0.0, float(part["g"]) * delta)
		part["at"] += part["vel"] * delta
	_parts = _parts.filter(func(p: Dictionary) -> bool: return p["age"] < p["life"])
	for circle in _rings:
		circle["age"] += delta
	_rings = _rings.filter(func(r: Dictionary) -> bool: return r["age"] < RING_TIME)
	for shot in _shots:
		shot["age"] += delta
		var kit: Dictionary = KITS.get(shot["element"], KITS[MonsterData.Element.NORMAL])
		for i in 3:
			_add(_shot_at(shot), Vector2.from_angle(_rng.randf_range(0.0, TAU)) * 40.0,
				kit["kind"], Color.WHITE, _rng.randi_range(3, 5), 0.26, 0.0)
	_shots = _shots.filter(func(s: Dictionary) -> bool: return s["age"] < s["time"])
	queue_redraw()


func _shot_at(shot: Dictionary) -> Vector2:
	var t := clampf(float(shot["age"]) / float(shot["time"]), 0.0, 1.0)
	return (shot["from"] as Vector2).lerp(shot["to"], t) + Vector2(0.0, -14.0 * sin(t * PI))


func _draw() -> void:
	for circle in _rings:
		var t: float = float(circle["age"]) / RING_TIME
		var radius: float = lerpf(6.0, circle["radius"], 1.0 - pow(1.0 - t, 2.0))
		var color := Color(circle["color"], 1.0 - t)
		# Anel de brilhos, sem linha suavizada.
		var dots := int(radius * 1.6)
		for i in dots:
			var at: Vector2 = circle["at"] + Vector2.from_angle(TAU * float(i) / float(dots)) * Vector2(radius, radius * 0.8)
			FineFx.particle(self, at, FineFx.Kind.GLINT, 4.0 if i % 3 == 0 else 2.0, circle["age"], color)
	for part in _parts:
		# Encolhe no fim da vida em vez de esmaecer.
		var left: float = 1.0 - float(part["age"]) / float(part["life"])
		var size := maxf(1.0, ceilf(float(part["size"]) * minf(1.0, left * 1.8)))
		# A vida sorteada desencontra o giro: cada peca vira no seu tempo.
		FineFx.particle(self, part["at"], part["kind"], size, float(part["age"]) + float(part["life"]) * 10.0, part["color"])
	for shot in _shots:
		FineFx.shot(self, _shot_at(shot), SHOT_ROWS.get(shot["element"], 0), shot["age"], shot["to"].x < shot["from"].x)
