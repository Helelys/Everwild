extends SceneTree
## Capturas da barra de equipamentos e das ferramentas (2026-12-20). Sem --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_tools.gd
## Grava em production/qa/evidence/: ferramentas_bau.png (painel do bau com as
## ferramentas), ferramentas_barra.png (barra com as tres ferramentas),
## ferramentas_regando.png (agua caindo no lote), ferramentas_machado.png e
## ferramentas_picareta.png (impacto com lascas e faiscas).

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUT_DIR := "res://production/qa/evidence/"
const ItemData := preload("res://scripts/inventory/item_data.gd")

var _main: Node
var _regions: RegionManager
var _player: Player


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.clear_souls()
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _frames(8)
	_regions = _main.get_node("Regions") as RegionManager
	_player = _regions.get_player() as Player
	var ui := _main.get_node("GameUI")
	ui.close_panels()
	var chest: Chest = null
	for node in _regions.get_current_instance().find_children("*", "Chest", true, false):
		chest = node as Chest
	_player.global_position = chest.global_position + Vector2(0, 16)
	await _frames(4)
	ui.call("open_chest_panel", chest)
	await _wait(0.4)
	await _shot("ferramentas_bau.png")
	ui.close_panels()
	var inv := _main.get_node("Inventory") as Inventory
	for id: StringName in [ItemData.AXE, ItemData.PICKAXE, ItemData.WATERING_CAN]:
		chest.storage.remove_item(id, 1)
		inv.add_item(id, 1)
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _frames(6)
	var field := _regions.get_current_instance().find_child("FarmingField", true, false)
	for x in 3:
		var plot: Node2D = field.call("add_plot", Vector2i(24 + x, 21))
		plot.call("plant", &"carrot")
	var target: Node2D = field.call("get_plot_at", Vector2i(25, 21))
	_player.global_position = target.global_position + Vector2(0, -16)
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(Vector2.DOWN)
	_select(ItemData.WATERING_CAN)
	await _wait(0.4)
	await _shot("ferramentas_barra.png")
	_main.call("use_tool")
	await _wait(0.6 * 0.62)
	await _shot("ferramentas_regando.png")
	await _wait(0.6)
	await _strike(ItemData.AXE, "Tree_", "ferramentas_machado.png")
	await _strike(ItemData.PICKAXE, "Stone_", "ferramentas_picareta.png")
	quit(0)


func _select(id: StringName) -> void:
	var inv := _main.get_node("Inventory") as Inventory
	for i in inv.get_slots().size():
		var slot = inv.get_slot(i)
		if slot != null and slot["id"] == id:
			(_main.call("get_hotbar") as Hotbar).select(i)


func _strike(tool: StringName, prefix: String, file: String) -> void:
	var entities := _regions.get_current_instance().get_node("Entities")
	var best: Node2D
	for child in entities.get_children():
		if String(child.name).begins_with(prefix) and Gathering.kind_of(child) != &"" \
				and (child is not WorldRock or (child as WorldRock).row == 3):
			if best == null or (child as Node2D).position.y > best.position.y:
				best = child as Node2D
	_player.global_position = best.global_position + Vector2(0, 14)
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(Vector2.UP)
	_select(tool)
	await _frames(4)
	_main.call("use_tool")
	await _wait(0.45 * 0.72)
	await _shot(file)
	await _wait(0.6)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT_DIR + file))
	print("Captura: ", file)
