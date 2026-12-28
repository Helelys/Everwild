extends SceneTree
## Etapa 67 (2026-12-27): placas da batalha e tela inicial em pixel fino.
##   godot --headless --path . --script res://tools/validate_stage67.gd

const MENU := "res://scenes/ui/main_menu.tscn"
const BATTLE := "res://scenes/combat/battle_scene.tscn"
const TITLE_DIR := "res://art/ui/title/"
const LAYERS: Array[String] = ["sky", "landscape", "foreground"]
const SCREEN := Rect2(0, 0, 640, 360)

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	await _check_title()
	await _check_battle()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _check_title() -> void:
	for layer in LAYERS:
		var art := load(TITLE_DIR + layer + ".png") as Texture2D
		_check(art != null and art.get_size() == Vector2(1280, 720), "camada %s em pixel fino (1280x720)" % layer)
	var fall := load(TITLE_DIR + "waterfall.png") as Texture2D
	_check(fall.get_height() == 128, "a cachoeira emenda a cada 64 px da tela")
	var menu := (load(MENU) as PackedScene).instantiate() as Control
	root.add_child(menu)
	await create_timer(0.8).timeout
	var big: Array[String] = []
	for rect: TextureRect in menu.get_node("Backdrop").find_children("*", "TextureRect", true, false):
		if rect.texture.resource_path.begins_with(TITLE_DIR) and not rect.size.is_equal_approx(rect.texture.get_size() * 0.5):
			big.append(String(rect.name))
	_check(big.is_empty(), "toda a arte aparece pela metade %s" % [big])
	for path: String in ["%NewGameButton", "%ContinueButton", "%OptionsButton", "%QuitButton"]:
		var button := menu.get_node(path) as Button
		_check(button.get_theme_stylebox("normal") is FineBox and button.icon != null \
				and button.get_theme_constant("icon_max_width") == 16 and button.size.y < 30.0, "botão %s com placa e símbolo" % button.text)
	var version := menu.get_node("%Version") as Label
	var place := version.get_global_rect()
	var screen := menu.get_viewport_rect().size
	_check(version.visible and version.text == "Versão " + str(ProjectSettings.get_setting("application/config/version")),
		"mostra a versão do projeto (%s)" % version.text)
	_check(place.end.x <= screen.x and place.position.x > screen.x * 0.5 and place.position.y >= 0.0 and place.end.y < 40.0,
		"versão no canto superior direito %s" % place)
	var logo := menu.get_node("%Logo") as TextureRect
	_check(logo.size.is_equal_approx(logo.texture.get_size() * 0.5), "logotipo sem deformar")
	menu.queue_free()
	await process_frame


func _check_battle() -> void:
	var battle := (load(BATTLE) as PackedScene).instantiate()
	root.add_child(battle)
	await create_timer(0.3).timeout
	var plates := 0
	var rings := 0
	var outside: Array[String] = []
	for control: Control in battle.find_children("*", "Control", true, false):
		plates += int(control is BattleHudArt.Plate)
		rings += int(control is BattleHudArt.Ring)
		if control is BattleHudArt.Plate and not SCREEN.encloses(control.get_global_rect()):
			outside.append(String(control.name))
	_check(plates == 4 and rings == 2, "quatro placas e dois aros de retrato (%d, %d)" % [plates, rings])
	_check(outside.is_empty(), "as placas cabem na tela %s" % [outside])
	var plate := battle.find_child("CommandPlate", true, false) as Control
	var area := plate.get_global_rect()
	var loose: Array[String] = []
	var commands: Array[Button] = []
	for button: Button in battle.find_children("*", "Button", true, false):
		if not button.get_theme_stylebox("normal") is FineBox or not area.encloses(button.get_global_rect()):
			loose.append(button.text)
		if button.icon != null:
			commands.append(button)
	_check(loose.is_empty(), "os botões são tábuas dentro da placa %s" % [loose])
	_check(commands.size() == 4, "os quatro comandos têm símbolo")
	var crossed := false
	for a in commands:
		for b in commands:
			crossed = crossed or a != b and a.get_rect().intersects(b.get_rect())
	_check(not crossed, "os comandos não se sobrepõem")
	battle.queue_free()
	await process_frame
