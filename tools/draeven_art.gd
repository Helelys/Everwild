extends RefCounted
## Arte procedural definitiva do Draeven (96x96, 5 animacoes, 31 quadros).
##
## Macaco-aranha robô ninja de aço escuro: tronco curvo com placa no dorso,
## capuz de aço com visor de brasa e pontas varridas para trás, mandíbula de
## placa, fornalha redonda no peito (aro, grelha e brasa que pulsa), cachecol
## de fumaça que sai da nuca, dois braços longos com garras de três dedos,
## duas pernas de aranha nas costas (hasteas finas com gancho incandescente) e
## pernas curtas digitígradas com pés de garra.
##
## Ataque = golpe preciso e rápido: o braço puxa para trás, corta em arco
## descendente com rastro quente e faíscas, emenda uma varredura ascendente e
## volta à guarda. Derrota = ajoelha, a fornalha apaga (brasa -> cinza), o
## fumo rareia, as pernas de aranha caem e o visor se apaga. Entrada = cai do
## alto com as pernas de aranha abertas, aterrissa com anel de poeira e
## faíscas e se recompõe.
##
## Paleta 100% derivada de MONSTER_ART["draeven"] em tools/generate_pixel_art.gd
## (outline, eye, accent e a rampa de fogo: brasa, chama, miolo) + âncoras de
## aço e fumaça de scripts/art/palette.gd (ROCK_OUTLINE, ROCK_DARK, ROCK_MID,
## ROCK_LIGHT, WET_GLINT, PEBBLE, PEBBLE_TILE_LIGHT, ELEM_NORMAL, PETAL_WHITE,
## UI_SLOT_BEVEL_DARK); nenhum hex novo.
##
## Nota de conceito: o desenho segue o pedido do Lote 4 (robô ninja de aço
## escuro), e não a ficha de `assets/monsters/draeven.tres` ("Serpente alada de
## escamas rubras", Fogo + Grama) — a divergência está registrada em
## docs/art_v2/README.md, na seção do Lote 4.
##
## Contrato (o mesmo de tools/ravok_art.gd e tools/myrthalis_art.gd):
## - `const ANIMATIONS: Array[Dictionary]` com "name", "row", "frames", "fps", "loop"
## - `static func anim_index(anim_name) -> int`
## - `static func frame_count(index) -> int`
## - `static func frame(index, frame_index) -> Image`
## - determinismo total: Image + Canvas.set_pixel, sem RNG, sem antialias

const Canvas := preload("res://tools/creature_canvas.gd")

const FRAME_SIZE := 96
const SHEET_COLUMNS := 8
const SHEET_ROWS := 5
const ART_DIR := "res://art/draeven/"
const SHEET_PATH := "res://art/draeven/draeven_sheet.png"
const FRAMES_PATH := "res://art/draeven/draeven_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"draeven"
const GROUND_Y := 84.5

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 6.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 8, "fps": 12.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 7, "fps": 9.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const KEY_FRAMES: Array[int] = [2, 3, 0, 6, 4]

# Paleta: rampa de fogo de MONSTER_ART["draeven"] (fornalha, visor, faíscas),
# aço e fumaça das âncoras de scripts/art/palette.gd.
const PAL := {
	"outline": Color("2b1010"),
	"void": Color("17100b"),
	"eye": Color("1f1010"),
	"steel_deep": Color("34383d"),
	"steel_dark": Color("6d737b"),
	"steel_mid": Color("8d939b"),
	"steel_light": Color("b0b6bd"),
	"steel_hi": Color("a9c7d6"),
	"smoke_dark": Color("9a948c"),
	"smoke_mid": Color("b9b4ab"),
	"smoke_light": Color("d9cbb0"),
	"smoke_hi": Color("f5f2e6"),
	"fire_deep": Color("6e1e22"),
	"fire_dark": Color("9c2e30"),
	"fire_mid": Color("c84a3e"),
	"fire_light": Color("e8735a"),
	"fire_hi": Color("ffae80"),
	"fire_core": Color("ffdcc0"),
	"fire_gold": Color("ffd166"),
	"belly": Color("ffdcc0"),
}


