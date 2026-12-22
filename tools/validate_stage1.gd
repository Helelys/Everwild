extends SceneTree
## Validacao automatizada da Etapa 1 (sem interface grafica).
##
## Carrega a cena principal, simula entradas de teclado (InputMap) e confere:
## estrutura do cenario, animacoes, movimento em 8 direcoes, colisao com props,
## limites e acompanhamento da camera.
##
## Uso: godot --headless --path . --script res://tools/validate_stage1.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const EXPECTED_ANIMATION_FRAMES := {
	"idle_down": 2, "idle_left": 2, "idle_right": 2, "idle_up": 2,
	"walk_down": 4, "walk_left": 4, "walk_right": 4, "walk_up": 4,
	# Golpes com o corpo inteiro (2026-12-20): 5 tempos por ferramenta e direcao.
	"axe_down": 6, "axe_left": 6, "axe_right": 6, "axe_up": 6,
	"pickaxe_down": 6, "pickaxe_left": 6, "pickaxe_right": 6, "pickaxe_up": 6,
	# Regador (2026-12-20): segura, levanta, inclina, derrama e termina.
	"watering_can_down": 6, "watering_can_left": 6, "watering_can_right": 6, "watering_can_up": 6,
	"hoe_down": 6, "hoe_left": 6, "hoe_right": 6, "hoe_up": 6,
	"sickle_down": 6, "sickle_left": 6, "sickle_right": 6, "sickle_up": 6,
	# Sentado (2026-12-21): um quadro por direcao.
	"sit_down": 1, "sit_left": 1, "sit_right": 1, "sit_up": 1,
}
const MAP_CELLS := 60 * 42
const ROCK_CELL := Vector2i(16, 20)
const CAMERA_SAMPLE_POSITION := Vector2(600, 300)
const CAMERA_CORNER_POSITION := Vector2(40, 40)

var _failures := 0
var _player: CharacterBody2D
var _sprite: AnimatedSprite2D
var _camera: Camera2D
var _entities: Node2D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Etapa 5: a selecao inicial de monstro antecede a fazenda. Este teste
	# representa uma partida ja iniciada, entao a escolha e' confirmada antes.
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	print("=== Validação da Etapa 1 ===")
	var main_scene: PackedScene = load(MAIN_SCENE_PATH)
	_check(main_scene != null, "cena principal carregada")
	if main_scene == null:
		_finish()
		return
	var main := main_scene.instantiate()
	root.add_child(main)
	await _wait_physics(6)

	var world: Node = main.get_node_or_null("DemoWorld")
	_check(world != null, "DemoWorld presente em main.tscn")
	if world == null:
		_finish()
		return
	_check_world(world)
	if _player == null or _sprite == null or _camera == null:
		_finish()
		return
	_check_sprite_frames()
	_check_animation_names()
	await _check_movement_and_facing()
	await _check_collision()
	await _check_camera()

	print("---")
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
	_finish()


