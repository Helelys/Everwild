extends SceneTree
## Validacao automatizada da Etapa 9: opcoes do jogo (GameSettings + tela de opcoes).
##
## Cobre: padroes sem arquivo, gravar e reler, valores invalidos voltam ao
## padrao, porcentagem limitada a 0..1, ciclo de escolhas com volta, liga e
## desliga, restaurar padroes, lista de resolucoes (multiplos de 640x360),
## leitura de "1280x720", limite de FPS e volume do barramento aplicados; e no
## menu principal: "Opcoes" abre a tela com as abas Video / Audio / Jogo, cada
## aba mostra as suas opcoes, Esc fecha e devolve o foco ao botao "Opcoes".
## Usa um arquivo de teste proprio: as opcoes reais do jogador nao mudam.
##
## Uso: godot --headless --path . --script res://tools/validate_stage9.gd

const TEST_PATH := "user://test_settings_stage9.cfg"
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== Validacao da Etapa 9 (opcoes) ===")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	await _check_settings_unit()
	await _check_menu()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d FALHA(S)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _new_settings() -> GameSettings:
	var settings := GameSettings.new()
	settings.set_storage_path(TEST_PATH)
	root.add_child(settings)
	return settings


func _check_settings_unit() -> void:
	var settings := _new_settings()
	await process_frame
	_check(settings.get_value(&"window_mode") == GameSettings.WINDOWED, "padrao: modo janela")
	_check(settings.get_value(&"resolution") == GameSettings.DEFAULT_RESOLUTION, "padrao: 1280x720")
	_check(settings.get_value(&"vsync") == true and settings.get_value(&"pixel_perfect") == true,
		"padrao: VSync e pixels perfeitos ligados")
	_check(settings.get_value(&"show_hints") == true and settings.get_value(&"show_fps") == false,
		"padrao: dicas ligadas, FPS desligado")
	_check(settings.keys_in("video").size() == 5 and settings.keys_in("audio").size() == 3
		and settings.keys_in("game").size() == 2, "5 opcoes de video, 3 de audio, 2 de jogo")

	settings.set_value(&"max_fps", 60)
	_check(Engine.max_fps == 60, "limite de FPS aplicado (60)")
	settings.set_value(&"window_mode", GameSettings.FULLSCREEN)
	settings.set_value(&"sfx_volume", 0.5)
	settings.set_value(&"master_volume", 1.7)
	_check(is_equal_approx(float(settings.get_value(&"master_volume")), 1.0), "porcentagem limitada a 100%")
	var bus := AudioServer.get_bus_index(&"SFX")
	_check(bus >= 0 and is_equal_approx(AudioServer.get_bus_volume_db(bus), linear_to_db(0.5)),
		"volume dos efeitos aplicado no barramento SFX")
	settings.set_value(&"max_fps", 999)
	_check(settings.get_value(&"max_fps") == 0, "escolha invalida volta ao padrao (sem limite)")
	settings.set_value(&"max_fps", 120)

	var reread := GameSettings.new()
	reread.load_from(TEST_PATH)
	_check(reread.get_value(&"window_mode") == GameSettings.FULLSCREEN and reread.get_value(&"max_fps") == 120
		and is_equal_approx(float(reread.get_value(&"sfx_volume")), 0.5), "opcoes gravadas e relidas do arquivo")
	reread.free()

	settings.cycle(&"window_mode", 1)
	_check(settings.get_value(&"window_mode") == GameSettings.EXCLUSIVE, "ciclo: tela cheia -> exclusiva")
	settings.cycle(&"window_mode", 1)
	_check(settings.get_value(&"window_mode") == GameSettings.WINDOWED, "ciclo: volta para janela no fim")
	settings.cycle(&"window_mode", -1)
	_check(settings.get_value(&"window_mode") == GameSettings.EXCLUSIVE, "ciclo para tras: janela -> exclusiva")
	settings.cycle(&"show_fps", 1)
	_check(settings.get_value(&"show_fps") == true and settings.value_label(&"show_fps") == "Ligado",
		"liga/desliga troca e mostra 'Ligado'")
	_check(settings.value_label(&"sfx_volume") == "50%", "porcentagem mostrada como 50%")

	var sizes: Array = settings.resolution_choices()
	_check(sizes.has("640x360") and sizes.has("1280x720") and sizes.has("1920x1080"),
		"resolucoes multiplas de 640x360 (headless: todas cabem)")
	_check(GameSettings.parse_resolution("1920x1080") == Vector2i(1920, 1080)
		and GameSettings.parse_resolution("abc") == Vector2i(1280, 720), "leitura de resolucao com padrao")

	settings.reset_defaults()
	_check(settings.get_value(&"window_mode") == GameSettings.WINDOWED and settings.get_value(&"max_fps") == 0
		and settings.get_value(&"show_fps") == false, "restaurar padroes")
	settings.queue_free()
	await process_frame


func _check_menu() -> void:
	var menu: Control = (load(MENU_SCENE) as PackedScene).instantiate()
	root.add_child(menu)
	await process_frame
	await process_frame
	var options_button := menu.get_node("%OptionsButton") as Button
	options_button.emit_signal("pressed")
	await process_frame
	var options: OptionsMenu = menu.get_options_menu()
	_check(options != null and options.visible and menu.is_options_open(), "'Opcoes' abre a tela de opcoes")
	_check(not (menu.get_node("Center") as Control).visible, "menu principal escondido com as opcoes abertas")
	var settings := GameSettings.instance(menu)
	if settings == null:
		_check(options.get_node_or_null("Center/Panel") != null, "tela de opcoes montada (sem autoload)")
	else:
		for section in ["video", "audio", "game"]:
			options.open(section)
			await process_frame
			var rows := options.find_child("Rows", true, false) as VBoxContainer
			_check(rows != null and rows.get_child_count() == settings.keys_in(section).size(),
				"aba %s mostra %d opcoes" % [section, settings.keys_in(section).size()])
		_check(options.get_control(&"show_fps") is Button, "liga/desliga e' um botao de escolha")
		options.open("audio")
		await process_frame
		_check(options.get_control(&"music_volume") is HSlider, "volume e' um controle deslizante")
	var esc := InputEventAction.new()
	esc.action = &"ui_cancel"
	esc.pressed = true
	Input.parse_input_event(esc)
	await process_frame
	await process_frame
	_check(not menu.is_options_open(), "Esc fecha a tela de opcoes")
	_check((menu.get_node("Center") as Control).visible and options_button.has_focus(),
		"menu volta com o foco em 'Opcoes'")
	menu.queue_free()
	await process_frame
