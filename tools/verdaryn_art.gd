extends RefCounted
## Arte procedural definitiva do Verdaryn (96x96, 5 animacoes, 31 quadros).
##
## Guardiao folhoso da grama: corpo redondo de folhagem, coroa de folhas que
## abre e fecha, broto/flor na ponta da cauda e bochechas menta. Paleta 100%
## derivada de MONSTER_ART["verdaryn"] em tools/generate_pixel_art.gd mais
## ancoras ja existentes do palette.gd (accent, flower, solos e folhas secas).
##
## Contrato:
## - `const ANIMATIONS: Array[Dictionary]` com "name", "row", "frames", "fps", "loop"
## - `static func frame_count(index) -> int`
## - `static func frame(index, frame_index) -> Image`
## - determinismo total: Image + Canvas.set_pixel, sem RNG, sem antialias

const Canvas := preload("res://tools/creature_canvas.gd")

const FRAME_SIZE := 96
const SHEET_COLUMNS := 8
const SHEET_ROWS := 5
const ART_DIR := "res://art/verdaryn/"
const SHEET_PATH := "res://art/verdaryn/verdaryn_sheet.png"
const FRAMES_PATH := "res://art/verdaryn/verdaryn_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"verdaryn"

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 6.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 8, "fps": 12.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 7, "fps": 9.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const KEY_FRAMES: Array[int] = [2, 2, 0, 6, 3]

# Paleta: rampa MONSTER_ART["verdaryn"] (outline..eye) + ancoras existentes.
const PAL := {
	"outline": Color("122a14"),
	"deep": Color("2a4f2c"),
	"dark": Color("3a6e3a"),
	"mid": Color("528c48"),
	"light": Color("74ad5e"),
	"highlight": Color("a3cf84"),
	"belly": Color("d9ecc0"),
	"eye": Color("152014"),
	"accent": Color("8fd0a0"),      # verdaryn.accent (MONSTER_ART)
	"flower": Color("f2cf5b"),      # FLOWER_WHITE_CENTER
	"soil_light": Color("cba277"),  # DIRT_LIGHT
	"soil": Color("b98f63"),        # DIRT_BASE
	"soil_dark": Color("9e7550"),   # DIRT_DARK
	"soil_deep": Color("8a6444"),   # DIRT_SHADOW
	"dry_hi": Color("cba277"),      # DIRT_LIGHT
	"dry_gold": Color("9a8442"),    # LITTER_LEAF_GOLD
	"dry_mid": Color("7d5f30"),     # LITTER_LEAF_BROWN
	"dry_dark": Color("5b3c22"),    # WOOD_SHADE
	"dry_deep": Color("46301c"),    # WOOD_DEEP
}

