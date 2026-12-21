class_name FurnitureCatalog
extends RefCounted
## Catalogo dos moveis (2026-12-21): camas e cadeiras que o jogador compra na
## loja da cidade e arruma em casa (furniture_placer.gd).
##
## Cada movel e' um item da mochila (item_data.gd le daqui). "price": preco na
## loja; "views": tamanho em pixels das vistas de frente, de lado e de costas
## (impressos por tools/generate_furniture.gd). A arte e' uma tira com as tres
## vistas, com a base do movel no centro embaixo de cada celula.

const ART_DIR := "res://assets/objects/furniture/"
const KIND_BED: StringName = &"bed"
const KIND_BENCH: StringName = &"bench"
const KIND_ARMCHAIR: StringName = &"armchair"
const VIEW_FRONT := 0
const VIEW_SIDE := 1
const VIEW_BACK := 2
## Giros de 90 graus no sentido horario: a cabeceira/encosto fica em cima (0),
## a direita (1), embaixo (2) ou a esquerda (3).
const ORIENTATIONS := 4
const ORIENTATION_VIEWS: Array[int] = [VIEW_FRONT, VIEW_SIDE, VIEW_BACK, VIEW_SIDE]
## Parte da altura do desenho que ocupa o chao (o resto e' altura do movel).
const BED_DEPTH := 0.8
const BENCH_SIDE_DEPTH := 0.75
const ARMCHAIR_DEPTH := 12
const SEAT_DEPTH := 9

const PIECES := {
	&"bed_blue_diamond": {"name": "Cama de losangos", "kind": &"bed", "price": 180,
		"views": [Vector2i(23, 38), Vector2i(30, 32), Vector2i(23, 34)]},
	&"bed_green": {"name": "Cama verde", "kind": &"bed", "price": 150,
		"views": [Vector2i(23, 38), Vector2i(30, 32), Vector2i(23, 34)]},
	&"bed_red": {"name": "Cama vermelha", "kind": &"bed", "price": 150,
		"views": [Vector2i(23, 38), Vector2i(32, 32), Vector2i(23, 34)]},
	&"bed_cream": {"name": "Cama creme", "kind": &"bed", "price": 160,
		"views": [Vector2i(23, 39), Vector2i(32, 32), Vector2i(23, 36)]},
	&"bed_iron_blue": {"name": "Cama de ferro azul", "kind": &"bed", "price": 220,
		"views": [Vector2i(23, 39), Vector2i(32, 32), Vector2i(23, 36)]},
	&"bed_iron_purple": {"name": "Cama de ferro roxa", "kind": &"bed", "price": 240,
		"views": [Vector2i(24, 40), Vector2i(32, 33), Vector2i(24, 38)]},
	&"bed_double_blue": {"name": "Cama de casal", "kind": &"bed", "price": 450,
		"views": [Vector2i(35, 40), Vector2i(32, 44), Vector2i(35, 38)]},
	&"bed_royal": {"name": "Cama real", "kind": &"bed", "price": 900,
		"views": [Vector2i(35, 43), Vector2i(31, 44), Vector2i(35, 38)]},
	&"bed_leaf": {"name": "Cama da floresta", "kind": &"bed", "price": 260,
		"views": [Vector2i(27, 40), Vector2i(31, 36), Vector2i(27, 37)]},
	&"bed_cream_stripe": {"name": "Cama listrada", "kind": &"bed", "price": 200,
		"views": [Vector2i(25, 38), Vector2i(31, 34), Vector2i(25, 36)]},
	&"bed_pine": {"name": "Cama do pinheiro", "kind": &"bed", "price": 260,
		"views": [Vector2i(25, 39), Vector2i(32, 34), Vector2i(25, 36)]},
	&"bed_iron_violet": {"name": "Cama trancada roxa", "kind": &"bed", "price": 280,
		"views": [Vector2i(27, 39), Vector2i(32, 36), Vector2i(27, 35)]},
	&"bed_canopy_cream": {"name": "Dossel claro", "kind": &"bed", "price": 650,
		"views": [Vector2i(28, 45), Vector2i(35, 44), Vector2i(28, 41)]},
	&"bed_canopy_dark": {"name": "Dossel sombrio", "kind": &"bed", "price": 700,
		"views": [Vector2i(29, 45), Vector2i(34, 45), Vector2i(29, 42)]},
	&"bed_gold_green": {"name": "Cama nobre verde", "kind": &"bed", "price": 380,
		"views": [Vector2i(28, 38), Vector2i(30, 37), Vector2i(28, 36)]},
	&"bed_gold_star": {"name": "Cama da estrela", "kind": &"bed", "price": 400,
		"views": [Vector2i(28, 38), Vector2i(34, 37), Vector2i(28, 36)]},
	&"chair_wood": {"name": "Cadeira simples", "kind": &"chair", "price": 40,
		"views": [Vector2i(18, 28), Vector2i(16, 28), Vector2i(18, 23)]},
	&"chair_red": {"name": "Cadeira vermelha", "kind": &"chair", "price": 60,
		"views": [Vector2i(19, 29), Vector2i(16, 29), Vector2i(19, 23)]},
	&"chair_green": {"name": "Cadeira verde", "kind": &"chair", "price": 60,
		"views": [Vector2i(19, 29), Vector2i(16, 29), Vector2i(19, 23)]},
	&"chair_blue": {"name": "Cadeira azul", "kind": &"chair", "price": 60,
		"views": [Vector2i(18, 29), Vector2i(16, 29), Vector2i(18, 23)]},
	&"armchair_cream": {"name": "Poltrona rustica", "kind": &"armchair", "price": 180,
		"views": [Vector2i(24, 27), Vector2i(24, 27), Vector2i(24, 27)]},
	&"armchair_red": {"name": "Poltrona vermelha", "kind": &"armchair", "price": 200,
		"views": [Vector2i(26, 29), Vector2i(26, 29), Vector2i(26, 29)]},
	&"armchair_blue": {"name": "Poltrona azul", "kind": &"armchair", "price": 200,
		"views": [Vector2i(25, 28), Vector2i(25, 28), Vector2i(25, 28)]},
	&"armchair_green": {"name": "Poltrona verde", "kind": &"armchair", "price": 200,
		"views": [Vector2i(25, 29), Vector2i(25, 29), Vector2i(25, 29)]},
	&"throne": {"name": "Trono roxo", "kind": &"armchair", "price": 600,
		"views": [Vector2i(25, 31), Vector2i(25, 31), Vector2i(25, 31)]},
	&"stool_wood": {"name": "Banquinho", "kind": &"stool", "price": 25,
		"views": [Vector2i(16, 18), Vector2i(16, 18), Vector2i(16, 18)]},
	&"stool_green": {"name": "Banquinho verde", "kind": &"stool", "price": 35,
		"views": [Vector2i(17, 17), Vector2i(17, 17), Vector2i(17, 17)]},
	&"stool_red": {"name": "Banquinho verm.", "kind": &"stool", "price": 35,
		"views": [Vector2i(15, 17), Vector2i(15, 17), Vector2i(15, 17)]},
	&"stool_blue": {"name": "Banquinho azul", "kind": &"stool", "price": 35,
		"views": [Vector2i(16, 17), Vector2i(16, 17), Vector2i(16, 17)]},
	&"chair_carved": {"name": "Cadeira entalhada", "kind": &"chair", "price": 70,
		"views": [Vector2i(17, 28), Vector2i(16, 28), Vector2i(17, 23)]},
	&"chair_tall": {"name": "Cadeira alta", "kind": &"chair", "price": 70,
		"views": [Vector2i(17, 29), Vector2i(16, 29), Vector2i(17, 24)]},
	&"armchair_wood_green": {"name": "Poltrona de tabua", "kind": &"armchair", "price": 160,
		"views": [Vector2i(22, 27), Vector2i(22, 27), Vector2i(22, 27)]},
	&"bench_blue": {"name": "Banco azul", "kind": &"bench", "price": 150,
		"views": [Vector2i(34, 25), Vector2i(18, 40), Vector2i(34, 19)]},
	&"bench_red": {"name": "Banco vermelho", "kind": &"bench", "price": 170,
		"views": [Vector2i(37, 26), Vector2i(18, 43), Vector2i(37, 18)]},
}


