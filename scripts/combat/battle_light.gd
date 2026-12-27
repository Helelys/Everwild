class_name BattleLight
extends RefCounted
## Luz da batalha conforme a hora (2026-12-27): so' visual. A luz do mundo a' noite
## e' escura demais para uma luta, entao as cores da noite cheia vem de
## DayCycleConfig (assets/data/day_cycle.tres) e as horas do meio misturam as duas.
## Os paineis e os golpes nao recebem luz: continuam legiveis.

## Cor (multiplicador) do cenario, do chao onde lutam e dos Lumons.
var field := Color.WHITE
var arena := Color.WHITE
var creatures := Color.WHITE
## 0 = dia, 1 = noite cheia.
var darkness := 0.0
## A lava nao escurece: ela e' a propria luz.
var lava := false


## `tint`: luz do mundo agora (DayClock.current_tint). `style`: BattleField.STYLE_*.
static func at(tint: Color, config: DayCycleConfig, style: StringName) -> BattleLight:
	var light := BattleLight.new()
	light.lava = style == &"volcano"
	var night := config.battle_lava_night if light.lava else config.battle_night
	if style == &"cemetery":
		night = config.battle_cemetery_night
	if night.size() < 3:
		return light
	light.darkness = clampf(inverse_lerp(1.0, config.darkest_luminance(), tint.get_luminance()), 0.0, 1.0)
	light.field = tint.lerp(night[0], light.darkness)
	light.arena = tint.lerp(night[1], light.darkness)
	light.creatures = tint.lerp(night[2], light.darkness)
	return light


func is_day() -> bool:
	return field == Color.WHITE