const POSES := [
	# idle: respira, a brasa pulsa, o cachecol balanca, as pernas de aranha mexem
	[
		{},
		{"breathe": 0.8, "glow": 1.0, "wave": 0.5, "scarf_len": 21.0, "sp_up": 0.06, "embers": 1},
		{"breathe": 1.1, "glow": 1.15, "wave": 0.9, "scarf_len": 22.0, "tilt": -1.6, "spread": 0.42, "sp_up": 0.12, "tip_glow": 0.25, "embers": 2, "eyes": "focus"},
		{"breathe": 0.7, "glow": 0.95, "wave": 0.4, "scarf_len": 21.0, "tilt": -0.6, "spread": 0.38, "sp_up": 0.05, "embers": 1},
		{"breathe": 0.45, "glow": 0.82, "wave": -0.3, "scarf_len": 19.6, "spread": 0.33, "sp_up": -0.03, "jaw": 0.1},
		{"breathe": 0.25, "glow": 0.72, "wave": -0.6, "scarf_len": 19.0, "spread": 0.3, "jaw": 0.15, "eyes": "closed"},
	],
	# attack: puxa o braco, corta em arco descendente, varre para cima e volta
	[
		{"crouch": 0.3, "lean": 1.4, "tilt": 3.0, "hand_dx": 5.0, "hand_dy": -9.0, "claw": 0.6, "glow": 1.1, "spread": 0.6, "sp_up": 0.4, "tip_glow": 0.5, "eyes": "focus", "jaw": 0.2, "wave": -0.6, "scarf_len": 18.0},
		{"crouch": 0.55, "lean": 3.0, "tilt": 6.0, "hand_dx": 10.0, "hand_dy": -15.0, "claw": 0.85, "glow": 1.3, "spread": 0.8, "sp_up": 0.75, "tip_glow": 0.8, "eyes": "focus", "jaw": 0.35, "wave": -1.0, "scarf_len": 16.0},
		{"crouch": 0.35, "lean": -1.0, "tilt": -4.0, "hand_dx": -5.0, "hand_dy": -8.0, "claw": 0.5, "glow": 1.2, "spread": 0.7, "sp_up": 0.5, "tip_glow": 0.6, "slash": 0.55, "trail_from": -84.0, "trail_to": -52.0, "eyes": "focus", "jaw": 0.3, "sparks": 2, "wave": -0.4, "scarf_len": 19.0},
		{"crouch": 0.3, "lean": -3.0, "tilt": -8.0, "squash": 0.2, "hand_dx": -17.0, "hand_dy": 4.0, "claw": 0.9, "glow": 1.35, "spread": 0.6, "sp_up": 0.35, "tip_glow": 0.5, "slash": 1.0, "trail_from": -62.0, "trail_to": -184.0, "eyes": "focus", "jaw": 0.45, "sparks": 4, "ring": 0.7, "wave": 0.2, "scarf_len": 23.0},
		{"lean": -2.4, "tilt": -6.0, "squash": 0.25, "crouch": 0.2, "hand_dx": -18.0, "hand_dy": 9.0, "claw": 0.75, "glow": 1.2, "slash": 0.8, "trail_from": -150.0, "trail_to": -190.0, "eyes": "open", "jaw": 0.3, "sparks": 4, "ring": 1.0, "embers": 2, "wave": 0.5, "scarf_len": 24.0},
		{"lean": 1.0, "tilt": 2.0, "crouch": 0.4, "hand_dx": -15.0, "hand_dy": -3.0, "claw": 0.55, "glow": 1.1, "slash": 0.6, "trail_from": -172.0, "trail_to": -104.0, "eyes": "focus", "jaw": 0.25, "sparks": 2, "ring": 0.45, "wave": 0.1, "scarf_len": 21.0},
		{"lean": -2.0, "tilt": -6.0, "stretch": 0.15, "hand_dx": -13.0, "hand_dy": -13.0, "claw": 0.6, "glow": 1.25, "spread": 0.7, "sp_up": 0.6, "tip_glow": 0.6, "slash": 0.95, "trail_from": -112.0, "trail_to": -46.0, "eyes": "focus", "jaw": 0.4, "sparks": 3, "ring": 0.6, "wave": -0.3, "scarf_len": 20.0},
		{"lean": 0.4, "crouch": 0.2, "hand_dx": -4.0, "hand_dy": 7.0, "glow": 1.0, "slash": 0.25, "trail_from": -92.0, "trail_to": -64.0, "eyes": "open", "jaw": 0.15, "sparks": 1, "embers": 1, "wave": 0.25},
	],
	# hit: recua, o visor falha, o cachecol chicoteia, faiscas voam
	[
		{"lean": 3.5, "lift": 1.2, "tilt": 8.0, "crouch": 0.25, "squash": 0.15, "eyes": "shut", "jaw": 0.45, "flash": "full", "sparks": 3, "spread": 0.75, "sp_up": 0.5, "glow": 1.2, "hand_dx": -4.0, "hand_dy": 8.0, "wave": 1.0, "scarf_len": 22.0},
		{"lean": 4.2, "lift": 0.6, "tilt": 6.0, "crouch": 0.3, "eyes": "squint", "jaw": 0.3, "flash": "half", "sparks": 2, "spread": 0.65, "sp_up": 0.3, "glow": 1.05, "wave": 0.8, "embers": 1, "scarf_len": 21.0},
		{"lean": 2.4, "tilt": 2.0, "crouch": 0.2, "eyes": "dim", "jaw": 0.15, "glow": 0.8, "sparks": 1, "spread": 0.45, "sp_up": 0.1, "wave": 0.4},
		{"lean": 0.8, "tilt": -1.0, "eyes": "open", "glow": 0.75, "spread": 0.38, "wave": 0.1, "embers": 1},
	],
	# defeat: ajoelha, a fornalha apaga, o fumo rareia, as pernas de aranha caem
	[
		{"lean": 2.5, "lift": 0.8, "tilt": 8.0, "crouch": 0.3, "eyes": "shut", "jaw": 0.5, "flash": "half", "glow": 0.9, "sparks": 3, "spread": 0.6, "sp_up": 0.4, "wave": 0.9, "hand_dx": -4.0, "hand_dy": 14.0, "scarf_len": 21.0},
		{"lean": 2.0, "lift": 0.2, "tilt": 6.0, "crouch": 0.55, "eyes": "dim", "jaw": 0.35, "glow": 0.65, "sparks": 2, "spread": 0.55, "sp_droop": 0.25, "wave": 0.7, "hand_dx": -5.0, "hand_dy": 15.0},
		{"lean": 1.2, "tilt": 5.0, "crouch": 0.8, "eyes": "dim", "jaw": 0.25, "glow": 0.45, "sparks": 1, "spread": 0.5, "sp_droop": 0.5, "ash": 0.3, "wave": 0.5, "hand_dx": -6.0, "hand_dy": 16.0},
		{"lean": 0.8, "tilt": 4.5, "crouch": 1.0, "eyes": "dim", "jaw": 0.2, "glow": 0.3, "spread": 0.45, "sp_droop": 0.7, "ash": 0.6, "smoke": 0.7, "wave": 0.3, "embers": 1},
		{"lean": 0.6, "tilt": 4.2, "crouch": 1.15, "eyes": "closed", "jaw": 0.15, "glow": 0.16, "spread": 0.4, "sp_droop": 0.85, "ash": 0.85, "smoke": 0.45, "scarf_len": 16.0, "hand_dx": -8.0, "hand_dy": 17.0, "head_y": 1.2},
		{"lean": 0.5, "tilt": 4.0, "crouch": 1.25, "eyes": "closed", "jaw": 0.1, "glow": 0.06, "spread": 0.38, "sp_droop": 0.95, "ash": 1.0, "smoke": 0.3, "scarf_len": 14.0, "head_y": 1.8, "embers": 1},
		{"lean": 0.4, "tilt": 4.0, "crouch": 1.3, "breathe": 0.1, "eyes": "off", "jaw": 0.1, "glow": 0.0, "spread": 0.36, "sp_droop": 1.0, "ash": 1.0, "smoke": 0.22, "scarf_len": 13.0, "head_y": 2.2, "head_x": -0.8},
	],
	# entrance: cai do alto, aterrissa com anel de poeira e faiscas, se recompoe
	[
		{"lift": 8.0, "crouch": 0.5, "stretch": 0.15, "tilt": -4.0, "eyes": "wide", "jaw": 0.4, "glow": 1.2, "spread": 1.0, "sp_up": 0.9, "tip_glow": 0.7, "wave": -1.2, "scarf_len": 22.0, "hand_dx": -6.0, "hand_dy": -4.0, "claw": 0.5},
		{"lift": 4.5, "crouch": 0.45, "stretch": 0.1, "tilt": -3.0, "eyes": "wide", "jaw": 0.35, "glow": 1.15, "spread": 0.95, "sp_up": 0.75, "tip_glow": 0.5, "wave": -0.8, "scarf_len": 21.0, "hand_dx": -6.0, "hand_dy": -2.0, "claw": 0.45},
		{"lift": 1.6, "crouch": 0.6, "stretch": 0.05, "tilt": -2.0, "eyes": "focus", "jaw": 0.3, "glow": 1.1, "spread": 0.9, "sp_up": 0.5, "tip_glow": 0.3, "wave": -0.4, "scarf_len": 20.0, "hand_dx": -8.0, "hand_dy": 4.0, "claw": 0.55},
		{"lift": 0.2, "crouch": 1.25, "squash": 0.35, "tilt": 3.0, "eyes": "shut", "jaw": 0.45, "flash": "half", "glow": 1.05, "spread": 1.0, "sp_up": 0.15, "ring": 1.0, "sparks": 3, "wave": 0.2, "hand_dx": -14.0, "hand_dy": 15.0, "claw": 0.7},
		{"crouch": 0.5, "stretch": 0.12, "tilt": -2.0, "eyes": "focus", "glow": 1.0, "spread": 0.6, "sp_up": 0.3, "ring": 0.45, "sparks": 2, "embers": 1, "wave": 0.4, "hand_dx": -10.0, "hand_dy": 12.0},
		{"crouch": 0.15, "eyes": "open", "glow": 0.95, "spread": 0.4, "sp_up": 0.1, "ring": 0.15, "wave": 0.15, "hand_dx": -9.0, "hand_dy": 12.0, "scarf_len": 20.5},
	],
]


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


