extends SceneTree
## Procura arte antiga (1 pixel por pixel do mundo) que ainda aparece no jogo:
## visita cada regiao e lista desenhos visiveis sem escala de pixel fino.
##   godot --headless --path . --script res://tools/audit_old_art.gd

var _seen: Dictionary = {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 6:
		await process_frame
	_walk(main.get_node("GameUI"), "UI")
	var regions := main.get_node("Regions") as RegionManager
	for data in RegionCatalog.build_all():
		regions.change_region(data.id, &"")
		for i in 4:
			await process_frame
		_walk(regions.get_current_instance(), String(data.id))
		_walk(regions.get_player(), "jogador")
	var keys := _seen.keys()
	keys.sort()
	for key: String in keys:
		print("ANTIGO ", key, " <- ", ", ".join(_seen[key].keys()).left(150))
	print("TOTAL ", keys.size())
	quit()


func _walk(node: Node, place: String) -> void:
	if node is CanvasItem and not (node as CanvasItem).visible and place != "UI":
		return
	var texture: Texture2D
	var step := Vector2.ONE
	if node is Sprite2D:
		texture = (node as Sprite2D).texture
		step = (node as Sprite2D).global_scale.abs()
	elif node is AnimatedSprite2D and (node as AnimatedSprite2D).sprite_frames != null:
		var anim := node as AnimatedSprite2D
		texture = anim.sprite_frames.get_frame_texture(anim.animation, anim.frame)
		step = anim.global_scale.abs()
	elif node is TextureRect:
		texture = (node as TextureRect).texture
		if texture != null and texture.get_width() > 0:
			step = Vector2.ONE * (node as TextureRect).size.x / texture.get_width()
	elif node is TileMapLayer:
		var layer := node as TileMapLayer
		if layer.enabled and layer.self_modulate.a > 0.0 and not layer.get_used_cells().is_empty():
			var source := layer.tile_set.get_source(layer.get_cell_source_id(layer.get_used_cells()[0])) as TileSetAtlasSource
			if source != null:
				texture = source.texture
				step = layer.global_scale.abs()
	if texture != null and step.x > 0.6:
		var path := texture.resource_path
		if path.is_empty() and texture is AtlasTexture and (texture as AtlasTexture).atlas != null:
			path = (texture as AtlasTexture).atlas.resource_path
		var key := "%s x%.2f" % [path if not path.is_empty() else "(gerada) " + texture.get_class(), step.x]
		if not _seen.has(key):
			_seen[key] = {}
		_seen[key]["%s:%s" % [place, node.name]] = true
	for child in node.get_children():
		_walk(child, place)
