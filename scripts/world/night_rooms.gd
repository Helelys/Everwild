class_name NightRooms
extends RefCounted
## Janelas dos interiores (2026-12-23): de noite a sala perde o sol no piso e
## mostra o ceu escuro. Os fundos noturnos tem o mesmo nome dos de dia e ficam em
## DIR (tools/generate_night_rooms.gd). Galinheiro e celeiro cuidam do proprio
## fundo (RanchInterior); o que nao tem par noturno fica como esta'.

const DIR := "res://art/night_rooms/"
const DAY_META: StringName = &"day_texture"
const OVERLAY_NODE := "NightWindows"
const WINDOW_TILE_ART := DIR + "window_tile.png"
## Janela no tileset das casas simples (CabinArt.TILE_WALL_WINDOW).
const WINDOW_TILE := Vector2i(3, 0)


## Troca os fundos da regiao para a hora atual (pode chamar sempre).
static func apply(region: Node, night: bool) -> void:
	if region == null:
		return
	var sprites: Array[Node] = [region.get_node_or_null("RoomArt")]
	var wings := region.get_node_or_null(CabinInterior.WING_NODE)
	if wings != null:
		sprites.append_array(wings.get_children())
	for sprite in sprites:
		if sprite is Sprite2D:
			_swap(sprite as Sprite2D, night)
	_apply_tiles(region, night)


static func _swap(sprite: Sprite2D, night: bool) -> void:
	if not sprite.has_meta(DAY_META):
		if not night or sprite.texture == null:
			return
		var path := DIR + sprite.texture.resource_path.get_file()
		if path == sprite.texture.resource_path or not ResourceLoader.exists(path):
			return
		sprite.set_meta(DAY_META, sprite.texture)
	var day: Texture2D = sprite.get_meta(DAY_META)
	sprite.texture = load(DIR + day.resource_path.get_file()) if night else day


## Casas feitas de tiles: um desenho por cima de cada janela.
static func _apply_tiles(region: Node, night: bool) -> void:
	var overlay := region.get_node_or_null(OVERLAY_NODE) as Node2D
	if overlay == null:
		var ground := region.get_node_or_null(RegionBase.GROUND_NODE) as TileMapLayer
		if not night or ground == null or region.has_node("RoomArt") or not region is RegionBase \
				or not RegionCatalog.TOWN_INTERIORS.has((region as RegionBase).region_id):
			return
		overlay = Node2D.new()
		overlay.name = OVERLAY_NODE
		for cell in ground.get_used_cells_by_id(-1, WINDOW_TILE):
			var window := Sprite2D.new()
			window.texture = load(WINDOW_TILE_ART)
			window.position = ground.map_to_local(cell)
			overlay.add_child(window)
		region.add_child(overlay)
		region.move_child(overlay, ground.get_index() + 1)
	overlay.visible = night
