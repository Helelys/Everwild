class_name CabinInterior
extends RegionBase
## Casa do jogador por dentro (2026-12-21): a sala de sempre e, conforme o
## nivel da casa (HouseUpgrades), os comodos da reforma ligados a ela por um
## corredor curto: o quarto a leste (nivel 1) e a cozinha a oeste (nivel 2).
##
## Os comodos sao montados aqui, em tempo de jogo: desenho por cima da sala,
## paredes, enfeites fixos e as casas do chao (que dao a camera o tamanho da
## casa). A parede da sala do lado do comodo vira duas, com o vao do
## corredor. Os moveis do jogador continuam onde estavam; o piso dos comodos
## entra na area de arrumar moveis (get_extra_areas) e a frente dos corredores
## fica livre (get_blocked_rects). Refaz-se quando a marceneira termina uma
## reforma (grupo HouseUpgrades.VIEWS_GROUP).

## Os comodos foram refeitos (o fogao da cozinha e' novo: main.gd liga o "E").
signal rebuilt

const WING_NODE := "Wings"
const WING_WALLS_NODE := "WingWalls"
const DECOR_PREFIX := "Wing_"
## Casa do chao usada pela sala (CabinArt.TILE_VOID): so' marca o tamanho.
const VOID_TILE := Vector2i(5, 0)
const WALLS_NODE := "Walls"

## Comodos: nivel que libera, nome, desenho (e onde fica), piso, corredor,
## casas do chao, parede da sala que ganha o vao, paredes novas e enfeites
## [nome, cena, posicao].
const WINGS: Array[Dictionary] = [
	{"name": "Bedroom", "title": "Quarto", "level": 1,
		"art": "res://art/farm/rooms/cabin_room_east.png", "art_at": Vector2(256, 0),
		"floor": Rect2(288, 48, 160, 112), "passage": Rect2(256, 96, 32, 32), "cells": Rect2i(20, 0, 10, 12),
		"opens": "Wall2",
		"walls": [Rect2(256, 16, 32, 80), Rect2(256, 128, 32, 48), Rect2(272, 16, 192, 32),
			Rect2(448, 16, 16, 160), Rect2(272, 160, 192, 16)],
		"keep_clear": [Rect2(232, 96, 24, 32), Rect2(288, 96, 24, 32)],
		"decor": [["Wardrobe", "res://scenes/town/home_wardrobe.tscn", Vector2(424, 60)],
			["Armchair", "res://scenes/town/home_armchair.tscn", Vector2(318, 66)],
			["Plant", "res://scenes/town/plant.tscn", Vector2(436, 152)]]},
	{"name": "Kitchen", "title": "Cozinha", "level": 2,
		"art": "res://art/farm/rooms/cabin_room_west.png", "art_at": Vector2(-160, 0),
		"floor": Rect2(-128, 48, 160, 112), "passage": Rect2(32, 96, 32, 32), "cells": Rect2i(-10, 0, 10, 12),
		"opens": "Wall1",
		"walls": [Rect2(32, 16, 32, 80), Rect2(32, 128, 32, 48), Rect2(-144, 16, 192, 32),
			Rect2(-144, 16, 16, 160), Rect2(-144, 160, 192, 16)],
		"keep_clear": [Rect2(64, 96, 24, 32), Rect2(8, 96, 24, 32)],
		"decor": [["Stove", "res://scenes/town/kitchen_stove.tscn", Vector2(-104, 62)],
			["JarRack", "res://scenes/town/jar_rack.tscn", Vector2(-56, 62)],
			["LowShelf", "res://scenes/town/low_shelf.tscn", Vector2(-12, 62)],
			["Table", "res://scenes/town/home_table.tscn", Vector2(-48, 122)],
			["BreadBasket", "res://scenes/town/bread_basket.tscn", Vector2(-112, 150)]]},
]


## A reforma chegou com a casa fora da tela: refaz quando ela voltar a aparecer
## (assim as paredes novas nao colidem enquanto o jogador esta' em outro lugar).
var _pending := false


