extends RefCounted
## Camas e cadeiras (2026-12-21), convertidas da imagem de referencia do
## usuario (art_src/pxl/ref/furniture/furniture_ref.webp, 34 pecas).
##
## A vista de FRENTE e' a propria referencia, reduzida e levada as cores da
## paleta. Girar a imagem deitaria o movel, entao as outras vistas sao montadas:
## - COSTAS: o mesmo movel visto por tras (cabeceira ou encosto na frente);
## - LADO: a cabeceira/encosto a esquerda (o jogo espelha para a direita).
## Cada peca vira uma tira de tres celulas (frente, lado, costas), com a base
## no centro embaixo de cada celula, e um icone 16x16.
## Gravado por tools/generate_furniture.gd -- art.

const Palette := preload("res://scripts/art/palette.gd")
const RockArt := preload("res://tools/rock_art.gd")

const REF_PATH := "res://art_src/pxl/ref/furniture/furniture_ref.webp"
const OUT_DIR := "res://assets/objects/furniture/"
const ROW_COUNTS: Array[int] = [8, 8, 9, 9]
## Largura da vista de frente, por tipo (2026-12-22): cada movel cabe nas
## casas de 16 px da grade de colocar. Camas de casal ocupam duas.
const WIDTHS := {"bed": 16, "chair": 14, "armchair": 16, "stool": 13, "bench": 32}
const DOUBLE_BEDS: Array[String] = ["bed_double_blue", "bed_royal"]
const DOUBLE_WIDTH := 32
## As camas de solteiro ficam um pouco mais compridas que na referencia, para
## preencher as duas casas.
const BED_STRETCH := 1.14
const ICON_SIZE := 16
const VIEWS := 3

## Materiais: do contorno ao brilho (o indice 2 e' o tom medio).
const WOOD: Array[String] = ["INK_DARK", "C_HAIR_DARK", "C_HAIR", "SHOP_WOOD_MID", "SHOP_WOOD_LIGHT"]
const IRON: Array[String] = ["INK_DARK", "ROCK_OUTLINE", "ROCK_DARK", "ROCK_MID", "ROCK_LIGHT"]
const BLACK_IRON: Array[String] = ["INK_DARK", "ROCK_OUTLINE", "ROCK_OUTLINE", "ROCK_SLATE_DEEP", "ROCK_DARK"]
const GOLD: Array[String] = ["INK_DARK", "C_HAIR_DARK", "GOLD_SHADE", "GOLD", "GOLD_LIGHT"]
const SHEET: Array[String] = ["MUSHROOM_STEM_SHADE", "MUSHROOM_STEM", "PETAL_WHITE"]
const BLUE: Array[String] = ["INK_DARK", "TITLE_WATER_DARK", "C_OVERALL_SHADE", "C_OVERALL", "C_OVERALL_LIGHT"]
const GREEN: Array[String] = ["INK_DARK", "FOREST_LEAF_DEEP", "LEAF_DARK", "LEAF_MID", "LEAF_LIGHT"]
const RED: Array[String] = ["INK_DARK", "RUBY_SHADE", "SHOP_RUG_DARK", "RUBY_BODY", "BERRY"]
const CREAM: Array[String] = ["INK_DARK", "SEED_DARK", "HUD_PAPER_SHADE", "HUD_PAPER", "HUD_PAPER_LIGHT"]
const PURPLE: Array[String] = ["INK_DARK", "SHOP_PLUM", "SHOP_PLUM", "CLOTH_PURPLE", "ROCK_VIOLET_MID"]
const COAL: Array[String] = ["INK_DARK", "INK_DARK", "ROCK_OUTLINE", "ROCK_OUTLINE", "ROCK_SLATE_DEEP"]

