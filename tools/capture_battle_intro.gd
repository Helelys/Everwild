extends SceneTree
## Capturas da entrada da batalha, dos golpes e da pausa (Etapa 51). SEM --headless:
##   godot --path . --script res://tools/capture_battle_intro.gd -- <pasta de saida>

var _out := ""


func _initialize() -> void:
	_run.call_deferred()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/2026-12-24-%s.png" % [_out, name])


func _until(intro: BattleIntro, time: float) -> void:
	while is_instance_valid(intro) and intro._time < time:
		await process_frame


func _run() -> void:
	_out = OS.get_cmdline_user_args()[0]
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	GameState.add_lumon(LumonInstance.create(MonsterCatalog.NERITH_ID, 5))
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 8:
		await physics_frame
	(main.get_node("Regions") as RegionManager).change_region(&"forest", &"from_farm")
	for i in 40:
		await process_frame
	main.call("_on_wild_encounter_requested", MonsterCatalog.SYLVARN_ID, 4)
	var battle: Node = main.get("_battle")
	var intro: BattleIntro = battle.call("get_intro")
	await _until(intro, 0.03)
	await _shot("entrada-1-clarao")
	await _until(intro, 0.55)
	await _shot("entrada-2-losangos")
	await _until(intro, BattleIntro.REVEAL_AT + 0.16)
	await _shot("entrada-3-abrindo")
	await _until(intro, BattleIntro.REVEAL_AT + 0.5)
	await _shot("entrada-4-pouso")
	if is_instance_valid(intro):
		await intro.finished
	while battle.call("is_resolving"):
		await process_frame
	await create_timer(1.0).timeout
	var manager: BattleManager = battle.call("get_manager")
	for sample: Array in [["fisico", &"tackle", 1.0], ["especial-forte", _special(MonsterData.Element.FIRE), 2.0],
			["agua", _special(MonsterData.Element.WATER), 1.0]]:
		battle.call("_play_fx", {"side": BattleManager.SIDE_PLAYER, "action": BattleManager.ACTION_ATTACK, "move": sample[1],
			"damage": 12, "effectiveness": sample[2], "target": manager.get_opponent()})
		await create_timer(0.1).timeout
		await _shot("golpe-%s-a" % sample[0])
		await create_timer(0.17).timeout
		await _shot("golpe-%s-b" % sample[0])
		await create_timer(1.0).timeout
	manager.get_opponent().hp = 1
	battle.call("use_move", 0)
	await create_timer(1.5).timeout
	await _shot("xp-da-equipe")
	battle.call("_on_return_pressed")
	await create_timer(0.5).timeout
	main.call("_on_wild_encounter_requested", MonsterCatalog.SYLVARN_ID, 4)
	main.get("_battle").queue_free()
	main.set("_battle", null)
	var boss := (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
	boss.set("opponent_id", MonsterCatalog.THALASSOR_ID)
	boss.set("boss", ThalassorQuest.BOSS)
	boss.set("intro", true)
	main.get_node("GameUI").add_child(boss)
	intro = boss.call("get_intro")
	await _until(intro, BattleIntro.REVEAL_AT + 0.9)
	await _shot("entrada-chefe")
	quit()


func _special(element: MonsterData.Element) -> StringName:
	for id: StringName in MoveCatalog.MOVES:
		if MoveCatalog.is_damage(id) and MoveCatalog.is_special(id) and MoveCatalog.move_element(id) == element:
			return id
	return &"tackle"
