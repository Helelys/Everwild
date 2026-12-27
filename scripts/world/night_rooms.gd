class_name NightRooms
extends RefCounted
## Janelas dos interiores (2026-12-23): de noite a sala perde o sol no piso e
## mostra o ceu escuro. Os fundos noturnos tem o mesmo nome dos de dia e ficam em
## DIR (art_src/scenery/rooms.mjs e town_rooms.mjs). Galinheiro e celeiro cuidam do proprio
## fundo (RanchInterior); o que nao tem par noturno fica como esta'.

const DIR := "res://art/night_rooms/"
const DAY_META: StringName = &"day_texture"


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
