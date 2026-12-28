extends SceneTree
## Fotografa os personagens em pixel fino no jogo. Com janela:
##   godot --path . --script res://tools/capture_people.gd -- <parte> [pasta]
## Partes: vila (os 14 moradores + jogador), golpes, criador, telas, poca, taverna,
## predios (portas da vila), lojas, casas, foras (praia, fazenda e floresta).

const NPC_DIR := "res://assets/characters/npc/"
const PEOPLE: Array[String] = [NPC_DIR + "lauro", NPC_DIR + "bras", NPC_DIR + "clara", NPC_DIR + "lena", NPC_DIR + "dalva",
	NPC_DIR + "rosa", NPC_DIR + "tito", NPC_DIR + "iara", NPC_DIR + "lia", NPC_DIR + "joca", "res://art/tavern/nilo",
	"res://art/ranch/tiao", "res://art/village/mascate", "res://art/heart/aurora"]

var _out := "res://production/qa/evidence"
var _main: Node
var _regions: RegionManager
var _player: Player


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var part := args[0] if not args.is_empty() else "vila"
	if args.size() > 1:
		_out = args[1]
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	if part == "criador":
		await _creator()
		quit()
		return
	if part == "telas" or part == "poca":
		PlayerProfile.look.from_dict({"penteado": 3, "corpo": 1, "skin": 2, "hair": 6, "shirt": 2, "pants": 6})
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_main)
	await _frames(8)
	_regions = _main.get_node("Regions") as RegionManager
	_player = _regions.get_player() as Player
	(_main.get_node("DayClock") as Node).call("set_time", 1, 720)
	await call("_" + part)
	quit()


func _vila() -> void:
	_regions.change_region(&"town")
	await _frames(20)
	var stage := _player.get_parent()
	for i in PEOPLE.size():
		var row := i / 7
		_actor(stage, load(PEOPLE[i] + "_frames.tres") as SpriteFrames,
			_player.global_position + Vector2(-108 + (i % 7) * 36, -46 + row * 74), Vector2.DOWN, false)
	await _frames(70)
	await _save("vila")
	for actor in stage.find_children("Pose*", "", true, false):
		(actor as CutsceneActor).face([Vector2.LEFT, Vector2.RIGHT, Vector2.UP][actor.get_index() % 3])
		(actor as CutsceneActor).set_walking(true)
	await _frames(23)
	await _save("vila-andando")


func _golpes() -> void:
	await _frames(20)
	var stage := _player.get_parent()
	var frames := _player.get_animator().sprite_frames
	var tools: Array[String] = ["axe", "pickaxe", "watering_can", "hoe", "sickle"]
	for i in 15:
		var actor := _actor(stage, frames, _player.global_position + Vector2(-120 + (i % 5) * 60, -56 + (i / 5) * 58), Vector2.DOWN, false)
		actor.sprite.play(tools[i % 5] + "_" + ["down", "right", "up"][i / 5])
		actor.sprite.pause()
	_player.visible = false
	for frame: int in [2, 3, 4]:
		for actor in stage.find_children("Pose*", "", true, false):
			(actor as CutsceneActor).sprite.frame = frame
		await _frames(4)
		await _save("golpes-%d" % frame)


func _telas() -> void:
	await _frames(20)
	var ui := _main.get("_ui") as Node
	await _save("fazenda")
	var press := InputEventAction.new()
	press.action = &"inventory" if InputMap.has_action(&"inventory") else &"toggle_inventory"
	press.pressed = true
	Input.parse_input_event(press)
	await _frames(20)
	await _save("mochila")
	ui.call("close_panels")
	await _frames(4)
	var feed := ui.find_child("FeedPanel", true, false)
	if feed != null:
		feed.call("open", &"carrot")
		await _frames(20)
		await _save("comer")


## Todas as cadeiras ocupadas, cada morador na sua (NpcRoutine nao entra aqui).
func _taverna() -> void:
	(_main.get_node("DayClock") as Node).call("set_time", 1, 1200)
	_regions.change_region(RegionCatalog.TAVERN_ID)
	await _frames(120)
	await _save("taverna")