## Pecas na ordem da referencia. "frame": madeira/ferro; "cloth": tecido;
## "knob": bolas dos cantos; "extra": outras cores do desenho.
## Camas: "head" e "foot" = onde acaba a cabeceira e comeca a peseira (fracao
## da altura). Cadeiras: "seat" e "legs" = topo do assento e topo dos pes.
const PIECES: Array[Dictionary] = [
	{"id": "bed_blue_diamond", "kind": "bed", "frame": WOOD, "cloth": BLUE, "pattern": "checks", "head": 0.20, "foot": 0.79},
	{"id": "bed_green", "kind": "bed", "frame": WOOD, "cloth": GREEN, "head": 0.20, "foot": 0.78},
	{"id": "bed_red", "kind": "bed", "frame": WOOD, "cloth": RED, "head": 0.16, "foot": 0.79},
	{"id": "bed_cream", "kind": "bed", "frame": WOOD, "cloth": CREAM, "head": 0.18, "foot": 0.79},
	{"id": "bed_iron_blue", "kind": "bed", "frame": IRON, "cloth": BLUE, "head": 0.20, "foot": 0.81},
	{"id": "bed_iron_purple", "kind": "bed", "frame": BLACK_IRON, "cloth": PURPLE, "head": 0.22, "foot": 0.82},
	{"id": "bed_double_blue", "kind": "bed", "frame": WOOD, "cloth": BLUE, "pattern": "rings", "head": 0.26, "foot": 0.84},
	{"id": "bed_royal", "kind": "bed", "frame": GOLD, "cloth": RED, "extra": WOOD, "head": 0.31, "foot": 0.83},
	{"id": "bed_leaf", "kind": "bed", "frame": WOOD, "cloth": GREEN, "extra": ["FOREST_LITTER_BASE"], "head": 0.19, "foot": 0.77},
	{"id": "bed_cream_stripe", "kind": "bed", "frame": WOOD, "cloth": CREAM, "extra": ["C_OVERALL"], "head": 0.18, "foot": 0.80},
	{"id": "bed_pine", "kind": "bed", "frame": WOOD, "cloth": GREEN, "extra": ["GOLD_SHADE"], "head": 0.21, "foot": 0.82},
	{"id": "bed_iron_violet", "kind": "bed", "frame": IRON, "cloth": PURPLE, "extra": ["ROCK_VIOLET_DARK"], "head": 0.21, "foot": 0.82},
	{"id": "bed_canopy_cream", "kind": "bed", "frame": WOOD, "cloth": PURPLE, "curtain": CREAM, "slab": 11, "head": 0.21, "foot": 0.80},
	{"id": "bed_canopy_dark", "kind": "bed", "frame": BLACK_IRON, "cloth": COAL, "curtain": RED, "slab": 5, "head": 0.21, "foot": 0.78},
	{"id": "bed_gold_green", "kind": "bed", "frame": WOOD, "cloth": GREEN, "knob": GOLD, "head": 0.19, "foot": 0.77},
	{"id": "bed_gold_star", "kind": "bed", "frame": WOOD, "cloth": PURPLE, "knob": GOLD, "head": 0.17, "foot": 0.83},
	{"id": "chair_wood", "kind": "chair", "frame": WOOD, "cloth": WOOD, "seat": 0.46, "legs": 0.80},
	{"id": "chair_red", "kind": "chair", "frame": WOOD, "cloth": RED, "seat": 0.42, "legs": 0.76},
	{"id": "chair_green", "kind": "chair", "frame": WOOD, "cloth": GREEN, "seat": 0.42, "legs": 0.76},
	{"id": "chair_blue", "kind": "chair", "frame": WOOD, "cloth": BLUE, "seat": 0.42, "legs": 0.76},
	{"id": "armchair_cream", "kind": "armchair", "frame": WOOD, "cloth": CREAM, "arms": WOOD},
	{"id": "armchair_red", "kind": "armchair", "frame": WOOD, "cloth": RED, "arms": RED},
	{"id": "armchair_blue", "kind": "armchair", "frame": WOOD, "cloth": BLUE, "arms": BLUE},
	{"id": "armchair_green", "kind": "armchair", "frame": WOOD, "cloth": GREEN, "arms": GREEN},
	{"id": "throne", "kind": "armchair", "frame": GOLD, "cloth": PURPLE, "arms": PURPLE, "extra": ["SHOP_WINE", "ELEM_WATER"]},
	{"id": "stool_wood", "kind": "stool", "frame": WOOD, "cloth": WOOD},
	{"id": "stool_green", "kind": "stool", "frame": WOOD, "cloth": GREEN},
	{"id": "stool_red", "kind": "stool", "frame": WOOD, "cloth": RED},
	{"id": "stool_blue", "kind": "stool", "frame": WOOD, "cloth": BLUE},
	{"id": "chair_carved", "kind": "chair", "frame": WOOD, "cloth": BLUE, "seat": 0.43, "legs": 0.76},
	{"id": "chair_tall", "kind": "chair", "frame": WOOD, "cloth": RED, "seat": 0.40, "legs": 0.72},
	{"id": "armchair_wood_green", "kind": "armchair", "frame": WOOD, "cloth": GREEN, "arms": WOOD},
	{"id": "bench_blue", "kind": "bench", "frame": WOOD, "cloth": BLUE, "seat": 0.40, "legs": 0.80},
	{"id": "bench_red", "kind": "bench", "frame": WOOD, "cloth": RED, "seat": 0.36, "legs": 0.80},
]


