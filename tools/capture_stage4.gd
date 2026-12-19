extends SceneTree
## Gera capturas de tela da Etapa 4 (floresta, porteiras e transicoes).
## Executar SEM --headless: godot --path . --script res://tools/capture_stage4.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUTPUT_DIR := "res://tools/_preview"

var _main: Node
var _regions: Node
var _player: CharacterBody2D
var _camera: Camera2D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Etapa 5: as capturas mostram uma partida ja iniciada (monstro confirmado).
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_frames(12)
	_regions = _main.get_node("Regions")
	_player = _regions.get_player() as CharacterBody2D
	_camera = _player.get_node("Camera2D") as Camera2D

	# 1) Fazenda: trilha leste com a porteira da floresta e o prompt E.
	var farm := _regions.get_current_instance() as Node2D
	var farm_gate := farm.get_node("Entities/ExitToForest") as Node2D
	await _face_and_wait(farm_gate.global_position + Vector2(-20, -14), Vector2.RIGHT, 60)
	print("Regiao inicial: ", _regions.get_current_region_id(), " | jogador=", _player.global_position,
		" | camera=", _camera.get_screen_center_position())
	await _capture("stage4_01_farm_gate.png")

	# 2) Transicao real (tecla E) para a floresta.
	await _press_interact()
	await _wait_frames(45)
	var forest := _regions.get_current_instance() as Node2D
	print("Apos E na porteira: regiao=", _regions.get_current_region_id(), " | jogador=", _player.global_position)
	await _capture("stage4_02_forest_entry.png")

	# Visao geral do mapa da floresta (camera temporariamente afastada).
	var saved_zoom := _camera.zoom
	var saved_position := _player.global_position
	_camera.zoom = Vector2(0.25, 0.25)
	_player.global_position = Vector2(720, 560)
	_camera.reset_smoothing()
	await _wait_frames(4)
	await _capture("stage4_03_forest_overview.png")
	_camera.zoom = saved_zoom
	_player.global_position = saved_position
	_camera.reset_smoothing()
	await _wait_frames(4)

	# 3) Clareira grande.
	await _face_and_wait(Vector2(34 * 16 + 8, 30 * 16 + 8), Vector2.DOWN, 70)
	await _capture("stage4_04_forest_clearing.png")

	# 4) Clareira media (norte).
	await _face_and_wait(Vector2(58 * 16 + 8, 15 * 16 + 8), Vector2.DOWN, 70)
	await _capture("stage4_05_forest_north.png")

	# 5) Clareira pequena (sudeste).
	await _face_and_wait(Vector2(64 * 16 + 8, 52 * 16 + 8), Vector2.RIGHT, 70)
	await _capture("stage4_06_forest_south.png")

	# 6) Porteira da floresta com prompt E e retorno para a fazenda.
	var forest_gate := forest.get_node("Entities/ExitToFarm") as Node2D
	await _face_and_wait(forest_gate.global_position + Vector2(22, -8), Vector2.LEFT, 50)
	await _capture("stage4_07_forest_gate_prompt.png")
	await _press_interact()
	await _wait_frames(40)
	print("Apos E na porteira da floresta: regiao=", _regions.get_current_region_id(),
		" | jogador=", _player.global_position)
	await _capture("stage4_08_back_to_farm.png")
	quit(0)


func _face_and_wait(target: Vector2, facing: Vector2, frames: int) -> void:
	_player.global_position = target
	_player.velocity = Vector2.ZERO
	var animator := _player.get_node("Sprite")
	if animator.has_method("set_facing"):
		animator.call("set_facing", facing)
	_camera.reset_smoothing()
	await _wait_frames(frames)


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
