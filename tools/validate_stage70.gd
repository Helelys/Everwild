extends SceneTree
## Etapa 70 (2026-12-27): a batalha acompanha a hora do dia (BattleLight).
##   godot --headless --path . --script res://tools/validate_stage70.gd

const BattleField := preload("res://scripts/combat/battle_field.gd")
const NOON := 720
const DUSK := 1110
const MIDNIGHT := 1440

var _failures := 0
var _config := load("res://assets/data/day_cycle.tres") as DayCycleConfig


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	_check_colors()
	await _check_field()
	await _check_game()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _light(minute: int, style: StringName) -> BattleLight:
	var clock := DayClock.new()
	clock.set_time(1, minute)
	var light := BattleLight.at(clock.current_tint(), _config, style)
	clock.free()
	return light


func _check_colors() -> void:
	var noon := _light(NOON, BattleField.STYLE_FOREST)
	_check(noon.is_day() and noon.arena == Color.WHITE and noon.creatures == Color.WHITE, "ao meio-dia nada muda")
	var dusk := _light(DUSK, BattleField.STYLE_FOREST)
	_check(not dusk.is_day() and dusk.field.r > dusk.field.b, "o entardecer é alaranjado")
	for style: StringName in [BattleField.STYLE_FOREST, BattleField.STYLE_BEACH, BattleField.STYLE_VOLCANO]:
		var night := _light(MIDNIGHT, style)
		_check(is_equal_approx(night.darkness, 1.0) and night.field.get_luminance() < 0.8 * night.arena.get_luminance(),
			"%s: noite cheia, com clarão onde lutam" % style)
		_check(night.creatures.get_luminance() >= 0.7 and night.creatures.get_luminance() > night.arena.get_luminance(),
			"%s: os Lumons continuam bem visíveis" % style)
	_check(_light(MIDNIGHT, BattleField.STYLE_VOLCANO).lava and not _light(MIDNIGHT, BattleField.STYLE_BEACH).lava, "só a lava brilha sozinha")


func _check_field() -> void:
	var field := BattleField.new()
	root.add_child(field)
	field.light = _light(NOON, BattleField.STYLE_FOREST)
	_check(field.material == null and not field.has_node("Fireflies"), "de dia o cenário fica como foi pintado")
	field.light = _light(DUSK, BattleField.STYLE_FOREST)
	_check(field.material != null and not field.has_node("Fireflies"), "no entardecer ainda não há vagalumes")
	field.light = _light(MIDNIGHT, BattleField.STYLE_FOREST)
	_check(field.has_node("Fireflies"), "de noite os vagalumes saem na clareira")
	field.queue_free()
	await process_frame


## No jogo: hora e lugar da luta decidem a luz; paineis e golpes nao escurecem.
func _check_game() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await process_frame
	var regions := main.get_node("Regions") as RegionManager
	var clock := main.get_node("DayClock") as DayClock
	regions.change_region(RegionCatalog.FOREST_ID, &"default")
	for i in 4:
		await physics_frame
	clock.set_time(1, NOON)
	_check((main.call("_battle_light") as BattleLight).is_day(), "na floresta de dia a luta é clara")
	clock.set_time(1, MIDNIGHT)
	main.call("_on_wild_encounter_requested", MonsterCatalog.MORVANE_ID, 4)
	await process_frame
	var battle := main.get("_battle") as Control
	_check(battle != null and battle.get_node("Field").material is ShaderMaterial, "de noite a luta escurece")
	var night := _light(MIDNIGHT, BattleField.STYLE_FOREST)
	for path: String in ["EnemyPanel/EnemyAnim", "PlayerPanel/PlayerAnim"]:
		var tint := (battle.get_node(path) as CanvasItem).modulate
		_check(Color(tint, 1.0).is_equal_approx(night.creatures), "%s recebe a luz da noite" % path.get_file())
	for path: String in ["EnemyPanel", "PlayerPanel", "ActionPanel", "Fx"]:
		_check(Color((battle.get_node(path) as CanvasItem).modulate, 1.0) == Color.WHITE, "%s continua claro" % path)
	battle.emit_signal(&"return_requested", 0)
	await process_frame
	regions.change_region(RegionCatalog.TIDAL_GROTTO_ID, &"default")
	await physics_frame
	_check(main.call("_battle_light") == null, "na gruta a hora não importa")
	main.queue_free()
	await process_frame