## [{"id", "kind", "views": [frente, lado, costas], "strip", "cell", "icon"}]
static func build_all() -> Array[Dictionary]:
	var refs := RockArt.crop(REF_PATH, ROW_COUNTS)
	var fronts: Array[Image] = []
	for i in PIECES.size():
		fronts.append(_front(refs[i]["image"], PIECES[i]))
	var out: Array[Dictionary] = []
	for i in PIECES.size():
		var piece := PIECES[i]
		var views: Array[Image] = [fronts[i]]
		match String(piece["kind"]):
			"bed":
				var slab := _slab(fronts[i], piece)
				if piece.has("slab"):
					slab = _borrowed_slab(fronts[int(piece["slab"])], PIECES[int(piece["slab"])], piece, slab.get_size())
				views.append(_bed_side(slab, piece))
				views.append(_bed_back(fronts[i], slab, piece))
			"stool":
				views.append(fronts[i])
				views.append(fronts[i])
			"armchair":
				views.append(_armchair_side(fronts[i].get_size(), piece))
				views.append(_armchair_back(fronts[i], piece))
			"bench":
				views.append(_bench_side(fronts[i].get_size(), piece))
				views.append(_seat_back(fronts[i], piece))
			_:
				views.append(_chair_side(fronts[i].get_size(), piece))
				views.append(_seat_back(fronts[i], piece))
		var cell := Vector2i.ZERO
		for view in views:
			cell = cell.max(view.get_size())
		cell.x += cell.x % 2
		var strip := _image(Vector2i(cell.x * VIEWS, cell.y))
		for v in views.size():
			var size := views[v].get_size()
			strip.blit_rect(views[v], Rect2i(Vector2i.ZERO, size),
				Vector2i(cell.x * v + (cell.x - size.x) / 2, cell.y - size.y))
		out.append({"id": piece["id"], "kind": piece["kind"], "views": views, "strip": strip, "cell": cell,
			"icon": _icon(fronts[i])})
	return out


static func colors_of(names: Array) -> Array[Color]:
	var out: Array[Color] = []
	for token: String in names:
		out.append(Palette.tokens()[token])
	return out


# ---------------------------------------------------------------- frente

static func _front(src: Image, piece: Dictionary) -> Image:
	var names: Array[String] = []
	var groups: Array = [piece["frame"], piece["cloth"]]
	for key: String in ["curtain", "knob", "arms", "extra"]:
		if piece.has(key):
			groups.append(piece[key])
	if String(piece["kind"]) == "bed":
		groups.append(SHEET)
	for group: Array in groups:
		for token: String in group:
			if not names.has(token):
				names.append(token)
	var own: Array = piece["cloth"] + (piece.get("extra", []) as Array)
	var double := DOUBLE_BEDS.has(String(piece["id"]))
	var scale := Vector2.ONE * src.get_width() / float(DOUBLE_WIDTH if double else int(WIDTHS[piece["kind"]]))
	if String(piece["kind"]) == "bed" and not double:
		scale.y /= BED_STRETCH
	var img := _reduce(src, colors_of(names), colors_of(own), scale)
	if piece.has("pattern"):
		_quilt(img, String(piece["pattern"]), piece)
	return img


