extends SceneTree
## Capturas dos 5 estados da animacao do Varkhan na cena de batalha real.
## Executar SEM --headless: godot --path . --script res://tools/capture_varkhan.gd
##
## Gera docs/art_v1/captures/varkhan_1..5_*.png (tela 640x360) e a tira
## ampliada tools/_preview/varkhan_states_zoom.png para inspecao dos pixels.
## O roteiro e' so' visual: usa o Varkhan como jogador contra o Kaedron, com o
## action_delay padrao (0.6 s), e captura entrada, idle, ataque, dano e derrota.

const Palette := preload("res://scripts/art/palette.gd")
const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const OUTPUT_DIR := "res://docs/art_v1/captures"
const PREVIEW_DIR := "res://tools/_preview"
## PlayerPanel na tela 640x360 (x, y, largura, altura), para a tira ampliada.
const PANEL_RECT := Rect2i(16, 140, 240, 126)
const ZOOM := 2

var _battle
var _manager: BattleManager
var _shots: Array[Image] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PREVIEW_DIR))
	print("=== Capturas da animação do Varkhan (batalha) ===")
	await _capture_states()
	_save_zoom_strip()
	quit(0)


func _capture_states() -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var packed: PackedScene = load(BATTLE_SCENE_PATH) as PackedScene
	_battle = packed.instantiate()
	_battle.set("opponent_id", MonsterCatalog.KAEDRON_ID)
	_battle.set_action_delay(0.6)
	root.add_child(_battle)
	_manager = _battle.get_manager()
	var attack_button := _battle.get_node("ActionPanel/AttackButton") as Button
	await _wait_frames(3)
	# 1) Entrada: chamas na base e o corpo surgindo (0.6 s, 6 quadros a 10 fps).
	await _wait_seconds(0.2)
	await _capture("varkhan_1_entrance.png")
	# 2) Idle: a animacao de entrada terminou e o loop assume.
	await _wait_seconds(0.65)
	await _capture("varkhan_2_idle.png")
	# 3) Ataque: o jogador ataca (8 quadros a 14 fps = 0.57 s).
	attack_button.pressed.emit()
	await _wait_seconds(0.2)
	await _capture("varkhan_3_attack.png")
	# 4) Dano: o Kaedron responde sozinho e o Varkhan leva o golpe (0.33 s).
	while _battle.is_resolving():
		await process_frame
	await _wait_seconds(0.12)
	await _capture("varkhan_4_hit.png")
	# 5) Derrota: o Varkhan fica com 1 de HP, ataca e cai no contra-ataque.
	await _wait_seconds(0.4)
	_manager.get_player().take_damage(_manager.get_player().hp - 1)
	attack_button.pressed.emit()
	while _battle.is_resolving():
		await process_frame
	await _wait_seconds(0.45)
	await _capture("varkhan_5_defeat.png")
	print("Resultado: ", _manager.get_outcome(), " | turnos=", _manager.get_turn_count(),
		" | HP jogador=", _manager.get_player().hp, "/", _manager.get_player().max_hp)
	# Conferencia: a derrota para no ultimo quadro e o sprite nao reinicia.
	await _wait_seconds(0.6)
	var anim := _battle.get_node("PlayerPanel/PlayerAnim") as AnimatedSprite2D
	var last: int = anim.sprite_frames.get_frame_count(anim.animation) - 1
	print("Animação final: ", anim.animation, " quadro=", anim.frame, "/", last,
		" tocando=", anim.is_playing(), " visivel=", anim.visible)
	_battle.queue_free()
	await _wait_frames(3)


func _capture(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	_shots.append(image.duplicate())
	var absolute: String = ProjectSettings.globalize_path(OUTPUT_DIR.path_join(file_name))
	var err := image.save_png(absolute)
	if err != OK:
		push_error("Falha ao salvar captura %s (erro %d)" % [absolute, err])
	else:
		print("Captura: ", file_name)


## Tira unica com os 5 paineis ampliados (nearest) para conferir os pixels.
func _save_zoom_strip() -> void:
	if _shots.is_empty():
		return
	var width: int = PANEL_RECT.size.x * ZOOM
	var height: int = PANEL_RECT.size.y * ZOOM
	var strip := Image.create_empty(width * _shots.size(), height, false, Image.FORMAT_RGBA8)
	strip.fill(Palette.UI_FILL)
	for i in _shots.size():
		var cut: Image = _shots[i].get_region(PANEL_RECT)
		cut.resize(width, height, Image.INTERPOLATE_NEAREST)
		strip.blit_rect(cut, Rect2i(0, 0, width, height), Vector2i(i * width, 0))
	strip.save_png(ProjectSettings.globalize_path(PREVIEW_DIR.path_join("varkhan_states_zoom.png")))
	print("Tira ampliada: varkhan_states_zoom.png (", width * _shots.size(), "x", height, ")")


func _wait_frames(frames: int) -> void:
	for i in frames:
		await process_frame


func _wait_seconds(seconds: float) -> void:
	if seconds <= 0.0:
		await process_frame
		return
	await create_timer(seconds).timeout