# --------------------------------------------------------------------- paleta

static func _palette(flash: String) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if flash == "half":
		pal["steel_deep"] = PAL["steel_dark"]
		pal["steel_dark"] = PAL["steel_mid"]
		pal["steel_mid"] = PAL["steel_light"]
		pal["steel_light"] = PAL["steel_hi"]
		pal["smoke_dark"] = PAL["smoke_mid"]
		pal["smoke_mid"] = PAL["smoke_light"]
		pal["smoke_light"] = PAL["smoke_hi"]
	elif flash == "full":
		pal["outline"] = PAL["belly"]
		pal["steel_deep"] = PAL["steel_mid"]
		pal["steel_dark"] = PAL["steel_light"]
		pal["steel_mid"] = PAL["steel_hi"]
		pal["steel_light"] = PAL["smoke_hi"]
		pal["steel_hi"] = PAL["smoke_hi"]
		pal["smoke_dark"] = PAL["smoke_light"]
		pal["smoke_mid"] = PAL["smoke_hi"]
		pal["smoke_light"] = PAL["smoke_hi"]
		pal["fire_deep"] = PAL["fire_mid"]
		pal["fire_dark"] = PAL["fire_light"]
		pal["fire_mid"] = PAL["fire_hi"]
		pal["fire_light"] = PAL["fire_core"]
		pal["fire_hi"] = PAL["belly"]
	return pal


# ------------------------------------------------------------------ primitivas

## Segmento afunilado (bezier reto) com raios ra -> rb.
static func _seg(img: Image, a: Vector2, b: Vector2, ra: float, rb: float, color: Color) -> void:
	Canvas.bezier_tube(img, a, a.lerp(b, 0.5), b, ra, rb, color, 10)


## Haste mecanica de dois segmentos: base escura, luz por cima, juntas
## esfericas com parafuso. `far` = membro de tras (mais escuro).
static func _limb(img: Image, a: Vector2, joint: Vector2, tip: Vector2, r0: float, r1: float,
		r2: float, far: bool, pal: Dictionary) -> void:
	var base: Color = pal["steel_deep"]
	var mid: Color = pal["steel_dark"] if far else pal["steel_mid"]
	var hi: Color = pal["steel_mid"] if far else pal["steel_light"]
	_seg(img, a, joint, r0, r1, base)
	_seg(img, joint, tip, r1, r2, base)
	var up := Vector2(-0.45, -0.85)
	_seg(img, a + up, joint + up, r0 * 0.46, r1 * 0.46, mid)
	_seg(img, joint + up, tip + up, r1 * 0.46, r2 * 0.46, mid)
	# juntas: disco escuro, aro medio e parafuso claro
	Canvas.ellipse(img, joint.x, joint.y, r1 + 0.9, r1 + 0.9, base)
	Canvas.ellipse(img, joint.x - 0.4, joint.y - 0.5, r1 + 0.2, r1 + 0.2, mid)
	Canvas.ellipse(img, joint.x - 0.6, joint.y - 0.7, r1 * 0.45, r1 * 0.45, hi)
	Canvas.ellipse(img, a.x - 0.3, a.y - 0.4, r0 * 0.42, r0 * 0.42, mid)
	Canvas.ellipse(img, tip.x - 0.3, tip.y - 0.4, r2 * 0.42, r2 * 0.42, mid)


## Mao-gancho: palma, tres dedos afiados apontando para `deg` e abertura `open`.
static func _claw(img: Image, c: Vector2, deg: float, open: float, far: bool, pal: Dictionary) -> void:
	var base: Color = pal["steel_deep"]
	var edge: Color = pal["steel_dark"] if far else pal["steel_mid"]
	var tipc: Color = pal["steel_mid"] if far else pal["steel_light"]
	Canvas.ellipse(img, c.x, c.y, 4.0, 3.6, base)
	Canvas.ellipse(img, c.x - 0.5, c.y - 0.7, 2.9, 2.4, edge)
	Canvas.ellipse(img, c.x - 0.9, c.y - 1.1, 1.3, 1.0, tipc)
	for i in 3:
		var a: float = deg_to_rad(deg + (float(i) - 1.0) * (16.0 + 20.0 * open))
		var dir := Vector2(cos(a), sin(a))
		var side := dir.orthogonal()
		var root: Vector2 = c + dir * 2.4
		var mid: Vector2 = c + dir * 6.4
		var tip: Vector2 = c + dir * (9.6 + 0.3 * float(i)) - side * (0.9 * (float(i) - 1.0))
		_seg(img, root, mid, 1.7, 1.25, base)
		_seg(img, root + Vector2(-0.3, -0.45), mid + Vector2(-0.3, -0.45), 0.5, 0.4, edge)
		Canvas.polygon(img, [mid + side * 1.5, tip, mid - side * 1.5], base)
		Canvas.line(img, mid + Vector2(-0.3, -0.4), mid.lerp(tip, 0.8) + Vector2(-0.3, -0.4), tipc, 1.0)
	Canvas.ellipse(img, c.x - 1.5, c.y - 1.7, 1.0, 0.8, tipc)