## Desenho da colcha azul (a reducao borra os losangos da referencia).
static func _quilt(img: Image, pattern: String, piece: Dictionary) -> void:
	var cloth := colors_of(piece["cloth"])
	var top := roundi(img.get_height() * (float(piece["head"]) + 0.24))
	var center := Vector2i(img.get_width() / 2, (top + roundi(img.get_height() * float(piece["foot"]))) / 2)
	for y in range(top, img.get_height()):
		for x in range(3, img.get_width() - 3):
			if img.get_pixel(x, y) != cloth[3] and img.get_pixel(x, y) != cloth[2]:
				continue
			var d := Vector2i(x, y) - center
			if pattern == "checks":
				var lit := (posmod(d.x + d.y + 4, 8) < 4) == (posmod(d.x - d.y + 4, 8) < 4)
				img.set_pixel(x, y, cloth[3] if lit else cloth[2])
			else:
				var ring := absi(d.x) + absi(d.y) * 2
				img.set_pixel(x, y, cloth[4] if ring <= 2 or ring in [7, 8, 13, 14] else cloth[3])


## Reduz por voto da maioria. O roxo e o vermelho do tecido so' viram tons do
## proprio tecido (`own`), senao manchariam de cinza ou de marrom.
static func _reduce(src: Image, colors: Array[Color], own: Array[Color], scale: Vector2) -> Image:
	var size := Vector2i(ceili(src.get_width() / scale.x - 0.01), ceili(src.get_height() / scale.y - 0.01))
	var out := _image(size)
	var origin := Vector2((size.x - src.get_width() / scale.x) * 0.5, size.y - src.get_height() / scale.y)
	for y in size.y:
		for x in size.x:
			var from := (Vector2(x, y) - origin) * scale
			var votes := {}
			var empty := 0
			var total := 0
			for sy in range(floori(from.y), floori(from.y + scale.y)):
				for sx in range(floori(from.x), floori(from.x + scale.x)):
					total += 1
					if sx < 0 or sy < 0 or sx >= src.get_width() or sy >= src.get_height() \
							or src.get_pixel(sx, sy).a < 0.5:
						empty += 1
						continue
					var c := src.get_pixel(sx, sy)
					var k := 0
					if c.v > 0.2 and c.b > c.g * 1.3 and c.r > c.g * 1.05 and own.has(Palette.CLOTH_PURPLE):
						k = colors.find(own[RockArt._nearest(c, own)])
					elif c.r > c.g * 2.6 and c.r > c.b * 2.0 and own.has(Palette.BERRY):
						k = colors.find(own[RockArt._nearest(Color(c.r * 1.2, c.g * 1.2, c.b * 1.2), own)])
					else:
						k = RockArt._nearest(c, colors)
					votes[k] = int(votes.get(k, 0)) + 1
			if empty * 2 > total or votes.is_empty():
				continue
			var best := -1
			for k: int in votes:
				if best < 0 or votes[k] > votes[best]:
					best = k
			out.set_pixel(x, y, colors[best])
	return out


# ---------------------------------------------------------------- camas

## Colchao visto de cima: do travesseiro ate a peseira.
static func _slab(front: Image, piece: Dictionary) -> Image:
	var top := roundi(front.get_height() * float(piece["head"]))
	var bottom := roundi(front.get_height() * float(piece["foot"]))
	return front.get_region(Rect2i(0, top, front.get_width(), bottom - top))


## Dosseis: as cortinas cobrem o colchao, entao ele vem de outra cama (com o
## tecido trocado).
static func _borrowed_slab(front: Image, from: Dictionary, piece: Dictionary, size: Vector2i) -> Image:
	var slab := _slab(front, from)
	var old := colors_of(from["cloth"])
	var fresh := colors_of(piece["cloth"])
	for y in slab.get_height():
		for x in slab.get_width():
			var k := old.find(slab.get_pixel(x, y))
			if k > 0:
				slab.set_pixel(x, y, fresh[k])
	slab.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	return slab


