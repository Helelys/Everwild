extends SceneTree
## Fotos de um Lumon em todas as telas em que ele aparece.
##   godot --path . --script res://tools/capture_lumon.gd -- <id> <prefixo do arquivo>

var _prefix := ""


func _initialize() -> void:
	_run.call_deferred()


func _shot(title: String, wait: float = 0.4) -> void:
	await create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [_prefix, title])


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var id := StringName(args[0])
	_prefix = args[1]
	GameState.clear_selection()
	GameState.confirm_monster_selection(id)
	var battle := (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
	battle.set("opponent_id", id)
	battle.set_action_delay(0.4)
	root.add_child(battle)
	await _shot("1-batalha", 1.6)
	for i in 4:
		for side: String in ["_enemy_anim", "_player_anim"]:
			var anim := battle.get(side) as AnimatedSprite2D
			anim.play(&"attack")
			anim.pause()
			anim.frame = 1 + i
		await _shot("2-golpe%d" % i, 0.05)
	battle.queue_free()
	await process_frame
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await create_timer(0.5).timeout
	var ui := main.get_node("GameUI")
	ui.open_soul_panel()
	await _shot("3-equipe")
	(ui.find_child("SheetButton", true, false) as Button).pressed.emit()
	await _shot("4-ficha")
	ui.close_panels()
	ui.open_lumonario_panel()
	await _shot("5-lumonario")
	ui.close_panels()
	ui.open_computer_panel()
	await _shot("6-computador")
	ui.close_panels()
	ui.open_monster_selection()
	await _shot("7-escolha")
	quit()
