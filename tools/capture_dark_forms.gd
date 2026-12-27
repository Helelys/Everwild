extends SceneTree
## Fotos dos Lumons novos do cemiterio e das versoes Dark (2026-12-27): batalhas e Lumonario.
##   godot --path . --script res://tools/capture_dark_forms.gd -- <prefixo de saida>

## [parceiro, adversario, cenario]
const FIGHTS := [
	[&"corvrax", &"varkoth", &"cemetery"], [&"nyxune", &"corvrax", &"cemetery"], [&"varkoth", &"nyxune", &"cemetery"],
	[&"ravok_dark", &"elarion_dark", &"forest"], [&"tidepuff_dark", &"marinix_dark", &"beach"],
	[&"veydrak_dark", &"rokthar_dark", &"cave"], [&"zarveth_dark", &"caldrak_dark", &"volcano"]]
const CARDS := [&"corvrax", &"varkoth", &"nyxune", &"ravok_dark", &"rokthar_dark", &"zarveth_dark"]

var _prefix := ""


func _initialize() -> void:
	_run.call_deferred()


func _shot(title: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [_prefix, title])


func _run() -> void:
	_prefix = OS.get_cmdline_user_args()[0]
	var clock := DayClock.new()
	clock.config = load("res://assets/data/day_cycle.tres")
	clock.set_time(1, 23 * 60)
	for i in FIGHTS.size():
		var fight: Array = FIGHTS[i]
		GameState.clear_selection()
		GameState.reset_progress()
		GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
		GameState.get_lead().species_id = fight[0]
		GameState.get_lead().set_level(30)
		var battle := (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
		battle.set("opponent_id", fight[1])
		battle.set("opponent_level", 30)
		battle.set("field_style", fight[2])
		if fight[2] != &"cave":
			battle.set("light", BattleLight.at(clock.current_tint(), clock.config, fight[2]))
		root.add_child(battle)
		await create_timer(1.7).timeout
		await _shot("luta-%d" % (i + 1))
		battle.queue_free()
		await process_frame
	clock.free()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for id: StringName in MonsterCatalog.monster_ids():
		GameState.mark_awakened(id)
	for i in 10:
		await process_frame
	var panel := (main.get("_ui") as Node).get_node(^"LumonarioPanel") as Control
	panel.call("open")
	for id: StringName in CARDS:
		panel.call("select", MonsterCatalog.monster_ids().find(id))
		await process_frame
		await _shot("lumonario-%s" % id)
	quit()
