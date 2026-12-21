extends RefCounted
## Arvores V2 (2026-12-20): convertidas da imagem de referencia do usuario
## (art_src/pxl/ref/trees/, 9 arvores recortadas em tree_N.png).
##
## Conversao: cada pixel do sprite final cobre um bloco da imagem de
## referencia; cada pixel do bloco e' levado a cor mais proxima de uma lista de
## tokens da Palette e vence a cor mais frequente (transparente se a maioria for
## fundo). So' entram cores que ja' existem na paleta.
##
## Uso no jogo:
##   - props/tree.png e props/tree_big.png: carvalho verde (arvore 1);
##   - props/pine.png: pinheiro (arvore 2);
##   - trees/*.png: as outras, guardadas por estacao (scripts/world/tree_catalog.gd).

const Palette := preload("res://scripts/art/palette.gd")
const REF_DIR := "res://art_src/pxl/ref/trees/"

const TRUNK := ["INK_DARK", "TRUNK_DARK", "TRUNK", "TRUNK_LIGHT", "BARK_BROWN"]
const GREEN := ["LEAF_OUTLINE", "FOREST_LEAF_DEEP", "LEAF_DARK", "FOREST_LEAF_DARK", "LEAF_MID",
	"FOREST_LEAF_MID", "LEAF_LIGHT", "TALL_GRASS_LIGHT", "LEAF_HIGHLIGHT", "ELEM_GRASS"]

## Arvore N da referencia -> arquivo, tamanho e cores.
const TREES: Array = [
	{"ref": 1, "out": "res://assets/environment/props/tree.png", "size": Vector2i(48, 52), "colors": GREEN + TRUNK},
	{"ref": 1, "out": "res://assets/environment/props/tree_big.png", "size": Vector2i(56, 60), "colors": GREEN + TRUNK},
	{"ref": 2, "out": "res://assets/environment/props/pine.png", "size": Vector2i(40, 56),
		"colors": ["PINE_OUTLINE", "PINE_DEEP", "PINE_DARK", "PINE_MID", "PINE_LIGHT", "PINE_HIGHLIGHT",
			"LEAF_MID", "LEAF_LIGHT", "FOREST_LEAF_MID"] + TRUNK},
	{"ref": 3, "out": "res://assets/environment/trees/autumn_maple.png", "size": Vector2i(48, 50),
		"colors": ["MUSHROOM_CAP_BROWN", "LITTER_LEAF_RUST", "CARROT_DARK", "FLOWER_YELLOW_CENTER",
			"CARROT_ORANGE", "GOLD_AMBER", "CARROT_LIGHT", "FLOWER_YELLOW"] + TRUNK},
	{"ref": 4, "out": "res://assets/environment/trees/spring_cherry.png", "size": Vector2i(48, 46),
		"colors": ["RUBY_SHADE", "RUBY_BODY", "MUSHROOM_CAP_LIGHT", "FLOWER_PINK", "TITLE_HORIZON_GLOW",
			"RUBY_HIGHLIGHT"] + TRUNK},
	{"ref": 5, "out": "res://assets/environment/trees/winter_frost.png", "size": Vector2i(48, 49),
		"colors": ["TITLE_SKY_HIGH", "TITLE_MOUNT_MID", "TITLE_WATER_DARK", "TITLE_WATER", "PINE_MID",
			"PINE_HIGHLIGHT", "ELEM_WATER", "WET_GLINT"] + TRUNK},
	{"ref": 6, "out": "res://assets/environment/trees/summer_oak.png", "size": Vector2i(50, 48),
		"colors": ["FOREST_LEAF_OUTLINE", "FOREST_LEAF_DEEP", "FOREST_LEAF_DARK", "FOREST_LEAF_MID",
			"FOREST_LEAF_LIGHT", "FOREST_LEAF_HIGHLIGHT"] + TRUNK},
	{"ref": 7, "out": "res://assets/environment/trees/summer_willow.png", "size": Vector2i(48, 48),
		"colors": GREEN + TRUNK},
	{"ref": 8, "out": "res://assets/environment/trees/spring_jacaranda.png", "size": Vector2i(48, 49),
		"colors": ["TITLE_SKY_TOP", "TITLE_MOUNT_FAR", "TITLE_MOUNT_FAR_LIGHT", "BLUEBELL_DARK",
			"TITLE_HORIZON", "BLUEBELL_MID", "BLUEBELL_LIGHT"] + TRUNK},
	{"ref": 9, "out": "res://assets/environment/trees/spring_birch.png", "size": Vector2i(46, 53),
		"colors": GREEN + ["INK_DARK", "ROCK_DARK", "MUSHROOM_STEM_SHADE", "PETAL_WHITE", "TRUNK_DARK"]},
]


## A arvore convertida que vai para `out_path` (usado por generate_pixel_art.gd).
static func convert_for(out_path: String) -> Image:
	for entry: Dictionary in TREES:
		if entry["out"] == out_path:
			return convert_tree(entry)
	push_error("TreeArt: nenhuma arvore para %s" % out_path)
	return null


static func convert_tree(entry: Dictionary) -> Image:
	var src := Image.load_from_file(ProjectSettings.globalize_path(REF_DIR + "tree_%d.png" % int(entry["ref"])))
	src.convert(Image.FORMAT_RGBA8)
	var size: Vector2i = entry["size"]
	var colors: Array[Color] = []
	for token: String in entry["colors"]:
		colors.append(Palette.tokens()[token])
	var out := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	# Escala unica nos dois eixos; o tronco fica no centro da base.
	var scale := maxf(float(src.get_width()) / size.x, float(src.get_height()) / size.y)
	var used := Vector2(src.get_width(), src.get_height()) / scale
	var origin := Vector2((size.x - used.x) / 2.0, size.y - used.y)
	for y in size.y:
		for x in size.x:
			var sx0 := (x - origin.x) * scale
			var sy0 := (y - origin.y) * scale
			if sx0 + scale <= 0 or sy0 + scale <= 0 or sx0 >= src.get_width() or sy0 >= src.get_height():
				continue
			var votes := {}
			var empty := 0
			var total := 0
			for sy in range(int(sy0), int(sy0 + scale)):
				for sx in range(int(sx0), int(sx0 + scale)):
					if sx < 0 or sy < 0 or sx >= src.get_width() or sy >= src.get_height():
						continue
					total += 1
					var c := src.get_pixel(sx, sy)
					if c.a < 0.5:
						empty += 1
						continue
					var k := _nearest(c, colors)
					votes[k] = int(votes.get(k, 0)) + 1
			if total == 0 or empty * 2 > total:
				continue
			var best := -1
			var best_votes := -1
			for k: int in votes:
				if votes[k] > best_votes:
					best = k
					best_votes = votes[k]
			out.set_pixel(x, y, colors[best])
	return out


static func _nearest(c: Color, colors: Array[Color]) -> int:
	var best := 0
	var best_d := INF
	for i in colors.size():
		var o := colors[i]
		# Distancia ponderada pela percepcao (verde pesa mais).
		var dr := c.r - o.r
		var dg := c.g - o.g
		var db := c.b - o.b
		var d := 2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db
		if d < best_d:
			best_d = d
			best = i
	return best
