extends SceneTree
## Etapa 59 (2026-12-26): montanha em pixel fino (chao, paredoes, escadas e boca
## da caverna), sem mudar trilhas, paredes nem saidas.
##   godot --headless --path . --script res://tools/validate_stage59.gd

const FINE := "res://art/farm/"
const Mountain := preload("res://tools/generate_mountain.gd")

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
	regions.change_region(RegionCatalog.MOUNTAIN_ID, &"from_farm")
	await _physics(4)
	var mountain := regions.get_current_instance() as RegionBase
	_check(mountain.fine_art, "a montanha usa o pixel fino")
	_check_art(mountain)
	_check_ground(mountain)
	_check_cliffs(mountain)
	# A boca da caverna continua abrindo no mesmo lugar.
	var entrance := mountain.get_node("Entities/CaveEntrance") as CaveEntrance
	var asked: Array[bool] = []
	entrance.enter_requested.connect(func() -> void: asked.append(true))
	var player := regions.get_player()
	player.global_position = Mountain.FROM_CAVE_SPAWN
	var animator := player.get_node("Sprite")
	Input.action_press(&"move_up")
	await _physics(3)
	Input.action_release(&"move_up")
	await _physics(3)
	_check(String(animator.call("get_facing")) == "up" and entrance.can_interact(), "dá para entrar na caverna olhando para a boca")
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _check_art(mountain: RegionBase) -> void:
	var old: Array[String] = []
	var kinds := {}
	for sprite: Sprite2D in mountain.find_children("*", "Sprite2D", true, false):
		if sprite.texture == null or not sprite.is_visible_in_tree():
			continue
		var path := sprite.texture.resource_path
		if path.begins_with(FINE):
			kinds[path.trim_prefix(FINE).get_base_dir()] = true
			if sprite.scale.abs() != FineSprite.SCALE:
				old.append("%s (escala)" % sprite.get_path())
		elif path.begins_with("res://assets/environment") or path.begins_with("res://assets/world"):
			old.append("%s: %s" % [sprite.get_parent().name, path.get_file()])
	_check(old.is_empty(), "nenhum desenho antigo sobrou %s" % [old.slice(0, 5)])
	_check(kinds.has("mountain") and kinds.has("trees") and kinds.has("rocks") and kinds.has("props"), "chão, árvores, pedras e arbustos novos %s" % [kinds.keys()])


func _check_ground(mountain: RegionBase) -> void:
	var size := mountain.get_map_rect().size
	for layer: String in ["DirtOverlay", "GrassOverlay", "CliffsOverlay"]:
		var sprite := mountain.get_node(layer) as Sprite2D
		_check(sprite.texture.get_size() * sprite.scale == size, "%s cobre o mapa inteiro" % layer)
	for i in Mountain.PATHS.size():
		var path: Rect2i = Mountain.PATHS[i]
		var middle := Vector2(path.position * 16) + Vector2(path.size * 16) * 0.5
		var step := StepSurface.at(mountain, RegionCatalog.MOUNTAIN_ID, middle)
		_check(step == StepSurface.DIRT, "trilha %d continua de terra" % (i + 1))


func _check_cliffs(mountain: RegionBase) -> void:
	var cells := mountain.get_node("Cliffs") as TileMapLayer
	var image := (mountain.get_node("CliffsOverlay") as Sprite2D).texture.get_image()
	_check(not cells.visible and cells.collision_enabled, "a camada antiga do paredão só segue como parede")
	# Nenhuma parede invisivel: a beirada e' irregular (na arte antiga tambem),
	# entao vale a parte da celula coberta de pedra, nao o pixel do meio.
	var bare: Array[Vector2i] = []
	for cell in cells.get_used_cells():
		var stone := 0
		for y in range(2, 32, 4):
			for x in range(2, 32, 4):
				stone += int(image.get_pixelv(cell * 32 + Vector2i(x, y)).a > 0.5)
		if stone < 13: # um quinto dos 64 pontos
			bare.append(cell)
	_check(bare.is_empty(), "toda parede tem pedra desenhada %s" % [bare])
	var clear := true
	for stair: Sprite2D in mountain.get_node("Stairs").get_children():
		for y in range(4, 48, 8):
			clear = clear and image.get_pixelv(Vector2i((stair.position + Vector2(24, y)) * 2.0)).a < 0.5
	_check(clear, "as três escadas estão livres de pedra")


func _physics(count: int) -> void:
	for i in count:
		await physics_frame
