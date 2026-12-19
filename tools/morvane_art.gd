extends RefCounted
## Arte procedural definitiva do Morvane (96x96, 5 animacoes, 31 quadros).
##
## Fera de couro grosso (elemento Normal): corpo macico, cupula no ombro,
## placas de couro no flanco, chifres curvos grandes, crista de espinhos
## dorsais, patas em coluna com casco e cauda com clava espinhosa. Paleta 100%
## derivada de MONSTER_ART["morvane"] em tools/generate_pixel_art.gd (rampa de
## marrons + accent c85a4a nos cascos, pontas dos espinhos e garras).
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
const ART_DIR := "res://art/morvane/"
const SHEET_PATH := "res://art/morvane/morvane_sheet.png"
const FRAMES_PATH := "res://art/morvane/morvane_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"morvane"
const GROUND_Y := 84.5

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 6.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 8, "fps": 12.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 7, "fps": 9.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const KEY_FRAMES: Array[int] = [2, 2, 0, 6, 4]

# Paleta: rampa MONSTER_ART["morvane"] (outline..accent), sem literais extras.
const PAL := {
	"outline": Color("2a1c18"),
	"deep": Color("4f3a34"),
	"dark": Color("6e544a"),
	"mid": Color("937468"),
	"light": Color("b89c8c"),
	"highlight": Color("dcc6b6"),
	"belly": Color("efdfd2"),
	"eye": Color("1a1210"),
	"accent": Color("c85a4a"),
}