func _ready() -> void:
	add_to_group(HouseUpgrades.VIEWS_GROUP)
	visibility_changed.connect(_on_visibility_changed)
	_rebuild()


## Monta os comodos liberados pelo nivel atual (e tira os que nao estao).
func refresh_house() -> void:
	if not visible:
		_pending = true
		return
	_rebuild()


func _on_visibility_changed() -> void:
	if visible and _pending:
		_pending = false
		_rebuild()


func _rebuild() -> void:
	var old_art := get_node_or_null(WING_NODE)
	if old_art != null:
		remove_child(old_art)
		old_art.free()
	var old_walls := get_node_or_null(WING_WALLS_NODE)
	if old_walls != null:
		remove_child(old_walls)
		old_walls.free()
	var entities := get_entities()
	if entities != null:
		for child in entities.get_children():
			if String(child.name).begins_with(DECOR_PREFIX):
				entities.remove_child(child)
				child.free()
	var art_root := Node2D.new()
	art_root.name = WING_NODE
	add_child(art_root)
	var room_art := get_node_or_null("RoomArt")
	if room_art != null:
		move_child(art_root, room_art.get_index() + 1)
	var wall_body := StaticBody2D.new()
	wall_body.name = WING_WALLS_NODE
	wall_body.collision_mask = 0
	add_child(wall_body)
	var main_walls := get_node_or_null(WALLS_NODE)
	var ground := get_ground()
	for wing: Dictionary in WINGS:
		var open := is_wing_open(wing.name)
		if main_walls != null:
			var opened := main_walls.get_node_or_null(String(wing.opens)) as CollisionShape2D
			if opened != null:
				opened.set_deferred(&"disabled", open)
		var cells: Rect2i = wing.cells
		for y in range(cells.position.y, cells.end.y):
			for x in range(cells.position.x, cells.end.x):
				if ground == null:
					break
				if open:
					ground.set_cell(Vector2i(x, y), 0, VOID_TILE)
				else:
					ground.erase_cell(Vector2i(x, y))
		if not open:
			continue
		var sprite := Sprite2D.new()
		sprite.name = String(wing.name)
		sprite.texture = load(String(wing.art))
		sprite.centered = false
		sprite.position = wing.art_at
		sprite.scale = FineSprite.SCALE
		art_root.add_child(sprite)
		for rect: Rect2 in wing.walls:
			var shape := CollisionShape2D.new()
			var box := RectangleShape2D.new()
			box.size = rect.size
			shape.shape = box
			shape.position = rect.get_center()
			wall_body.add_child(shape)
		if entities != null:
			for entry: Array in wing.decor:
				var node := (load(String(entry[1])) as PackedScene).instantiate() as Node2D
				node.name = "%s%s_%s" % [DECOR_PREFIX, String(wing.name), String(entry[0])]
				node.position = entry[2]
				entities.add_child(node)
	if fine_art:
		FineNature.dress_props(self)
	if is_inside_tree():
		var camera := get_viewport().get_camera_2d()
		if camera != null and is_visible_in_tree():
			apply_camera_limits(camera)
			refresh_edges()
	rebuilt.emit()


## True se o comodo ("Bedroom", "Kitchen") ja' foi construido.
func is_wing_open(wing_name: String) -> bool:
	for wing: Dictionary in WINGS:
		if wing.name == wing_name:
			return HouseUpgrades.level() >= int(wing.level)
	return false


## Piso dos comodos construidos (alem da sala), para arrumar moveis.
func get_extra_areas() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for wing: Dictionary in WINGS:
		if is_wing_open(wing.name):
			out.append(wing.floor)
	return out


## Frente dos corredores: nada de moveis ali, para nao trancar o caminho.
func get_blocked_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for wing: Dictionary in WINGS:
		if is_wing_open(wing.name):
			for rect: Rect2 in wing.keep_clear:
				out.append(rect)
	return out


## Meio do piso do comodo (para os testes e capturas).
func get_wing_center(wing_name: String) -> Vector2:
	for wing: Dictionary in WINGS:
		if wing.name == wing_name:
			return (wing.floor as Rect2).get_center()
	return Vector2.ZERO
