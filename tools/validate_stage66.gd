extends SceneTree
## Etapa 66 (2026-12-26): visual dos menus em pixel fino (FineBox).
##   godot --headless --path . --script res://tools/validate_stage66.gd

const UI_DIR := "res://scripts/ui/"
const OLD_ART: Array[String] = ["res://assets/ui/panel.png", "res://assets/ui/slot.png", "res://assets/ui/coin.png",
	"res://assets/ui/ruby.png", "res://assets/ui/trophy.png"]

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	_check_pieces()
	_check_spans()
	_check_scripts()
	await _check_screens()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _check_pieces() -> void:
	var bad: Array[StringName] = []
	for piece: StringName in FineBox.CUTS:
		var cut: Array = FineBox.CUTS[piece]
		var art := FineBox.texture(piece)
		if art == null or cut[0] * 2 >= art.get_width() or cut[1] + cut[2] >= art.get_height():
			bad.append(piece)
	_check(bad.is_empty(), "as peças existem e sobra meio entre os cortes %s" % [bad])
	_check(is_same(FineBox.texture(&"frame"), FineBox.texture(&"frame")), "a imagem fica na memória (senão a peça sai branca)")


## Os trechos cobrem a caixa inteira, sem buraco nem sobra.
func _check_spans() -> void:
	var ok := true
	for length: float in [3.0, 16.0, 22.0, 57.5, 268.0]:
		for tiled: bool in [true, false]:
			var at := 10.0
			for span: Array in FineBox._spans(10.0, length, 104.0, 28.0, 32.0, tiled):
				ok = ok and is_equal_approx(span[0], at) and span[2] >= 0.0 and span[2] + span[3] <= 104.01
				at += span[1]
			ok = ok and is_equal_approx(at, 10.0 + length)
	_check(ok, "os cortes cobrem caixas de qualquer tamanho")


## Toda peca citada no codigo existe, e ninguem usa a arte antiga.
func _check_scripts() -> void:
	var missing: Array[String] = []
	var old: Array[String] = []
	var pattern := RegEx.create_from_string("(?:FineBox\\.(?:create|stamp|texture)\\(|get_canvas_item\\(\\), )&\"(\\w+)\"")
	for file in DirAccess.get_files_at(UI_DIR):
		if not file.ends_with(".gd"):
			continue
		var source := FileAccess.get_file_as_string(UI_DIR + file)
		for found in pattern.search_all(source):
			if not ResourceLoader.exists("%s%s.png" % [FineBox.DIR, found.get_string(1)]):
				missing.append("%s: %s" % [file, found.get_string(1)])
		for path in OLD_ART:
			if source.contains(path):
				old.append("%s: %s" % [file, path])
	_check(missing.is_empty(), "toda peça citada existe %s" % [missing])
	_check(old.is_empty(), "nenhuma tela usa a arte antiga %s" % [old])


func _check_screens() -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(&"varkhan")
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 20:
		await process_frame
	var ui := main.get_node("GameUI")
	var frames := 0
	var plain: Array[String] = []
	for control: Control in ui.find_children("*", "Control", true, false):
		if control is BackpackUi.FrameArt:
			frames += 1
		var drawn: bool = control is BackpackUi.FrameArt or control is BackpackUi.SlotArt or control is BackpackUi.TabArt \
			or control is BackpackUi.CloseArt or control.get_script() == HudPlate
		if drawn and control.material != FineBox.MATERIAL:
			plain.append(String(control.get_path()))
	_check(frames >= 10, "os menus usam a moldura nova (%d)" % frames)
	_check(plain.is_empty(), "todas as peças nítidas em qualquer janela %s" % [plain])
	var chest := (load("res://scenes/objects/chest.tscn") as PackedScene).instantiate() as Chest
	root.add_child(chest)
	ui.open_chest_panel(chest)
	await process_frame
	var frame := ui.find_child("ChestPanel", true, false).get_node("Frame") as Panel
	_check(frame.get_theme_stylebox("panel") is FineBox, "o baú usa o painel de madeira")
	main.queue_free()
	chest.queue_free()
	await process_frame


const BackpackUi := preload("res://scripts/ui/backpack_ui.gd")
const HudPlate := preload("res://scripts/ui/hud_plate.gd")