const POSES := [
	# idle: respira, a crista de espinhos abre e fecha, cabeca e cauda balancam
	[
		{"spines": 0.55, "tail": 0.0},
		{"breathe": 0.5, "spines": 0.70, "tail": 0.35, "tilt": -0.6},
		{"breathe": 1.0, "spines": 0.90, "tail": 0.60, "tilt": -1.0, "dust": 1},
		{"breathe": 0.6, "spines": 0.70, "tail": 0.25, "eyes": "closed"},
		{"breathe": 0.2, "spines": 0.50, "tail": -0.40, "tilt": 0.6, "dust": 1},
		{"spines": 0.45, "tail": -0.25, "tilt": 0.3},
	],
	# attack: golpe 1 = cabecada com os chifres; golpe 2 = pisada com a pata
	[
		{"crouch": 0.5, "head_x": 3.0, "tilt": 2.0, "spines": 1.0, "tail": 0.60, "hoof": 0.5, "eyes": "focus", "mouth": "grit"},
		{"crouch": 0.8, "head_x": 5.0, "tilt": 3.0, "spines": 1.0, "tail": 0.80, "eyes": "focus", "mouth": "grit", "dust": 1},
		{"lean": -3.0, "crouch": 0.2, "head_x": -3.0, "tilt": -1.5, "head_y": 2.0, "spines": 1.0, "tail": -0.60, "eyes": "focus", "mouth": "grit", "shock": 0.65, "dust": 2},
		{"lean": -2.0, "crouch": 0.1, "head_x": -2.0, "tilt": -1.0, "spines": 0.90, "tail": 0.30, "eyes": "focus", "mouth": "flat", "shock": 0.30, "dust": 1},
		{"hoof": 1.0, "tilt": -3.0, "crouch": -0.2, "spines": 1.0, "tail": 0.50, "eyes": "focus", "mouth": "grit"},
		{"hoof": 0.8, "tilt": -4.0, "crouch": -0.4, "spines": 1.0, "tail": 0.70, "eyes": "wide", "mouth": "open", "roar": 0.4},
		{"crouch": 0.7, "tilt": 1.5, "spines": 1.0, "tail": -0.50, "eyes": "focus", "mouth": "open", "stomp": 1.0, "dust": 3, "pebbles": 3},
		{"crouch": 0.35, "tilt": 0.8, "spines": 0.80, "tail": 0.20, "eyes": "open", "mouth": "smile", "stomp": 0.40, "dust": 1},
	],
	# hit: recua, crista fecha, cabeca chicoteia e o corpo assenta no chao
	[
		{"lean": 3.2, "bob": -2.0, "tilt": -3.0, "crouch": 0.30, "spines": 0.25, "tail": 0.90, "eyes": "shut", "mouth": "open", "flash": "full", "dust": 2},
		{"lean": 3.8, "bob": -1.0, "tilt": -1.5, "crouch": 0.45, "spines": 0.30, "tail": 0.50, "eyes": "shut", "mouth": "open", "flash": "half", "stomp": 0.50, "dust": 2},
		{"lean": 2.0, "crouch": 0.20, "spines": 0.55, "tail": -0.30, "eyes": "squint", "mouth": "flat", "stomp": 0.25},
		{"lean": 0.8, "spines": 0.45, "tail": -0.50, "eyes": "sad", "mouth": "flat"},
	],
	# defeat: cambaleia, as patas dobram, o corpo desce ate' o chao e escurece
	[
		{"lean": 2.0, "sink": 0.10, "tilt": 2.0, "spines": 0.30, "tail": 0.80, "eyes": "shut", "mouth": "open", "flash": "half", "dust": 2},
		{"lean": 1.0, "sink": 0.26, "tilt": 3.5, "head_y": 1.0, "spines": 0.22, "tail": 0.30, "eyes": "closed", "mouth": "flat", "ash": 0, "dust": 2},
		{"sink": 0.44, "tilt": 4.5, "head_y": 1.6, "spines": 0.16, "tail": -0.20, "eyes": "closed", "mouth": "flat", "ash": 1, "dust": 1},
		{"sink": 0.60, "tilt": 5.0, "head_y": 2.0, "spines": 0.12, "tail": -0.50, "eyes": "closed", "mouth": "flat", "ash": 1},
		{"sink": 0.76, "tilt": 5.5, "head_y": 2.2, "spines": 0.09, "tail": -0.80, "eyes": "closed", "mouth": "flat", "ash": 2, "dust": 1},
		{"sink": 0.90, "tilt": 6.0, "head_y": 2.4, "spines": 0.07, "tail": -1.0, "eyes": "closed", "mouth": "flat", "ash": 2, "pebbles": 1},
		{"sink": 1.0, "tilt": 6.4, "head_y": 2.2, "spines": 0.05, "tail": -1.0, "eyes": "closed", "mouth": "flat", "ash": 3, "dust": 2, "pebbles": 2},
	],
	# entrance: levanta de dentro da nuvem de poeira e ruge
	[
		{"sink": 0.85, "spines": 0.10, "tail": 0.0, "eyes": "closed", "mouth": "flat", "dust": 6, "ash": 1},
		{"sink": 0.60, "spines": 0.30, "tail": 0.20, "eyes": "closed", "mouth": "flat", "dust": 5},
		{"sink": 0.30, "spines": 0.55, "tail": 0.40, "eyes": "squint", "mouth": "flat", "dust": 4},
		{"sink": 0.10, "crouch": 0.20, "spines": 0.80, "tail": 0.60, "eyes": "focus", "mouth": "grit", "dust": 3},
		{"crouch": -0.2, "tilt": -3.0, "spines": 1.0, "tail": 0.80, "eyes": "focus", "mouth": "open", "roar": 1.0, "dust": 2, "pebbles": 2},
		{"spines": 0.70, "tail": 0.30, "tilt": -0.8, "eyes": "open", "mouth": "smile", "dust": 1},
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

static func _rot(v: Vector2, deg: float) -> Vector2:
	var rad: float = deg_to_rad(deg)
	return Vector2(v.x * cos(rad) - v.y * sin(rad), v.x * sin(rad) + v.y * cos(rad))


## `ash` 0..3 apaga o accent (cascos/espinhos) e escurece o couro (derrota);
## `flash` clareia a rampa no quadro de impacto.
static func _palette(flash: String, ash: int) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if ash == 1:
		pal["accent"] = PAL["light"]
		pal["belly"] = PAL["highlight"]
	elif ash == 2:
		pal["accent"] = PAL["mid"]
		pal["belly"] = PAL["highlight"]
		pal["highlight"] = PAL["light"]
		pal["light"] = PAL["mid"]
	elif ash >= 3:
		pal["accent"] = PAL["dark"]
		pal["belly"] = PAL["mid"]
		pal["highlight"] = PAL["mid"]
		pal["light"] = PAL["mid"]
		pal["mid"] = PAL["dark"]
		pal["dark"] = PAL["deep"]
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


# ------------------------------------------------------------- patas e cauda

## Pata em coluna: tubo grosso do quadril ao tornozelo (`foot`) com sombra
## traseira, faixa de luz e casco escuro com faixa accent. `far` escurece a
## pata de tras.
static func _draw_leg(img: Image, hip: Vector2, foot: Vector2, r: float, far: bool,
		pal: Dictionary) -> void:
	var fill: Color = pal["dark"] if far else pal["mid"]
	var shade: Color = pal["deep"] if far else pal["dark"]
	var knee: Vector2 = hip.lerp(foot, 0.5) + Vector2(-1.0, 0.0)
	Canvas.bezier_tube(img, hip, knee, foot, r, r * 0.94, fill, 10)
	Canvas.line(img, hip + Vector2(r * 0.55, 1.6), foot + Vector2(r * 0.55, -1.6), shade, 2.0)
	Canvas.line(img, hip + Vector2(-r * 0.50, 1.6), foot + Vector2(-r * 0.50, -2.0),
		pal["light"] if not far else pal["mid"], 1.4)
	# casco: bloco escuro, faixa accent no alto, brilho e unha
	Canvas.ellipse(img, foot.x, foot.y + 2.6, r * 1.20, 3.0, pal["deep"])
	Canvas.ellipse(img, foot.x, foot.y + 0.2, r * 1.06, 1.8, pal["accent"])
	Canvas.ellipse(img, foot.x - r * 0.42, foot.y - 0.2, r * 0.46, 1.0, pal["belly"])
	Canvas.line(img, Vector2(foot.x + r * 0.16, foot.y - 1.4), Vector2(foot.x + r * 0.16, foot.y + 5.0),
		pal["outline"], 1.0)


## Cauda grossa com clava espinhosa: curva com `tail` (-1..1) e espinhos que
## crescem com `spines`.
static func _draw_tail(img: Image, base: Vector2, tail: float, spines: float, pal: Dictionary) -> void:
	var ctrl: Vector2 = base + Vector2(7.0, -8.0 - 2.5 * tail)
	var tip: Vector2 = base + Vector2(10.0 + 3.5 * tail, -9.0 - 5.0 * tail)
	Canvas.bezier_tube(img, base, ctrl, tip, 4.4, 2.4, pal["mid"], 12)
	Canvas.bezier_tube(img, base + Vector2(0.8, 1.4), ctrl + Vector2(0.6, 1.8), tip + Vector2(0.2, 1.6),
		2.2, 1.3, pal["dark"], 12)
	# clava: bolota escura com tres espinhos accent
	var club: Vector2 = tip + Vector2(1.4, -0.6)
	Canvas.ellipse(img, club.x, club.y, 4.2, 3.8, pal["deep"])
	for i in 3:
		var rad: float = deg_to_rad(-72.0 + 56.0 * float(i))
		var dir := Vector2(cos(rad), sin(rad))
		var root: Vector2 = club + dir * 2.4
		var reach: float = 4.0 + 2.6 * spines
		var side: Vector2 = dir.orthogonal() * 1.8
		Canvas.polygon(img, [root + side, root + dir * reach, root - side], pal["accent"])
		Canvas.polygon(img, [root + side * 0.42, root + dir * reach * 0.70, root - side * 0.42], pal["light"])
	Canvas.ellipse(img, club.x - 1.0, club.y - 1.2, 2.4, 2.0, pal["mid"])
	Canvas.ellipse(img, club.x - 1.5, club.y - 1.7, 1.0, 0.9, pal["light"])


# ------------------------------------------------------------- corpo e cabeca

## Tronco macico de couro grosso: cupula no ombro, dorso escuro, barriga
## clara em faixa e duas placas de couro claras com borda escura no flanco.
static func _draw_body(img: Image, cx: float, cy: float, rx: float, ry: float, breathe: float,
		pal: Dictionary) -> void:
	var white := Color(1, 1, 1, 1)
	var clip := Canvas.new_image(FRAME_SIZE)
	Canvas.ellipse(clip, cx, cy, rx, ry, white)
	Canvas.ellipse(clip, cx - rx * 0.28, cy - ry * 0.40, rx * 0.64, ry * 0.66, white)
	Canvas.paint_in(img, clip, pal["mid"])
	# sombra da garupa e do ventre
	Canvas.ellipse_in(img, clip, cx + rx * 0.82, cy + ry * 0.06, rx * 0.26, ry * 0.80, pal["dark"])
	# barriga clara: faixa larga acompanhando a base do tronco
	Canvas.ellipse_in(img, clip, cx - rx * 0.06, cy + ry * 0.76, rx * 0.86, ry * 0.34 + breathe * 0.4,
		pal["light"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.12, cy + ry * 0.94, rx * 0.64, ry * 0.22 + breathe * 0.4,
		pal["highlight"])
	# dorso escuro com crista mais escura no alto
	Canvas.ellipse_in(img, clip, cx + rx * 0.02, cy - ry * 0.68, rx * 0.96, ry * 0.42, pal["dark"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.10, cy - ry * 0.94, rx * 0.66, ry * 0.22, pal["deep"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.42, cy - ry * 0.44, rx * 0.30, ry * 0.22, pal["light"])
	# placas de couro no flanco: escudo claro com borda escura e brilho
	for i in 2:
		var px: float = cx + rx * (-0.16 + 0.48 * float(i))
		var py: float = cy + ry * (0.20 + 0.10 * float(i))
		var prx: float = rx * 0.25
		var pry: float = ry * 0.30
		Canvas.ellipse_in(img, clip, px, py + 1.5, prx, pry, pal["dark"])
		Canvas.ellipse_in(img, clip, px, py, prx, pry, pal["light"])
		Canvas.ellipse_in(img, clip, px - prx * 0.28, py - pry * 0.34, prx * 0.46, pry * 0.40,
			pal["highlight"])


## Crista de espinhos dorsais: cinco placas triangulares ao longo do dorso que
## abrem com `spines` 0..1 (0.1 = deitadas, 1 = ericadas).
static func _draw_spines(img: Image, cx: float, cy: float, rx: float, ry: float, spines: float,
		pal: Dictionary) -> void:
	for i in 5:
		var t: float = float(i) / 4.0
		var px: float = cx + rx * (-0.12 + 0.94 * t)
		var base_y: float = cy - ry * (0.88 - 0.22 * t * t)
		var h: float = (5.2 + 4.6 * float(i % 2)) * (0.40 + 0.64 * spines) * (1.0 - 0.28 * t)
		var w: float = 4.4 - 0.5 * t
		var lean_x: float = 1.6 + 2.6 * t
		Canvas.polygon(img, [Vector2(px - w, base_y + 1.8), Vector2(px + lean_x, base_y - h),
			Vector2(px + w, base_y + 1.2)], pal["dark"])
		Canvas.polygon(img, [Vector2(px - w * 0.54, base_y + 0.4), Vector2(px + lean_x * 0.70, base_y - h * 0.74),
			Vector2(px + w * 0.50, base_y - 0.2)], pal["light"])
		Canvas.polygon(img, [Vector2(px + lean_x - 1.5, base_y - h + 2.6), Vector2(px + lean_x, base_y - h),
			Vector2(px + lean_x + 1.5, base_y - h + 2.8)], pal["accent"])


## Cabeca larga com focinho em cunha, testa escura, queixo escuro e narina.
static func _draw_head(img: Image, hx: float, hy: float, pal: Dictionary) -> void:
	var white := Color(1, 1, 1, 1)
	var clip := Canvas.new_image(FRAME_SIZE)
	Canvas.ellipse(clip, hx, hy, 12.6, 11.4, white)
	Canvas.ellipse(clip, hx - 8.4, hy + 4.4, 7.8, 6.2, white)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.ellipse_in(img, clip, hx + 1.0, hy - 6.4, 11.4, 5.4, pal["dark"])
	Canvas.ellipse_in(img, clip, hx - 1.0, hy - 8.6, 7.6, 2.8, pal["deep"])
	Canvas.ellipse_in(img, clip, hx - 9.0, hy + 3.0, 7.2, 4.6, pal["light"])
	Canvas.ellipse_in(img, clip, hx - 8.6, hy + 7.0, 6.2, 2.6, pal["dark"])
	Canvas.ellipse_in(img, clip, hx - 1.4, hy - 5.0, 5.6, 2.6, pal["light"])
	Canvas.ellipse(img, hx - 13.6, hy + 2.6, 2.0, 1.6, pal["outline"])
	Canvas.ellipse(img, hx - 14.2, hy + 2.0, 0.8, 0.7, pal["highlight"])


## Par de chifres: um grande curvado para cima e para frente (com anel e ponta
## accent) e um menor atras. `glint` 0..1 acende a estrela na ponta do maior.
static func _draw_horns(img: Image, hx: float, hy: float, glint: float, pal: Dictionary) -> void:
	var far0 := Vector2(hx + 6.4, hy - 8.0)
	var far1 := Vector2(hx + 9.4, hy - 14.6)
	var far2 := Vector2(hx + 4.0, hy - 18.2)
	Canvas.bezier_tube(img, far0, far1, far2, 3.2, 0.9, pal["dark"], 10)
	Canvas.polygon(img, [Vector2(far2.x - 1.6, far2.y + 2.4), Vector2(far2.x - 0.6, far2.y - 2.2),
		Vector2(far2.x + 2.0, far2.y + 1.8)], pal["accent"])
	var near0 := Vector2(hx - 1.8, hy - 8.6)
	var near1 := Vector2(hx + 2.4, hy - 19.0)
	var near2 := Vector2(hx - 8.8, hy - 21.6)
	Canvas.bezier_tube(img, near0, near1, near2, 4.4, 1.1, pal["light"], 12)
	Canvas.bezier_tube(img, near0 + Vector2(-0.6, -0.8), near1 + Vector2(-0.8, -0.8),
		near2 + Vector2(0.6, 0.8), 1.7, 0.6, pal["highlight"], 12)
	Canvas.ellipse(img, near0.x - 0.2, near0.y + 1.2, 4.6, 1.7, pal["accent"])
	Canvas.polygon(img, [Vector2(near2.x - 2.6, near2.y - 1.0), Vector2(near2.x - 0.6, near2.y - 2.4),
		Vector2(near2.x + 1.6, near2.y - 0.2)], pal["accent"])
	if glint > 0.05:
		var gs: float = 2.6 + 2.6 * glint
		var gx: float = near2.x - 1.6
		var gy: float = near2.y - 2.2
		Canvas.polygon(img, [Vector2(gx, gy - gs), Vector2(gx + gs * 0.42, gy), Vector2(gx, gy + gs),
			Vector2(gx - gs * 0.42, gy)], pal["belly"])
		Canvas.polygon(img, [Vector2(gx - gs, gy), Vector2(gx, gy - gs * 0.42), Vector2(gx + gs, gy),
			Vector2(gx, gy + gs * 0.42)], pal["highlight"])


## Sobrancelha pesada, olho (`eyes`), boca (`mouth`) no focinho e as duas presas
## inferiores claras.
static func _draw_face(img: Image, hx: float, hy: float, eyes: String, mouth: String,
		pal: Dictionary) -> void:
	Canvas.polygon(img, [Vector2(hx - 11.4, hy - 4.4), Vector2(hx + 1.6, hy - 7.0),
		Vector2(hx + 2.4, hy - 3.0), Vector2(hx - 10.2, hy - 2.2)], pal["dark"])
	var ex: float = hx - 5.0
	var ey: float = hy - 0.2
	var r: float = 3.4
	var rim: Color = pal["eye"]
	match eyes:
		"closed":
			Canvas.arc(img, ex, ey + 0.8, r, r * 0.8, 20.0, 160.0, rim, 1.8)
		"happy":
			Canvas.arc(img, ex, ey + 1.0, r + 0.4, r * 0.9, 20.0, 160.0, rim, 2.0)
		"shut":
			Canvas.line(img, Vector2(ex - r * 0.8, ey - r * 0.8), Vector2(ex + r * 0.8, ey + r * 0.8), rim, 2.0)
			Canvas.line(img, Vector2(ex - r * 0.8, ey + r * 0.8), Vector2(ex + r * 0.8, ey - r * 0.8), rim, 2.0)
		"squint":
			Canvas.line(img, Vector2(ex - r, ey), Vector2(ex + r, ey), rim, 2.0)
			Canvas.ellipse(img, ex, ey + 0.8, 1.6, 1.1, rim)
		"wide":
			Canvas.ellipse(img, ex, ey, r + 0.7, r + 0.8, rim)
			Canvas.ellipse(img, ex - 1.2, ey - 1.4, 1.6, 1.7, pal["belly"])
			Canvas.ellipse(img, ex + 1.0, ey + 1.0, 0.9, 0.8, pal["accent"])
		"sad":
			Canvas.ellipse(img, ex, ey, r, r + 0.2, rim)
			Canvas.ellipse(img, ex - 1.0, ey - 1.1, 1.2, 1.2, pal["belly"])
			Canvas.line(img, Vector2(ex - r - 0.4, ey - r - 1.6), Vector2(ex + r * 0.4, ey - r - 0.2),
				pal["deep"], 2.0)
		"focus":
			Canvas.ellipse(img, ex, ey, r - 0.4, r - 0.2, rim)
			Canvas.ellipse(img, ex - 1.0, ey - 1.0, 1.1, 1.1, pal["belly"])
			Canvas.line(img, Vector2(ex - r - 0.8, ey - r - 1.8), Vector2(ex + r, ey - r - 0.2),
				pal["deep"], 2.2)
		_:
			Canvas.ellipse(img, ex, ey, r, r + 0.2, rim)
			Canvas.ellipse(img, ex - 1.0, ey - 1.3, 1.3, 1.3, pal["belly"])
			Canvas.ellipse(img, ex + 0.9, ey + 1.1, 0.8, 0.8, pal["accent"])
	var mx: float = hx - 11.0
	var my: float = hy + 6.4
	match mouth:
		"open":
			Canvas.polygon(img, [Vector2(mx + 5.6, my - 2.0), Vector2(mx - 3.8, my + 0.2),
				Vector2(mx + 2.6, my + 3.8)], rim)
			Canvas.ellipse(img, mx + 0.8, my + 1.8, 2.2, 1.4, pal["accent"])
		"flat":
			Canvas.line(img, Vector2(mx + 5.4, my - 0.2), Vector2(mx - 3.6, my + 0.4), rim, 1.8)
		"grit":
			Canvas.line(img, Vector2(mx + 5.4, my - 0.2), Vector2(mx - 3.6, my + 0.4), rim, 2.3)
			for i in 2:
				Canvas.line(img, Vector2(mx + 2.0 - 3.2 * float(i), my + 0.1), Vector2(mx + 2.0 - 3.2 * float(i), my + 1.8),
					pal["belly"], 1.1)
		_:
			Canvas.arc(img, mx + 0.6, my - 1.0, 4.2, 2.4, 20.0, 160.0, rim, 1.7)
	# presas inferiores (claras, apontando para cima)
	Canvas.polygon(img, [Vector2(mx - 2.6, my + 1.6), Vector2(mx - 1.0, my - 1.8),
		Vector2(mx + 0.4, my + 1.4)], pal["highlight"])
	Canvas.polygon(img, [Vector2(mx - 6.6, my + 1.2), Vector2(mx - 5.4, my - 1.6),
		Vector2(mx - 4.0, my + 1.0)], pal["highlight"])


# ------------------------------------------------------------------- efeitos

## Onda do impacto dos chifres: arcos abrindo para a esquerda, lascas radiais
## e poeira levantada.
static func _draw_shock(img: Image, origin: Vector2, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	for k in 2:
		var rr: float = (4.5 + 6.0 * float(k)) * (0.60 + 0.60 * amount)
		Canvas.arc(img, origin.x, origin.y, rr, rr * 0.94, 104.0, 256.0,
			pal["belly"] if k == 0 else pal["highlight"], 2.4 - 0.5 * float(k))
	for i in 4:
		var rad: float = deg_to_rad(136.0 + 30.0 * float(i))
		var dir := Vector2(cos(rad), sin(rad))
		var r0: float = 6.0 + 5.0 * amount
		Canvas.line(img, origin + dir * r0, origin + dir * (r0 + 3.0 + 2.4 * amount), pal["highlight"], 1.8)
	for i in 3:
		var hx: int = Canvas.hash(i + 2, 29, seed_value)
		var hy: int = Canvas.hash(i + 2, 53, seed_value)
		var px: float = origin.x - 4.0 - float(hx % 9)
		var py: float = origin.y + 6.0 + float(hy % 8)
		Canvas.ellipse(img, px, py, 3.0, 2.4, pal["belly"])
		Canvas.ellipse(img, px + 1.4, py + 0.8, 1.6, 1.2, pal["highlight"])


## Rugido: dois arcos claros saindo da boca para a esquerda.
static func _draw_roar(img: Image, origin: Vector2, roar: float, pal: Dictionary) -> void:
	if roar <= 0.05:
		return
	for k in 2:
		var rr: float = 5.0 + 4.0 * float(k) + 3.0 * roar
		Canvas.arc(img, origin.x, origin.y, rr, rr * 0.88, 124.0, 236.0,
			pal["belly"] if k == 0 else pal["highlight"], 2.2 - 0.4 * float(k))


## Anel e rachaduras da pisada no chao mais a poeira levantada.
static func _draw_stomp(img: Image, cx: float, ground: float, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var rx: float = 9.0 + 11.0 * amount
	Canvas.arc(img, cx, ground + 0.2, rx, rx * 0.18, 0.0, 360.0, pal["light"], 2.2)
	Canvas.arc(img, cx, ground + 0.2, rx * 0.62, rx * 0.12, 0.0, 360.0, pal["highlight"], 1.8)
	for i in 5:
		var rad: float = deg_to_rad(10.0 + 40.0 * float(i))
		var dir := Vector2(cos(rad), sin(rad) * 0.26)
		var base := Vector2(cx, ground + 0.2)
		Canvas.line(img, base + dir * (rx * 0.32), base + dir * (rx * 0.92), pal["outline"], 1.6)
	for i in 4:
		var hx: int = Canvas.hash(i + 3, 31, seed_value)
		var px: float = cx - 15.0 + float(hx % 30)
		var py: float = ground - 4.0 - float(hx % 5) * 1.4
		Canvas.ellipse(img, px, py, 3.2, 2.4, pal["belly"])
		Canvas.ellipse(img, px - 1.2, py - 1.0, 1.7, 1.3, pal["highlight"])


## Nuvenzinhas de poeira junto ao chao (`count` bolotas claras com topo branco).
## As bolotas ficam em tres faixas (frente do peito, traseira da garupa e base
## do ventre) para nao sujarem o couro com manchas claras.
static func _draw_dust(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 4, 43, seed_value)
		var hy: int = Canvas.hash(i + 4, 71, seed_value)
		var px: float = 0.0
		var py: float = 0.0
		var w: float = 3.6
		var h: float = 2.8
		var band: int = (hx >> 4) % 3
		match band:
			0:
				px = 9.0 + float(hx % 20)
				py = 74.0 + float(hy % 10)
			1:
				px = 78.0 + float(hx % 12)
				py = 72.0 + float(hy % 12)
			_:
				px = 30.0 + float(hx % 44)
				py = 84.0 + float(hy % 3)
				w = 3.0
				h = 2.2
		var top: Color = pal["highlight"] if band == 2 else pal["belly"]
		var body: Color = pal["belly"] if band == 2 else pal["highlight"]
		Canvas.ellipse(img, px, py, w, h, top)
		Canvas.ellipse(img, px + w * 0.5, py - h * 0.5, w * 0.55, h * 0.55, body)
		Canvas.ellipse(img, px - w * 0.55, py + h * 0.32, w * 0.47, h * 0.46, pal["light"])


## Pedrinhas arremessadas pelo impacto (`count` lascas escuras com facetas).
static func _draw_pebbles(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 5, 61, seed_value)
		var hy: int = Canvas.hash(i + 5, 83, seed_value)
		var px: float = 16.0 + float(hx % 60)
		var py: float = 52.0 + float(hy % 26)
		var s: float = 2.4 + float(hx % 2) * 0.8
		Canvas.polygon(img, [Vector2(px - s, py), Vector2(px - s * 0.4, py - s),
			Vector2(px + s, py - s * 0.5), Vector2(px + s * 0.6, py + s * 0.8)], pal["dark"])
		Canvas.ellipse(img, px - s * 0.2, py - s * 0.4, s * 0.36, s * 0.30, pal["light"])


# ------------------------------------------------------------------ composicao

## Monta o quadro a partir de uma pose: patas, cauda, tronco, crista, cabeca,
## rosto e efeitos, e fecha com o contorno externo da paleta.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("flash", "")), int(pose.get("ash", 0)))
	var img := Canvas.new_image(FRAME_SIZE)
	var lean: float = Canvas.f(pose, "lean", 0.0)
	var bob: float = Canvas.f(pose, "bob", 0.0)
	var sink: float = Canvas.f(pose, "sink", 0.0)
	var crouch: float = Canvas.f(pose, "crouch", 0.0)
	var breathe: float = Canvas.f(pose, "breathe", 0.0)
	var tilt: float = Canvas.f(pose, "tilt", 0.0)
	var head_x: float = Canvas.f(pose, "head_x", 0.0)
	var head_y: float = Canvas.f(pose, "head_y", 0.0)
	var spines: float = Canvas.f(pose, "spines", 0.60)
	var tail: float = Canvas.f(pose, "tail", 0.0)
	var hoof: float = Canvas.f(pose, "hoof", 0.0)
	var shock: float = Canvas.f(pose, "shock", 0.0)
	var stomp: float = Canvas.f(pose, "stomp", 0.0)
	var roar: float = Canvas.f(pose, "roar", 0.0)
	var glint: float = Canvas.f(pose, "glint", 0.0)
	var dust: int = int(pose.get("dust", 0))
	var pebbles: int = int(pose.get("pebbles", 0))
	var eyes: String = String(pose.get("eyes", "open"))
	var mouth: String = String(pose.get("mouth", "smile"))

	var ground: float = GROUND_Y
	var foot_near: float = ground - 1.3
	var foot_far: float = ground - 2.3
	var bx: float = 55.0 + lean
	var rx: float = 21.5 - 0.5 * sink
	var ry: float = 17.6 - crouch * 1.4 + 0.6 * breathe - 2.4 * sink
	var by: float = 57.5 + bob + sink * 11.0 + crouch * 2.8
	var hx: float = bx - 23.0 + head_x + crouch * 1.8
	var hy: float = by - 7.0 + tilt + sink * 3.0 + head_y
	var splay: float = 2.2 * sink + 1.2 * crouch

	# patas de tras (mais escuras, um pixel acima do chao)
	_draw_leg(img, Vector2(bx - 3.0, by + ry * 0.45), Vector2(bx - 1.4 - splay * 0.4, foot_far),
		4.2, true, pal)
	_draw_leg(img, Vector2(bx + 12.5, by + ry * 0.45), Vector2(bx + 14.2 + splay * 0.4, foot_far),
		4.2, true, pal)
	# cauda atras do tronco
	_draw_tail(img, Vector2(bx + 14.0, by - 2.0), tail, spines, pal)
	# tronco e crista dorsal
	_draw_body(img, bx, by, rx, ry, breathe, pal)
	_draw_spines(img, bx, by, rx, ry, spines, pal)
	# patas da frente (a dianteira levanta com `hoof`)
	_draw_leg(img, Vector2(bx - 10.0, by + ry * 0.52),
		Vector2(bx - 9.0 - splay - 2.0 * hoof, foot_near - 13.0 * hoof), 4.6, false, pal)
	_draw_leg(img, Vector2(bx + 17.0, by + ry * 0.50), Vector2(bx + 18.0 + splay, foot_near),
		4.6, false, pal)
	# cabeca, chifres e rosto
	_draw_head(img, hx, hy, pal)
	_draw_horns(img, hx, hy, glint, pal)
	_draw_face(img, hx, hy, eyes, mouth, pal)
	# efeitos
	if roar > 0.05:
		_draw_roar(img, Vector2(hx - 10.0, hy + 6.4), roar, pal)
	if shock > 0.05:
		_draw_shock(img, Vector2(hx - 10.0, hy - 6.0), shock, seed_value, pal)
	if stomp > 0.05:
		_draw_stomp(img, bx - 9.0, ground, stomp, seed_value, pal)
	if pebbles > 0:
		_draw_pebbles(img, pebbles, seed_value, pal)
	if dust > 0:
		_draw_dust(img, dust, seed_value, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img