## Pe digitigrado: almofada com tres garras apontando para tras-esquerda.
static func _foot(img: Image, p: Vector2, far: bool, pal: Dictionary) -> void:
	var base: Color = pal["steel_deep"]
	var edge: Color = pal["steel_deep"] if far else pal["steel_dark"]
	for i in 3:
		var a: float = deg_to_rad(150.0 + 20.0 * float(i))
		var d := Vector2(cos(a), sin(a))
		var s := d.orthogonal()
		var r0: Vector2 = p + d * 2.8
		var tip: Vector2 = p + d * 7.2
		Canvas.polygon(img, [r0 + s * 1.6, tip, r0 - s * 1.6], base)
		Canvas.line(img, r0 + s * 0.3, tip, edge, 1.0)
	Canvas.ellipse(img, p.x, p.y - 1.4, 4.8, 3.2, base)
	Canvas.ellipse(img, p.x - 0.6, p.y - 2.2, 3.2, 1.8, edge)
	Canvas.ellipse(img, p.x - 1.2, p.y - 2.6, 1.5, 0.8, pal["steel_dark"] if far else pal["steel_mid"])


## Perna de aranha das costas: tres hasteas finas, juntas esfericas e gancho
## na ponta. `s` e a escala, `spread` abre, `sp_up` levanta, `sp_droop` deixa
## cair na derrota; `glow` acende o gancho (0 = apagado, sem cor de fogo).
static func _spider(img: Image, root: Vector2, s: float, spread: float, sp_up: float,
		sp_droop: float, glow: float, far: bool, pal: Dictionary) -> void:
	var mid: Vector2 = root + Vector2(5.0 + 3.0 * spread, -10.0 - 3.0 * sp_up + 9.0 * sp_droop) * s
	var knee: Vector2 = mid + Vector2(7.0 + 3.0 * spread, 4.0 + 4.0 * sp_up - 4.0 * sp_droop) * s
	var tip: Vector2 = knee + Vector2(1.5 + 1.5 * spread, 8.0 + 4.0 * sp_up + 6.0 * sp_droop) * s
	var base: Color = pal["steel_deep"]
	var edge: Color = pal["steel_dark"] if far else pal["steel_mid"]
	var hi: Color = pal["steel_mid"] if far else pal["steel_light"]
	_seg(img, root, mid, 2.6, 2.1, base)
	_seg(img, mid, knee, 2.1, 1.7, base)
	_seg(img, knee, tip, 1.7, 1.0, base)
	var up := Vector2(-0.4, -0.7)
	_seg(img, root + up, mid + up, 1.1, 0.9, edge)
	_seg(img, mid + up, knee + up, 0.9, 0.7, edge)
	_seg(img, knee + up, tip + up, 0.7, 0.45, edge)
	var joints: Array[Vector2] = [mid, knee]
	for p in joints:
		Canvas.ellipse(img, p.x, p.y, 2.5, 2.5, edge)
		Canvas.ellipse(img, p.x - 0.5, p.y - 0.6, 0.9, 0.9, hi)
	# gancho: lamina curva na ponta
	var d: Vector2 = (tip - knee).normalized()
	var sd: Vector2 = d.orthogonal()
	Canvas.polygon(img, [tip + sd * 1.3 - d * 0.8, tip + d * 4.6 + sd * 2.4, tip + d * 5.4 - sd * 0.2, tip - sd * 1.3 - d * 0.8], base)
	Canvas.line(img, tip + d * 0.4, tip + d * 4.2 + sd * 1.0, hi, 1.0)
	if glow > 0.05:
		var g: float = clampf(glow, 0.0, 1.0)
		var gc: Vector2 = tip + d * 2.6 + sd * 0.9
		Canvas.ellipse(img, gc.x, gc.y, 2.0 + 1.3 * g, 2.0 + 1.3 * g, pal["fire_dark"])
		Canvas.ellipse(img, gc.x, gc.y, 1.3 + 0.8 * g, 1.3 + 0.8 * g, pal["fire_light"])
		Canvas.ellipse(img, gc.x - 0.2, gc.y - 0.2, 0.7 + 0.4 * g, 0.7 + 0.4 * g, pal["fire_core"])


## Fornalha do peito: aro de aco com parafusos, grelha e brasa que pulsa
## conforme `glow` (0 = apagada de vez, sem cor de fogo).
static func _furnace(img: Image, c: Vector2, r: float, glow: float, pal: Dictionary) -> void:
	Canvas.ellipse(img, c.x, c.y, r + 2.4, r + 2.4, pal["steel_deep"])
	Canvas.ellipse(img, c.x - 0.5, c.y - 0.7, r + 1.7, r + 1.7, pal["steel_mid"])
	Canvas.ellipse(img, c.x, c.y, r + 0.5, r + 0.5, pal["steel_dark"])
	Canvas.ellipse(img, c.x, c.y, r - 0.4, r - 0.4, pal["void"])
	Canvas.arc(img, c.x - 0.4, c.y - 0.6, r + 1.8, r + 1.8, 190.0, 318.0, pal["steel_hi"], 1.3)
	for k in 4:
		var a: float = deg_to_rad(32.0 + 90.0 * float(k))
		Canvas.ellipse(img, c.x - 0.4 + cos(a) * (r + 1.3), c.y - 0.6 + sin(a) * (r + 1.3), 0.8, 0.8, pal["steel_light"])
	if glow > 0.04:
		var g: float = clampf(glow, 0.0, 1.4)
		var k2: float = 0.5 + 0.5 * minf(g, 1.0)
		Canvas.ellipse(img, c.x, c.y + r * 0.08, r * 0.90, r * 0.84, pal["fire_mid"] if g > 0.38 else pal["fire_dark"])
		Canvas.ellipse(img, c.x - 0.2, c.y + r * 0.05, r * 0.68 * k2, r * 0.62 * k2, pal["fire_light"])
		Canvas.ellipse(img, c.x - 0.4, c.y + r * 0.02, r * 0.46 * k2, r * 0.42 * k2, pal["fire_hi"])
		Canvas.ellipse(img, c.x - 0.6, c.y - r * 0.02, r * 0.24 * k2, r * 0.22 * k2, pal["fire_core"])
	# grelha: duas barras verticais e uma travessa (finas, para a brasa aparecer)
	var bar: Color = pal["steel_deep"]
	for i in 2:
		var x: float = c.x - r * 0.44 + float(i) * r * 0.88
		Canvas.line(img, Vector2(x, c.y - r * 0.90), Vector2(x, c.y + r * 0.90), bar, maxf(1.0, r * 0.22))
	Canvas.line(img, Vector2(c.x - r * 0.90, c.y + r * 0.30), Vector2(c.x + r * 0.90, c.y + r * 0.30), bar, maxf(1.0, r * 0.20))


