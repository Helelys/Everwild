extends RefCounted
## Arte procedural definitiva do Elarion (96x96, 5 animacoes, 31 quadros).
##
## Espirito-gota de agua (elemento Agua) com auréola dourada flutuante que
## queima (Fogo secundario): corpo de gota translucido, aleta caudal, maos-orbe
## flutuantes, halo em anel com chamas. Paleta 100% derivada de
## MONSTER_ART["elarion"] em tools/generate_pixel_art.gd mais ancoras ja
## existentes do palette.gd (GOLD_*, ELEM_FIRE, ELEM_WATER, FLOWER_WHITE_CENTER).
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
const ART_DIR := "res://art/elarion/"
const SHEET_PATH := "res://art/elarion/elarion_sheet.png"
const FRAMES_PATH := "res://art/elarion/elarion_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"elarion"
const GROUND_Y := 84.5
const HOVER_BOTTOM := 72.5

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 6.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 8, "fps": 12.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 7, "fps": 9.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const KEY_FRAMES: Array[int] = [2, 2, 0, 6, 4]

# Paleta: rampa MONSTER_ART["elarion"] (outline..accent) + ancoras existentes.
const PAL := {
	"outline": Color("0f2a44"),
	"deep": Color("1b4a7a"),
	"dark": Color("26689e"),
	"mid": Color("3a8cc4"),
	"light": Color("62b4e4"),
	"highlight": Color("b8ecff"),
	"belly": Color("eafaff"),
	"eye": Color("102038"),
	"accent": Color("f5e6a0"),      # accent do MONSTER_ART (halo)
	"fire": Color("ff9a6b"),        # ELEM_FIRE
	"gold_hi": Color("ffe680"),     # GOLD_BRIGHT
	"gold": Color("f0d072"),        # GOLD_LIGHT
	"spray": Color("7cc8ff"),       # ELEM_WATER
}