static func _bed_side(slab: Image, piece: Dictionary) -> Image:
	var frame := colors_of(piece["frame"])
	var knob := colors_of(piece.get("knob", piece["frame"]))
	var length := slab.get_height()
	var depth := slab.get_width() - 2
	var canopy := piece.has("curtain")
	var rise := 13 if canopy else 6
	var size := Vector2i(length + 8, rise + depth + 5)
	var img := _image(size)
	# Colchao deitado: a cabeceira fica a esquerda.
	_rect(img, 4, rise + 2, length, depth - 2, frame[0])
	for y in slab.get_height():
		for x in range(1, slab.get_width() - 1):
			var c := slab.get_pixel(x, y)
			if c.a > 0.0:
				img.set_pixel(4 + y, rise + depth - x, c)
	# Lateral da cama (a tabua que aparece na frente).
	var rail_y := rise + depth - 1
	_rect(img, 4, rail_y, length, 5, frame[0])
	_rect(img, 4, rail_y + 1, length, 1, frame[4])
	_rect(img, 4, rail_y + 2, length, 1, frame[2])
	# Cabeceira e peseira de perfil: o topo claro e a ponta que da' para nos.
	_end_board(img, Rect2i(0, 0, 5, size.y), 13 + rise - 6, frame, knob)
	_end_board(img, Rect2i(size.x - 4, rise - 2, 4, size.y - rise + 2), 9, frame, knob)
	if canopy:
		_curtain(img, Rect2i(4, 3, 9, size.y - 7), colors_of(piece["curtain"]))
	return img


## Tabua vista de perfil. `face`: altura da ponta da frente.
static func _end_board(img: Image, r: Rect2i, face: int, frame: Array[Color], knob: Array[Color]) -> void:
	_rect(img, r.position.x, r.position.y, r.size.x, r.size.y, frame[0])
	var inner := r.size.x - 2
	var x := r.position.x + 1
	_rect(img, x, r.position.y + 1, inner, r.size.y - 2, frame[2])
	_rect(img, x, r.position.y + 1, inner, r.size.y - face - 1, frame[3])
	_rect(img, x, r.position.y + 1, 1, r.size.y - face - 1, frame[4])
	var tip := r.end.y - face
	for y: int in [r.position.y + 1, tip]:
		_rect(img, x, y, inner, 2, knob[3])
		_rect(img, x, y, 1, 1, knob[4])
		_rect(img, x, y + 2, inner, 1, frame[0])
	_rect(img, x, tip + 3, 1, face - 4, frame[3])


## Cortina do dossel presa na cabeceira, abrindo em direcao ao colchao.
static func _curtain(img: Image, r: Rect2i, cloth: Array[Color]) -> void:
	for y in r.size.y:
		var t := float(y) / float(r.size.y)
		var w := roundi(lerpf(float(r.size.x), 4.0, sin(t * PI * 0.62)))
		for x in w:
			var fold: int = [3, 4, 3, 2][x % 4]
			img.set_pixel(r.position.x + x, r.position.y + y, cloth[fold])
		img.set_pixel(r.position.x + w, r.position.y + y, cloth[0])
	_rect(img, r.position.x, r.position.y, r.size.x + 1, 1, cloth[0])


