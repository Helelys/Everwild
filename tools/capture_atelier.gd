extends SceneTree
## Fotografa o atelie do Valentim e as historias da Emily, da Jheny e da Alana. Com janela:
##   godot --path . --script res://tools/capture_atelier.gd -- lugar|roupas|emily|jheny|alana [pasta] [cena]

var _out := "res://production/qa/evidence"
var _main: Node
var _ui: Node
var _regions: RegionManager
var _clock: Node
var _box: Control


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 1:
		_out = args[1]
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	# Quem esta' usando o computador nao mexe na foto.
	root.set_disable_input(true)
	await _frames(8)
	_ui = _main.get("_ui")
	_regions = _main.get_node("Regions") as RegionManager
	_clock = _main.get_node("DayClock")
	_box = _ui.call("get_dialog_box")
	match args[0]:
		"lugar":
			await _place()
		"roupas":
			await _clothes()
		_:
			await _story(StringName(args[0]), args[2].to_int() if args.size() > 2 else -1)
	quit()


func _place() -> void:
	await _go(&"town", 5, 1080, Vector2(900, 650))
	await _save("fachada")
	await _go(&"town", 5, 1300, Vector2(860, 632))
	await _save("fachada-noite")
	await _go(&"atelier", 5, 720, Vector2(176, 140))
	await _save("por-dentro")
	await _go(&"atelier", 5, 1430, Vector2(230, 158))
	await _save("por-dentro-noite")


func _clothes() -> void:
	(_main.get("_economy") as Economy).add_coins(5000)
	await _go(&"atelier", 5, 720, Vector2(176, 122))
	_main.call("_on_npc_talk_requested", _main.find_child("Npc_Valentim", true, false))
	await _frames(20)
	while _box.visible:
		_box.call("advance")
		await _frames(4)
	var panel: Control = _ui.call("get_wardrobe_panel")
	await _frames(20)
	await _save("provador")
	for look: Array in [[6, 7, 4], [3, 1, 2], [7, 3, 1]]:
		panel.call("try_on", look[0])
		panel.call("pick_color", &"shirt", look[1])
		panel.call("pick_color", &"pants", look[2])
		await _frames(10)
		if look[0] == 6:
			await _save("provador-casaco")
		panel.call("confirm")
	await _frames(10)
	await _save("provador-comprado")
	panel.call("close")
	await _frames(20)
	await _save("de-poncho")


## Uma foto pequena por caixa de fala de cada cena (ou so' da cena `only`).
func _story(id: StringName, only: int) -> void:
	GameState.meet(id)
	for index in FriendshipConfig.shared().scene_levels.size():
		Friendship.add_points(id, 5000)
		var scene := Friendship.next_scene(id)
		if only >= 0 and index != only:
			Friendship.live_scene(id, 5)
			Friendship.take_after(id, 99)
			continue
		await _go(scene["region"], 6 + index, int(scene["from"]) + 10, YouthYard.data_of(id).home_position + Vector2(-22, 8))
		_main.get("_town_life").call("snap")
		var npc := _main.find_child("Npc_%s" % String(id).capitalize(), true, false) as Npc
		for node in get_nodes_in_group(Npc.GROUP):
			if (node as Npc).routine_id == id and _regions.get_current_instance().is_ancestor_of(node):
				npc = node
		for i in 1500:
			if not npc.is_walking():
				break
			await physics_frame
		_regions.get_player().global_position = npc.global_position + Vector2(-22, 6)
		await _frames(30)
		_main.call("_on_npc_talk_requested", npc)
		await _follow("%s-%d" % [id, index + 1])
		if only >= 0:
			return
		Friendship.take_after(id, 99)


## Passa as falas ate' o controle voltar, fotografando cada caixa.
func _follow(file: String) -> void:
	var shot := 0
	var idle := 0
	while idle < 30:
		await process_frame
		if not _box.visible:
			idle = idle + 1 if not _main.call("is_cutscene_running") else 0
			continue
		idle = 0
		_box.call("advance")
		await _frames(4)
		shot += 1
		await _small("%s-%02d" % [file, shot])
		if _box.call("is_choosing"):
			_box.call("choose", 0)
		else:
			_box.call("advance")
		await _frames(2)


func _small(file: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.resize(640, 360, Image.INTERPOLATE_BILINEAR)
	image.save_png("%s/2026-12-27-historia-%s.png" % [_out, file])


func _go(region: StringName, day: int, minute: int, at: Vector2) -> void:
	_clock.call("set_time", day, minute)
	_regions.change_region(region, &"from_farm" if region == &"town" else &"from_town")
	await _frames(4)
	_regions.get_player().global_position = at
	await _frames(40)


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _save(file: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/2026-12-27-atelie-%s.png" % [_out, file])