const POSES := [
	# idle: respiracao lenta, coroa abrindo, broto desabrochando, piscada
	[
		{"crown": 0.85, "bud": 0.55, "tail": 0.0},
		{"lift": -0.8, "breathe": 0.6, "crown": 0.92, "bud": 0.65, "tail": 0.30, "dew": 1},
		{"lift": -1.2, "breathe": 1.0, "crown": 1.0, "bud": 0.80, "tail": 0.55, "tilt": -1.0, "dew": 2},
		{"lift": -0.8, "breathe": 0.7, "crown": 0.90, "bud": 0.60, "tail": 0.20, "eyes": "closed"},
		{"lift": -0.3, "breathe": 0.3, "crown": 0.82, "bud": 0.50, "tail": -0.35, "ear": 1.0, "dew": 1},
		{"crown": 0.78, "bud": 0.45, "tail": -0.15},
	],
	# attack: golpe 1 = tempestade de folhas; golpe 2 = pisada que faz brotar o solo
	[
		{"crouch": 0.7, "lift": 0.5, "crown": 0.50, "tilt": 2.0, "eyes": "focus", "mouth": "flat", "ear": -1.0, "bud": 0.30},
		{"crouch": 0.9, "lift": 1.0, "crown": 0.80, "tilt": 1.0, "eyes": "focus", "mouth": "grit", "ear": -1.0, "bud": 0.20, "loose": 2},
		{"crouch": 0.4, "lift": -1.2, "crown": 1.0, "tilt": -2.0, "eyes": "focus", "mouth": "open", "ear": -1.0, "storm": 0.85, "loose": 3},
		{"crouch": 0.2, "lift": -0.4, "crown": 0.90, "tilt": -0.5, "eyes": "focus", "mouth": "open", "ear": -0.6, "storm": 0.45, "loose": 2},
		{"crouch": 1.0, "lift": 1.6, "crown": 0.60, "tilt": 2.5, "eyes": "focus", "mouth": "grit", "ear": -1.0, "bud": 0.30},
		{"paw_up": 1.0, "lift": -4.0, "crown": 0.95, "tilt": -3.0, "eyes": "wide", "mouth": "open", "ear": -1.0, "bud": 0.60, "dew": 2},
		{"paw_up": 0.35, "lift": 1.8, "crouch": 0.7, "crown": 0.55, "tilt": 2.0, "eyes": "shut", "mouth": "grit", "ear": -1.0, "slam": 1.0, "loose": 2},
		{"crouch": 0.15, "lift": -0.2, "crown": 0.70, "tilt": -0.5, "eyes": "open", "mouth": "smile", "slam": 0.35, "bud": 0.45},
	],
	# hit: recua, folhas voam e a coroa fecha
	[
		{"lean": 4.0, "lift": 0.8, "tilt": 3.0, "crown": 0.15, "bud": 0.20, "tail": 0.80, "eyes": "shut", "mouth": "open", "flash": "full", "loose": 3, "ear": -1.0},
		{"lean": 5.0, "lift": 0.4, "tilt": 2.0, "crown": 0.25, "bud": 0.25, "tail": 0.50, "eyes": "shut", "mouth": "open", "flash": "half", "loose": 2},
		{"lean": 2.4, "lift": -0.4, "tilt": 0.8, "crown": 0.50, "bud": 0.35, "tail": -0.20, "eyes": "squint", "mouth": "flat"},
		{"lean": 0.7, "lift": 0.0, "tilt": -0.4, "crown": 0.65, "bud": 0.45, "tail": -0.50, "eyes": "sad", "mouth": "flat"},
	],
	# defeat: murcha - coroa cai, broto fecha, corpo seca e afunda
	[
		{"lean": 2.0, "lift": 0.6, "tilt": 2.0, "crown": 0.35, "bud": 0.30, "tail": 0.40, "eyes": "shut", "mouth": "open", "flash": "half", "loose": 2},
		{"lean": 1.4, "lift": 1.4, "tilt": 2.6, "crown": 0.20, "bud": 0.18, "tail": 0.0, "eyes": "closed", "mouth": "flat", "loose": 3},
		{"lean": 0.8, "lift": 2.2, "tilt": 3.0, "crown": 0.08, "bud": 0.08, "tail": -0.40, "eyes": "closed", "mouth": "flat", "wilt": 1, "loose": 3},
		{"lift": 2.8, "tilt": 3.2, "crown": 0.0, "bud": 0.0, "tail": -0.70, "eyes": "closed", "mouth": "flat", "wilt": 1, "loose": 4, "crouch": 0.25},
		{"lift": 3.2, "tilt": 3.4, "crown": 0.0, "bud": 0.0, "tail": -0.90, "eyes": "closed", "mouth": "flat", "wilt": 2, "loose": 4, "crouch": 0.50},
		{"lift": 3.4, "tilt": 3.4, "crown": 0.0, "bud": 0.0, "tail": -1.0, "eyes": "closed", "mouth": "flat", "wilt": 2, "loose": 5, "crouch": 0.70, "ear": -0.8},
		{"lift": 3.6, "tilt": 3.6, "crown": 0.0, "bud": 0.0, "tail": -1.0, "eyes": "closed", "mouth": "flat", "wilt": 3, "loose": 6, "crouch": 0.85, "ear": -1.0},
	],
	# entrance: brota de um monte de terra, desabrocha e assenta
	[
		{"buried": 1.0, "lift": 2.0, "crown": 0.0, "bud": 0.0, "eyes": "closed", "mouth": "flat", "mound": 1.0, "sprout": 0.20},
		{"buried": 0.8, "lift": 1.0, "crown": 0.10, "bud": 0.0, "eyes": "closed", "mouth": "flat", "mound": 0.90, "sprout": 0.50, "loose": 1},
		{"buried": 0.45, "lift": -0.5, "crown": 0.35, "bud": 0.15, "eyes": "closed", "mouth": "flat", "mound": 0.70, "sprout": 0.80, "loose": 2},
		{"buried": 0.0, "lift": -1.8, "tilt": -2.0, "crown": 0.75, "bud": 0.50, "eyes": "open", "mouth": "smile", "mound": 0.45, "sprout": 1.0, "dew": 2},
		{"lift": -0.8, "tilt": -0.5, "crown": 0.95, "bud": 0.85, "eyes": "happy", "mouth": "smile", "mound": 0.20, "sprout": 1.0, "dew": 3},
		{"lift": 0.0, "crown": 0.85, "bud": 0.55, "eyes": "open", "mouth": "smile", "mound": 0.05, "sprout": 0.90, "dew": 1},
	],
]