static func _bed_back(front: Image, slab: Image, piece: Dictionary) -> Image:
	var w := front.get_width()
	var head := roundi(front.get_height() * float(piece["head"]))
	var foot := roundi(front.get_height() * float(piece["foot"]))
	var frame := colors_of(piece["frame"])
	var base_rows := front.get_height() - foot - 3
	var edge := 4
	var board := front.get_region(Rect2i(0, 0, w, head))
	# Enfeites acima da tabua ficam por cima do travesseiro, sem deixar um vao.
	var crest := 0
	while crest < head - 3 and _opaque_in_row(board, crest) <= (w - 8) / 2:
		crest += 1
	var img := _image(Vector2i(w, edge + slab.get_height() + head + base_rows - 2 - crest))
	# A peseira, do outro lado: so' a borda de cima aparece.
	img.blit_rect(front, Rect2i(0, foot, w, edge), Vector2i.ZERO)
	var flipped := slab.duplicate() as Image
	flipped.flip_y()
	_blend(img, flipped, Vector2i(0, edge))
	# A cabeceira na frente, de costas, cobrindo parte do travesseiro.
	var y := edge + slab.get_height() - 2 - crest
	if piece.has("curtain"):
		var cloth := colors_of(piece["curtain"])
		_rect(img, 3, y + 4, w - 6, head - 4, cloth[2])
		for x in range(3, w - 3):
			_rect(img, x, y + 4, 1, head - 4, cloth[[3, 4, 3, 2][x % 4]])
	else:
		# Fundo da cabeceira: nada do travesseiro aparece entre as barras.
		for by in range(crest, head):
			_rect(img, 3, y + by, w - 6, 1, frame[1])
	_blend(img, board, Vector2i(0, y))
	img.blit_rect(front, Rect2i(0, foot + 3, w, base_rows), Vector2i(0, y + head))
	return img


static func _opaque_in_row(img: Image, y: int) -> int:
	var count := 0
	for x in range(4, img.get_width() - 4):
		count += 1 if img.get_pixel(x, y).a > 0.0 else 0
	return count


# ---------------------------------------------------------------- cadeiras

## Costas de cadeiras e bancos: o encosto na frente, a travessa e os pes.
static func _seat_back(front: Image, piece: Dictionary) -> Image:
	var w := front.get_width()
	var h := front.get_height()
	var seat := roundi(h * float(piece["seat"]))
	var legs := roundi(h * float(piece["legs"]))
	var frame := colors_of(piece["frame"])
	var cloth := colors_of(piece["cloth"])
	var img := _image(Vector2i(w, seat + 4 + h - legs))
	# O assento aparece pelas frestas do encosto.
	_rect(img, 3, seat - 5, w - 6, 5, cloth[2])
	_rect(img, 3, seat - 5, w - 6, 1, cloth[3])
	var band := front.get_region(Rect2i(0, 0, w, seat))
	# As barras do encosto descem ate' a travessa, com o tecido entre elas.
	for y in range(seat - 5, seat):
		for x in range(3, w - 3):
			var bar := front.get_pixel(x, seat - 6)
			band.set_pixel(x, y, Color(0, 0, 0, 0) if bar == frame[0] or bar.a == 0.0 else bar)
	_blend(img, band, Vector2i.ZERO)
	_rect(img, 1, seat, w - 2, 4, frame[0])
	_rect(img, 2, seat, w - 4, 1, frame[4])
	_rect(img, 2, seat + 1, w - 4, 2, frame[3])
	img.blit_rect(front, Rect2i(0, legs, w, h - legs), Vector2i(0, seat + 4))
	return img


static func _chair_side(front: Vector2i, piece: Dictionary) -> Image:
	var frame := colors_of(piece["frame"])
	var cloth := colors_of(piece["cloth"])
	var size := Vector2i(13, front.y)
	var img := _image(size)
	var seat_y := size.y - 13
	# Pe' da frente.
	_rect(img, 9, seat_y + 6, 4, size.y - seat_y - 6, frame[0])
	_rect(img, 10, seat_y + 6, 2, size.y - seat_y - 7, frame[2])
	_rect(img, 10, seat_y + 6, 1, size.y - seat_y - 7, frame[3])
	# Assento de cima e a travessa.
	_rect(img, 3, seat_y - 1, 10, 10, frame[0])
	_rect(img, 4, seat_y, 8, 5, cloth[3])
	_rect(img, 4, seat_y, 8, 1, cloth[4])
	_rect(img, 4, seat_y + 5, 8, 1, frame[4])
	_rect(img, 4, seat_y + 6, 8, 2, frame[2])
	_end_board(img, Rect2i(0, 0, 4, size.y), size.y - 7, frame, frame)
	return img


