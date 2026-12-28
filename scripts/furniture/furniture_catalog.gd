class_name FurnitureCatalog
extends RefCounted
## Catalogo dos moveis (2026-12-21): camas, cadeiras, armarios e mesas que o
## jogador compra na loja da cidade e arruma em casa (furniture_placer.gd).
##
## Cada movel e' um item da mochila (item_data.gd le daqui). "price": preco na
## loja; "views": tamanho em pixels do mundo das vistas de frente, de lado e de
## costas; "cells": casas ocupadas de frente, quando o tipo nao basta. A arte e' uma tira com as tres
## vistas, com a base do movel no centro embaixo de cada celula.

## Desenho em pixel fino (2026-12-26): 2 pixels de arte por pixel do mundo.
const ART_DIR := "res://art/farm/furniture/"
const KIND_BED: StringName = &"bed"
const KIND_BENCH: StringName = &"bench"
const KIND_ARMCHAIR: StringName = &"armchair"
const KIND_STORAGE: StringName = &"storage"
const KIND_TABLE: StringName = &"table"
const KIND_DECOR: StringName = &"decor"
const VIEW_FRONT := 0
const VIEW_SIDE := 1
const VIEW_BACK := 2
## Giros de 90 graus no sentido horario: a cabeceira/encosto fica em cima (0),
## a direita (1), embaixo (2) ou a esquerda (3).
const ORIENTATIONS := 4
const ORIENTATION_VIEWS: Array[int] = [VIEW_FRONT, VIEW_SIDE, VIEW_BACK, VIEW_SIDE]
## Comprimento das camas em casas (2026-12-27: eram 2, curtas para os personagens
## de 38 px). Os jogos salvos antes disso passam por FurniturePlacer.refit_beds.
const BED_LENGTH := 3
const OLD_BED_LENGTH := 2
## Camas com duas casas de largura; as outras tem uma.
const DOUBLE_BEDS: Array[StringName] = [&"bed_double_blue", &"bed_royal"]
## Folga entre a colisao e a borda das casas, e fundo dos assentos (px).
const CELL_MARGIN := 1
const ARMCHAIR_DEPTH := 12
const SEAT_DEPTH := 10
## Sobra (px de arte) em volta do movel na vitrine: contorno e sombra.
const FRONT_MARGIN := Vector2(10, 4)

