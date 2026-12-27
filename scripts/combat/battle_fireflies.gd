class_name BattleFireflies
extends Node2D
## Vagalumes da clareira nas lutas de noite (2026-12-27): so' visual. Cada um da'
## voltas lentas e pisca no seu ritmo; semente fixa.

const Palette := preload("res://scripts/art/palette.gd")
const COUNT := 18
const AREA := Rect2(30, 90, 580, 200)
## Passeio em volta do ponto de casa (px da tela).
const REACH := Vector2(16, 9)

## Cada um: casa, fase e ritmo.
var _flies: Array[Dictionary] = []
var _time := 0.0


func _init() -> void:
	name = "Fireflies"
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261227
	for i in COUNT:
		_flies.append({"home": AREA.position + Vector2(rng.randf(), rng.randf()) * AREA.size, "phase": rng.randf() * TAU,
			"pace": rng.randf_range(0.5, 1.1)})


func _ready() -> void:
	FineBox.dress(self)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for fly in _flies:
		var t: float = _time * fly["pace"] + fly["phase"]
		var glow := smoothstep(-0.2, 0.7, sin(t * 1.7))
		if glow <= 0.0:
			continue
		var at := FineFx.snap(fly["home"] + Vector2(sin(t * 0.7), cos(t * 1.1)) * REACH)
		for y in range(-5, 6):
			for x in range(-5, 6):
				var far := Vector2(x, y).length()
				if far < 5.3:
					draw_rect(Rect2(at + Vector2(x, y) * FineFx.UNIT, Vector2.ONE * FineFx.UNIT),
						Color(Palette.LEAF_HIGHLIGHT, glow * (0.55 if far < 2.5 else (0.28 if far < 3.7 else 0.12))))
		draw_rect(Rect2(at - Vector2.ONE * FineFx.UNIT, Vector2.ONE * FineFx.UNIT * 2.0), Color(Palette.GOLD_BRIGHT, glow))