static func _bench_side(front: Vector2i, piece: Dictionary) -> Image:
	var frame := colors_of(piece["frame"])
	var cloth := colors_of(piece["cloth"])
	var size := Vector2i(15, front.x + 3)
	var img := _image(size)
	var bottom := size.y
	_rect(img, 3, 5, 12, bottom - 5, frame[0])
	# Braco de tras, assento comprido, braco e pe' da frente.
	_rect(img, 4, 6, 10, 2, frame[4])
	_rect(img, 4, 8, 10, 1, frame[2])
	_rect(img, 4, 10, 10, bottom - 21, cloth[3])
	_rect(img, 4, 10, 10, 1, cloth[4])
	_rect(img, 4, 10, 1, bottom - 21, cloth[2])
	_rect(img, 4, bottom - 12, 10, 1, cloth[2])
	_rect(img, 4, bottom - 10, 10, 2, frame[4])
	_rect(img, 4, bottom - 8, 10, 3, frame[3])
	_rect(img, 4, bottom - 6, 10, 1, frame[2])
	_rect(img, 4, bottom - 4, 7, 4, Color(0, 0, 0, 0))
	_rect(img, 11, bottom - 4, 3, 3, frame[2])
	_end_board(img, Rect2i(0, 0, 4, size.y), 14, frame, frame)
	return img


static func _armchair_side(front: Vector2i, piece: Dictionary) -> Image:
	var frame := colors_of(piece["frame"])
	var cloth := colors_of(piece["cloth"])
	var arms := colors_of(piece["arms"])
	var wood_arms: bool = piece["arms"] == WOOD
	var size := front
	var img := _image(size)
	var ground := size.y - 2
	# Pes.
	for x: int in [1, size.x - 4]:
		_rect(img, x, ground - 1, 3, 3, frame[0])
		_rect(img, x + 1, ground - 1, 1, 2, frame[3])
	# Braco de la' e a almofada do assento.
	_block(img, Rect2i(4, size.y - 14, size.x - 5, 6), arms[3], arms[4], arms[2])
	_block(img, Rect2i(5, size.y - 11, size.x - 6, 5), cloth[3], cloth[4], cloth[2])
	# Encosto alto, de perfil.
	var tone := colors_of(piece["cloth"] if not wood_arms else piece["frame"])
	_block(img, Rect2i(0, 0, 7, ground), tone[3], tone[4], tone[2])
	_rect(img, 1, 1, 3, 4, tone[4])
	if wood_arms:
		_rect(img, 5, 2, 1, 8, cloth[3])
	# Braco de ca', na frente de tudo.
	var arm := size.y - 9
	_block(img, Rect2i(3, arm, size.x - 4, ground - arm), arms[3], arms[4], arms[2])
	_rect(img, 4, arm + 1, size.x - 6, 2, arms[4])
	_rect(img, size.x - 4, arm + 2, 2, 2, arms[2])
	if frame[3] == Palette.GOLD:
		# Trono: filete dourado no encosto e na base.
		_rect(img, 1, 1, 1, ground - 3, frame[3])
		_rect(img, 1, 1, 5, 1, frame[4])
		_rect(img, 4, ground - 2, size.x - 6, 1, frame[3])
	return img


## Costas da poltrona: a mesma silhueta, forrada e lisa.
static func _armchair_back(front: Image, piece: Dictionary) -> Image:
	var w := front.get_width()
	var h := front.get_height()
	var frame := colors_of(piece["frame"])
	var cloth := colors_of(piece["frame"] if piece["arms"] == WOOD else piece["cloth"])
	var img := _image(front.get_size())
	var feet := h - 5
	var gold := frame[3] == Palette.GOLD
	for y in h:
		var x0 := 0
		while x0 < w and front.get_pixel(x0, y).a == 0.0:
			x0 += 1
		var x1 := w - 1
		while x1 >= 0 and front.get_pixel(x1, y).a == 0.0:
			x1 -= 1
		if x1 < x0:
			continue
		if y >= feet:
			for x in range(x0, x1 + 1):
				img.set_pixel(x, y, front.get_pixel(x, y))
			continue
		for x in range(x0, x1 + 1):
			var c := cloth[3]
			if x == x0 or x == x1 or front.get_pixel(x, maxi(y - 1, 0)).a == 0.0 or y == 0:
				c = cloth[0]
			elif x == x0 + 1 or y <= 2:
				c = cloth[4]
			elif x >= x1 - 2 or y >= feet - 2:
				c = cloth[2]
			img.set_pixel(x, y, c)
	# Costura do encosto separando-o dos bracos.
	var side := w / 5
	for x: int in [side, w - 1 - side]:
		_rect(img, x, h / 3, 1, feet - h / 3, cloth[2])
	_rect(img, side + 2, h / 2, w - side * 2 - 4, 1, cloth[2])
	_rect(img, side + 2, h / 2 + 1, w - side * 2 - 4, 1, cloth[4])
	if gold:
		_rect(img, side + 1, h / 4, w - side * 2 - 2, 1, frame[3])
		_rect(img, side, feet - 1, w - side * 2, 1, frame[3])
		img.blit_rect(front, Rect2i(0, 0, w, h / 6), Vector2i.ZERO)
	return img