## Cabeca: capuz de aco com duas pontas varridas para tras, visor de brasa
## com dois olhos (estilo `eyes`), sobrancelha e placa de mandibula que abre
## com `jaw` (0..1). `glow` <= 0.05 apaga os olhos.
static func _head(img: Image, h: Vector2, eyes: String, jaw: float, glow: float,
		pal: Dictionary) -> void:
	# pontas do capuz (atras, para cima e para tras)
	Canvas.polygon(img, [h + Vector2(5.0, -8.6), h + Vector2(14.6, -13.8), h + Vector2(9.8, -5.0)], pal["steel_dark"])
	Canvas.line(img, h + Vector2(6.0, -8.8), h + Vector2(13.4, -12.8), pal["steel_mid"], 1.1)
	Canvas.polygon(img, [h + Vector2(8.2, -3.4), h + Vector2(16.4, -4.6), h + Vector2(9.6, 0.8)], pal["steel_deep"])
	Canvas.line(img, h + Vector2(9.0, -3.6), h + Vector2(15.0, -4.4), pal["steel_dark"], 1.0)
	# cranio
	Canvas.ellipse(img, h.x, h.y, 11.8, 10.6, pal["steel_dark"])
	Canvas.ellipse(img, h.x + 1.8, h.y + 2.4, 10.8, 8.8, pal["steel_deep"])
	Canvas.ellipse(img, h.x - 2.2, h.y - 3.6, 8.6, 5.6, pal["steel_mid"])
	Canvas.ellipse(img, h.x - 4.4, h.y - 5.4, 3.8, 1.9, pal["steel_light"])
	Canvas.arc(img, h.x, h.y, 10.4, 9.2, 198.0, 322.0, pal["steel_light"], 1.4)
	# visor: fresta escura inclinada, com a sobrancelha de aco por cima
	Canvas.rot_ellipse(img, h.x - 2.6, h.y - 1.6, 7.8, 2.9, -8.0, pal["void"])
	Canvas.rot_ellipse(img, h.x - 2.8, h.y - 5.0, 7.2, 1.2, -11.0, pal["steel_deep"])
	Canvas.line(img, h + Vector2(-9.2, -5.4), h + Vector2(3.6, -4.0), pal["steel_mid"], 1.1)
	# olhos (duas brasas dentro do visor)
	var lit: bool = glow > 0.05 and eyes != "closed" and eyes != "off"
	var ecolor: Color = pal["fire_gold"]
	var core: Color = pal["fire_core"]
	var erx: float = 1.8
	var ery: float = 1.7
	match eyes:
		"focus":
			erx = 1.7
			ery = 1.3
			ecolor = pal["fire_hi"]
		"wide":
			erx = 2.2
			ery = 2.1
			ecolor = pal["fire_hi"]
		"squint":
			erx = 1.7
			ery = 0.8
			ecolor = pal["fire_mid"]
			core = pal["fire_hi"]
		"dim":
			erx = 1.3
			ery = 1.1
			ecolor = pal["fire_dark"]
			core = pal["fire_mid"]
		"shut":
			erx = 1.4
			ery = 0.6
			ecolor = pal["fire_dark"]
			core = pal["fire_dark"]
	var e1: Vector2 = h + Vector2(-6.0, -1.8)
	var e2: Vector2 = h + Vector2(-0.8, -2.2)
	var eyes_pts: Array[Vector2] = [e1, e2]
	if lit:
		for k in 2:
			var p: Vector2 = eyes_pts[k]
			var sc: float = 1.0 if k == 0 else 0.86
			if eyes == "shut":
				Canvas.line(img, p + Vector2(-1.7, 0.2), p + Vector2(1.7, 0.2), pal["steel_deep"], 1.3)
			else:
				Canvas.ellipse(img, p.x, p.y, erx * sc + 0.7, ery * sc + 0.7, ecolor)
				Canvas.ellipse(img, p.x - 0.2, p.y - 0.2, erx * sc * 0.62, ery * sc * 0.62, core)
	else:
		Canvas.ellipse(img, e1.x, e1.y, 1.0, 0.9, pal["fire_deep"])
		Canvas.ellipse(img, e2.x, e2.y, 0.8, 0.7, pal["fire_deep"])
		if eyes == "closed":
			Canvas.line(img, e1 + Vector2(-1.7, 0.4), e1 + Vector2(1.7, 0.4), pal["steel_deep"], 1.3)
			Canvas.line(img, e2 + Vector2(-1.4, 0.3), e2 + Vector2(1.4, 0.3), pal["steel_deep"], 1.2)
	# placa de mandibula: gira para baixo em torno do canto do visor
	var pivot: Vector2 = h + Vector2(-0.6, 1.0)
	var ang: float = deg_to_rad(jaw * 26.0)
	var ca: float = cos(ang)
	var sa: float = sin(ang)
	var raw: Array[Vector2] = [Vector2(-11.2, -0.6), Vector2(2.6, -0.8), Vector2(5.0, 5.0),
		Vector2(1.0, 8.6), Vector2(-7.2, 6.8), Vector2(-11.6, 2.6)]
	var pts: Array[Vector2] = []
	for q in raw:
		var d: Vector2 = h + q - pivot
		pts.append(pivot + Vector2(d.x * ca - d.y * sa, d.x * sa + d.y * ca))
	Canvas.polygon(img, pts, pal["steel_dark"])
	Canvas.line(img, pts[0], pts[1], pal["steel_mid"], 1.3)
	Canvas.line(img, pts[5], pts[0], pal["steel_mid"], 1.1)
	Canvas.line(img, pts[3], pts[2], pal["steel_deep"], 1.1)
	# ranhuras de ventilacao e uma presa curta na frente
	for i in 3:
		var q2: Vector2 = pts[0].lerp(pts[1], 0.26 + 0.22 * float(i))
		Canvas.line(img, q2 + Vector2(0.0, 1.6), q2 + Vector2(0.0, 4.4), pal["steel_deep"], 1.0)
	Canvas.polygon(img, [pts[1] + Vector2(-1.2, -0.8), pts[1] + Vector2(1.0, -0.4), pts[1] + Vector2(-0.2, 3.2)], pal["steel_light"])