# ---------------------------------------------------------------- consulta

static func anim_index(anim_name: StringName) -> int:
	for i in ANIMATIONS.size():
		if ANIMATIONS[i]["name"] == anim_name:
			return i
	return 0


static func frame_count(index: int) -> int:
	return int((ANIMATIONS[clampi(index, 0, ANIMATIONS.size() - 1)] as Dictionary)["frames"])


static func key_frame(index: int) -> int:
	return KEY_FRAMES[clampi(index, 0, KEY_FRAMES.size() - 1)]


static func frame(index: int, frame_index: int) -> Image:
	var poses: Array = POSES[clampi(index, 0, POSES.size() - 1)]
	var pose: Dictionary = poses[clampi(frame_index, 0, poses.size() - 1)]
	return _draw_pose(pose, index * 100 + frame_index)


static func sheet() -> Image:
	var img := Image.create(FRAME_SIZE * SHEET_COLUMNS, FRAME_SIZE * SHEET_ROWS, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for row in ANIMATIONS.size():
		var count: int = int(ANIMATIONS[row]["frames"])
		for col in count:
			img.blit_rect(frame(row, col), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(col * FRAME_SIZE, row * FRAME_SIZE))
	return img


static func strip(index: int) -> Image:
	var count: int = frame_count(index)
	var img := Image.create(FRAME_SIZE * count, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for col in count:
		img.blit_rect(frame(index, col), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(col * FRAME_SIZE, 0))
	return img


# ---------------------------------------------------------------- helpers

## Gira `v` por `deg` graus (horario na tela).
static func _rot(v: Vector2, deg: float) -> Vector2:
	var rad: float = deg_to_rad(deg)
	return Vector2(v.x * cos(rad) - v.y * sin(rad), v.x * sin(rad) + v.y * cos(rad))


## Paleta da pose: `wilt` 0..3 seca a folhagem (dourado -> palha -> casca) e
## `flash` clareia a rampa no quadro de impacto.
static func _palette(flash: String, wilt: int) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if wilt == 1:
		pal["highlight"] = PAL["dry_gold"]
	elif wilt == 2:
		pal["highlight"] = PAL["dry_hi"]
		pal["light"] = PAL["dry_gold"]
	elif wilt >= 3:
		pal["deep"] = PAL["dry_deep"]
		pal["dark"] = PAL["dry_dark"]
		pal["mid"] = PAL["dry_mid"]
		pal["light"] = PAL["dry_gold"]
		pal["highlight"] = PAL["dry_hi"]
		pal["accent"] = PAL["dry_hi"]
	if flash == "half":
		pal["deep"] = PAL["dark"]
		pal["dark"] = PAL["mid"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["belly"]
	elif flash == "full":
		pal["outline"] = PAL["highlight"]
		pal["deep"] = PAL["light"]
		pal["dark"] = PAL["light"]
		pal["mid"] = PAL["highlight"]
		pal["light"] = PAL["belly"]
		pal["highlight"] = PAL["belly"]
	return pal


# ------------------------------------------------------------------- folhas

## Folha bicolor com nervura: base em `root`, ponta a `length` px no angulo
## `deg`. Metade superior (lado +perp) mais clara que a inferior; haste escura.
static func _draw_leaf(img: Image, root: Vector2, deg: float, length: float, width: float,
		pal: Dictionary, tone: String) -> void:
	if length <= 0.8:
		return
	var dir := Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)))
	var perp := Vector2(-dir.y, dir.x)
	var base_col: Color = pal["dark"] if tone == "dark" else pal["mid"]
	var top_col: Color = pal["mid"] if tone == "dark" else pal["light"]
	var rib_col: Color = pal["light"] if tone == "dark" else pal["highlight"]
	var a: Vector2 = root + dir * (length * 0.12)
	var b: Vector2 = root + dir * (length * 0.44) + perp * (width * 0.50)
	var c: Vector2 = root + dir * (length * 0.80) + perp * (width * 0.26)
	var tip: Vector2 = root + dir * length
	var c2: Vector2 = root + dir * (length * 0.80) - perp * (width * 0.26)
	var b2: Vector2 = root + dir * (length * 0.44) - perp * (width * 0.50)
	Canvas.polygon(img, [a, b, c, tip, c2, b2], base_col)
	Canvas.polygon(img, [a, b, c, tip], top_col)
	Canvas.line(img, root + dir * (length * 0.08), root + dir * (length * 0.92), rib_col, 1.2)
	Canvas.line(img, root, root + dir * (length * 0.18), pal["deep"], 2.0)


