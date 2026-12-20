extends SceneTree
## Grama V3 (tools/grass_overlay.gd) nas cenas que ja' existem, em duas fases
## (o PNG precisa ser importado entre elas):
##   godot --headless --path . --script res://tools/generate_grass_overlay.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_grass_overlay.gd -- scenes
## "art": grava assets/environment/grass/<regiao>_grass.png.
## "scenes": chao de terra + GrassOverlay na fazenda e na cidade; na floresta
## tambem o TallGrass (capim alto das manchas de encontro, em PNG).

const GrassOverlay := preload("res://tools/grass_overlay.gd")
const FarmLayout := preload("res://tools/farm_layout_v2.gd")
const Town := preload("res://tools/generate_town.gd")

const FOREST_SCENE := "res://scenes/world/regions/forest.tscn"
const FOREST_SEED := 20261221

const REGIONS: Array = [
	{"scene": "res://scenes/world/demo_world.tscn", "png": GrassOverlay.FARM_PNG},
	{"scene": "res://scenes/world/regions/town.tscn", "png": GrassOverlay.TOWN_PNG},
]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in REGIONS.size():
		var r: Dictionary = REGIONS[i]
		var size: Vector2i = FarmLayout.SIZE if i == 0 else Town.SIZE
		var dirt: Dictionary = GrassOverlay.dirt_from_rects(FarmLayout.PATHS if i == 0 else Town.PATHS)
		var s: int = FarmLayout.SEED if i == 0 else Town.SEED
		if args.has("art"):
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(String(r.png).get_base_dir()))
			var img := GrassOverlay.build_image(size, dirt, s)
			img.save_png(ProjectSettings.globalize_path(r.png))
			print("Gerado: ", r.png, " ", img.get_size())
		if args.has("scenes"):
			var root := (load(r.scene) as PackedScene).instantiate() as Node2D
			GrassOverlay.apply(root, size, dirt, s, r.png)
			var packed := PackedScene.new()
			var err := packed.pack(root)
			if err == OK:
				err = ResourceSaver.save(packed, r.scene)
			print("Cena: ", r.scene, " salvar: ", err)
			root.free()
	_forest(args)
	quit()


func _forest(args: PackedStringArray) -> void:
	var root := (load(FOREST_SCENE) as PackedScene).instantiate() as Node2D
	var size: Vector2i = (root.get_node("Ground") as TileMapLayer).get_used_rect().end
	var cells: Dictionary = GrassOverlay.forest_cells(root)
	var covered: Dictionary = GrassOverlay.forest_ground_cells(cells)
	if args.has("art"):
		var img := GrassOverlay.build_image(size, GrassOverlay.not_grass(size, covered), FOREST_SEED,
			GrassOverlay.forest_palette(), GrassOverlay.forest_zones(cells))
		img.save_png(ProjectSettings.globalize_path(GrassOverlay.FOREST_PNG))
		print("Gerado: ", GrassOverlay.FOREST_PNG, " ", img.get_size(), " (grama %d, musgo %d, folhas %d)"
			% [cells.grass.size(), cells.moss.size(), cells.litter.size()])
		var patch := {}
		for c: Vector2 in root.get_node("GrassEncounters").get("patch_cells") as PackedVector2Array:
			patch[Vector2i(c)] = true
		var tall := GrassOverlay.build_tall_image(size, patch, FOREST_SEED)
		tall.save_png(ProjectSettings.globalize_path(GrassOverlay.TALL_PNG))
		print("Gerado: ", GrassOverlay.TALL_PNG, " (", patch.size(), " celulas de capim alto)")
	if args.has("scenes"):
		GrassOverlay.apply_forest(root, size, cells, FOREST_SEED)
		var packed := PackedScene.new()
		var err := packed.pack(root)
		if err == OK:
			err = ResourceSaver.save(packed, FOREST_SCENE)
		print("Cena: ", FOREST_SCENE, " salvar: ", err)
	root.free()
