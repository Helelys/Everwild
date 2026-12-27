extends SceneTree
## Fotos da abertura na cidade. SEM --headless:
##   godot --path . --script res://tools/capture_city_fine.gd -- <prefixo>


func _initialize() -> void:
	_run.call_deferred()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s-%s.png" % [OS.get_cmdline_user_args()[0], name])


func _run() -> void:
	GameState.clear_selection()
	PlayerProfile.reset()
	PlayerProfile.player_name = "Bia"
	PlayerProfile.intro_pending = true
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	var ui := main.get_node("GameUI")
	await create_timer(4.6).timeout
	await _shot("andando")
	var talked := false
	while true:
		await process_frame
		var bus := main.find_child("Cutscene_bus", true, false) as Sprite2D
		if bus != null and bus.global_position.x < IntroCutscene.BUS_STOP.x + 10.0:
			await _shot("onibus")
			break
		if bool(ui.call("is_dialog_open")):
			if not talked:
				talked = true
				await create_timer(1.0).timeout
				await _shot("fala")
			(ui.call("get_dialog_box") as Node).call("advance")
	quit()
