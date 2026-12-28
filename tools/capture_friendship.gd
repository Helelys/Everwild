extends SceneTree
## Fotografa a amizade com os jovens da vila. Com janela:
##   godot --path . --script res://tools/capture_friendship.gd -- geral|cenas [pasta]

const ItemData := preload("res://scripts/inventory/item_data.gd")
const SANDY: StringName = &"sandy"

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
	await _frames(8)
	_ui = _main.get("_ui")
	_regions = _main.get_node("Regions") as RegionManager
	_clock = _main.get_node("DayClock")
	_box = _ui.call("get_dialog_box")
	GameState.meet(SANDY)
	if args.has("cenas"):
		await _scenes()
	else:
		await _general()
	quit()


func _general() -> void:
	var inventory := _main.get("_inventory") as Inventory
	inventory.add_item(ItemData.COFFEE, 5)
	var bar := _main.call("get_hotbar") as Hotbar
	for index in Hotbar.SLOTS:
		bar.select(index)
		if bar.get_selected_item() == ItemData.COFFEE:
			break
	var npc := await _meet(&"tavern", 5, 600, Vector2(266, 124))
	npc.talk()
	await _until_choice()
	await _save("presente")
	_box.call("choose", 0)
	await _frames(100)
	await _save("presente-resposta")
	_finish()
	await _frames(20)
	Friendship.give(SANDY, ItemData.WINE, 5)
	Friendship.add_points(SANDY, 900)
	for id: StringName in [&"emily", &"davi", &"ravi", &"alana"]:
		GameState.meet(id)
		Friendship.add_points(id, 65 + 20 * String(id).length())
	_ui.call("open_friends_panel")
	await _frames(20)
	await _save("painel")
	var panel := _ui.call("get_friends_panel") as Control
	panel.call("select", &"martim")
	await _frames(10)
	await _save("painel-desconhecido")
	for step in 4:
		Friendship.live_scene(SANDY, 5)
		Friendship.add_points(SANDY, 900)
	Friendship.live_scene(SANDY, 5)
	Friendship.set_bond(SANDY, Friendship.BOND_ROMANCE)
	_ui.call("open_friends_panel")
	panel.call("select", SANDY)
	await _frames(10)
	await _save("painel-namoro")
	_ui.call("close_panels")
	_regions.change_region(&"shop", &"from_town")
	await _frames(20)
	var lauro := _regions.get_current_instance().find_child("Npc_Lauro", true, false) as Npc
	_ui.call("open_shop_panel", "Venda do Lauro", _main.call("_season_stock", lauro.stock))
	await _frames(20)
	await _save("loja")


func _scenes() -> void:
	var names := ["tres-bandas", "do-lado-de-fora", "o-maco", "o-dia-um", "a-primeira"]
	for index in 5:
		Friendship.add_points(SANDY, 5000)
		var scene := Friendship.next_scene(SANDY)
		var at: Vector2 = [Vector2(266, 124), Vector2(312, 602), Vector2(604, 402), Vector2(266, 124), Vector2(604, 402)][index]
		var npc := await _meet(scene["region"], 10 + index * 3, int(scene["from"]) + 30, at)
		await _frames(30)
		npc.talk()
		var shots := 0
		while _main.call("is_cutscene_running"):
			if _box.call("is_choosing"):
				if shots < 2:
					await _save("cena-%s-%d" % [names[index], shots + 1])
				shots += 1
				_box.call("choose", 0)
			elif _box.call("is_open"):
				if index == 4 and _box.call("get_speaker") == "" and shots < 3:
					await _frames(90)
					await _save("cena-a-primeira-toca")
					shots = 3
				_box.call("advance")
			await process_frame
		if index == 4:
			while not _box.call("is_choosing"):
				if _box.call("is_open"):
					_box.call("advance")
				await process_frame
			await _save("escolha-final")
			_box.call("choose", 0)
		for i in 400:
			if _box.call("is_open"):
				_box.call("advance")
			await process_frame
			if not _main.get("_friend_talk").call("is_busy"):
				break
		await _frames(20)


func _meet(region: StringName, day: int, minute: int, at: Vector2) -> Npc:
	_clock.call("set_time", day, minute)
	_regions.change_region(region, &"from_farm" if region == &"town" else &"from_town")
	await _frames(4)
	_regions.get_player().global_position = at
	await _frames(20)
	return _regions.get_current_instance().find_child("Npc_Sandy", true, false) as Npc


func _until_choice() -> void:
	while not _box.call("is_choosing"):
		await process_frame
	await _frames(20)


func _finish() -> void:
	while _box.call("is_open"):
		_box.call("advance")


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _save(file: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/2026-12-27-amizade-%s.png" % [_out, file])
