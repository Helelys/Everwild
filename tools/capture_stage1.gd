extends SceneTree
## Gera capturas de tela do jogo para inspecao visual (executar SEM --headless).
## Uso: godot --path . --script res://tools/capture_stage1.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUTPUT_DIR := "res://tools/_preview"
const PATH_SAMPLE_POSITION := Vector2(600, 350)

var _player: Node2D
var _sprite: AnimatedSprite2D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Etapa 5: as capturas mostram uma partida ja iniciada (monstro confirmado).
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	var main := (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _wait_frames(12)
	_player = main.get_node("DemoWorld/Entities/Player") as Node2D
	_sprite = _player.get_node("Sprite") as AnimatedSprite2D

	await _capture("game_01_start.png")

	Input.action_press("move_right")
	Input.action_press("move_down")
	await _wait_frames(30)
	await _capture("game_02_walk_diagonal.png")
	Input.action_release("move_right")
	Input.action_release("move_down")
	await _wait_frames(20)

	_player.position = PATH_SAMPLE_POSITION
	Input.action_press("move_up")
	await _wait_frames(16)
	await _capture("game_03_path_walk_up.png")
	Input.action_release("move_up")
	await _wait_frames(10)

	# Encosta na arvore marcada ao lado da trilha para conferir colisao + Y-sort.
	var tree := _find_tree_near(Vector2(584, 332))
	if tree != null:
		_player.position = tree.global_position + Vector2(0, 34)
		Input.action_press("move_up")
		await _wait_frames(45)
		print("Colisões ativas no último passo: ", (_player as CharacterBody2D).get_slide_collision_count())
		await _capture("game_04_tree_collision.png")
		Input.action_release("move_up")

	quit(0)


func _find_tree_near(expected: Vector2) -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for child in _player.get_parent().get_children():
		if not (child is Node2D) or not String(child.name).begins_with("Tree_"):
			continue
		var distance: float = (child as Node2D).global_position.distance_to(expected)
		if distance < best_distance:
			best_distance = distance
			best = child as Node2D
	return best if best_distance <= 8.0 else null


func _wait_frames(frames: int) -> void:
	for i in frames:
		await physics_frame


func _capture(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	var absolute: String = ProjectSettings.globalize_path(OUTPUT_DIR.path_join(file_name))
	var err := image.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar captura %s (erro %d)" % [absolute, err])
	else:
		print("Captura: ", file_name, " animacao=", _sprite.animation, " player=", _player.global_position)
