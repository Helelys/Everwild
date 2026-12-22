extends SceneTree
## Icones 16x16 das ferramentas (refeitos em 2026-12-22 com as sprites do
## usuario, tools/tool_sprite_art.gd): machado, picareta, regador, enxada e
## foice. Usados na mochila, no bau e na barra de equipamentos.
##   godot --headless --path . --script res://tools/generate_tool_icons.gd

const Palette := preload("res://scripts/art/palette.gd")
const PlayerArt := preload("res://tools/player_art.gd")
const ToolArt := preload("res://tools/tool_sprite_art.gd")


func _initialize() -> void:
	for tool: StringName in ToolArt.SOURCES:
		var img := ToolArt.icon(tool)
		PlayerArt._outline(img, Palette.INK_DARK)
		var path := "res://assets/items/%s.png" % tool
		img.save_png(ProjectSettings.globalize_path(path))
		print("Ícone: ", path)
	quit()