# ---------------------------------------------------------------- icone

## Icone 16x16: a frente reduzida a caber, com a cor mais comum de cada bloco.
static func _icon(front: Image) -> Image:
	var scale := maxf(1.0, maxf(front.get_width(), front.get_height()) / float(ICON_SIZE))
	var colors: Array[Color] = []
	for y in front.get_height():
		for x in front.get_width():
			var c := front.get_pixel(x, y)
			if c.a > 0.0 and not colors.has(c):
				colors.append(c)
	var small := _image(Vector2i(ICON_SIZE, ICON_SIZE))
	var size := Vector2i(mini(ICON_SIZE, ceili(front.get_width() / scale)), mini(ICON_SIZE, ceili(front.get_height() / scale)))
	var offset := (Vector2i(ICON_SIZE, ICON_SIZE) - size) / 2
	for y in size.y:
		for x in size.x:
			var votes := {}
			var empty := 0
			for sy in range(floori(y * scale), maxi(floori(y * scale) + 1, floori((y + 1) * scale))):
				for sx in range(floori(x * scale), maxi(floori(x * scale) + 1, floori((x + 1) * scale))):
					if sx >= front.get_width() or sy >= front.get_height() or front.get_pixel(sx, sy).a == 0.0:
						empty += 1
						continue
					var c := front.get_pixel(sx, sy)
					# O contorno pesa menos: no tamanho pequeno ele engoliria a cor.
					votes[c] = float(votes.get(c, 0.0)) + (0.45 if c == Palette.INK_DARK else 1.0)
			if votes.is_empty() or empty > votes.size() * 2:
				continue
			var best: Color = votes.keys()[0]
			for c: Color in votes:
				if votes[c] > votes[best]:
					best = c
			small.set_pixelv(offset + Vector2i(x, y), best)
	return small


# ---------------------------------------------------------------- helpers

## Bloco estofado de cantos arredondados, com contorno, luz em cima e sombra
## embaixo.
static func _block(img: Image, r: Rect2i, mid: Color, light: Color, dark: Color) -> void:
	_rect(img, r.position.x + 1, r.position.y, r.size.x - 2, r.size.y, Palette.INK_DARK)
	_rect(img, r.position.x, r.position.y + 1, r.size.x, r.size.y - 2, Palette.INK_DARK)
	_rect(img, r.position.x + 1, r.position.y + 1, r.size.x - 2, r.size.y - 2, mid)
	_rect(img, r.position.x + 1, r.position.y + 1, r.size.x - 2, 1, light)
	_rect(img, r.position.x + 1, r.end.y - 3, r.size.x - 2, 2, dark)


static func _blend(img: Image, src: Image, at: Vector2i) -> void:
	img.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), at)


static func _image(size: Vector2i) -> Image:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	var r := Rect2i(x, y, maxi(w, 0), maxi(h, 0)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if r.has_area():
		img.fill_rect(r, color)


static func _disc(img: Image, cx: int, cy: int, r: int, color: Color) -> void:
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if x * x + y * y <= r * r + 1:
				_rect(img, cx + x, cy + y, 1, 1, color)