const PIECES := {
	&"bed_blue_diamond": {"name": "Cama de losangos", "kind": &"bed", "price": 180,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_green": {"name": "Cama verde", "kind": &"bed", "price": 150,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_red": {"name": "Cama vermelha", "kind": &"bed", "price": 150,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_cream": {"name": "Cama creme", "kind": &"bed", "price": 160,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_iron_blue": {"name": "Cama de ferro azul", "kind": &"bed", "price": 220,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_iron_purple": {"name": "Cama de ferro roxa", "kind": &"bed", "price": 240,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_double_blue": {"name": "Cama de casal", "kind": &"bed", "price": 450,
		"views": [Vector2i(32, 48), Vector2i(45, 39), Vector2i(32, 44)]},
	&"bed_royal": {"name": "Cama real", "kind": &"bed", "price": 900,
		"views": [Vector2i(32, 49), Vector2i(45, 39), Vector2i(32, 44)]},
	&"bed_leaf": {"name": "Cama da floresta", "kind": &"bed", "price": 260,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_cream_stripe": {"name": "Cama listrada", "kind": &"bed", "price": 200,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_pine": {"name": "Cama do pinheiro", "kind": &"bed", "price": 260,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_iron_violet": {"name": "Cama trancada roxa", "kind": &"bed", "price": 280,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_canopy_cream": {"name": "Dossel claro", "kind": &"bed", "price": 650,
		"views": [Vector2i(16, 59), Vector2i(45, 59), Vector2i(16, 58)]},
	&"bed_canopy_dark": {"name": "Dossel sombrio", "kind": &"bed", "price": 700,
		"views": [Vector2i(16, 59), Vector2i(45, 59), Vector2i(16, 58)]},
	&"bed_gold_green": {"name": "Cama nobre verde", "kind": &"bed", "price": 380,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"bed_gold_star": {"name": "Cama da estrela", "kind": &"bed", "price": 400,
		"views": [Vector2i(16, 47), Vector2i(45, 26), Vector2i(16, 44)]},
	&"chair_wood": {"name": "Cadeira simples", "kind": &"chair", "price": 40,
		"views": [Vector2i(14, 23), Vector2i(13, 23), Vector2i(14, 20)]},
	&"chair_red": {"name": "Cadeira vermelha", "kind": &"chair", "price": 60,
		"views": [Vector2i(14, 22), Vector2i(13, 22), Vector2i(14, 18)]},
	&"chair_green": {"name": "Cadeira verde", "kind": &"chair", "price": 60,
		"views": [Vector2i(14, 23), Vector2i(13, 23), Vector2i(14, 20)]},
	&"chair_blue": {"name": "Cadeira azul", "kind": &"chair", "price": 60,
		"views": [Vector2i(14, 23), Vector2i(13, 23), Vector2i(14, 20)]},
	&"armchair_cream": {"name": "Poltrona rústica", "kind": &"armchair", "price": 180,
		"views": [Vector2i(16, 19), Vector2i(16, 19), Vector2i(16, 19)]},
	&"armchair_red": {"name": "Poltrona vermelha", "kind": &"armchair", "price": 200,
		"views": [Vector2i(16, 18), Vector2i(16, 18), Vector2i(16, 18)]},
	&"armchair_blue": {"name": "Poltrona azul", "kind": &"armchair", "price": 200,
		"views": [Vector2i(16, 19), Vector2i(16, 19), Vector2i(16, 19)]},
	&"armchair_green": {"name": "Poltrona verde", "kind": &"armchair", "price": 200,
		"views": [Vector2i(16, 19), Vector2i(16, 19), Vector2i(16, 19)]},
	&"throne": {"name": "Trono roxo", "kind": &"armchair", "price": 600,
		"views": [Vector2i(16, 20), Vector2i(16, 20), Vector2i(16, 20)]},
	&"stool_wood": {"name": "Banquinho", "kind": &"stool", "price": 25,
		"views": [Vector2i(13, 15), Vector2i(13, 15), Vector2i(13, 15)]},
	&"stool_green": {"name": "Banquinho verde", "kind": &"stool", "price": 35,
		"views": [Vector2i(13, 14), Vector2i(13, 14), Vector2i(13, 14)]},
	&"stool_red": {"name": "Banquinho verm.", "kind": &"stool", "price": 35,
		"views": [Vector2i(13, 16), Vector2i(13, 16), Vector2i(13, 16)]},
	&"stool_blue": {"name": "Banquinho azul", "kind": &"stool", "price": 35,
		"views": [Vector2i(13, 15), Vector2i(13, 15), Vector2i(13, 15)]},
	&"chair_carved": {"name": "Cadeira entalhada", "kind": &"chair", "price": 70,
		"views": [Vector2i(14, 25), Vector2i(13, 25), Vector2i(14, 21)]},
	&"chair_tall": {"name": "Cadeira alta", "kind": &"chair", "price": 70,
		"views": [Vector2i(14, 24), Vector2i(13, 24), Vector2i(14, 21)]},
	&"armchair_wood_green": {"name": "Poltrona de tábua", "kind": &"armchair", "price": 160,
		"views": [Vector2i(16, 20), Vector2i(16, 20), Vector2i(16, 20)]},
	&"bench_blue": {"name": "Banco azul", "kind": &"bench", "price": 150,
		"views": [Vector2i(32, 24), Vector2i(15, 35), Vector2i(32, 19)]},
	&"bench_red": {"name": "Banco vermelho", "kind": &"bench", "price": 170,
		"views": [Vector2i(32, 23), Vector2i(15, 35), Vector2i(32, 17)]},
	&"wardrobe_wood": {"name": "Guarda-roupa", "kind": &"storage", "price": 220, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 42), Vector2i(16, 48), Vector2i(31, 42)]},
	&"wardrobe_mirror": {"name": "Armário de espelho", "kind": &"storage", "price": 420, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 43), Vector2i(16, 49), Vector2i(31, 43)]},
	&"wardrobe_green": {"name": "Armário florido", "kind": &"storage", "price": 380, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 42), Vector2i(16, 48), Vector2i(31, 42)]},
	&"wardrobe_royal": {"name": "Armário real", "kind": &"storage", "price": 800, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 48), Vector2i(16, 50), Vector2i(31, 48)]},
	&"dresser_wood": {"name": "Cômoda", "kind": &"storage", "price": 160, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 29), Vector2i(16, 30), Vector2i(31, 29)]},
	&"dresser_blue": {"name": "Cômoda azul", "kind": &"storage", "price": 240, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 36), Vector2i(16, 36), Vector2i(31, 36)]},
	&"bookcase_wood": {"name": "Estante de livros", "kind": &"storage", "price": 260, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 45), Vector2i(16, 51), Vector2i(31, 45)]},
	&"china_cabinet": {"name": "Cristaleira", "kind": &"storage", "price": 450, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 44), Vector2i(16, 50), Vector2i(31, 44)]},
	&"nightstand": {"name": "Criado-mudo", "kind": &"table", "price": 120, "cells": Vector2i(1, 1),
		"views": [Vector2i(16, 27), Vector2i(16, 27), Vector2i(16, 27)]},
	&"table_wood": {"name": "Mesa de madeira", "kind": &"table", "price": 120, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 22), Vector2i(16, 36), Vector2i(31, 22)]},
	&"table_round": {"name": "Mesa redonda", "kind": &"table", "price": 220, "cells": Vector2i(2, 2),
		"views": [Vector2i(32, 34), Vector2i(32, 34), Vector2i(32, 34)]},
	&"table_long": {"name": "Mesa de jantar", "kind": &"table", "price": 380, "cells": Vector2i(3, 2),
		"views": [Vector2i(47, 33), Vector2i(31, 49), Vector2i(47, 33)]},
	&"table_white": {"name": "Mesa branca", "kind": &"table", "price": 200, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 24), Vector2i(16, 36), Vector2i(31, 24)]},
	&"table_stone": {"name": "Mesa de pedra", "kind": &"table", "price": 240, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 23), Vector2i(16, 36), Vector2i(31, 23)]},
	&"desk_wood": {"name": "Escrivaninha", "kind": &"table", "price": 260, "cells": Vector2i(2, 1),
		"views": [Vector2i(31, 25), Vector2i(16, 39), Vector2i(31, 25)]},
	&"coffee_table": {"name": "Mesa de centro", "kind": &"table", "price": 110, "cells": Vector2i(2, 1),
		"views": [Vector2i(29, 19), Vector2i(16, 33), Vector2i(29, 19)]},
	&"lamp_floor": {"name": "Abajur de pé", "kind": &"decor", "price": 140, "cells": Vector2i(1, 1),
		"views": [Vector2i(15, 40), Vector2i(15, 40), Vector2i(15, 40)]},
	&"plant_tall": {"name": "Vaso alto", "kind": &"decor", "price": 90, "cells": Vector2i(1, 1),
		"views": [Vector2i(16, 38), Vector2i(16, 38), Vector2i(16, 38)]},
}