## O jogador na frente de cada porta da vila, com um morador ao lado.
func _predios() -> void:
	_regions.change_region(&"town")
	await _frames(20)
	var town := _regions.get_current_instance() as RegionBase
	for id: String in ["Shop", "Smithy", "Hospital", "FurnitureShop", "Carpentry", "Tavern", "HouseA", "HouseB", "HouseC", "Atelier"]:
		var door := town.get_entities().get_node(id + "/Door") as Node2D
		_player.global_position = door.global_position + Vector2(0, 8)
		_player.get_animator().set_facing(Vector2.UP)
		await _frames(45)
		await _save("porta-" + id.to_lower())


func _lojas() -> void:
	await _visit([&"shop", &"smithy", &"hospital", &"furniture_shop", &"carpentry", &"house_c"])


func _casas() -> void:
	await _visit([&"house_a", &"house_b", &"cabin", &"coop", &"barn", &"greenhouse"])


## Entra em cada interior e fotografa perto do morador ou da cama de la'.
func _visit(ids: Array[StringName]) -> void:
	for id in ids:
		_regions.change_region(id)
		await _frames(30)
		await _save(String(id))
		var target: Node2D = null
		for node in _regions.get_current_instance().find_children("*", "", true, false):
			if (node is Npc and (node as Npc).is_visible_in_tree()) or (target == null and node is Bed):
				target = node as Node2D
		if target != null:
			_player.global_position = target.global_position + Vector2(0, 26 if target is Npc else 12)
			_player.get_animator().set_facing(Vector2.UP)
			await _frames(45)
			await _save(String(id) + "-perto")


func _foras() -> void:
	_player.global_position = (_regions.get_current_instance().find_child("Cabin", true, false) as Node2D).global_position + Vector2(0, 10)
	_player.get_animator().set_facing(Vector2.UP)
	await _frames(45)
	await _save("cabana")
	for id: StringName in [&"beach", &"forest"]:
		_regions.change_region(id)
		await _frames(20)
		for node in _regions.get_current_instance().find_children("*", "", true, false):
			if node is Npc:
				_player.global_position = (node as Node2D).global_position + Vector2(24, 0)
				_player.get_animator().set_facing(Vector2.LEFT)
		await _frames(50)
		await _save(String(id))


func _poca() -> void:
	_regions.change_region(&"beach", &"from_boat")
	await _frames(10)
	var puddle := _regions.get_current_instance().get_node("Puddles").get_child(0) as Puddle
	_player.global_position = puddle.global_position + puddle.world_size() * Vector2(0.5, 0.35)
	await _frames(70)
	await _save("poca")


func _creator() -> void:
	var creator := (load("res://scenes/ui/character_creator.tscn") as PackedScene).instantiate()
	root.add_child(creator)
	creator.call("set_names", "Bia", "Recanto")
	await _frames(20)
	await _save("criador")
	creator.call("cycle", &"style_body", 1)
	creator.call("cycle", &"style_hair", 1)
	for i in 3:
		creator.call("cycle", &"hair", 1)
		creator.call("cycle", &"skin", 1)
		creator.call("cycle", &"shirt", 1)
	await _frames(20)
	await _save("criador-cores")
	creator.call("set_names", "", "Recanto")
	creator.call("set_pronoun", 2)
	creator.call("randomize_look")
	await _frames(20)
	await _save("criador-sem-nome")


func _actor(stage: Node, frames: SpriteFrames, at: Vector2, facing: Vector2, walking: bool) -> CutsceneActor:
	var actor := CutsceneActor.new()
	actor.name = "Pose%d" % stage.get_child_count()
	stage.add_child(actor)
	actor.global_position = at
	actor.setup(frames, facing)
	actor.set_walking(walking)
	return actor


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _save(file: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/2026-12-27-personagens-%s.png" % [_out, file])
