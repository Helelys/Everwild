extends SceneTree
## Capturas da tela inicial. Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_title.gd
## Grava em production/qa/evidence/: tela_inicial.png (logo apos a entrada),
## tela_inicial_animada.png (2 s depois: nuvens, cachoeira, rubi e particulas
## em outra posicao) e tela_inicial_sair.png (foco no botao "Sair").

const OUTPUT_DIR := "res://production/qa/evidence"
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var menu: Control = (load(MENU_SCENE) as PackedScene).instantiate()
	root.add_child(menu)
	await _wait(1.0)
	await _shot("tela_inicial.png")
	await _wait(2.0)
	await _shot("tela_inicial_animada.png")
	(menu.get_node("%QuitButton") as Button).grab_focus()
	await _wait(0.3)
	await _shot("tela_inicial_sair.png")
	quit(0)


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path(OUTPUT_DIR.path_join(file)))
	print("Captura: ", file, " ", image.get_size())
