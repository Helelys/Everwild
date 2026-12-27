extends SceneTree
## Fotos dos Lumons do cemiterio (2026-12-27): batalhas, golpes Fantasma e Dark e Lumonario.
##   godot --path . --script res://tools/capture_graveyard_lumons.gd -- <prefixo de saida>

## [parceiro, aparencia, adversario, aparencia, cenario]
const FIGHTS := [
	[&"umbrax", 0, &"spectrion", 0, &"forest"], [&"spectrion", 0, &"spectrion", 1, &"cave"],
	[&"noctalis", 0, &"marionyx", 0, &"forest"], [&"marionyx", 0, &"noctalis", 0, &"beach"],
	[&"spectrion", 1, &"umbrax", 0, &"volcano"]]

var _prefix := ""


func _initialize() -> void:
	_run.call_deferred()


func _shot(title: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [_prefix, title])


func _run() -> void:
	_prefix = OS.get_cmdline_user_args()[0]
	for i in FIGHTS.size():
		var fight: Array = FIGHTS[i]
		GameState.clear_selection()
		GameState.reset_progress()
		GameState.confirm_monster_selection(fight[0])
		GameState.get_lead().variant = fight[1]
		GameState.get_lead().set_level(30)
		var battle := (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
		battle.set("opponent_id", fight[2])
		battle.set("opponent_look", fight[3])
		battle.set("opponent_level", 30)
		battle.set("field_style", fight[4])
		root.add_child(battle)
		await create_timer(1.7).timeout
		await _shot("luta-%d" % (i + 1))
		var fx := battle.call("get_fx") as BattleFx
		var foe := battle.get("_enemy_anim") as AnimatedSprite2D
		var ally := battle.get("_player_anim") as AnimatedSprite2D
		foe.play(&"attack")
		foe.pause()
		foe.frame = 4
		ally.play(&"hit")
		ally.pause()
		fx.set_process(false)
		var element := MonsterCatalog.get_monster(fight[2]).element
		fx.shoot(Vector2(385, 125), Vector2(270, 175), element, 0.32)
		for n in 7:
			fx.call("_process", 0.02)
		fx.burst(Vector2(240, 170), element, 24, 1.0)
		for n in 5:
			fx.call("_process", 0.02)
		await _shot("golpe-%d" % (i + 1))
		foe.play(&"defeat")
		foe.pause()
		foe.frame = 1
		await _shot("queda-%d" % (i + 1))
		battle.queue_free()
		await process_frame
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for id: StringName in MonsterCatalog.GRAVEYARD_IDS:
		GameState.mark_awakened(id)
	for i in 10:
		await process_frame
	var panel := (main.get("_ui") as Node).get_node(^"LumonarioPanel") as Control
	panel.call("open")
	for id: StringName in MonsterCatalog.GRAVEYARD_IDS:
		panel.call("select", MonsterCatalog.monster_ids().find(id))
		await process_frame
		await _shot("lumonario-%s" % id)
	panel.call("select", MonsterCatalog.monster_ids().find(MonsterCatalog.SPECTRION_ID))
	panel.call("next_look")
	await process_frame
	await _shot("lumonario-spectrion-2")
	quit()