func _finish() -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("move_up")
	Input.action_release("move_down")
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check_world(world: Node) -> void:
	var ground := world.get_node_or_null("Ground") as TileMapLayer
	var decor := world.get_node_or_null("Decor") as TileMapLayer
	_entities = world.get_node_or_null("Entities") as Node2D
	_check(ground != null and decor != null and _entities != null, "nos Ground, Decor e Entities existem")
	if ground == null or decor == null or _entities == null:
		return
	_check(ground.get_used_rect() == Rect2i(0, 0, 60, 42), "mapa com 60x42 tiles (recorte: %s)" % ground.get_used_rect())
	_check(ground.get_used_cells().size() == MAP_CELLS, "todos os %d tiles do chão pintados" % MAP_CELLS)
	_check(decor.get_used_cells().size() > 40, "decorações espalhadas pelo mapa (%d)" % decor.get_used_cells().size())
	_check(_entities.y_sort_enabled, "Entities com Y-sort ativado")

	var tree_count := 0
	var other_props := 0
	for child in _entities.get_children():
		if child is StaticBody2D:
			if String(child.name).begins_with("Tree_"):
				tree_count += 1
			else:
				other_props += 1
	# Fazenda V2 (2026-12-19): a borda e' uma parede de terra (camada Cliffs,
	# com colisao); as arvores ficam no miolo, para o corte de arvores.
	_check(tree_count > 60, "árvores espalhadas pelo miolo da fazenda (%d árvores)" % tree_count)
	var cliffs := world.get_node_or_null("Cliffs") as TileMapLayer
	var rim := 0
	var walled := 0
	if cliffs != null:
		for y in 42:
			for x in 60:
				# Passagens abertas ate a borda (2026-12-20): sul (floresta) e leste
				# (cidade); norte (montanha) desde 2026-12-21.
				if (x == 0 or y == 0 or x == 59 or y == 41) and not (y == 41 and x >= 30 and x <= 33) \
						and not (x == 59 and y >= 20 and y <= 23) and not (y == 0 and x >= 30 and x <= 33):
					rim += 1
					if cliffs.get_cell_source_id(Vector2i(x, y)) != -1:
						walled += 1
	_check(cliffs != null and rim > 0 and walled == rim and cliffs.tile_set != null \
			and cliffs.tile_set.get_physics_layers_count() > 0,
		"borda da fazenda fechada por parede de terra com colisão (%d/%d)" % [walled, rim])
	_check(other_props > 10, "pedras e arbustos espalhados (%d)" % other_props)

	_player = _entities.get_node_or_null("Player") as CharacterBody2D
	_check(_player != null, "Player instanciado em Entities")
	if _player == null:
		return
	_sprite = _player.get_node_or_null("Sprite") as AnimatedSprite2D
	_camera = _player.get_node_or_null("Camera2D") as Camera2D
	_check(_sprite != null and _camera != null, "Sprite e Camera2D presentes no Player")
	_check(_player is Player, "script player.gd aplicado ao Player")
	_check(_player.position.distance_to(Vector2(408, 362)) < 1.0, "posição inicial do Player (%s)" % _player.position)
	_check(_camera.limit_left == 0 and _camera.limit_top == 0 and _camera.limit_right == 960 and _camera.limit_bottom == 672,
		"limites da câmera = mapa (L:%d T:%d R:%d B:%d)" % [_camera.limit_left, _camera.limit_top, _camera.limit_right, _camera.limit_bottom])
	_check(_camera.zoom == Vector2(2, 2), "zoom da câmera = 2x")
	_check(_camera.position_smoothing_enabled, "suavização da câmera ativada")


func _check_sprite_frames() -> void:
	var frames: SpriteFrames = _sprite.sprite_frames
	_check(frames != null, "SpriteFrames atribuido ao Sprite")
	if frames == null:
		return
	var names: PackedStringArray = frames.get_animation_names()
	_check(names.size() == EXPECTED_ANIMATION_FRAMES.size(), "24 animações no SpriteFrames (encontradas: %d)" % names.size())
	for animation: String in EXPECTED_ANIMATION_FRAMES:
		var expected_count: int = EXPECTED_ANIMATION_FRAMES[animation]
		var has_animation := frames.has_animation(animation)
		_check(has_animation and frames.get_frame_count(animation) == expected_count,
			"animação %s com %d quadros" % [animation, expected_count])
	_check(frames.get_animation_speed(&"walk_down") > frames.get_animation_speed(&"idle_down"),
		"caminhada mais rápida que idle (walk %.0f fps / idle %.0f fps)" % [frames.get_animation_speed(&"walk_down"), frames.get_animation_speed(&"idle_down")])


func _check_animation_names() -> void:
	_check(_sprite.animation == &"idle_down" and _sprite.is_playing(), "inicia em idle_down tocando")
	_check(_sprite.sprite_frames.get_frame_texture(&"idle_down", 0) is AtlasTexture, "quadros usam AtlasTexture da folha de sprites")


