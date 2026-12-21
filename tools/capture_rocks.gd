extends SceneTree
## Capturas das pedras V2, do tremor e da barra de energia (2026-12-21). Sem --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_rocks.gd
## Grava em production/qa/evidence/: pedras_linhas.png (as 5 linhas lado a lado
## na fazenda), pedras_fazenda.png e pedras_floresta.png (pedras do mapa) e
## pedras_tremor_1.png e _2.png (quadros seguidos do tremor).

const OUT_DIR := "res://production/qa/evidence/"
const ItemData := preload("res://scripts/inventory/item_data.gd")

var _regions: RegionManager
var _player: Player


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.clear_souls()
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _frames(8)
	_regions = main.get_node("Regions") as RegionManager
	_player = _regions.get_player() as Player
	main.get_node("GameUI").close_panels()
	(main.get_node("Inventory") as Inventory).add_item(ItemData.PICKAXE, 1)
	_regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _frames(6)
	await _go_to_boulder()
	main.call("get_energy").set_energy(70)
	await _shot("pedras_fazenda.png")
	# Tremor: um rochedo sozinho na clareira do ponto inicial.
	var entities := _regions.get_current_instance().get_node("Entities")
	var line: Array[Node] = []
	for row in range(1, 6):
		var rock := (load("res://scenes/world/props/rock.tscn") as PackedScene).instantiate() as WorldRock
		rock.row = row
		rock.col = [2, 7, 1, 4, 4][row - 1]
		rock.position = Vector2([330, 358, 400, 455, 525][row - 1], 312)
		entities.add_child(rock)
		line.append(rock)
	_player.global_position = Vector2(455, 326)
	(_player.get_node("Sprite") as PlayerAnimator).set_facing(Vector2.UP)
	await create_timer(0.5).timeout
	await _shot("pedras_linhas.png")
	main.call("use_tool")
	while not _player.get_tool_swing().is_recoiling():
		await process_frame
	for i in range(1, 3):
		await _shot("pedras_tremor_%d.png" % i)
	_regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _frames(6)
	await _go_to_boulder()
	await _shot("pedras_floresta.png")
	quit(0)


## Leva o jogador para perto do maior rochedo da regiao.
func _go_to_boulder() -> void:
	var best: WorldRock = null
	for child in _regions.get_current_instance().get_node("Entities").get_children():
		if child is WorldRock and (best == null or (child as WorldRock).row > best.row):
			best = child as WorldRock
	_player.global_position = best.global_position + Vector2(0, 16)
	await create_timer(0.6).timeout


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT_DIR + file))
	print("Captura: ", file)