## Cachecol de fumaca: fita que sai da nuca, sobe em onda e se desfaz em
## baforadas. `len` e o comprimento, `wave` o balanco, `thick` a espessura e
## `smoke` (0..1) a densidade (rareia na derrota).
static func _scarf(img: Image, origin: Vector2, len: float, wave: float, thick: float,
		smoke: float, pal: Dictionary) -> void:
	var t: float = clampf(smoke, 0.0, 1.0)
	if t <= 0.04 or len <= 2.0:
		return
	var p1: Vector2 = origin + Vector2(len * 0.36, wave * 2.2 - len * 0.28)
	var p2: Vector2 = origin + Vector2(len * 0.66, wave * 3.6 - len * 0.60)
	Canvas.bezier_tube(img, origin, p1, p2, thick, thick * 0.42, pal["smoke_dark"])
	Canvas.bezier_tube(img, origin + Vector2(0.0, -0.9), p1 + Vector2(0.0, -1.1), p2 + Vector2(0.0, -0.8),
		thick * 0.46 * t, thick * 0.22 * t, pal["smoke_mid"])
	Canvas.bezier_tube(img, origin + Vector2(0.4, -1.4), p1 + Vector2(0.4, -1.7), p2 + Vector2(0.4, -1.4),
		thick * 0.20 * t, thick * 0.10 * t, pal["smoke_light"])
	# baforadas soltas na ponta
	for i in 3:
		var tt: float = 0.76 + 0.11 * float(i)
		var c: Vector2 = Canvas.bezier(origin, p1, p2, tt) + Vector2(float(i) * 3.4, -2.6 * float(i) - 0.6)
		var rr: float = (1.2 + 0.5 * float(i)) * (0.65 + 0.35 * t)
		Canvas.ellipse(img, c.x, c.y, rr, rr * 0.86, pal["smoke_dark"])
		Canvas.ellipse(img, c.x - 0.5, c.y - 0.6, rr * 0.62, rr * 0.52, pal["smoke_mid"])
		Canvas.ellipse(img, c.x - 0.8, c.y - 0.9, rr * 0.28, rr * 0.24, pal["smoke_light"])


# --------------------------------------------------------------------- efeitos

## Rastro quente do golpe: fita curva em arco ao redor do ombro, fina atras e
## larga na frente, terminando numa lamina clara.
static func _slash(img: Image, pivot: Vector2, radius: float, deg_from: float, deg_to: float,
		strength: float, pal: Dictionary) -> void:
	var s: float = clampf(strength, 0.0, 1.0)
	if s <= 0.03:
		return
	var steps: int = int(maxf(6.0, absf(deg_to - deg_from) * 0.8))
	var a0: float = deg_to_rad(deg_from)
	var prev_o: Vector2 = pivot + Vector2(cos(a0), sin(a0)) * (radius + 0.8)
	var prev_i: Vector2 = pivot + Vector2(cos(a0), sin(a0)) * (radius - 1.0)
	for i in range(1, steps + 1):
		var t: float = float(i) / float(steps)
		var a: float = deg_to_rad(deg_from + (deg_to - deg_from) * t)
		var dir := Vector2(cos(a), sin(a))
		var o: Vector2 = pivot + dir * (radius + (0.6 + 1.8 * s) * t)
		var inn: Vector2 = pivot + dir * (radius - (0.6 + 5.6 * s) * t)
		var col: Color = pal["fire_dark"]
		if t > 0.5:
			col = pal["fire_light"]
		if t > 0.78:
			col = pal["fire_hi"]
		Canvas.polygon(img, [prev_i, prev_o, o, inn], col)
		if t > 0.7:
			Canvas.line(img, inn.lerp(o, 0.72), o, pal["fire_core"] if t > 0.9 else pal["fire_hi"], 1.4)
		prev_o = o
		prev_i = inn
	Canvas.polygon(img, [prev_i, prev_o, prev_o + Vector2(1.8, 0.8), prev_i + Vector2(-1.2, -0.6)], pal["steel_hi"])


## Faiscas em estrela de quatro pontas em volta de `origin`.
static func _sparks(img: Image, origin: Vector2, count: int, seed_value: int, spread: float,
		pal: Dictionary) -> void:
	for i in count:
		var h1: int = Canvas.hash(i, 7, seed_value)
		var h2: int = Canvas.hash(i, 19, seed_value)
		var a: float = float(h1 % 360) * 0.0174533
		var dist: float = spread * (0.4 + 0.6 * float(h2 % 100) / 100.0)
		var p: Vector2 = origin + Vector2(cos(a) * dist, sin(a) * dist * 0.72)
		if p.x < 6.0 or p.x > 90.0 or p.y < 4.0 or p.y > 90.0:
			continue
		var big: float = 1.5 + float(h1 % 3) * 0.65
		Canvas.line(img, p + Vector2(-big, 0.0), p + Vector2(big, 0.0), pal["fire_light"], 1.4)
		Canvas.line(img, p + Vector2(0.0, -big), p + Vector2(0.0, big), pal["fire_light"], 1.4)
		Canvas.line(img, p + Vector2(-big * 0.55, -big * 0.55), p + Vector2(big * 0.55, big * 0.55), pal["fire_hi"], 1.2)
		Canvas.line(img, p + Vector2(-big * 0.55, big * 0.55), p + Vector2(big * 0.55, -big * 0.55), pal["fire_hi"], 1.2)
		Canvas.ellipse(img, p.x, p.y, big * 0.5, big * 0.5, pal["fire_core"])