# ------------------------------------------------------------- corpo e cabeca

## Tronco redondo de folhagem: dorso com musgo claro, flanco listrado de
## nervuras e barriga creme. `breathe` 0..1 infla a faixa de luz do dorso.
static func _draw_body(img: Image, cx: float, cy: float, rx: float, ry: float, breathe: float,
		pal: Dictionary) -> void:
	var clip: Image = Canvas.mask_ellipse(cx, cy, rx, ry)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.10, cy - ry * 0.54, rx * 0.80, ry * 0.26, pal["light"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.16, cy - ry * 0.74, rx * 0.56, ry * 0.14 + breathe * 0.4,
		pal["highlight"])
	Canvas.ellipse_in(img, clip, cx + rx * 0.04, cy + ry * 0.62, rx * 0.86, ry * 0.32, pal["dark"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.10, cy + ry * 0.66, rx * 0.56, ry * 0.26, pal["belly"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.08, cy + ry * 0.84, rx * 0.40, ry * 0.10, pal["highlight"])
	for i in 2:
		var k: float = 0.16 + 0.30 * float(i)
		Canvas.arc_in(img, clip, cx + rx * k, cy - ry * 0.10, rx * 0.20, ry * (0.52 + 0.08 * breathe),
			18.0, 162.0, pal["deep"], 1.4)
	# tufos de musgo no dorso
	Canvas.ellipse_in(img, clip, cx + rx * 0.22, cy - ry * 0.62, rx * 0.26, ry * 0.16, pal["highlight"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.34, cy - ry * 0.44, rx * 0.20, ry * 0.14, pal["highlight"])


## Par de orelhas redondas de folha (desenhadas antes da cabeca).
static func _draw_ears(img: Image, hx: float, hy: float, ear: float, pal: Dictionary) -> void:
	var ear_far := Vector2(hx + 4.6, hy - 10.0)
	var ear_near := Vector2(hx - 5.2 + ear * 1.2, hy - 8.6 - ear * 0.8)
	var ears: Array = [[ear_far, true], [ear_near, false]]
	for item: Array in ears:
		var c: Vector2 = item[0]
		var far: bool = bool(item[1])
		Canvas.ellipse(img, c.x, c.y, 4.2, 4.7, pal["deep"] if far else pal["dark"])
		Canvas.ellipse(img, c.x, c.y, 2.4, 2.8, pal["outline"] if far else pal["deep"])
		Canvas.ellipse(img, c.x - 1.0, c.y - 1.4, 1.4, 1.5, pal["dark"] if far else pal["light"])


## Cabeca redonda com focinho curto e claro a esquerda e nariz escuro.
static func _draw_head(img: Image, hx: float, hy: float, pal: Dictionary) -> void:
	var clip: Image = Canvas.mask_ellipse(hx, hy, 10.6, 9.4)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.ellipse_in(img, clip, hx - 1.4, hy - 5.4, 7.8, 2.8, pal["light"])
	Canvas.ellipse_in(img, clip, hx - 2.6, hy - 6.6, 4.4, 1.4, pal["highlight"])
	Canvas.ellipse_in(img, clip, hx + 1.0, hy + 5.8, 8.4, 3.4, pal["dark"])
	Canvas.ellipse(img, hx - 8.4, hy + 2.6, 4.8, 3.9, pal["light"])
	Canvas.ellipse(img, hx - 8.0, hy + 4.2, 3.8, 1.7, pal["mid"])
	Canvas.ellipse(img, hx - 11.6, hy + 1.4, 1.8, 1.4, pal["outline"])
	Canvas.ellipse(img, hx - 12.1, hy + 1.0, 0.7, 0.6, pal["highlight"])


## Rosto: bochecha menta, olhos (`eyes`) e boca (`mouth`) no focinho.
static func _draw_face(img: Image, hx: float, hy: float, eyes: String, mouth: String,
		pal: Dictionary) -> void:
	var ex: float = hx - 3.6
	var ey: float = hy - 1.2
	var r: float = 3.0
	var rim: Color = pal["eye"]
	Canvas.ellipse(img, hx - 1.6, hy + 3.4, 2.8, 1.6, pal["accent"])
	match eyes:
		"closed":
			Canvas.arc(img, ex, ey + 0.6, r, r * 0.8, 20.0, 160.0, rim, 1.7)
		"happy":
			Canvas.arc(img, ex, ey + 0.8, r + 0.4, r * 0.9, 20.0, 160.0, rim, 1.9)
		"shut":
			Canvas.line(img, Vector2(ex - r * 0.8, ey - r * 0.8), Vector2(ex + r * 0.8, ey + r * 0.8), rim, 1.8)
			Canvas.line(img, Vector2(ex + r * 0.8, ey - r * 0.8), Vector2(ex - r * 0.8, ey + r * 0.8), rim, 1.8)
		"squint":
			Canvas.line(img, Vector2(ex - r, ey), Vector2(ex + r, ey), rim, 1.8)
			Canvas.ellipse(img, ex, ey + 0.6, 1.4, 1.0, rim)
		"wide":
			Canvas.ellipse(img, ex, ey, r + 0.7, r + 0.8, rim)
			Canvas.ellipse(img, ex - 1.1, ey - 1.3, 1.4, 1.5, pal["belly"])
			Canvas.ellipse(img, ex + 0.9, ey + 0.9, 0.8, 0.7, pal["accent"])
		"sad":
			Canvas.ellipse(img, ex, ey, r, r + 0.2, rim)
			Canvas.ellipse(img, ex - 1.0, ey - 1.1, 1.2, 1.2, pal["belly"])
			Canvas.line(img, Vector2(ex - r - 0.4, ey - r - 1.4), Vector2(ex + r * 0.4, ey - r - 0.2),
				pal["deep"], 1.8)
		"focus":
			Canvas.ellipse(img, ex, ey, r - 0.3, r - 0.1, rim)
			Canvas.ellipse(img, ex - 1.0, ey - 1.0, 1.0, 1.0, pal["belly"])
			Canvas.line(img, Vector2(ex - r - 0.6, ey - r - 1.6), Vector2(ex + r, ey - r - 0.2),
				pal["deep"], 2.0)
		_:
			Canvas.ellipse(img, ex, ey, r, r + 0.2, rim)
			Canvas.ellipse(img, ex - 1.0, ey - 1.2, 1.3, 1.3, pal["belly"])
			Canvas.ellipse(img, ex + 0.9, ey + 1.0, 0.7, 0.7, pal["accent"])
			Canvas.line(img, Vector2(ex - r - 0.4, ey - r - 1.3), Vector2(ex + r * 0.6, ey - r - 1.5),
				pal["deep"], 1.6)
	var mx: float = hx - 9.2
	var my: float = hy + 4.3
	match mouth:
		"open":
			Canvas.polygon(img, [Vector2(mx + 3.2, my - 1.0), Vector2(mx - 2.8, my + 0.6),
				Vector2(mx + 1.4, my + 2.4)], rim)
			Canvas.ellipse(img, mx + 0.6, my + 1.2, 1.2, 0.8, pal["accent"])
		"flat":
			Canvas.line(img, Vector2(mx + 3.0, my + 0.2), Vector2(mx - 2.6, my + 0.6), rim, 1.7)
		"grit":
			Canvas.line(img, Vector2(mx + 3.0, my + 0.2), Vector2(mx - 2.6, my + 0.6), rim, 2.1)
			for i in 2:
				Canvas.line(img, Vector2(mx + 1.2 - 2.2 * float(i), my + 0.4),
					Vector2(mx + 1.2 - 2.2 * float(i), my + 1.6), pal["belly"], 1.0)
		_:
			Canvas.arc(img, mx, my - 0.4, 3.0, 2.2, 20.0, 160.0, rim, 1.6)


# ------------------------------------------------------------------- coroa

## Coroa de tres folhas no topo da cabeca: `crown` 0 = murcha/caida, 1 = leque
## aberto. `tilt` inclina o leque junto com o olhar.
static func _draw_crown(img: Image, hx: float, hy: float, crown: float, tilt: float,
		pal: Dictionary) -> void:
	var root := Vector2(hx + 1.4, hy - 7.2)
	var droop: float = 1.0 - clampf(crown, 0.0, 1.0)
	var specs: Array = [
		{"deg": 306.0 + droop * 42.0, "len": 13.0 * (0.46 + 0.54 * crown), "w": 5.8, "tone": "light"},
		{"deg": 236.0 - droop * 44.0 + tilt * 0.6, "len": 14.5 * (0.50 + 0.50 * crown), "w": 6.4, "tone": "dark"},
		{"deg": 272.0 - droop * 26.0 + tilt * 0.4, "len": 17.0 * (0.44 + 0.56 * crown), "w": 7.0, "tone": "dark"},
	]
	for spec: Dictionary in specs:
		_draw_leaf(img, root, float(spec["deg"]), float(spec["len"]), float(spec["w"]), pal,
			String(spec["tone"]))


## Coleira de folhas curtas no ombro (atras da cabeca), abrindo com a coroa.
static func _draw_mane(img: Image, bx: float, by: float, crown: float, pal: Dictionary) -> void:
	var lift: float = 0.30 + 0.70 * clampf(crown, 0.0, 1.0)
	for i in 3:
		var root := Vector2(bx - 14.4 + 4.0 * float(i), by - 8.2 + 0.7 * float(i))
		var deg: float = 292.0 + 21.0 * float(i) - 16.0 * (1.0 - lift)
		_draw_leaf(img, root, deg, 9.6 - 0.7 * float(i), 5.0, pal, "light" if i == 1 else "dark")


# -------------------------------------------------------------------- pernas

## Pata grossa e curta: coxa, joelho e pata com tres dedos. `far` desenha o
## par de tras, mais escuro.
static func _draw_leg(img: Image, hip: Vector2, foot: Vector2, far: bool, pal: Dictionary) -> void:
	var base: Color = pal["deep"] if far else pal["dark"]
	var shine: Color = pal["dark"] if far else pal["light"]
	var mid: Vector2 = hip.lerp(foot, 0.5) + Vector2(-1.2, 0.6)
	Canvas.bezier_tube(img, hip, mid, foot, 4.2, 3.6, base, 10)
	Canvas.bezier_tube(img, hip + Vector2(-1.0, -0.6), mid + Vector2(-1.0, -0.6), foot + Vector2(-1.0, -0.5),
		1.4, 1.1, shine, 10)
	Canvas.ellipse(img, foot.x - 0.6, foot.y + 0.4, 4.4, 2.4, base)
	Canvas.ellipse(img, foot.x - 1.0, foot.y - 0.4, 3.0, 1.2, shine)
	for k in 3:
		Canvas.line(img, Vector2(foot.x - 3.2 + 2.0 * float(k), foot.y + 0.8),
			Vector2(foot.x - 3.6 + 2.0 * float(k), foot.y + 2.2), pal["deep"], 1.2)


# --------------------------------------------------------- cauda e broto/flor

## Cauda fina de folha que termina num broto; `bud` 0 = botao fechado, 1 = flor
## aberta. `tail` (-1..1) gira a cauda em torno da base. Devolve a ponta.
static func _draw_tail(img: Image, base: Vector2, tail: float, bud: float, pal: Dictionary) -> Vector2:
	var deg: float = tail * 30.0
	var t1: Vector2 = base + _rot(Vector2(6.5, 1.6), deg)
	var t2: Vector2 = base + _rot(Vector2(12.0, -5.8), deg)
	Canvas.bezier_tube(img, base, t1, t2, 3.4, 2.2, pal["dark"], 12)
	Canvas.bezier_tube(img, base + _rot(Vector2(0.0, -1.4), deg), t1 + _rot(Vector2(0.2, -1.2), deg),
		t2 + _rot(Vector2(0.2, -0.8), deg), 1.3, 0.8, pal["light"], 10)
	Canvas.bezier_tube(img, base + _rot(Vector2(0.6, 2.0), deg), t1 + _rot(Vector2(0.8, 1.8), deg),
		t2 + _rot(Vector2(0.6, 1.2), deg), 1.2, 0.8, pal["deep"], 10)
	if bud <= 0.06:
		Canvas.ellipse(img, t2.x + 1.0, t2.y - 0.6, 3.0, 3.6, pal["dark"])
		Canvas.ellipse(img, t2.x + 0.4, t2.y - 1.6, 1.4, 1.6, pal["highlight"])
	else:
		var petal_r: float = 1.7 + 1.5 * bud
		for k in 5:
			var a: float = deg_to_rad(-90.0 + 72.0 * float(k) + deg)
			var px: float = t2.x + cos(a) * (1.6 + 2.2 * bud)
			var py: float = t2.y + sin(a) * (1.6 + 2.2 * bud)
			Canvas.ellipse(img, px, py, petal_r, petal_r, pal["belly"] if k % 2 == 0 else pal["highlight"])
		Canvas.ellipse(img, t2.x, t2.y, 1.2 + 1.0 * bud, 1.2 + 1.0 * bud,
			pal["flower"] if bud > 0.6 else pal["accent"])
	return t2


# ------------------------------------------------------------------ efeitos

## Rajada de folhas (golpe 1): leque de folhas voando para a esquerda com
## rastros e dois arcos de vento. `amount` 0..1 controla o alcance.
static func _draw_storm(img: Image, origin: Vector2, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	for k in 2:
		Canvas.arc(img, origin.x, origin.y, 9.0 + 7.0 * float(k), 8.0 + 6.0 * float(k), 120.0, 240.0,
			pal["highlight"] if k == 0 else pal["light"], 1.4)
	for i in 6:
		var deg: float = 186.0 + 11.0 * float(i)
		var dir := Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)))
		var wob: float = (float(Canvas.hash(i + 1, 19, seed_value) % 5) - 2.0) * 1.3
		var dist: float = 9.0 + 14.0 * amount + float(Canvas.hash(i + 1, 47, seed_value) % 5) * 1.2
		var pos: Vector2 = origin + dir * dist + Vector2(0.0, wob)
		Canvas.line(img, pos + Vector2(7.0, 0.5), pos + Vector2(11.0, wob * 0.3), pal["light"], 1.4)
		_draw_leaf(img, pos, deg + wob * 4.0, 7.6, 4.4, pal, "light" if i % 2 == 0 else "dark")


## Pisada (golpe 2): ondas no chao, torroes jogados para cima e dois brotinhos
## que nascem no ponto do impacto.
static func _draw_slam(img: Image, cx: float, ground: float, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	for k in 2:
		var rr: float = 11.0 + 9.0 * float(k) + 6.0 * amount
		Canvas.arc(img, cx, ground, rr, rr * 0.34, 182.0, 358.0,
			pal["highlight"] if k == 0 else pal["light"], 2.0 - 0.3 * float(k))
	for i in 5:
		var hx: int = Canvas.hash(i + 1, 29, seed_value)
		var ang: float = 200.0 + 28.0 * float(i)
		var dist: float = 6.0 + 12.0 * amount + float(hx % 4)
		var dir := Vector2(cos(deg_to_rad(ang)), sin(deg_to_rad(ang)))
		var pos: Vector2 = Vector2(cx, ground - 1.0) + dir * dist
		Canvas.ellipse(img, pos.x, pos.y, 1.8 + float(hx % 2) * 0.6, 1.4,
			pal["soil"] if i % 2 == 0 else pal["soil_dark"])
	for k in 2:
		var sx: float = cx - 8.0 + 15.0 * float(k)
		Canvas.line(img, Vector2(sx, ground), Vector2(sx, ground - 5.0 - 3.0 * amount), pal["mid"], 1.6)
		Canvas.ellipse(img, sx - 1.6, ground - 6.0 - 2.0 * amount, 1.6, 1.0, pal["light"])
		Canvas.ellipse(img, sx + 1.6, ground - 5.0 - 2.0 * amount, 1.6, 1.0, pal["light"])


## Folhas soltas caindo (dano, derrota e entrada): posicoes via Canvas.hash.
static func _draw_loose(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 1, 43, seed_value)
		var hy: int = Canvas.hash(i + 1, 71, seed_value)
		var x: float = 9.0 + float(hx % 76)
		var y: float = 12.0 + float(hy % 62)
		var tone: String = "light" if hx % 2 == 0 else "dark"
		_draw_leaf(img, Vector2(x, y), 20.0 + float(hy % 5) * 26.0, 6.4, 3.6, pal, tone)


## Gotas de orvalho/menta no ar (brilho da grama).
static func _draw_dew(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 3, 53, seed_value)
		var hy: int = Canvas.hash(i + 3, 89, seed_value)
		var x: float = 16.0 + float(hx % 64)
		var y: float = 18.0 + float(hy % 48)
		Canvas.ellipse(img, x, y, 1.5, 1.7, pal["accent"])
		Canvas.ellipse(img, x - 0.4, y - 0.5, 0.7, 0.7, pal["belly"])


## Monte de terra da entrada (e os brotinhos que ele cria). Desenhado depois do
## corpo para cobrir o que ainda esta' enterrado.
static func _draw_mound(img: Image, cx: float, amount: float, sprout: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.05 and sprout <= 0.05:
		return
	if sprout > 0.05:
		for k in 3:
			var sx: float = cx - 10.0 + 10.0 * float(k)
			var h: float = (4.0 + 5.0 * sprout) * (0.8 + 0.2 * float(k % 2))
			Canvas.bezier_tube(img, Vector2(sx, 84.0), Vector2(sx - 1.0, 84.0 - h * 0.5),
				Vector2(sx - 2.0, 84.0 - h), 1.6, 1.0, pal["mid"], 8)
			Canvas.ellipse(img, sx - 3.6, 84.0 - h - 0.4, 2.0, 1.2, pal["light"])
			Canvas.ellipse(img, sx - 0.6, 84.0 - h - 1.4, 1.7, 1.1, pal["highlight"])
	if amount > 0.05:
		var rx: float = 17.0 + 11.0 * amount
		var ry: float = 2.6 + 2.6 * amount
		Canvas.ellipse(img, cx + 1.5, 85.0, rx, ry, pal["soil_deep"])
		Canvas.ellipse(img, cx, 84.0, rx - 2.0, ry - 0.8, pal["soil"])
		Canvas.ellipse(img, cx - 2.0, 83.4, rx - 6.0, ry - 1.6, pal["soil_light"])
		for i in 6:
			var hx: int = Canvas.hash(i + 2, 17, seed_value)
			var hy: int = Canvas.hash(i + 2, 37, seed_value)
			var px: float = cx + (float(hx % 100) / 50.0 - 1.0) * (rx - 5.0)
			var py: float = 84.0 - float(hy % 100) / 100.0 * ry * 1.4
			Canvas.ellipse(img, px, py, 1.8, 1.4, pal["soil_dark"])


# -------------------------------------------------------------------- quadro

static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("flash", "")), int(pose.get("wilt", 0)))
	var img := Canvas.new_image(FRAME_SIZE)
	var lean: float = Canvas.f(pose, "lean", 0.0)
	var lift: float = Canvas.f(pose, "lift", 0.0)
	var tilt: float = Canvas.f(pose, "tilt", 0.0)
	var breathe: float = Canvas.f(pose, "breathe", 0.0)
	var crown: float = Canvas.f(pose, "crown", 0.85)
	var bud: float = Canvas.f(pose, "bud", 0.55)
	var tail: float = Canvas.f(pose, "tail", 0.0)
	var ear: float = Canvas.f(pose, "ear", 0.0)
	var crouch: float = Canvas.f(pose, "crouch", 0.0)
	var paw_up: float = Canvas.f(pose, "paw_up", 0.0)
	var storm: float = Canvas.f(pose, "storm", 0.0)
	var slam: float = Canvas.f(pose, "slam", 0.0)
	var loose: int = int(pose.get("loose", 0))
	var dew: int = int(pose.get("dew", 0))
	var mound: float = Canvas.f(pose, "mound", 0.0)
	var sprout: float = Canvas.f(pose, "sprout", 0.0)
	var buried: float = Canvas.f(pose, "buried", 0.0)
	var eyes: String = String(pose.get("eyes", "open"))
	var mouth: String = String(pose.get("mouth", "smile"))

	var ground: float = 84.5
	var bx: float = 55.0 + lean
	var by: float = 64.5 + lift + crouch * 1.6 + buried * 3.0
	var rx: float = 15.5
	var ry: float = 11.8 - crouch * 1.0 + 0.5 * breathe
	var hx: float = bx - 20.5
	var hy: float = by - 4.6 + tilt * 0.85 + buried * 1.2

	# patas dianteiras (a de tras mais escura); `paw_up` levanta as duas
	var front_foot := Vector2(bx - 10.6, ground)
	var far_front_foot := Vector2(bx - 7.4, ground - 1.0)
	if paw_up > 0.01:
		front_foot = Vector2(bx - 11.0 - 2.6 * paw_up, ground - 7.6 * paw_up)
		far_front_foot = Vector2(bx - 8.2 - 2.0 * paw_up, ground - 6.4 * paw_up)

	_draw_leg(img, Vector2(bx - 6.2, by + 6.6), far_front_foot, true, pal)
	_draw_leg(img, Vector2(bx + 12.4, by + 6.4), Vector2(bx + 13.6, ground - 1.0), true, pal)
	_draw_tail(img, Vector2(bx + 13.6, by - 2.6), tail, bud, pal)
	_draw_body(img, bx, by, rx, ry, breathe, pal)
	_draw_leg(img, Vector2(bx - 9.2, by + 6.8), front_foot, false, pal)
	_draw_leg(img, Vector2(bx + 9.4, by + 6.8), Vector2(bx + 11.0, ground), false, pal)
	_draw_mane(img, bx, by, crown, pal)
	_draw_ears(img, hx, hy, ear, pal)
	_draw_head(img, hx, hy, pal)
	_draw_face(img, hx, hy, eyes, mouth, pal)
	_draw_crown(img, hx, hy, crown, tilt, pal)
	_draw_mound(img, bx - 2.0, mound, sprout, seed_value, pal)
	_draw_storm(img, Vector2(bx - 12.0, by - 7.5), storm, seed_value, pal)
	_draw_slam(img, bx - 13.0, ground, slam, seed_value, pal)
	_draw_loose(img, loose, seed_value, pal)
	_draw_dew(img, dew, seed_value, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img
