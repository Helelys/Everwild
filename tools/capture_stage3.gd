extends SceneTree
## Gera capturas de tela da Etapa 3 (inventario, economia, HUD, caixa de vendas).
## Executar SEM --headless: godot --path . --script res://tools/capture_stage3.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUTPUT_DIR := "res://tools/_preview"
const CropData = preload("res://scripts/farming/crop_data.gd")
const ItemData = preload("res://scripts/inventory/item_data.gd")

var _player: CharacterBody2D
var _field: Node2D
var _inventory: Node
var _economy: Node
var _ui: Node
var _sell_box: Node2D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Etapa 5: as capturas mostram uma partida ja iniciada (monstro confirmado).
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	var main := (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _wait_frames(12)
	var world := main.get_node("DemoWorld")
	_player = world.get_node("Entities/Player") as CharacterBody2D
	_field = world.get_node("FarmingField") as Node2D
	_sell_box = world.get_node("Entities/SellBox") as Node2D
	_inventory = main.get_node("Inventory")
	_economy = main.get_node("Economy")
	_ui = main.get_node("GameUI")
	# O crescimento e' controlado manualmente (advance_time) nas capturas.
	for child in _field.get_children():
		if child.has_method("advance_time"):
			child.set_process(false)

	# 1) Canteiro com estados variados, caixa de vendas e HUD.
	_showcase_plots()
	_player.global_position = Vector2(552, 392)
	Input.action_press("move_down")
	await _wait_frames(3)
	Input.action_release("move_down")
	await _wait_frames(70)
	await _capture("stage3_01_world_hud.png")

	# 2) Inventario aberto com cenouras.
	_inventory.add_item(ItemData.CARROT, 3)
	_ui.toggle_inventory()
	await _wait_frames(3)
	await _capture("stage3_02_inventory.png")
	_ui.toggle_inventory()

	# 3) Caixa de vendas: prompt E e painel de venda.
	_player.global_position = _sell_box.global_position + Vector2(-14, 2)
	_player.velocity = Vector2.ZERO
	Input.action_press("move_right")
	await _wait_frames(3)
	Input.action_release("move_right")
	await _wait_frames(50)
	await _capture("stage3_03_sell_prompt.png")
	await _press_interact()
	await _wait_frames(3)
	await _capture("stage3_04_sell_panel.png")

	# 4) Venda de 2 cenouras: mensagem, HUD e lista atualizados.
	_ui.get_node("SellPanel").set_quantity(ItemData.CARROT, 2)
	_ui.get_node("SellPanel").confirm_ship(ItemData.CARROT)
	await _wait_frames(3)
	await _capture("stage3_05_after_sell.png")
	print("Moedas após venda: ", _economy.get_coins(), " | cenouras restantes: ",
		_inventory.get_count(ItemData.CARROT))
	quit(0)


func _showcase_plots() -> void:
	var prepared: Node = _field.get_plot_at(Vector2i(34, 25))
	prepared.prepare()
	var seeded: Node = _field.get_plot_at(Vector2i(35, 25))
	seeded.prepare()
	seeded.plant(CropData.CARROT)
	seeded.water()
	var growing: Node = _field.get_plot_at(Vector2i(34, 26))
	growing.prepare()
	growing.plant(CropData.CARROT)
	growing.water()
	growing.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED) + 0.1)
	var mature: Node = _field.get_plot_at(Vector2i(35, 26))
	mature.prepare()
	mature.plant(CropData.CARROT)
	mature.water()
	mature.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED) + 0.1)
	mature.water()
	mature.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.GROWING) + 0.1)


func _wait_frames(frames: int) -> void:
	for i in frames:
		await physics_frame


func _press_interact() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_E
	event.physical_keycode = KEY_E
	event.pressed = true
	Input.parse_input_event(event)
	await _wait_frames(2)
	var release := InputEventKey.new()
	release.keycode = KEY_E
	release.physical_keycode = KEY_E
	release.pressed = false
	Input.parse_input_event(release)
	await _wait_frames(2)


func _capture(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	var absolute: String = ProjectSettings.globalize_path(OUTPUT_DIR.path_join(file_name))
	var err := image.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar captura %s (erro %d)" % [absolute, err])
	else:
		print("Captura: ", file_name)