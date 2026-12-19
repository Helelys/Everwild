extends SceneTree
## Capturas da tela de opcoes do menu principal (tela 640x360). Executar SEM --headless:
##   godot --path . --script res://tools/capture_options.gd
## Grava em production/qa/evidence/: opcoes_video.png, opcoes_audio.png, opcoes_jogo.png.
## So' abre as abas: nenhuma opcao e' alterada.

const OUTPUT_DIR := "res://production/qa/evidence"
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var menu: Control = (load(MENU_SCENE) as PackedScene).instantiate()
	root.add_child(menu)
	for i in 30:
		await process_frame
	(menu.get_node("%OptionsButton") as Button).emit_signal("pressed")
	var options: OptionsMenu = menu.get_options_menu()
	for pair in [["video", "opcoes_video.png"], ["audio", "opcoes_audio.png"], ["game", "opcoes_jogo.png"]]:
		options.open(pair[0])
		for i in 10:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := ProjectSettings.globalize_path(OUTPUT_DIR.path_join(pair[1]))
		image.save_png(path)
		print("Captura: ", pair[1], " ", image.get_size())
	quit(0)
