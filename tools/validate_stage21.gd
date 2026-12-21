extends SceneTree
## Validacao da Etapa 21 (2026-12-21): os minerios das cavernas estao nos
## arquivos do jogo (arte + OreCatalog) e nenhum mapa os usa ainda.
##   godot --headless --path . --script res://tools/validate_stage21.gd

var _failures := 0


func _initialize() -> void:
	print("=== Validacao da Etapa 21 (minerios guardados) ===")
	for ore in OreCatalog.ALL:
		var heights: Array[int] = []
		for variant in range(1, OreCatalog.VARIANTS + 1):
			var path := OreCatalog.texture_path(ore, variant)
			if ResourceLoader.exists(path):
				heights.append((load(path) as Texture2D).get_height())
		_check(heights.size() == OreCatalog.VARIANTS, "%s: 6 imagens" % OreCatalog.DISPLAY_NAMES[ore])
		_check(heights.size() == 6 and heights[1] < heights[2] and heights[3] < heights[4],
			"%s: pequenas < medias < grandes %s" % [ore, heights])
	_check(OreCatalog.texture_path(&"copper", 7) == "" and OreCatalog.texture_path(&"nada", 1) == "",
		"pedido invalido devolve vazio")
	_check(OreCatalog.size_of(2) == OreCatalog.SIZE_SMALL and OreCatalog.size_of(4) == OreCatalog.SIZE_MEDIUM
		and OreCatalog.size_of(5) == OreCatalog.SIZE_LARGE, "tamanhos por variante")
	var using: Array[String] = []
	var scenes := _scenes("res://scenes/")
	for path in scenes:
		var text := FileAccess.get_file_as_string(path)
		if text.contains("environment/ores") or text.contains("ore_catalog"):
			using.append(path)
	_check(scenes.size() > 20 and using.is_empty(), "nenhuma das %d cenas usa minerio %s" % [scenes.size(), using])
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "%d VERIFICACAO(OES) FALHARAM" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	print("[OK] " if condition else "[FALHA] ", description)
	if not condition:
		_failures += 1


func _scenes(dir: String) -> Array[String]:
	var out: Array[String] = []
	for sub in DirAccess.get_directories_at(dir):
		out.append_array(_scenes(dir + sub + "/"))
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".tscn"):
			out.append(dir + file)
	return out