## Brasas soltas subindo pelo corpo (poucas e deterministicas).
static func _embers(img: Image, origin: Vector2, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var h1: int = Canvas.hash(i, 31, seed_value)
		var h2: int = Canvas.hash(i, 47, seed_value)
		var x: float = origin.x + float(h1 % 40) - 20.0
		var y: float = origin.y - float(h2 % 32) - 6.0
		if x < 7.0 or x > 89.0 or y < 5.0:
			continue
		Canvas.ellipse(img, x, y, 1.5, 1.5, pal["fire_light"])
		Canvas.ellipse(img, x - 0.2, y - 0.2, 0.9, 0.9, pal["fire_gold"])
		Canvas.ellipse(img, x - 0.3, y - 0.3, 0.45, 0.45, pal["fire_core"])


## Anel de poeira no chao (aterrissagem e impacto do golpe) com tufos nas pontas.
static func _ring(img: Image, cx: float, cy: float, amount: float, pal: Dictionary) -> void:
	var a: float = clampf(amount, 0.0, 1.0)
	if a <= 0.04:
		return
	var r: float = 9.0 + 16.0 * a
	Canvas.ring(img, cx, cy, r, r * 0.28, 2.4, pal["smoke_dark"])
	Canvas.ring(img, cx - 0.6, cy - 1.0, r * 0.72, r * 0.20, 1.3, pal["smoke_mid"])
	Canvas.ring(img, cx, cy, r * 1.12, r * 0.26, 1.4, pal["smoke_dark"])
	for k in 4:
		var sx: float = -1.0 if k < 2 else 1.0
		var fx: float = 0.70 if k % 2 == 0 else 1.02
		var p: Vector2 = Vector2(cx + sx * r * fx, cy - 1.2 - 1.4 * a)
		Canvas.ellipse(img, p.x, p.y, 2.8 + 1.6 * a, 1.9 + 1.0 * a, pal["smoke_dark"])
		Canvas.ellipse(img, p.x - 0.4, p.y - 0.5, 1.6 + 0.8 * a, 1.0 + 0.5 * a, pal["smoke_mid"])


## Mancha de fuligem no chao na derrota (cresce com `amount`).
static func _ash(img: Image, cx: float, cy: float, amount: float, pal: Dictionary) -> void:
	var a: float = clampf(amount, 0.0, 1.0)
	if a <= 0.04:
		return
	Canvas.ellipse(img, cx, cy, 16.0 + 10.0 * a, 2.6 + 1.8 * a, pal["steel_deep"])
	Canvas.ellipse(img, cx - 2.0, cy - 0.6, 9.0 + 6.0 * a, 1.5 + 1.0 * a, pal["void"])
	if a > 0.5:
		for k in 3:
			Canvas.ellipse(img, cx - 10.0 + 9.0 * float(k) * a, cy - 2.6 - 0.5 * float(k), 1.6, 1.0, pal["steel_deep"])


# ------------------------------------------------------------------ composicao

## Cotovelo: ponto medio da reta ombro->mao deslocado para o lado de baixo.
static func _elbow(a: Vector2, b: Vector2, k: float) -> Vector2:
	var d: Vector2 = b - a
	var l: float = maxf(1.0, d.length())
	var perp: Vector2 = d.orthogonal() / l
	if perp.y < 0.0:
		perp = -perp
	return a.lerp(b, 0.5) + perp * (l * k)


## Monta um quadro do Draeven a partir de um dicionario de pose (ver POSES).
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal := _palette(String(pose.get("flash", "")))
	var img := Canvas.new_image(FRAME_SIZE)

	var lean: float = Canvas.f(pose, "lean", 0.0)
	var lift: float = Canvas.f(pose, "lift", 0.0)
	var crouch: float = Canvas.f(pose, "crouch", 0.0)
	var breathe: float = Canvas.f(pose, "breathe", 0.35)
	var stretch: float = Canvas.f(pose, "stretch", 0.0)
	var squash: float = Canvas.f(pose, "squash", 0.0)
	var tilt: float = Canvas.f(pose, "tilt", 0.0)
	var head_x: float = Canvas.f(pose, "head_x", 0.0)
	var head_y: float = Canvas.f(pose, "head_y", 0.0)
	var glow: float = Canvas.f(pose, "glow", 0.9)
	var jaw: float = Canvas.f(pose, "jaw", 0.0)
	var scarf_len: float = Canvas.f(pose, "scarf_len", 20.0)
	var smoke: float = Canvas.f(pose, "smoke", 1.0)
	var wave: float = Canvas.f(pose, "wave", 0.0)
	var claw: float = Canvas.f(pose, "claw", 0.15)
	var hand_dx: float = Canvas.f(pose, "hand_dx", -8.0)
	var hand_dy: float = Canvas.f(pose, "hand_dy", 12.0)
	var far_dx: float = Canvas.f(pose, "far_dx", -15.0)
	var far_dy: float = Canvas.f(pose, "far_dy", 2.0)
	var spread: float = Canvas.f(pose, "spread", 0.35)
	var sp_up: float = Canvas.f(pose, "sp_up", 0.0)
	var sp_droop: float = Canvas.f(pose, "sp_droop", 0.0)
	var tip_glow: float = Canvas.f(pose, "tip_glow", 0.0)
	var slash: float = Canvas.f(pose, "slash", 0.0)
	var trail_from: float = Canvas.f(pose, "trail_from", -130.0)
	var trail_to: float = Canvas.f(pose, "trail_to", -60.0)
	var ring: float = Canvas.f(pose, "ring", 0.0)
	var ash: float = Canvas.f(pose, "ash", 0.0)
	var sparks: int = int(pose.get("sparks", 0))
	var embers: int = int(pose.get("embers", 0))
	var eyes: String = String(pose.get("eyes", "open"))

	# --- medidas do corpo
	var bx: float = 54.0 + lean
	var rx: float = 15.6 + 1.8 * squash - 1.4 * stretch - 0.8 * crouch
	var ry: float = 13.6 + 0.5 * breathe - 1.5 * crouch - 1.8 * squash + 1.6 * stretch
	var by: float = 56.0 - lift + crouch * 3.2
	var torso_deg: float = -14.0 + tilt
	var hx: float = bx - 16.4 + head_x - 0.8 * crouch - 1.8 * stretch + 1.6 * squash
	var hy: float = by - 19.2 + head_y + 0.8 * crouch + 1.4 * stretch - 1.0 * squash + tilt * 0.35
	var head := Vector2(hx, hy)
	var feet_y: float = GROUND_Y - 3.2 - lift

	# --- bracos: ombro, cotovelo e mao (a mao da frente sai de hand_dx/hand_dy)
	var sh_near := Vector2(bx + 2.0, by - 4.0)
	var hand_near: Vector2 = sh_near + Vector2(hand_dx, hand_dy)
	var elbow_near: Vector2 = _elbow(sh_near, hand_near, 0.26)
	var sh_far := Vector2(bx - 2.0, by - 2.0)
	var hand_far: Vector2 = sh_far + Vector2(far_dx, far_dy)
	var elbow_far: Vector2 = _elbow(sh_far, hand_far, 0.22)

	# --- pernas: quadril, joelho para frente e pe no chao
	var hip_far := Vector2(bx - 1.2, by + ry * 0.68)
	var hip_near := Vector2(bx + 4.4, by + ry * 0.74)
	var knee_far: Vector2 = hip_far + Vector2(-11.6 - 4.0 * crouch, 8.0 - 0.4 * crouch)
	var knee_near: Vector2 = hip_near + Vector2(-12.6 - 4.4 * crouch, 8.2 - 0.4 * crouch)
	var foot_far := Vector2(bx - 9.0 - 2.6 * crouch, feet_y + 1.2)
	var foot_near := Vector2(bx - 0.5 - 1.6 * crouch, feet_y)

	# --- chao: fuligem da derrota e anel de poeira
	_ash(img, bx + 2.0, GROUND_Y + 0.6, ash, pal)
	_ring(img, bx + 2.0, 82.6, ring, pal)

	# --- pernas de aranha nas costas (B atras, A na frente)
	_spider(img, Vector2(bx + 8.2, by - 1.2), 0.92, spread, sp_up, sp_droop, tip_glow * 0.8, true, pal)
	_spider(img, Vector2(bx + 5.6, by - 8.0), 1.0, spread, sp_up, sp_droop, tip_glow, false, pal)

	# --- braco de tras (sai por tras do tronco)
	_limb(img, sh_far, elbow_far, hand_far, 3.4, 2.9, 2.4, true, pal)
	_claw(img, hand_far, rad_to_deg((hand_far - elbow_far).angle()), claw, true, pal)

	# --- perna de tras, com pe de garra
	_limb(img, hip_far, knee_far, foot_far + Vector2(0.0, -2.0), 4.4, 3.4, 2.8, true, pal)
	_foot(img, foot_far, true, pal)

	# --- tronco: casco oval inclinado, placa dorsal, barriga e rebites
	Canvas.rot_ellipse(img, bx, by, rx, ry, torso_deg, pal["steel_dark"])
	var mask: Image = Canvas.mask_rot_ellipse(bx, by, rx, ry, torso_deg)
	Canvas.rot_ellipse_in(img, mask, bx - rx * 0.24, by + ry * 0.50, rx * 0.94, ry * 0.66, torso_deg, pal["steel_deep"])
	Canvas.rot_ellipse_in(img, mask, bx + rx * 0.14, by - ry * 0.46, rx * 0.78, ry * 0.46, torso_deg, pal["steel_mid"])
	Canvas.rot_ellipse_in(img, mask, bx - rx * 0.08, by - ry * 0.74, rx * 0.58, ry * 0.20, torso_deg, pal["steel_light"])
	Canvas.arc_in(img, mask, bx, by, rx - 1.2, ry - 1.2, 202.0, 330.0, pal["steel_light"], 1.5)
	Canvas.rot_ellipse_in(img, mask, bx - rx * 0.30, by + ry * 0.30, rx * 0.70, ry * 0.07, torso_deg + 26.0, pal["steel_deep"])
	Canvas.rot_ellipse_in(img, mask, bx + rx * 0.46, by - ry * 0.10, rx * 0.36, ry * 0.06, torso_deg - 62.0, pal["steel_deep"])
	for k in 3:
		var rp: Vector2 = Vector2(bx - rx * 0.34 + float(k) * rx * 0.36, by - ry * 0.62 + float(k) * 1.4)
		Canvas.ellipse(img, rp.x, rp.y, 1.0, 1.0, pal["steel_light"])

	# --- perna da frente, com pe de garra (quadril sobre o tronco)
	_limb(img, hip_near, knee_near, foot_near + Vector2(0.0, -2.0), 4.8, 3.8, 3.1, true, pal)
	_foot(img, foot_near, false, pal)

	# --- gola do pescoco (liga cabeca e tronco) e fornalha do peito
	Canvas.ellipse(img, bx - 9.4, by - 11.4, 7.4, 5.8, pal["steel_deep"])
	Canvas.ellipse(img, bx - 10.8, by - 13.0, 5.6, 3.8, pal["steel_dark"])
	_furnace(img, Vector2(bx - 8.6, by - 1.0), 4.2, glow, pal)

	# --- cachecol de fumaca saindo da nuca
	_scarf(img, head + Vector2(7.0, 6.0), scarf_len, wave, 3.4 + 0.4 * breathe, smoke, pal)

	# --- cabeca
	_head(img, head, eyes, jaw, glow, pal)

	# --- rastro do golpe: arco quente centrado no ombro da frente
	if slash > 0.03:
		var reach: float = maxf(12.0, (hand_near - sh_near).length() + 5.0)
		_slash(img, sh_near, reach, trail_from, trail_to, slash, pal)

	# --- braco da frente e garra
	_limb(img, sh_near, elbow_near, hand_near, 3.8, 3.2, 2.6, false, pal)
	_claw(img, hand_near, rad_to_deg((hand_near - elbow_near).angle()), claw, false, pal)

	# --- brasas e faiscas
	if embers > 0:
		_embers(img, Vector2(bx, by + 4.0), embers, seed_value, pal)
	if sparks > 0:
		var sp_origin: Vector2 = Vector2(bx - 20.0, by + 6.0) if slash > 0.03 else Vector2(bx - 4.0, by - 4.0)
		_sparks(img, sp_origin, sparks, seed_value, 15.0, pal)

	Canvas.add_outline_external(img, pal["outline"])
	return img











