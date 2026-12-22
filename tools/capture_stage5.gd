extends SceneTree
## Gera capturas de tela da Etapa 5 (selecao inicial de monstro e inicio do jogo).
## Executar SEM --headless: godot --path . --script res://tools/capture_stage5.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUTPUT_DIR := "res://tools/_preview"

var _main: Node
var _regions: RegionManager
var _player: Player
var _ui
var _selection


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Nova partida: sem monstro confirmado, a selecao inicial aparece sozinha.
	GameState.clear_selection()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	_main = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(_main)
	await _wait_frames(14)
	_regions = _main.get_node("Regions") as RegionManager
	_player = _regions.get_player() as Player
	_ui = _main.get_node("GameUI")
	_selection = _ui.get_monster_selection()
	print("Seleção aberta: ", _selection.is_open(), " | jogador livre: ", _player.is_control_enabled(),
		" | opções: ", _selection.get_option_ids())

	# 1) Tela de selecao recem-aberta (Varkhan destacado).
	await _capture("stage5_01_selection_initial.png")

	# 2) Outro cartao destacado (Nerith) e hover em Sylvarn.
	_selection.select_option(MonsterCatalog.NERITH_ID)
	var hover_card := _selection.get_node("Frame/OptionsPanel/Option_sylvarn") as Control
	hover_card.mouse_entered.emit()
	await _wait_frames(4)
	await _capture("stage5_02_selection_highlight.png")

	# 3) Pergunta de confirmacao (Sim, iniciar / Voltar).
	_selection.request_confirmation()
	await _wait_frames(4)
	await _capture("stage5_03_confirm_prompt.png")

	# 4) Confirma e volta para o mundo, com o jogador liberado.
	_selection.confirm_selection()
	await _wait_frames(30)
	print("Após confirmar: escolhido=", GameState.get_selected_monster_id(),
		" | seleção aberta: ", _selection.is_open(),
		" | jogador livre: ", _player.is_control_enabled(),
		" | regiao=", _regions.get_current_region_id())
	await _capture("stage5_04_after_confirm_farm.png")

	# 5) Floresta apos confirmar: escolha permanece e nada e' instanciado.
	_regions.change_region(RegionCatalog.FOREST_ID)
	await _wait_frames(45)
	print("Floresta: regiao=", _regions.get_current_region_id(),
		" | escolhido=", GameState.get_selected_monster_id(),
		" | seleção aberta: ", _selection.is_open())
	await _capture("stage5_05_forest_after_confirm.png")
	quit(0)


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
		print("Captura: ", file_name)