const POSES := [
	# idle: gota flutua, halo pulsa e queima, aleta ondula, gotas pingam
	[
		{"halo": 0.85, "flame": 0.55, "fin": 0.0},
		{"bob": -0.9, "halo": 0.92, "flame": 0.70, "fin": 0.35, "drops": 1},
		{"bob": -1.4, "halo": 1.0, "flame": 0.90, "fin": 0.60, "squash": 0.08, "drops": 2},
		{"bob": -0.9, "halo": 0.90, "flame": 0.65, "fin": 0.20, "eyes": "closed"},
		{"bob": -0.3, "halo": 0.84, "flame": 0.50, "fin": -0.45, "stretch": 0.06, "sparks": 1},
		{"halo": 0.80, "flame": 0.45, "fin": -0.20},
	],
	# attack: golpe 1 = jato de vapor quente; golpe 2 = estouro do halo (onda)
	[
		{"squash": 0.35, "lean": -1.2, "halo": 0.75, "flame": 1.0, "fin": 0.60, "eyes": "focus", "mouth": "grit", "sparks": 1},
		{"squash": 0.55, "lean": -1.8, "halo": 0.80, "flame": 1.0, "fin": 0.80, "eyes": "focus", "mouth": "open", "jet": 0.35, "steam": 1},
		{"stretch": 0.30, "lean": -2.2, "halo": 0.90, "flame": 1.0, "fin": -0.40, "eyes": "focus", "mouth": "open", "jet": 1.0, "steam": 2, "drops": 2},
		{"stretch": 0.16, "lean": -1.0, "halo": 0.85, "flame": 0.85, "fin": -0.20, "eyes": "focus", "mouth": "open", "jet": 0.55, "steam": 1},
		{"squash": 0.60, "halo": 0.50, "flame": 0.75, "fin": 0.50, "eyes": "shut", "mouth": "flat", "sparks": 2},
		{"squash": 0.30, "halo": 0.70, "flame": 1.0, "fin": 0.30, "eyes": "focus", "mouth": "grit", "burst": 0.35, "sparks": 3},
		{"stretch": 0.24, "halo": 1.0, "flame": 1.0, "fin": -0.60, "eyes": "wide", "mouth": "open", "burst": 1.0, "drops": 3, "steam": 2},
		{"halo": 0.86, "flame": 0.70, "fin": 0.10, "eyes": "open", "mouth": "smile", "burst": 0.40, "drops": 1, "steam": 1},
	],
	# hit: recua, halo apaga e tomba, gotas voam e a onda se espalha
	[
		{"lean": 3.5, "bob": -1.5, "squash": 0.30, "halo": 0.40, "halo_lift": -3.0, "flame": 0.20, "fin": 0.90, "eyes": "shut", "mouth": "open", "flash": "full", "drops": 3},
		{"lean": 4.2, "bob": -0.8, "squash": 0.42, "halo": 0.35, "halo_lift": -1.0, "flame": 0.15, "fin": 0.50, "eyes": "shut", "mouth": "open", "flash": "half", "drops": 2, "ripple": 1.0},
		{"lean": 2.0, "squash": 0.18, "halo": 0.60, "flame": 0.40, "fin": -0.20, "eyes": "squint", "mouth": "flat", "ripple": 0.5},
		{"lean": 0.6, "halo": 0.72, "flame": 0.45, "fin": -0.40, "eyes": "sad", "mouth": "flat"},
	],
	# defeat: derrete - vira poça, o halo cai e apaga, o fogo morre, cor acinza
	[
		{"lean": 1.6, "melt": 0.10, "halo": 0.30, "halo_lift": -4.0, "flame": 0.15, "fin": 0.60, "eyes": "shut", "mouth": "open", "flash": "half", "drops": 2},
		{"lean": 1.0, "melt": 0.26, "halo": 0.22, "halo_lift": -2.0, "flame": 0.0, "fin": 0.20, "eyes": "closed", "mouth": "flat", "puddle": 0.25, "ripple": 0.80},
		{"melt": 0.44, "halo": 0.18, "halo_lift": 0.0, "flame": 0.0, "fin": -0.20, "eyes": "closed", "mouth": "flat", "ash": 1, "puddle": 0.45, "steam": 1},
		{"melt": 0.60, "halo": 0.14, "halo_lift": 1.5, "fin": -0.50, "eyes": "closed", "mouth": "flat", "ash": 1, "puddle": 0.65, "steam": 1},
		{"melt": 0.76, "halo": 0.10, "halo_lift": 2.5, "fin": -0.80, "eyes": "closed", "mouth": "flat", "ash": 2, "puddle": 0.82, "steam": 2},
		{"melt": 0.90, "halo": 0.07, "halo_lift": 3.0, "fin": -1.0, "eyes": "closed", "mouth": "flat", "ash": 2, "puddle": 0.94, "steam": 2},
		{"melt": 1.0, "halo": 0.05, "halo_lift": 3.2, "fin": -1.0, "eyes": "closed", "mouth": "flat", "ash": 3, "puddle": 1.0, "steam": 3, "drops": 1},
	],
	# entrance: condensa da poca, sobe como gota e acende o halo
	[
		{"melt": 1.0, "halo": 0.0, "flame": 0.0, "fin": -1.0, "eyes": "closed", "mouth": "flat", "puddle": 1.0, "ash": 1, "steam": 1},
		{"melt": 0.80, "halo": 0.0, "flame": 0.0, "fin": -0.80, "eyes": "closed", "mouth": "flat", "puddle": 0.80, "ash": 1, "steam": 2},
		{"melt": 0.52, "halo": 0.18, "flame": 0.25, "fin": -0.40, "eyes": "closed", "mouth": "flat", "puddle": 0.55, "steam": 2, "drops": 2},
		{"melt": 0.20, "halo": 0.55, "flame": 0.60, "fin": 0.20, "eyes": "open", "mouth": "smile", "puddle": 0.30, "drops": 2, "sparks": 2},
		{"melt": 0.0, "halo": 1.0, "flame": 1.0, "fin": 0.60, "eyes": "happy", "mouth": "smile", "puddle": 0.12, "drops": 3, "sparks": 3},
		{"halo": 0.86, "flame": 0.60, "fin": 0.10, "eyes": "open", "mouth": "smile", "puddle": 0.03, "drops": 1},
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


## Paleta da pose: `ash` 0..3 apaga o fogo e leva a agua para um azul sujo
## (derrota); `flash` clareia a rampa no quadro de impacto.
static func _palette(flash: String, ash: int) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if ash == 1:
		pal["accent"] = PAL["highlight"]
		pal["belly"] = PAL["highlight"]
		pal["fire"] = PAL["accent"]
		pal["gold_hi"] = PAL["accent"]
	elif ash == 2:
		pal["accent"] = PAL["light"]
		pal["belly"] = PAL["light"]
		pal["fire"] = PAL["light"]
		pal["gold_hi"] = PAL["light"]
		pal["gold"] = PAL["light"]
		pal["highlight"] = PAL["light"]
	elif ash >= 3:
		pal["accent"] = PAL["light"]
		pal["belly"] = PAL["mid"]
		pal["fire"] = PAL["mid"]
		pal["gold_hi"] = PAL["light"]
		pal["gold"] = PAL["mid"]
		pal["highlight"] = PAL["light"]
		pal["light"] = PAL["mid"]
		pal["mid"] = PAL["dark"]
		pal["dark"] = PAL["deep"]
		pal["deep"] = PAL["outline"]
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


# ------------------------------------------------------------------- corpo

## Corpo de gota: base eliptica + ombros + ponta superior (`tip` px). O recorte
## e' montado a mao numa mascara para que luz, sombra, barriga e ondas nao
## vazem da silhueta. `ripple` 0..1 abre as ondas internas.
static func _draw_body(img: Image, cx: float, cy: float, rx: float, ry: float, tip: float,
		ripple: float, flame: float, pal: Dictionary) -> void:
	var white := Color(1, 1, 1, 1)
	var clip := Canvas.new_image(FRAME_SIZE)
	Canvas.ellipse(clip, cx, cy + ry * 0.25, rx, ry * 0.82, white)
	Canvas.ellipse(clip, cx + 0.6, cy - ry * 0.52, rx * 0.60, ry * 0.56, white)
	if tip > 1.0:
		Canvas.polygon(clip, [Vector2(cx - rx * 0.62, cy - ry * 0.42),
			Vector2(cx + 0.6, cy - ry * 0.95 - tip * 0.55), Vector2(cx + rx * 0.70, cy - ry * 0.42)], white)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx + rx * 0.08, cy + ry * 0.34, rx * 0.92, ry * 0.80), pal["light"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx - rx * 0.04, cy - ry * 0.36, rx * 0.88, ry * 0.72), pal["dark"])
	# nucleo mais claro na base (agua translucida)
	Canvas.ellipse_in(img, clip, cx - rx * 0.06, cy + ry * 0.34, rx * 0.62, ry * 0.50, pal["light"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.04, cy + ry * 0.70, rx * 0.44, ry * 0.26, pal["belly"])
	# brilhos especulares (esquerda em cima e um ponto menor a direita)
	Canvas.ellipse_in(img, clip, cx - rx * 0.44, cy - ry * 0.22, rx * 0.22, ry * 0.28, pal["highlight"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.36, cy - ry * 0.50, rx * 0.10, ry * 0.12, pal["belly"])
	Canvas.ellipse_in(img, clip, cx + rx * 0.42, cy + ry * 0.16, rx * 0.10, ry * 0.11, pal["highlight"])
	# ondas internas (sobem com `ripple`)
	for i in 2:
		var k: float = float(i)
		Canvas.arc_in(img, clip, cx, cy + ry * (0.10 + 0.22 * k), rx * (0.74 - 0.16 * k),
			ry * (0.56 - 0.12 * k), 24.0 - 10.0 * ripple, 156.0 + 10.0 * ripple, pal["deep"], 1.3)
	# reflexo quente do halo no topo quando o fogo esta' alto
	if flame > 0.35:
		Canvas.arc_in(img, clip, cx + rx * 0.10, cy - ry * 0.30, rx * 0.70, ry * 0.72, 244.0, 302.0,
			pal["accent"], 1.5)
	# bolhas
	for i in 2:
		var hx: int = Canvas.hash(i + 1, 23, 11)
		var bx: float = cx + (float(hx % 100) / 50.0 - 1.0) * rx * 0.45
		var by: float = cy + ry * (0.20 + 0.26 * float(i))
		Canvas.ellipse_in(img, clip, bx, by, 1.2 + 0.4 * float(i % 2), 1.2 + 0.4 * float(i % 2), pal["highlight"])


# -------------------------------------------------------------- rosto e aleta

## Olho grande de gota. `far` deixa o brilho um tom mais baixo (olho de tras).
static func _draw_eye(img: Image, ex: float, ey: float, r: float, eyes: String, far: bool,
		pal: Dictionary) -> void:
	var rim: Color = pal["eye"]
	var shine: Color = pal["highlight"] if far else pal["belly"]
	match eyes:
		"closed":
			Canvas.arc(img, ex, ey + r * 0.2, r, r * 0.8, 20.0, 160.0, rim, 1.7)
		"happy":
			Canvas.arc(img, ex, ey + r * 0.3, r + 0.3, r * 0.9, 20.0, 160.0, rim, 1.9)
		"shut":
			Canvas.line(img, Vector2(ex - r * 0.8, ey - r * 0.8), Vector2(ex + r * 0.8, ey + r * 0.8), rim, 1.8)
			Canvas.line(img, Vector2(ex + r * 0.8, ey - r * 0.8), Vector2(ex - r * 0.8, ey + r * 0.8), rim, 1.8)
		"squint":
			Canvas.line(img, Vector2(ex - r, ey), Vector2(ex + r, ey), rim, 1.8)
			Canvas.ellipse(img, ex, ey + 0.7, r * 0.45, r * 0.32, rim)
		"wide":
			Canvas.ellipse(img, ex, ey, r + 0.7, r + 0.8, rim)
			Canvas.ellipse(img, ex - r * 0.36, ey - r * 0.42, r * 0.46, r * 0.50, shine)
		"sad":
			Canvas.ellipse(img, ex, ey, r, r + 0.2, rim)
			Canvas.ellipse(img, ex - r * 0.32, ey - r * 0.36, r * 0.40, r * 0.40, shine)
			Canvas.line(img, Vector2(ex - r - 0.4, ey - r - 1.4), Vector2(ex + r * 0.5, ey - r - 0.2),
				pal["deep"], 1.8)
		"focus":
			Canvas.ellipse(img, ex, ey, r - 0.3, r - 0.1, rim)
			Canvas.ellipse(img, ex - r * 0.32, ey - r * 0.32, r * 0.34, r * 0.34, shine)
			Canvas.line(img, Vector2(ex - r - 0.6, ey - r - 1.6), Vector2(ex + r, ey - r - 0.2),
				pal["deep"], 2.0)
		_:
			Canvas.ellipse(img, ex, ey, r, r + 0.2, rim)
			Canvas.ellipse(img, ex - r * 0.34, ey - r * 0.40, r * 0.44, r * 0.44, shine)
			Canvas.ellipse(img, ex + r * 0.30, ey + r * 0.34, r * 0.24, r * 0.24, pal["spray"])


## Rosto em tres-quartos: olho esquerdo maior, olho direito menor e boca.
static func _draw_face(img: Image, cx: float, cy: float, rx: float, ry: float, eyes: String,
		mouth: String, pal: Dictionary) -> void:
	var shrink: float = clampf(ry / 13.6, 0.5, 1.0)
	_draw_eye(img, cx - rx * 0.34, cy + ry * 0.02, 3.7 * shrink, eyes, false, pal)
	_draw_eye(img, cx + rx * 0.42, cy - ry * 0.06, 2.9 * shrink, eyes, true, pal)
	var mx: float = cx + rx * 0.04
	var my: float = cy + ry * 0.52
	match mouth:
		"open":
			Canvas.ellipse(img, mx, my, 2.3, 1.9, pal["eye"])
			Canvas.ellipse(img, mx, my + 0.8, 1.3, 0.8, pal["spray"])
		"flat":
			Canvas.line(img, Vector2(mx - 2.4, my), Vector2(mx + 2.4, my), pal["eye"], 1.7)
		"grit":
			Canvas.line(img, Vector2(mx - 2.6, my), Vector2(mx + 2.6, my), pal["eye"], 2.2)
			Canvas.line(img, Vector2(mx - 0.9, my - 0.1), Vector2(mx - 0.9, my + 1.0), pal["belly"], 1.0)
			Canvas.line(img, Vector2(mx + 1.0, my - 0.1), Vector2(mx + 1.0, my + 1.0), pal["belly"], 1.0)
		_:
			Canvas.arc(img, mx, my - 1.4, 2.8, 2.0, 20.0, 160.0, pal["eye"], 1.6)


## Aleta caudal (crista) atras do corpo: leque de tres pontas que gira com `fin`
## e encolhe enquanto o corpo derrete (`melt`).
static func _draw_fin(img: Image, base: Vector2, fin: float, melt: float, pal: Dictionary) -> void:
	if melt > 0.85:
		return
	var deg: float = fin * 24.0
	var shrink: float = 1.0 - 0.6 * melt
	var local: Array = [Vector2(-1.0, -7.0), Vector2(10.0, -14.0), Vector2(7.0, -5.0),
		Vector2(17.0, -2.0), Vector2(8.0, 3.0), Vector2(11.0, 9.0), Vector2(-1.0, 7.0)]
	var pts: Array = []
	for p: Vector2 in local:
		pts.append(base + _rot(p * shrink, deg))
	Canvas.polygon(img, pts, pal["dark"])
	var tips: Array = [Vector2(10.0, -14.0), Vector2(17.0, -2.0), Vector2(11.0, 9.0)]
	for i in tips.size():
		var tip: Vector2 = base + _rot((tips[i] as Vector2) * shrink, deg)
		Canvas.line(img, base + _rot(Vector2(0.8, 0.0), deg), tip, pal["light"] if i == 1 else pal["deep"], 1.4)


## Mao-orbe flutuante de agua.
static func _draw_hand(img: Image, center: Vector2, r: float, pal: Dictionary) -> void:
	Canvas.ellipse(img, center.x, center.y, r, r * 1.05, pal["mid"])
	Canvas.ellipse(img, center.x + 0.2, center.y + r * 0.42, r * 0.84, r * 0.52, pal["dark"])
	Canvas.ellipse(img, center.x - r * 0.34, center.y - r * 0.36, r * 0.40, r * 0.42, pal["highlight"])
	Canvas.ellipse(img, center.x + r * 0.30, center.y + r * 0.28, r * 0.18, r * 0.18, pal["spray"])


# -------------------------------------------------------------- halo e poca

## Auroela dourada flutuante: anel eliptico com frente clara, verso dourado e
## chamas (fogo secundario) no arco de cima. `halo` 0..1 = brilho/presenca.
static func _draw_halo(img: Image, cx: float, cy: float, rx: float, ry: float, halo: float,
		flame: float, seed_value: int, pal: Dictionary) -> void:
	if halo <= 0.03 or rx <= 1.0:
		return
	var body_col: Color = pal["gold"] if halo < 0.55 else pal["accent"]
	Canvas.arc(img, cx, cy, rx, ry, 0.0, 360.0, body_col, 2.6)
	Canvas.arc(img, cx, cy, rx, ry, 12.0, 168.0, pal["gold_hi"], 1.5)
	Canvas.arc(img, cx, cy, rx, ry, 192.0, 348.0, pal["gold"], 1.2)
	if flame > 0.05:
		for i in 4:
			var rad: float = deg_to_rad(216.0 + 36.0 * float(i))
			var px: float = cx + cos(rad) * rx
			var py: float = cy + sin(rad) * ry
			var wob: float = (float(Canvas.hash(i + 1, 13, seed_value) % 5) - 2.0) * 0.7
			var h: float = (3.0 + 5.0 * flame) * (0.80 + 0.20 * float(i % 2))
			Canvas.polygon(img, [Vector2(px - 1.6, py + 0.4), Vector2(px + 1.6, py + 0.4),
				Vector2(px + wob, py - h)], pal["fire"])
			Canvas.polygon(img, [Vector2(px - 0.7, py), Vector2(px + 0.7, py),
				Vector2(px + wob * 0.5, py - h * 0.55)], pal["gold_hi"])


## Poca no chao (entrada e derrota): cresce com `amount` 0..1.
static func _draw_puddle(img: Image, cx: float, amount: float, seed_value: int, pal: Dictionary) -> void:
	if amount <= 0.04:
		return
	var rx: float = 13.0 + 20.0 * amount
	var ry: float = 2.4 + 2.2 * amount
	Canvas.ellipse(img, cx, GROUND_Y + 1.2, rx, ry, pal["deep"])
	Canvas.ellipse(img, cx - 1.0, GROUND_Y, rx - 2.0, ry - 0.8, pal["mid"])
	Canvas.ellipse(img, cx - rx * 0.30, GROUND_Y - 0.6, rx * 0.34, ry * 0.38, pal["light"])
	for i in 3:
		var hx: int = Canvas.hash(i + 1, 31, seed_value)
		var px: float = cx + (float(hx % 100) / 50.0 - 1.0) * (rx * 0.62)
		Canvas.ellipse(img, px, GROUND_Y + 0.4, 1.6, 0.9, pal["highlight"])


# ------------------------------------------------------------------- efeitos

## Jato de vapor quente (golpe 1): tubo de agua claro com nucleo branco, gotas
## na frente, vapor e fagulhas douradas.
static func _draw_jet(img: Image, origin: Vector2, jet: float, steam: int, seed_value: int,
		pal: Dictionary) -> void:
	if jet <= 0.05:
		return
	var length: float = 8.0 + 15.0 * jet
	var tip: Vector2 = origin + Vector2(-length, 3.0 + 3.0 * jet)
	var mid: Vector2 = origin + Vector2(-length * 0.5, 0.4)
	Canvas.bezier_tube(img, origin, mid, tip, 4.6, 2.6, pal["light"], 10)
	Canvas.bezier_tube(img, origin + Vector2(0.0, -1.2), mid + Vector2(0.0, -1.4),
		tip + Vector2(0.0, -0.9), 2.0, 1.2, pal["belly"], 10)
	Canvas.bezier_tube(img, origin + Vector2(0.0, 1.8), mid + Vector2(0.0, 1.6),
		tip + Vector2(0.0, 1.2), 1.6, 1.0, pal["mid"], 10)
	for i in 4:
		var hx: int = Canvas.hash(i + 2, 17, seed_value)
		var reach: float = length + 2.0 + float(hx % 4)
		var dy: float = -4.0 + float(hx % 8) + 2.0
		Canvas.ellipse(img, origin.x - reach, origin.y + dy, 1.8, 2.1, pal["spray"])
		Canvas.ellipse(img, origin.x - reach - 0.5, origin.y + dy - 0.6, 0.8, 0.8, pal["belly"])
	for i in steam:
		var hx: int = Canvas.hash(i + 5, 41, seed_value)
		var hy: int = Canvas.hash(i + 5, 59, seed_value)
		var sx: float = origin.x - 5.0 - float(hx % 16)
		var sy: float = origin.y - 4.0 - float(hy % 8) - 2.0 * float(i)
		Canvas.ellipse(img, sx, sy, 3.2 - 0.5 * float(i), 2.6 - 0.4 * float(i), pal["belly"])
		Canvas.ellipse(img, sx + 1.5, sy + 1.0, 1.6, 1.3, pal["highlight"])
	for i in 3:
		var hx: int = Canvas.hash(i + 9, 67, seed_value)
		var px: float = origin.x - 6.0 - float(hx % 18)
		var py: float = origin.y - 6.0 + float(hx % 11)
		Canvas.polygon(img, [Vector2(px, py - 2.2), Vector2(px + 1.6, py), Vector2(px, py + 2.2),
			Vector2(px - 1.6, py)], pal["fire"])
		Canvas.polygon(img, [Vector2(px, py - 1.0), Vector2(px + 0.7, py), Vector2(px, py + 1.0),
			Vector2(px - 0.7, py)], pal["gold_hi"])


## Estouro do halo (golpe 2): aneis de vapor em volta do corpo, gotas voando.
static func _draw_burst(img: Image, cx: float, cy: float, burst: float, seed_value: int,
		pal: Dictionary) -> void:
	if burst <= 0.05:
		return
	for k in 2:
		var rr: float = (14.0 + 10.0 * burst) + 6.0 * float(k)
		Canvas.arc(img, cx, cy + 4.0, rr, rr * 0.86, 0.0, 360.0,
			pal["highlight"] if k == 0 else pal["light"], 2.4 - 0.5 * float(k))
	var inner: float = 8.0 + 10.0 * burst
	Canvas.arc(img, cx, cy + 4.0, inner, inner * 0.86, 0.0, 360.0, pal["accent"], 2.0)
	for i in 6:
		var hx: int = Canvas.hash(i + 3, 73, seed_value)
		var rad: float = deg_to_rad(18.0 + 58.0 * float(i))
		var reach: float = 18.0 + 9.0 * burst + float(hx % 4)
		var px: float = cx + cos(rad) * reach
		var py: float = cy + 4.0 + sin(rad) * reach * 0.62
		Canvas.ellipse(img, px, py, 2.4, 2.7, pal["belly"])
		Canvas.ellipse(img, px - 0.6, py - 0.7, 1.0, 1.0, pal["highlight"])


## Ondas no chao (impacto): arcos rasos que se abrem.
static func _draw_ripple(img: Image, cx: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	for k in 2:
		var rr: float = 13.0 + 8.0 * float(k) + 9.0 * amount
		Canvas.arc(img, cx, GROUND_Y, rr, rr * 0.28, 184.0, 356.0,
			pal["highlight"] if k == 0 else pal["light"], 1.8 - 0.3 * float(k))


## Baforadas de vapor subindo (derrota/entrada).
static func _draw_steam(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 4, 47, seed_value)
		var hy: int = Canvas.hash(i + 4, 83, seed_value)
		var px: float = 26.0 + float(hx % 52)
		var py: float = 34.0 + float(hy % 34) - 6.0 * float(i % 2)
		Canvas.ellipse(img, px, py, 3.4, 2.8, pal["belly"])
		Canvas.ellipse(img, px + 2.0, py - 1.4, 1.8, 1.5, pal["highlight"])
		Canvas.ellipse(img, px - 2.2, py + 1.0, 1.6, 1.3, pal["light"])


## Gotas soltas voando (golpe, impacto, entrada).
static func _draw_drops(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 6, 37, seed_value)
		var hy: int = Canvas.hash(i + 6, 57, seed_value)
		var px: float = 12.0 + float(hx % 64)
		var py: float = 18.0 + float(hy % 46)
		Canvas.polygon(img, [Vector2(px, py - 4.2), Vector2(px + 2.0, py + 0.6), Vector2(px, py + 2.4),
			Vector2(px - 2.0, py + 0.6)], pal["light"])
		Canvas.ellipse(img, px - 0.6, py - 0.4, 0.9, 0.9, pal["belly"])


## Fagulhas douradas (faiscas do halo).
static func _draw_sparks(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 8, 61, seed_value)
		var hy: int = Canvas.hash(i + 8, 97, seed_value)
		var px: float = 16.0 + float(hx % 58)
		var py: float = 16.0 + float(hy % 44)
		Canvas.polygon(img, [Vector2(px, py - 2.6), Vector2(px + 2.0, py), Vector2(px, py + 2.6),
			Vector2(px - 2.0, py)], pal["gold_hi"])
		Canvas.ellipse(img, px, py, 1.1, 1.1, pal["fire"])


# -------------------------------------------------------------------- quadro

static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("flash", "")), int(pose.get("ash", 0)))
	var img := Canvas.new_image(FRAME_SIZE)
	var lean: float = Canvas.f(pose, "lean", 0.0)
	var bob: float = Canvas.f(pose, "bob", 0.0)
	var squash: float = Canvas.f(pose, "squash", 0.0)
	var stretch: float = Canvas.f(pose, "stretch", 0.0)
	var melt: float = Canvas.f(pose, "melt", 0.0)
	var halo: float = Canvas.f(pose, "halo", 0.85)
	var halo_lift: float = Canvas.f(pose, "halo_lift", 0.0)
	var flame: float = Canvas.f(pose, "flame", 0.5)
	var fin: float = Canvas.f(pose, "fin", 0.0)
	var jet: float = Canvas.f(pose, "jet", 0.0)
	var burst: float = Canvas.f(pose, "burst", 0.0)
	var ripple: float = Canvas.f(pose, "ripple", 0.0)
	var puddle: float = Canvas.f(pose, "puddle", 0.0)
	var steam: int = int(pose.get("steam", 0))
	var drops: int = int(pose.get("drops", 0))
	var sparks: int = int(pose.get("sparks", 0))
	var eyes: String = String(pose.get("eyes", "open"))
	var mouth: String = String(pose.get("mouth", "smile"))

	# corpo da gota: o fundo encosta no chao quando `melt` chega a 1 (poca)
	var cx: float = 54.0 + lean
	var rx: float = 14.6 * (1.0 + 0.28 * squash - 0.16 * stretch + 0.62 * melt)
	var ry: float = 13.6 * (1.0 - 0.22 * squash + 0.20 * stretch - 0.80 * melt)
	var tip: float = maxf(0.0, 20.0 * (1.0 - 0.55 * squash + 0.30 * stretch - melt))
	var cy: float = HOVER_BOTTOM + 11.6 * melt - 1.07 * ry + bob

	# maos-orbe flutuantes: abrem no jato/estouro e encolhem ao derreter
	var spread: float = 0.55 + 0.9 * jet + 0.5 * burst
	var hand_r: float = 4.3 * (1.0 - 0.60 * melt)
	var far_hand := Vector2(cx + rx * 1.05 + 2.4 * spread, cy + ry * 0.55 - 1.5 * fin)
	var near_hand := Vector2(cx - rx * 1.22 - 3.0 * spread, cy + ry * 0.40 + 1.2 * fin)

	_draw_puddle(img, cx, puddle, seed_value, pal)
	_draw_ripple(img, cx, ripple, pal)
	_draw_hand(img, far_hand, hand_r, pal)
	_draw_fin(img, Vector2(cx + rx * 0.78, cy + ry * 0.10), fin, melt, pal)
	_draw_body(img, cx, cy, rx, ry, tip, ripple, flame, pal)
	_draw_face(img, cx, cy, rx, ry, eyes, mouth, pal)
	_draw_hand(img, near_hand, hand_r + 0.2, pal)
	_draw_halo(img, cx + 1.0, cy - 30.0 + halo_lift, 12.0 - 7.0 * melt, 4.6 - 2.6 * melt,
		halo, flame, seed_value, pal)
	_draw_jet(img, Vector2(cx - rx * 0.90, cy + ry * 0.32), jet, steam, seed_value, pal)
	_draw_burst(img, cx, cy, burst, seed_value, pal)
	if jet <= 0.02 and burst <= 0.02:
		_draw_steam(img, steam, seed_value, pal)
	_draw_drops(img, drops, seed_value, pal)
	_draw_sparks(img, sparks, seed_value, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img

