extends SceneTree
## Refaz a fazenda V2 sobre scenes/world/demo_world.tscn (tools/farm_layout_v2.gd).
##   godot --headless --path . --script res://tools/rebuild_farm_v2.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/rebuild_farm_v2.gd -- farm
## "art" grava o atlas da parede (precisa importar antes do passo "farm").

const CliffArt := preload("res://tools/cliff_art.gd")
const FarmLayout := preload("res://tools/farm_layout_v2.gd")
const WORLD := "res://scenes/world/demo_world.tscn"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("art"):
		CliffArt.build(&"farm")
		print("Gerado: ", CliffArt.png_path(&"farm"))
	if args.has("farm"):
		CliffArt.build_tileset(&"farm")
		print("Gerado: ", CliffArt.tileset_path(&"farm"))
		var root := (load(WORLD) as PackedScene).instantiate() as Node2D
		var counts: Dictionary = FarmLayout.apply(root)
		var packed := PackedScene.new()
		var err := packed.pack(root)
		if err == OK:
			err = ResourceSaver.save(packed, WORLD)
		print("Fazenda V2: ", counts, " | salvar: ", err)
		root.free()
	quit()