func _check_movement_and_facing() -> void:
	var start_position := _player.position

	# Resposta imediata da aceleracao (nao teleporta para a velocidade maxima).
	Input.action_press("move_right")
	await _wait_physics(2)
	_check(_player.velocity.x > 0.0 and _player.velocity.x < Player.MAX_SPEED,
		"aceleração progressiva (velocidade após 2 quadros: %.1f)" % _player.velocity.x)
	await _wait_physics(16)
	_check(_sprite.animation == &"walk_right" and _sprite.is_playing(), "direita -> walk_right tocando")
	_check(absf(_player.velocity.length() - Player.MAX_SPEED) < 0.5, "velocidade limitada a MAX_SPEED (%.2f)" % _player.velocity.length())
	var moved: float = _player.position.x - start_position.x
	_check(moved > 8.0, "Player se deslocou para a direita (%.1f px)" % moved)
	Input.action_release("move_right")
	await _wait_physics(30)
	_check(_sprite.animation == &"idle_right", "soltar controles volta para idle_right (atual: %s)" % _sprite.animation)
	_check(_player.velocity.length() < 0.01, "atrito zera a velocidade (%.3f)" % _player.velocity.length())

	# Cada direcao e diagonais (o eixo dominante decide o sprite).
	var cases := [
		{"actions": ["move_left"], "facing": "left", "label": "esquerda -> walk_left"},
		{"actions": ["move_up"], "facing": "up", "label": "cima -> walk_up"},
		{"actions": ["move_down"], "facing": "down", "label": "baixo -> walk_down"},
		{"actions": ["move_right", "move_down"], "facing": "down", "label": "diagonal (direita+baixo), eixo vertical vence"},
		{"actions": ["move_left", "move_up"], "facing": "up", "label": "diagonal (esquerda+cima), eixo vertical vence"},
		{"actions": ["move_right", "move_up"], "facing": "up", "label": "diagonal (direita+cima), eixo vertical vence"},
	]
	for test_case: Dictionary in cases:
		await _reset_player(start_position)
		var actions: Array = test_case["actions"]
		for action: String in actions:
			Input.action_press(action)
		await _wait_physics(18)
		var expected := StringName("walk_" + str(test_case["facing"]))
		_check(_sprite.animation == expected, "%s (atual: %s)" % [test_case["label"], _sprite.animation])
		_check(absf(_player.velocity.length() - Player.MAX_SPEED) < 0.6,
			"diagonais normalizadas, sem ganho de velocidade (%s -> %.2f)" % [str(actions), _player.velocity.length()])
		for action: String in actions:
			Input.action_release(action)
		await _wait_physics(12)
		var idle := StringName("idle_" + str(test_case["facing"]))
		_check(_sprite.animation == idle, "parado -> %s (atual: %s)" % [idle, _sprite.animation])


func _check_collision() -> void:
	var rock := _find_prop_near("Rock_", Vector2(ROCK_CELL.x * 16 + 8, ROCK_CELL.y * 16 + 13))
	_check(rock != null, "pedra de referência encontrada perto do tile %s" % ROCK_CELL)
	if rock == null:
		return
	# A pedra fica sobre uma celula livre e a celula abaixo dela e' trilha (sem props).
	await _reset_player(rock.global_position + Vector2(0, 26))
	Input.action_press("move_up")
	await _wait_physics(50)
	var blocked_y := _player.position.y
	await _wait_physics(40)
	_check(_player.get_slide_collision_count() > 0, "move_and_slide detectou colisão com a pedra")
	_check(absf(_player.position.y - blocked_y) < 0.5, "Player permanece bloqueado ao empurrar a pedra")
	_check(absf(_player.position.y - (rock.global_position.y + 7.0)) < 1.5,
		"Player encosta na pedra sem atravessar (player y=%.1f, esperado~%.1f)" % [_player.position.y, rock.global_position.y + 7.0])
	Input.action_release("move_up")
	await _wait_physics(15)
	# Depois de soltar, o Player volta a andar livremente na direcao oposta.
	Input.action_press("move_down")
	await _wait_physics(15)
	_check(_player.position.y > blocked_y + 5.0, "Player se afasta da pedra após soltar a direção bloqueada")
	Input.action_release("move_down")
	await _wait_physics(10)


func _check_camera() -> void:
	_check(_camera.is_current(), "Camera2D ativa no viewport")
	await _reset_player(CAMERA_SAMPLE_POSITION)
	await _wait_physics(70)
	var center: Vector2 = _camera.get_screen_center_position()
	_check(center.distance_to(CAMERA_SAMPLE_POSITION) < 4.0,
		"câmera segue o Player suavemente (centro=%s, player=%s)" % [center, _player.global_position])

	await _reset_player(CAMERA_CORNER_POSITION)
	await _wait_physics(70)
	center = _camera.get_screen_center_position()
	var half_extent: Vector2 = root.get_visible_rect().size * 0.5 / _camera.zoom
	var expected_corner: Vector2 = Vector2(_camera.limit_left, _camera.limit_top) + half_extent
	_check(center.distance_to(expected_corner) < 4.0,
		"câmera para no limite do mapa no canto superior esquerdo (centro=%s, esperado~%s, viewport=%s)" % [center, expected_corner, root.get_visible_rect().size])


func _reset_player(target: Vector2) -> void:
	_player.global_position = target
	_player.velocity = Vector2.ZERO
	await _wait_physics(2)


func _find_prop_near(prefix: String, expected: Vector2) -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for child in _entities.get_children():
		if not (child is Node2D) or not String(child.name).begins_with(prefix):
			continue
		var distance: float = (child as Node2D).global_position.distance_to(expected)
		if distance < best_distance:
			best_distance = distance
			best = child as Node2D
	return best if best_distance <= 6.0 else null
