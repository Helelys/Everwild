extends SceneTree
## Fotografa a conversa com um morador que tem retrato. Com janela:
##   godot --path . --script res://tools/capture_portrait.gd -- <regiao> <no> <saida.png> [minuto do dia]
## O minuto importa: fora de casa (NpcSchedule) o morador nao aparece na foto.


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _frames(8)
	(main.get_node("DayClock") as Node).call("set_time", 1, int(args[3]) if args.size() > 3 else 720)
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(StringName(args[0]), &"default")
	await _frames(6)
	var npc := regions.get_current_instance().find_child(args[1], true, false) as Npc
	var player := regions.get_player() as Player
	player.global_position = npc.global_position + Vector2(0, 22)
	player.get_animator().set_facing(Vector2.UP)
	await _frames(40)
	npc.talk()
	await _frames(120)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[2])
	quit()


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