static func has_piece(id: StringName) -> bool:
	return PIECES.has(id)


## Todos os moveis, na ordem da loja (camas e depois cadeiras).
static func ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in PIECES:
		out.append(id)
	return out


static func is_bed(id: StringName) -> bool:
	return kind_of(id) == KIND_BED


static func kind_of(id: StringName) -> StringName:
	return StringName((PIECES.get(id, {}) as Dictionary).get("kind", &""))


## O movel no formato de item da mochila ({} se nao existir). Um por espaco.
static func item(id: StringName) -> Dictionary:
	if not PIECES.has(id):
		return {}
	var piece: Dictionary = PIECES[id]
	return {"display_name": piece["name"], "icon": "%s%s_icon.png" % [ART_DIR, id], "sell_price": 0,
		"buy_price": piece["price"], "stack": 1}


## Tira com as tres vistas.
static func texture(id: StringName) -> Texture2D:
	return load("%s%s.png" % [ART_DIR, id]) as Texture2D if PIECES.has(id) else null


## So' a vista de frente (vitrine da loja).
static func front_texture(id: StringName) -> Texture2D:
	var strip := texture(id)
	if strip == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = strip
	atlas.region = Rect2(0, 0, strip.get_width() / 3.0, strip.get_height())
	return atlas


static func view_size(id: StringName, orientation: int) -> Vector2i:
	return (PIECES[id]["views"] as Array)[ORIENTATION_VIEWS[posmod(orientation, ORIENTATIONS)]]


## Area do chao que o movel ocupa, relativa a base dele (centro embaixo).
static func footprint(id: StringName, orientation: int) -> Rect2:
	var size := view_size(id, orientation)
	var sideways := orientation % 2 == 1
	var area := Vector2(size.x - 4, SEAT_DEPTH)
	match kind_of(id):
		KIND_BED:
			area = Vector2(size.x - 2, roundi(size.y * BED_DEPTH))
		KIND_ARMCHAIR:
			area.y = ARMCHAIR_DEPTH
		KIND_BENCH:
			if sideways:
				area.y = roundi(size.y * BENCH_SIDE_DEPTH)
	return Rect2(-area.x * 0.5, -area.y, area.x, area.y)
