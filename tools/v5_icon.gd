extends RefCounted
## Icone 32x32 do catalogo no estilo V5 (assets/monsters/<id>.png): a pose
## parada nativa 64x64 da criatura (tools/varkhan_v5_art.gd e lot1..3_v5_art.gd)
## reduzida pela metade bloco a bloco. Cada bloco 2x2 vira a cor mais frequente
## (empate -> a mais escura, para olhos e contorno nao sumirem); bloco com menos
## de 2 pixels opacos fica transparente; bloco com tinta + brilho guarda o
## brilho do olho; por cima vai um olho em miniatura (4x5) no lugar do olho
## do kit, com as cores do proprio olho. Depois o contorno INK_DARK de 1 px e'
## refeito por fora. Sem cores novas: so as cores que ja estao no corpo V5.

const Palette := preload("res://scripts/art/palette.gd")
const VarkhanV5 := preload("res://tools/varkhan_v5_art.gd")
const Lot1 := preload("res://tools/lot1_v5_art.gd")
const Lot2 := preload("res://tools/lot2_v5_art.gd")
const Lot3 := preload("res://tools/lot3_v5_art.gd")
const Kit := preload("res://tools/chibi_kit.gd")
## Olhos em miniatura (metade do olho do kit): O tinta, W branco, E olho,
## H brilho, L linha da iris. As cores sao lidas do proprio olho 64x64.
const MINI_NEAR: Array = [".OO.", "OHEO", "OEEO", "OWLO", ".OO."]
const MINI_FAR: Array = [".O.", "OHO", "OEO", "OLO", ".O."]
## Varkhan V5 desenha os olhos fora do kit, nestes cantos.
const VARKHAN_EYES: Array[Vector2i] = [Vector2i(23, 18), Vector2i(36, 18)]
const SIZE := 32


## Corpo V5 64x64 da criatura `id` na pose parada.
static func body(id: StringName) -> Image:
	if id == &"varkhan":
		return VarkhanV5.idle(0)
	if Lot2.IDS.has(id):
		return Lot2.draw(id, {})
	if Lot3.IDS.has(id):
		return Lot3.draw(id, {})
	return Lot1.draw(id, {})


## Icone 32x32 da criatura `id`.
static func icon(id: StringName) -> Image:
	Kit.last_eyes = []
	var src: Image = body(id)
	var eyes: Array[Vector2i] = VARKHAN_EYES if id == &"varkhan" else Kit.last_eyes
	var out := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for y in SIZE:
		for x in SIZE:
			var counts := {}
			var opaque := 0
			for dy in 2:
				for dx in 2:
					var c: Color = src.get_pixel(x * 2 + dx, y * 2 + dy)
					if c.a < 0.5:
						continue
					opaque += 1
					var key: String = c.to_html(false)
					counts[key] = int(counts.get(key, 0)) + 1
			if opaque < 2:
				continue
			# Brilho do olho: bloco interno com tinta INK + pixel muito claro
			# fica com o claro (senao o olho vira uma mancha preta sem vida).
			var ink_key: String = Palette.INK_DARK.to_html(false)
			var bright := ""
			if opaque == 4 and counts.has(ink_key):
				for key: String in counts:
					if Color(key).get_luminance() > 0.85:
						bright = key
			if bright != "":
				out.set_pixel(x, y, Color(bright))
				continue
			var best := ""
			for key: String in counts:
				if best == "" or int(counts[key]) > int(counts[best]) \
						or (int(counts[key]) == int(counts[best]) and Color(key).get_luminance() < Color(best).get_luminance()):
					best = key
			out.set_pixel(x, y, Color(best))
	_outline(out)
	if eyes.size() == 2:
		var near: Vector2i = eyes[0]
		var key := {"O": src.get_pixel(near.x + 2, near.y), "W": src.get_pixel(near.x + 2, near.y + 1),
			"E": src.get_pixel(near.x + 3, near.y + 1), "H": src.get_pixel(near.x + 3, near.y + 3),
			"L": src.get_pixel(near.x + 3, near.y + 7)}
		_stamp(out, near / 2, MINI_NEAR, key)
		_stamp(out, Vector2i(eyes[1].x / 2, eyes[1].y / 2), MINI_FAR, key)
	return out


static func _stamp(img: Image, at: Vector2i, rows: Array, key: Dictionary) -> void:
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var ch: String = row[x]
			if key.has(ch) and at.x + x < SIZE and at.y + y < SIZE:
				img.set_pixel(at.x + x, at.y + y, key[ch])


static func _outline(img: Image) -> void:
	var ink: Color = Palette.INK_DARK
	var marks: Array[Vector2i] = []
	for y in SIZE:
		for x in SIZE:
			if img.get_pixel(x, y).a > 0.5:
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p := Vector2i(x, y) + d
				if p.x < 0 or p.y < 0 or p.x >= SIZE or p.y >= SIZE:
					continue
				var c: Color = img.get_pixel(p.x, p.y)
				if c.a > 0.5 and not c.is_equal_approx(ink):
					marks.append(Vector2i(x, y))
					break
	for m: Vector2i in marks:
		img.set_pixel(m.x, m.y, ink)
