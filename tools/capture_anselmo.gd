extends SceneTree
## Fotografa o Anselmo novo pescando, andando e conversando. Com janela:
##   godot --path . --script res://tools/capture_anselmo.gd -- <pasta de saida>

var _out := "res://production/qa/evidence"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if not OS.get_cmdline_user_args().is_empty():
		_out = OS.get_cmdline_user_args()[0]
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _frames(8)
	var regions := main.get_node("Regions") as RegionManager
	(main.get_node("DayClock") as Node).call("set_time", 1, 720)
	regions.change_region(&"beach", &"from_boat")
	await _frames(6)
	var fisher := regions.get_current_instance().find_child("Npc_Anselmo", true, false) as Npc
	var player := regions.get_player() as Player
	player.global_position = fisher.global_position + Vector2(0, -34)
	await _frames(60)
	await _save("pescando")
	player.global_position = fisher.global_position + Vector2(0, -24)
	player.get_animator().set_facing(Vector2.DOWN)
	fisher.talk()
	await _frames(100)
	await _save("conversa")
	((main.get("_ui") as Node).call("get_dialog_box") as Control).call("close")
	await _frames(4)
	# Figurantes na areia: os quatro lados, parado e andando.
	var stage := fisher.get_parent()
	for i in 8:
		var actor := CutsceneActor.new()
		stage.add_child(actor)
		actor.global_position = player.global_position + Vector2(-105 + i * 30, -150)
		actor.setup(fisher.frames, [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP][i % 4])
		actor.set_walking(i >= 4)
	player.global_position += Vector2(0, -130)
	await _frames(70)
	await _save("lados")
	quit()


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _save(file: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/2026-12-26-anselmo-%s.png" % [_out, file])
