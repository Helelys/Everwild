extends SceneTree
## Etapa 58 (2026-12-26): praia em pixel fino (areia, mar, pocas, coqueiros,
## pier e cabana), sem mudar paredes, pocas, pesca, saidas nem cocos.
##   godot --headless --path . --script res://tools/validate_stage58.gd

const OLD := "res://art/beach/"
## O que segue na pasta antiga de proposito: folha e vara do Anselmo (ja' sao pixel fino).
const KEPT: Array[String] = ["anselmo_sheet.png", "fishing_rod_0.png", "fishing_rod_1.png"]
const PIERS := {VillageProjects.Stage.OPEN: "pier_broken", VillageProjects.Stage.BUILDING: "pier_site", VillageProjects.Stage.DONE: "pier_new"}

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.BEACH_ID, &"from_town")
	await _physics(4)
	var beach := regions.get_current_instance() as RegionBase
	_check(beach.fine_art, "a praia usa o pixel fino")
	_check_textures(beach)
	_check_ground(beach)
	_check_palms(beach)
	_check_steps(beach)
	_check_pier(beach)
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _check_textures(beach: RegionBase) -> void:
	var old: Array[String] = []
	var wrong: Array[String] = []
	for node in beach.find_children("*", "Node2D", true, false):
		var paths: Array[String] = []
		if node is Sprite2D and (node as Sprite2D).texture != null:
			paths.append((node as Sprite2D).texture.resource_path)
		elif node is AnimatedSprite2D:
			var frames := (node as AnimatedSprite2D).sprite_frames
			for i in frames.get_frame_count(&"default") if frames.has_animation(&"default") else 0:
				paths.append(frames.get_frame_texture(&"default", i).resource_path)
		for path in paths:
			if path.begins_with(OLD) and path.get_file() not in KEPT:
				old.append("%s: %s" % [node.name, path.get_file()])
			if path.begins_with("res://art/farm/") and (node as Node2D).scale.abs() != FineSprite.SCALE:
				wrong.append(String(node.name))
	_check(old.is_empty(), "nenhum desenho antigo sobrou na praia %s" % [old])
	_check(wrong.is_empty(), "toda a arte nova na escala do pixel fino %s" % [wrong])


func _check_ground(beach: RegionBase) -> void:
	var size := beach.get_map_rect().size
	for layer: String in ["DirtOverlay", "GrassOverlay"]:
		var sprite := beach.get_node(layer) as Sprite2D
		_check(sprite.texture.get_size() * sprite.scale == size, "%s cobre o mapa inteiro" % layer)
	var sand := beach.get_node("Sand") as Sprite2D
	var sea := beach.get_node("Sea") as AnimatedSprite2D
	var sea_size := sea.sprite_frames.get_frame_texture(&"default", 0).get_size() * sea.scale
	_check(sand.position.y + sand.texture.get_size().y * sand.scale.y > sea.position.y, "a areia continua por baixo da beira do mar")
	_check(sea.position + sea_size == size and sea.sprite_frames.get_frame_count(&"default") == 8 and sea.is_playing(), "o mar animado (8 quadros) vai até o fim do mapa")
	_check(not (beach.get_node("Decor") as CanvasItem).visible, "os enfeites antigos do chão ficam escondidos")
	_check(beach.get_node("Sand").get_index() < beach.get_node("GrassOverlay").get_index(), "a grama cai por cima da areia")


func _check_palms(beach: RegionBase) -> void:
	var looks := {}
	var right := true
	var feet := true
	var count := 0
	for node in beach.get_entities().get_children():
		if not node is CoconutPalm:
			continue
		count += 1
		var palm := node as CoconutPalm
		var sprite := palm.get_node("Sprite") as Sprite2D
		var look := sprite.texture.resource_path.get_file().trim_prefix("palm_").to_int()
		looks[look] = true
		right = right and (look in CoconutPalm.FINE_WITH_COCONUTS) == palm.has_coconuts
		var bottom := (sprite.offset.y + sprite.texture.get_height() * 0.5) * sprite.scale.y
		feet = feet and bottom > 0.0 and bottom <= 4.0
	_check(count == 40 and looks.size() >= 8, "40 coqueiros, com %d desenhos diferentes" % looks.size())
	_check(right, "só tem cocos no desenho quem pode dar coco")
	_check(feet, "o pé de cada coqueiro continua no mesmo lugar")


func _check_steps(beach: RegionBase) -> void:
	var puddle := beach.get_node("Puddles").get_child(1) as Puddle
	for case: Array in [[Vector2(300, 60), StepSurface.GRASS, "grama"], [Vector2(480, 320), StepSurface.SAND, "areia"],
			[Vector2(168, 580), StepSurface.WOOD, "píer"], [puddle.position + puddle.world_size() * 0.5, StepSurface.WATER, "poça"]]:
		var found := StepSurface.at(beach, RegionCatalog.BEACH_ID, case[0])
		_check(found == case[1], "som do passo: %s (%s)" % [case[2], found])


func _check_pier(beach: RegionBase) -> void:
	for stage: VillageProjects.Stage in PIERS:
		var before := beach.get_node_or_null("PierProject")
		if before != null:
			before.free()
		VillageYard._build_pier(beach, stage)
		var pier := beach.get_node("PierProject") as Sprite2D
		_check(pier.texture.resource_path == "res://art/farm/village/%s.png" % PIERS[stage] and pier.texture.get_size() * pier.scale == Vector2(72, 148),
			"píer da vila: %s" % PIERS[stage])


func _physics(count: int) -> void:
	for i in count:
		await physics_frame
