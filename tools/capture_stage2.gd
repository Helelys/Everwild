extends SceneTree
## Gera capturas de tela da Etapa 2 (agricultura) para inspecao visual.
## Executar SEM --headless: godot --path . --script res://tools/capture_stage2.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUTPUT_DIR := "res://tools/_preview"
const CropData = preload("res://scripts/farming/crop_data.gd")

var _player: CharacterBody2D
var _field: Node2D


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
	# O crescimento e' controlado manualmente (advance_time) nas capturas.
	for child in _field.get_children():
		if child.has_method("advance_time"):
			child.set_process(false)

	# 1) Canteiro intacto com o indicador de selecao a frente do jogador.
	# Celula (34, 24), olhando para baixo: alvo = lote (34, 25).
	_player.global_position = Vector2(552, 394)
	Input.action_press("move_down")
	await _wait_frames(3)
	Input.action_release("move_down")
	await _wait_frames(70)  # camera suavizada convergindo
	await _capture("stage2_01_field_start.png")

	# 2) Mostruario de estados em lotes diferentes.
	var prepared: Node2D = _field.get_plot_at(Vector2i(34, 25))
	prepared.prepare()
	var seeded_wet: Node2D = _field.get_plot_at(Vector2i(35, 25))
	seeded_wet.prepare()
	seeded_wet.plant(CropData.CARROT)
	seeded_wet.water()
	var seeded_dry: Node2D = _field.get_plot_at(Vector2i(36, 25))
	seeded_dry.prepare()
	seeded_dry.plant(CropData.CARROT)
	var growing_dry: Node2D = _field.get_plot_at(Vector2i(34, 26))
	growing_dry.prepare()
	growing_dry.plant(CropData.CARROT)
	growing_dry.water()
	growing_dry.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED) + 0.1)
	var growing_wet: Node2D = _field.get_plot_at(Vector2i(35, 26))
	growing_wet.prepare()
	growing_wet.plant(CropData.CARROT)
	growing_wet.water()
	growing_wet.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED) + 0.1)
	growing_wet.water()
	var mature: Node2D = _field.get_plot_at(Vector2i(36, 26))
	mature.prepare()
	mature.plant(CropData.CARROT)
	mature.water()
	mature.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.SEED) + 0.1)
	mature.water()
	mature.advance_time(CropData.stage_duration(CropData.CARROT, CropData.Stage.GROWING) + 0.1)
	await _wait_frames(6)
	await _capture("stage2_02_states.png")

	# 3) Colheita pela tecla E no lote maduro (36, 26), aproximando pela direita.
	_player.global_position = mature.global_position + Vector2(14, 0)
	_player.velocity = Vector2.ZERO
	Input.action_press("move_left")
	await _wait_frames(3)
	Input.action_release("move_left")
	await _wait_frames(70)
	print("Antes do E: alvo=", _target_name(), " estado=", mature.state, " maduro=", mature.is_mature())
	await _press_interact()
	print("Depois do E (colher): alvo=", _target_name(), " estado=", mature.state)
	await _capture("stage2_03_harvested.png")

	# 4) Replantio no mesmo lote colhido.
	await _press_interact()
	print("Depois do E (plantar): alvo=", _target_name(), " estado=", mature.state)
	await _capture("stage2_04_replanted.png")
	quit(0)


func _target_name() -> String:
	var target: Node = _field.get_target_plot()
	return String(target.name) if target != null else "<nenhum>"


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
		print("Captura: ", file_name, " alvo=", _target_name(), " player=", _player.global_position)