static func has_piece(id: StringName) -> bool:
	return PIECES.has(id)


## Todos os moveis, na ordem da loja (camas, cadeiras, armarios e mesas).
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
	return {"display_name": piece["name"], "sell_price": 0,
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
	# A tira tem folga em cima e dos lados: recorta so' o movel, com o contorno.
	var frame := Vector2(strip.get_width() / 3.0, strip.get_height())
	var size := (Vector2(view_size(id, 0)) / FineSprite.SCALE + FRONT_MARGIN).min(frame)
	atlas.region = Rect2(((frame.x - size.x) * 0.5) as int, frame.y - size.y, size.x, size.y)
	return atlas


static func view_size(id: StringName, orientation: int) -> Vector2i:
	return (PIECES[id]["views"] as Array)[ORIENTATION_VIEWS[posmod(orientation, ORIENTATIONS)]]


## Casas da grade (largura x altura) que o movel ocupa nesta direcao.
static func cells(id: StringName, orientation: int) -> Vector2i:
	var size: Vector2i = (PIECES[id] as Dictionary).get("cells", Vector2i.ONE)
	match kind_of(id):
		KIND_BED:
			size = Vector2i(2 if DOUBLE_BEDS.has(id) else 1, BED_LENGTH)
		KIND_BENCH:
			size = Vector2i(2, 1)
	return Vector2i(size.y, size.x) if orientation % 2 == 1 else size


## Parte solida do movel, relativa a base dele (centro embaixo). Fica dentro
## das casas dele, com folga para o jogador passar.
static func footprint(id: StringName, orientation: int) -> Rect2:
	var size := Vector2(view_size(id, orientation))
	var room := Vector2(cells(id, orientation) * PlacementGrid.CELL)
	var area := Vector2(minf(size.x, room.x) - CELL_MARGIN * 2, room.y - CELL_MARGIN * 2)
	match kind_of(id):
		KIND_BED, KIND_STORAGE, KIND_TABLE, KIND_DECOR:
			pass
		KIND_ARMCHAIR:
			area.y = ARMCHAIR_DEPTH
		KIND_BENCH:
			if orientation % 2 == 0:
				area.y = SEAT_DEPTH
		_:
			area.y = SEAT_DEPTH
	return Rect2(-area.x * 0.5, -area.y, area.x, area.y)
