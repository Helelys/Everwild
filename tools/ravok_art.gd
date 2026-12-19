extends RefCounted
## Arte procedural definitiva do Ravok (96x96, 5 animacoes, 31 quadros).
##
## Urso-panda robusto e brincalhao (elemento Normal): corpo pesado sentado,
## patas curtas com almofadas rosadas, focinho branco, orelhas redondas e
## manchas oculares escuras; carrega no ombro uma haste de bambu gigante (nos,
## faixa de luz e folhas na ponta) e, no idle, mastiga um broto de bambu.
## Ataque = dois golpes de bambu (marreta descendente + varredura) com
## antecipacao, arco de movimento, choque e folhas soltas; derrota = senta,
## derruba a haste, adormece e solta "Z"s.
##
## Paleta 100% derivada de MONSTER_ART["morvane"] em tools/generate_pixel_art.gd
## (rampa de mamifero neutro: pelo escuro -> branco -> accent) mais as ancoras
## de folha/bambu de scripts/art/palette.gd (LEAF_HIGHLIGHT, MOSS_LIGHT, MOSS,
## LEAF_DARK, FOREST_LEAF_DEEP); nenhum hex novo.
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
const ART_DIR := "res://art/ravok/"
const SHEET_PATH := "res://art/ravok/ravok_sheet.png"
const FRAMES_PATH := "res://art/ravok/ravok_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"ravok"
const GROUND_Y := 84.5

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 6.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 8, "fps": 12.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 7, "fps": 9.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const KEY_FRAMES: Array[int] = [2, 3, 0, 6, 4]

# Paleta: rampa MONSTER_ART["morvane"] (pelo/branco/accent) + folhas de palette.gd.
const PAL := {
	"outline": Color("2a1c18"),
	"eye": Color("1a1210"),
	"fur_deep": Color("4f3a34"),
	"fur_dark": Color("6e544a"),
	"fur_mid": Color("937468"),
	"white_dark": Color("b89c8c"),
	"white_mid": Color("dcc6b6"),
	"white": Color("efdfd2"),
	"accent": Color("c85a4a"),
	"bamboo_hi": Color("74bd5c"),
	"bamboo_light": Color("66a84f"),
	"bamboo_mid": Color("4d8a3f"),
	"bamboo_dark": Color("2b5a30"),
	"bamboo_deep": Color("1f4529"),
}


const POSES := [
	# idle: mastiga um broto de bambu, respira, orelhas e cabeca balancam
	[
		{},
		{"breathe": 0.5, "bob": -0.5, "tilt": -0.4, "shoot_deg": -136.0},
		{"breathe": 1.0, "bob": -0.9, "tilt": -0.9, "eyes": "happy", "mouth": "chew", "bites": 1, "bits": 1, "shoot_deg": -134.0, "shoot_len": 10.0, "dust": 1},
		{"breathe": 0.6, "bob": -0.4, "eyes": "closed", "mouth": "chew", "bites": 1, "ear": "back", "shoot_deg": -126.0, "shoot_len": 10.0},
		{"breathe": 0.2, "bob": 0.3, "tilt": 0.6, "mouth": "open", "bites": 2, "bits": 2, "shoot_deg": -120.0, "shoot_len": 8.0, "ear": "up"},
		{"tilt": 0.2, "mouth": "smile", "bites": 2, "bits": 1, "shoot_deg": -124.0, "shoot_len": 8.0, "dust": 1},
	],
	# attack: golpe 1 = marreta descendente; golpe 2 = varredura ascendente
	[
		{"crouch": 0.35, "lean": 1.0, "pole_ang": -70.0, "grip": "pole", "grip_at": 11.0, "eyes": "focus", "mouth": "flat", "ear": "up", "two_hands": true},
		{"crouch": 0.6, "lean": 1.8, "pole_ang": -96.0, "pole_len": 38.0, "grip": "pole", "grip_at": 12.0, "eyes": "focus", "mouth": "grit", "two_hands": true, "dust": 1, "tilt": 1.0},
		{"crouch": 0.1, "lean": -2.0, "pole_ang": -196.0, "pole_front": true, "grip": "pole", "grip_at": 14.0, "eyes": "focus", "mouth": "open", "two_hands": true, "trail_from": -200.0, "trail_to": -158.0, "bits": 2},
		{"lean": -3.0, "crouch": 0.5, "pole_ang": -212.0, "pole_front": true, "grip": "pole", "grip_at": 16.0, "eyes": "focus", "mouth": "grit", "two_hands": true, "trail_from": -208.0, "trail_to": -168.0, "shock": 1.0, "shock_at": "ground", "shock_dx": -30.0, "dust": 3, "bits": 3, "squash": 0.3},
		{"lean": -2.0, "crouch": 0.3, "bob": -0.6, "pole_ang": -206.0, "pole_front": true, "grip": "pole", "grip_at": 14.0, "eyes": "open", "mouth": "open", "two_hands": true, "trail_from": -214.0, "trail_to": -198.0, "shock": 0.35, "shock_at": "ground", "shock_dx": -30.0, "dust": 2, "bits": 2},
		{"crouch": 0.45, "lean": 1.2, "pole_ang": -108.0, "pole_len": 38.0, "grip": "pole", "grip_at": 10.0, "eyes": "focus", "mouth": "flat", "two_hands": true, "tilt": 1.2, "dust": 1},
		{"lean": -2.5, "crouch": 0.2, "pole_ang": -206.0, "pole_front": true, "grip": "pole", "grip_at": 14.0, "eyes": "focus", "mouth": "grit", "two_hands": true, "trail_from": -188.0, "trail_to": -202.0, "shock": 0.9, "shock_at": "ground", "shock_dx": -28.0, "dust": 3, "bits": 3, "squash": 0.25},
		{"crouch": 0.15, "lean": 0.4, "bob": -0.5, "stretch": 0.1, "pole_ang": -88.0, "pole_len": 40.0, "grip": "pole", "grip_at": 11.0, "eyes": "happy", "mouth": "smile", "two_hands": true, "dust": 1, "bits": 1},
	],
	# hit: recua com a haste chicoteando, orelhas para tras, folhas voando
	[
		{"lean": 3.4, "bob": -1.8, "tilt": -2.0, "crouch": 0.3, "pole_ang": -62.0, "pole_len": 32.0, "grip": "pole", "grip_at": 10.0, "eyes": "shut", "mouth": "yell", "ear": "back", "flash": "full", "dust": 2, "bits": 3},
		{"lean": 4.2, "bob": -0.8, "tilt": -1.0, "crouch": 0.45, "pole_ang": -66.0, "pole_len": 32.0, "grip": "pole", "grip_at": 10.0, "eyes": "shut", "mouth": "open", "ear": "back", "flash": "half", "dust": 2, "bits": 2},
		{"lean": 2.2, "crouch": 0.2, "pole_ang": -68.0, "pole_len": 34.0, "grip": "pole", "grip_at": 9.0, "eyes": "squint", "mouth": "flat", "ear": "back", "bits": 1, "dust": 1},
		{"lean": 0.8, "pole_ang": -68.0, "pole_len": 36.0, "grip": "pole", "grip_at": 9.0, "eyes": "open", "mouth": "flat", "ear": "back", "bits": 1},
	],
	# defeat: senta pesado, a haste escorrega e cai, adormece soltando "Z"s
	[
		{"lean": 2.0, "sink": 0.15, "tilt": 2.0, "pole_ang": -50.0, "pole_len": 34.0, "grip": "pole", "grip_at": -7.0, "eyes": "shut", "mouth": "open", "ear": "back", "flash": "half", "dust": 2},
		{"lean": 2.6, "sink": 0.32, "tilt": 3.0, "pole_ang": -53.0, "pole_len": 30.0, "grip": "none", "eyes": "shut", "mouth": "open", "ear": "back", "dust": 2, "bits": 2},
		{"lean": 2.2, "sink": 0.5, "tilt": 3.0, "pole_ang": -26.0, "pole_len": 26.0, "pole_pivot_dy": 14.0, "grip": "none", "eyes": "shut", "mouth": "flat", "ear": "droop", "dust": 2, "bits": 1},
		{"lean": 1.6, "sink": 0.72, "tilt": 3.5, "pole_ground": true, "grip": "none", "eyes": "closed", "mouth": "flat", "ear": "droop", "dust": 2, "bits": 1},
		{"lean": 1.2, "sink": 0.88, "tilt": 4.0, "breathe": 0.5, "pole_ground": true, "grip": "none", "eyes": "closed", "mouth": "open", "ear": "droop", "dust": 1, "sleep": 1},
		{"lean": 0.8, "sink": 1.0, "tilt": 4.2, "bob": 0.5, "breathe": 1.0, "pole_ground": true, "grip": "none", "eyes": "closed", "mouth": "open", "ear": "droop", "dust": 1, "sleep": 2},
		{"lean": 0.6, "sink": 1.0, "tilt": 4.4, "bob": 0.9, "breathe": 0.5, "pole_ground": true, "grip": "none", "eyes": "closed", "mouth": "smile", "ear": "droop", "dust": 1, "sleep": 3},
	],
	# entrance: cai do alto com o bambu erguido, aterrissa com squash e comemora
	[
		{"bob": -15.0, "stretch": 0.22, "pole_ang": -100.0, "pole_len": 26.0, "pole_front": true, "grip": "pole", "grip_at": 4.0, "eyes": "wide", "mouth": "open", "ear": "up", "two_hands": true, "bits": 1},
		{"bob": -7.0, "stretch": 0.12, "pole_ang": -96.0, "pole_len": 28.0, "pole_front": true, "grip": "pole", "grip_at": 4.0, "eyes": "wide", "mouth": "open", "ear": "up", "two_hands": true, "dust": 1},
		{"squash": 0.35, "crouch": 0.55, "pole_ang": -84.0, "pole_len": 32.0, "pole_front": true, "grip": "pole", "grip_at": 2.0, "eyes": "shut", "mouth": "flat", "ear": "back", "two_hands": true, "dust": 4, "bits": 2, "shock": 0.5, "shock_at": "ground"},
		{"bob": -1.0, "stretch": 0.14, "crouch": -0.15, "pole_ang": -76.0, "pole_len": 38.0, "pole_front": true, "grip": "pole", "grip_at": 0.0, "eyes": "happy", "mouth": "open", "ear": "up", "two_hands": true, "dust": 2, "bits": 1},
		{"crouch": -0.05, "squash": 0.08, "pole_ang": -66.0, "pole_len": 40.0, "grip": "pole", "grip_at": -4.0, "eyes": "happy", "mouth": "smile", "two_hands": true, "dust": 1},
		{"pole_ang": -58.0, "tilt": 0.2, "grip": "shoot", "mouth": "smile", "dust": 1},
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



# ---------------------------------------------------------------- helpers

## `flash` clareia a rampa (pelo e bambu) nos quadros de impacto.
static func _palette(flash: String) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if flash == "half":
		pal["fur_deep"] = PAL["fur_dark"]
		pal["fur_dark"] = PAL["fur_mid"]
		pal["fur_mid"] = PAL["white_dark"]
		pal["bamboo_dark"] = PAL["bamboo_mid"]
		pal["bamboo_mid"] = PAL["bamboo_light"]
		pal["bamboo_light"] = PAL["bamboo_hi"]
	elif flash == "full":
		pal["outline"] = PAL["white"]
		pal["fur_deep"] = PAL["fur_mid"]
		pal["fur_dark"] = PAL["fur_mid"]
		pal["fur_mid"] = PAL["white_mid"]
		pal["bamboo_deep"] = PAL["bamboo_mid"]
		pal["bamboo_dark"] = PAL["bamboo_mid"]
		pal["bamboo_mid"] = PAL["bamboo_hi"]
		pal["bamboo_light"] = PAL["bamboo_hi"]
		pal["accent"] = PAL["white_mid"]
	return pal


## Folha de bambu: poligono em losango com metade iluminada e nervura escura.
## A ponta e limitada ao quadro para nunca recortar fora dos 96x96.
static func _leaf(img: Image, origin: Vector2, deg: float, length: float, width: float, pal: Dictionary) -> void:
	var rad: float = deg_to_rad(deg)
	var dir := Vector2(cos(rad), sin(rad))
	var side := dir.orthogonal()
	var tip: Vector2 = origin + dir * length
	tip.x = clampf(tip.x, 5.0, 90.0)
	tip.y = clampf(tip.y, 5.0, 90.0)
	var mid: Vector2 = origin.lerp(tip, 0.5)
	Canvas.polygon(img, [origin, mid + side * width, tip, mid - side * width], pal["bamboo_mid"])
	Canvas.polygon(img, [origin + dir * 0.6, mid + side * width * 0.55, tip - dir * 0.8, mid - side * width * 0.2], pal["bamboo_hi"])
	Canvas.line(img, origin, tip, pal["bamboo_deep"], 1.1)


## Haste de bambu: tubo com sombra inferior, faixa de luz, nos escuros
## (com reflexo) e folhas nas pontas. `base` -> `tip`.
static func _draw_pole(img: Image, base: Vector2, tip: Vector2, pal: Dictionary) -> void:
	var dir: Vector2 = (tip - base).normalized()
	var perp: Vector2 = dir.orthogonal()
	var length: float = base.distance_to(tip)
	Canvas.line(img, base + perp * 1.0, tip + perp * 1.0, pal["bamboo_dark"], 4.8)
	Canvas.line(img, base, tip, pal["bamboo_light"], 4.4)
	Canvas.line(img, base - perp * 0.7, tip - perp * 0.7, pal["bamboo_mid"], 2.0)
	Canvas.line(img, base - perp * 1.4, tip - perp * 1.4, pal["bamboo_hi"], 1.2)
	var nodes: int = int(length / 12.0)
	for i in range(1, nodes + 1):
		var p: Vector2 = base.lerp(tip, float(i) / float(nodes + 1))
		Canvas.line(img, p - perp * 2.5, p + perp * 2.5, pal["bamboo_deep"], 1.8)
		Canvas.line(img, p - perp * 2.5 - dir * 1.0, p + perp * 2.5 - dir * 1.0, pal["bamboo_hi"], 1.0)
	var tip_deg: float = rad_to_deg(atan2(dir.y, dir.x))
	_leaf(img, tip, tip_deg - 44.0, 8.4, 2.6, pal)
	_leaf(img, tip, tip_deg + 30.0, 7.6, 2.4, pal)
	_leaf(img, tip, tip_deg + 78.0, 5.6, 2.0, pal)
	var mid: Vector2 = base.lerp(tip, 0.42)
	_leaf(img, mid, tip_deg + 96.0, 6.4, 2.2, pal)


## Broto de bambu mastigado no idle: haste fina com no e folhas que diminuem
## conforme `bites` (0 = broto inteiro, 1 = uma folha comida, 2 = quase so o talo).
static func _draw_shoot(img: Image, paw: Vector2, deg: float, length: float, bites: int, pal: Dictionary) -> void:
	var rad: float = deg_to_rad(deg)
	var dir := Vector2(cos(rad), sin(rad))
	var side := dir.orthogonal()
	var stem_len: float = length if bites < 2 else length * 0.7
	var tip: Vector2 = paw + dir * stem_len
	Canvas.line(img, paw, tip, pal["bamboo_dark"], 3.4)
	Canvas.line(img, paw, tip, pal["bamboo_light"], 2.6)
	Canvas.line(img, paw - side * 0.6, tip - side * 0.6, pal["bamboo_hi"], 1.0)
	var node: Vector2 = paw.lerp(tip, 0.55)
	Canvas.line(img, node - side * 1.8, node + side * 1.8, pal["bamboo_deep"], 1.4)
	var leaves: int = 3 if bites < 1 else (2 if bites < 2 else 1)
	for i in leaves:
		var ang: float = deg + (-42.0 if i == 0 else (8.0 if i == 1 else 52.0))
		_leaf(img, tip, ang, 8.0 - float(i) * 1.2, 2.3, pal)


## Arco de movimento do golpe (rastro do bambu) com folhas soltas.
static func _draw_trail(img: Image, pivot: Vector2, radius: float, deg_from: float, deg_to: float, pal: Dictionary) -> void:
	Canvas.arc(img, pivot.x, pivot.y, radius, radius, deg_from, deg_to, pal["bamboo_mid"], 4.6)
	Canvas.arc(img, pivot.x, pivot.y, radius - 1.0, radius - 1.0, deg_from + 4.0, deg_to - 4.0, pal["bamboo_light"], 3.0)
	Canvas.arc(img, pivot.x, pivot.y, radius + 1.6, radius + 1.6, deg_from + 10.0, deg_to - 6.0, pal["bamboo_hi"], 1.4)
	for i in 5:
		var t: float = (float(i) + 0.5) / 5.0
		var a: float = deg_to_rad(lerpf(deg_from, deg_to, t))
		var p: Vector2 = pivot + Vector2(cos(a), sin(a)) * (radius - 7.0 - float(i % 2) * 4.0)
		_leaf(img, p, rad_to_deg(a) + 70.0, 5.2, 1.8, pal)



## Braco curto e grosso de panda: tubo curvo + pata redonda com brilho de pelo.
static func _draw_arm(img: Image, shoulder: Vector2, paw: Vector2, far: bool, pal: Dictionary) -> void:
	var fur: Color = pal["fur_deep"] if far else pal["fur_dark"]
	var fur_hi: Color = pal["fur_dark"] if far else pal["fur_mid"]
	var delta: Vector2 = paw - shoulder
	var length: float = maxf(1.0, delta.length())
	var perp: Vector2 = delta.orthogonal() / length
	var ctrl: Vector2 = shoulder.lerp(paw, 0.5) + perp * (2.0 if far else 2.8)
	var r0: float = 4.4 if far else 5.0
	Canvas.bezier_tube(img, shoulder, ctrl, paw, r0, r0 * 0.84, fur)
	Canvas.bezier_tube(img, shoulder + Vector2(0.0, -1.0), ctrl + Vector2(0.0, -1.2), paw + Vector2(0.0, -0.8), r0 * 0.40, r0 * 0.30, fur_hi)
	Canvas.ellipse(img, paw.x, paw.y, r0 * 0.94, r0 * 0.88, fur)
	Canvas.ellipse(img, paw.x - 0.8, paw.y - 1.0, r0 * 0.46, r0 * 0.36, fur_hi)


## Perna sentada: coxa redonda, canela curta e pe com almofadas rosadas.
static func _draw_leg(img: Image, hip: Vector2, foot: Vector2, far: bool, pal: Dictionary) -> void:
	var fur: Color = pal["fur_deep"] if far else pal["fur_dark"]
	var fur_hi: Color = pal["fur_dark"] if far else pal["fur_mid"]
	Canvas.bezier_tube(img, hip, hip.lerp(foot, 0.55) + Vector2(-2.0, 0.0), foot, 5.4, 4.6, fur)
	Canvas.ellipse(img, hip.x, hip.y, 8.1, 6.8, fur)
	Canvas.ellipse(img, hip.x - 1.6, hip.y - 1.6, 4.2, 2.9, fur_hi)
	Canvas.ellipse(img, foot.x, foot.y, 7.6, 3.5, fur)
	Canvas.ellipse(img, foot.x - 0.4, foot.y + 0.6, 3.0, 1.6, pal["accent"])
	for i in 3:
		Canvas.ellipse(img, foot.x - 4.2 + float(i) * 3.0, foot.y - 1.5, 1.0, 0.9, pal["accent"])


## Tronco em pera: branco com sela preta nos ombros/dorso, barriga branca
## saliente com sombra, brilho de pelo e tufos no contorno.
static func _draw_body(img: Image, bx: float, by: float, rx: float, ry: float, pal: Dictionary) -> void:
	var clip := Canvas.mask_ellipse(bx, by, rx, ry)
	Canvas.paint_in(img, clip, pal["white"])
	Canvas.ellipse_in(img, clip, bx - rx * 0.28, by + ry * 0.72, rx * 0.70, ry * 0.30, pal["white_mid"])
	# sela preta (ombros, dorso e nuca)
	Canvas.ellipse_in(img, clip, bx + rx * 0.34, by - ry * 0.62, rx * 0.92, ry * 0.76, pal["fur_dark"])
	Canvas.ellipse_in(img, clip, bx + rx * 0.78, by - ry * 0.20, rx * 0.46, ry * 0.88, pal["fur_deep"])
	Canvas.ellipse_in(img, clip, bx + rx * 0.10, by - ry * 0.74, rx * 0.30, ry * 0.16, pal["fur_mid"])
	Canvas.ellipse_in(img, clip, bx - rx * 0.58, by - ry * 0.74, rx * 0.52, ry * 0.34, pal["fur_dark"])
	# barriga branca
	Canvas.ellipse_in(img, clip, bx - rx * 0.34, by + ry * 0.28, rx * 0.72, ry * 0.70, pal["white"])
	Canvas.ellipse_in(img, clip, bx - rx * 0.34, by + ry * 0.74, rx * 0.58, ry * 0.22, pal["white_mid"])
	# tufos de pelo no ombro/dorso (fora da mascara)
	Canvas.tri(img, Vector2(bx + rx * 0.30, by - ry * 0.90), Vector2(bx + rx * 0.66, by - ry * 1.10), Vector2(bx + rx * 0.62, by - ry * 0.70), pal["fur_dark"])
	Canvas.tri(img, Vector2(bx + rx * 0.62, by - ry * 0.72), Vector2(bx + rx * 0.98, by - ry * 0.80), Vector2(bx + rx * 0.82, by - ry * 0.50), pal["fur_dark"])
	Canvas.tri(img, Vector2(bx - rx * 0.70, by - ry * 0.62), Vector2(bx - rx * 0.92, by - ry * 0.86), Vector2(bx - rx * 0.50, by - ry * 0.80), pal["fur_dark"])


## Cabeca de panda: orelhas redondas (com interior rosado), craneo branco com
## sombra posterior, manchas oculares inclinadas.
static func _draw_head(img: Image, hx: float, hy: float, ear: String, pal: Dictionary) -> void:
	var ear_dy: float = 0.0
	var ear_dx: float = 0.0
	if ear == "back":
		ear_dy = 1.2
		ear_dx = 1.6
	elif ear == "droop":
		ear_dy = 2.6
		ear_dx = 2.4
	var near_ear := Vector2(hx - 7.4 + ear_dx, hy - 9.8 + ear_dy)
	var far_ear := Vector2(hx + 9.0 + ear_dx * 0.7, hy - 9.0 + ear_dy)
	Canvas.ellipse(img, far_ear.x, far_ear.y, 4.4, 4.4, pal["fur_deep"])
	Canvas.ellipse(img, near_ear.x, near_ear.y, 4.9, 4.9, pal["fur_dark"])
	Canvas.ellipse(img, near_ear.x - 0.6, near_ear.y - 0.8, 3.1, 3.1, pal["fur_deep"])
	Canvas.ellipse(img, near_ear.x - 0.4, near_ear.y - 0.4, 1.7, 1.7, pal["accent"])
	var clip := Canvas.mask_ellipse(hx, hy, 13.2, 12.0)
	Canvas.paint_in(img, clip, pal["white"])
	Canvas.ellipse_in(img, clip, hx + 5.0, hy + 6.2, 11.0, 8.2, pal["white_mid"])
	Canvas.ellipse_in(img, clip, hx - 3.4, hy - 2.0, 11.0, 8.6, pal["white"])
	Canvas.rot_ellipse_in(img, clip, hx + 6.6, hy - 1.2, 2.9, 4.2, -14.0, pal["fur_deep"])
	Canvas.rot_ellipse_in(img, clip, hx - 4.4, hy - 0.8, 3.3, 4.6, 16.0, pal["fur_dark"])
	Canvas.rot_ellipse_in(img, clip, hx - 4.1, hy + 0.2, 2.6, 3.6, 16.0, pal["fur_deep"])



## Olhos sobre as manchas: `open`, `focus`, `wide`, `sad`, `happy`, `closed`,
## `shut`, `squint`. Esclera clara com pupila de tinta para o olhar ler bem
## contra a mancha escura; tracos de expressao em creme. O olho distante e
## um pouco menor.
static func _draw_eyes(img: Image, hx: float, hy: float, eyes: String, pal: Dictionary) -> void:
	for side in 2:
		var c: Vector2 = Vector2(hx - 4.6, hy - 0.8) if side == 0 else Vector2(hx + 6.2, hy - 1.0)
		var s: float = 1.0 if side == 0 else 0.88
		match eyes:
			"open", "focus", "wide", "sad":
				var r: float = 2.3 * s
				if eyes == "focus":
					r = 2.1 * s
				elif eyes == "wide":
					r = 2.8 * s
				elif eyes == "sad":
					r = 2.2 * s
				Canvas.ellipse(img, c.x, c.y, r, r * 1.06, pal["white"])
				Canvas.ellipse(img, c.x + r * 0.16, c.y + r * 0.14, r * 0.62, r * 0.66, pal["eye"])
				Canvas.ellipse(img, c.x - r * 0.44, c.y - r * 0.52, r * 0.30, r * 0.26, pal["white"])
				if eyes == "wide":
					Canvas.ellipse(img, c.x + r * 0.52, c.y + r * 0.56, r * 0.26, r * 0.24, pal["white"])
				if eyes == "focus":
					Canvas.line(img, c + Vector2(-2.8 * s, -2.9 * s), c + Vector2(2.6 * s, -1.9 * s), pal["white_mid"], 1.5)
				elif eyes == "sad":
					Canvas.line(img, c + Vector2(-2.8 * s, -2.4 * s), c + Vector2(-0.4 * s, -3.2 * s), pal["white_mid"], 1.4)
			"happy":
				Canvas.arc(img, c.x, c.y + 0.6, 2.6 * s, 2.2 * s, 200.0, 340.0, pal["white"], 1.6)
			"closed":
				Canvas.arc(img, c.x, c.y - 0.6, 2.6 * s, 2.2 * s, 20.0, 160.0, pal["white_mid"], 1.6)
			"shut":
				Canvas.line(img, c + Vector2(-2.4 * s, -2.2 * s), c + Vector2(2.4 * s, 2.2 * s), pal["white"], 1.6)
				Canvas.line(img, c + Vector2(2.4 * s, -2.2 * s), c + Vector2(-2.4 * s, 2.2 * s), pal["white"], 1.6)
			"squint":
				Canvas.line(img, c + Vector2(-2.6 * s, 0.2), c + Vector2(2.6 * s, -0.4), pal["white"], 1.7)
				Canvas.ellipse(img, c.x, c.y + 1.0, 1.4 * s, 0.9 * s, pal["white_mid"])
			_:
				Canvas.ellipse(img, c.x, c.y, 2.3 * s, 2.4 * s, pal["white"])
				Canvas.ellipse(img, c.x, c.y + 0.2, 1.4 * s, 1.5 * s, pal["eye"])


## Focinho saliente: volume branco, nariz preto com brilho, filtro e boca.
## `mouth`: `smile`, `open`, `yell`, `chew`, `flat`, `grit`.
static func _draw_muzzle(img: Image, hx: float, hy: float, mouth: String, pal: Dictionary) -> void:
	Canvas.ellipse(img, hx - 9.0, hy + 5.6, 6.8, 5.0, pal["white_mid"])
	Canvas.ellipse(img, hx - 9.6, hy + 4.4, 5.8, 4.4, pal["white"])
	var nx: float = hx - 11.8
	var ny: float = hy + 3.0
	Canvas.ellipse(img, nx, ny - 0.6, 3.1, 2.1, pal["eye"])
	Canvas.tri(img, Vector2(nx - 2.9, ny - 0.6), Vector2(nx + 2.7, ny - 0.6), Vector2(nx, ny + 2.8), pal["eye"])
	Canvas.ellipse(img, nx - 1.1, ny - 1.4, 1.0, 0.7, pal["white"])
	Canvas.line(img, Vector2(nx + 0.2, ny + 2.2), Vector2(nx + 1.0, ny + 4.6), pal["eye"], 1.4)
	var mx: float = nx + 1.0
	var my: float = ny + 4.6
	match mouth:
		"open":
			Canvas.ellipse(img, mx - 0.6, my + 1.6, 3.2, 2.6, pal["eye"])
			Canvas.ellipse(img, mx - 1.0, my + 2.4, 2.2, 1.5, pal["accent"])
			Canvas.ellipse(img, mx - 0.6, my + 0.2, 2.4, 0.8, pal["white"])
		"yell":
			Canvas.ellipse(img, mx - 0.4, my + 2.0, 3.6, 3.0, pal["eye"])
			Canvas.ellipse(img, mx - 0.8, my + 2.8, 2.4, 1.7, pal["accent"])
			Canvas.ellipse(img, mx - 0.6, my + 0.3, 2.8, 0.9, pal["white"])
		"chew":
			Canvas.ellipse(img, mx - 0.8, my + 1.2, 1.8, 1.5, pal["eye"])
		"flat":
			Canvas.line(img, Vector2(mx - 3.2, my + 1.0), Vector2(mx + 2.2, my + 1.2), pal["eye"], 1.4)
		"grit":
			Canvas.line(img, Vector2(mx - 3.2, my + 0.8), Vector2(mx + 2.4, my + 1.0), pal["eye"], 1.4)
			Canvas.line(img, Vector2(mx - 1.4, my + 0.8), Vector2(mx + 2.0, my + 0.9), pal["white"], 1.2)
			Canvas.line(img, Vector2(mx - 1.4, my + 0.2), Vector2(mx - 1.4, my + 1.8), pal["eye"], 1.2)
		_:
			Canvas.arc(img, mx - 0.4, my + 0.4, 3.2, 2.6, 15.0, 150.0, pal["eye"], 1.4)
			Canvas.line(img, Vector2(mx - 3.4, my - 0.4), Vector2(mx - 3.0, my + 1.4), pal["eye"], 1.4)


## Onda de choque do golpe: arcos claros e lascas de folha ao redor do impacto.
static func _draw_shock(img: Image, origin: Vector2, amount: float, seed_value: int, pal: Dictionary) -> void:
	var radius: float = 6.0 + 8.0 * amount
	Canvas.arc(img, origin.x, origin.y, radius * 0.55, radius * 0.46, 130.0, 240.0, pal["white_mid"], 2.4)
	Canvas.arc(img, origin.x, origin.y, radius * 0.55, radius * 0.46, 300.0, 60.0, pal["white_mid"], 2.4)
	Canvas.arc(img, origin.x, origin.y, radius, radius * 0.82, 145.0, 225.0, pal["white"], 2.2)
	Canvas.arc(img, origin.x, origin.y, radius, radius * 0.82, 305.0, 45.0, pal["white"], 2.2)
	for i in 4:
		var hx: int = Canvas.hash(i + 1, 31, seed_value)
		var ang: float = deg_to_rad(-170.0 + float(hx % 150) + (70.0 if i % 2 == 0 else 0.0))
		var reach: float = radius + 1.0 + float(hx % 3)
		var p: Vector2 = origin + Vector2(cos(ang), sin(ang)) * reach
		p.x = clampf(p.x, 5.0, 90.0)
		p.y = clampf(p.y, 5.0, 90.0)
		_leaf(img, p, rad_to_deg(ang), 4.6, 1.6, pal)


## Farelos de bambu: os dois primeiros saem da boca (mastigar no idle);
## os demais voam soltos pelo lado esquerdo (impactos e recuos).
static func _draw_bits(img: Image, count: int, seed_value: int, mouth: Vector2, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 7, 19, seed_value)
		var hy: int = Canvas.hash(i + 7, 53, seed_value)
		var p: Vector2
		var s: float = 2.0
		if i < 2 and count <= 2:
			p = Vector2(mouth.x - 3.0 - float(hx % 7), mouth.y + 1.0 + float(hy % 5))
			s = 1.6 + float(hx % 2) * 0.5
		else:
			p = Vector2(12.0 + float(hx % 28), 42.0 + float(hy % 34))
			s = 2.4 + float(hx % 3) * 0.7
		var deg: float = -150.0 + float(hy % 110)
		_leaf(img, p, deg, s * 2.4, s, pal)


## Nuvem de poeira: bandas nas laterais e na linha do chao.
static func _draw_dust(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 3, 17, seed_value)
		var hy: int = Canvas.hash(i + 3, 47, seed_value)
		var band: int = hx % 3
		var px: float
		var py: float
		var w: float
		var h: float
		if band == 0:
			px = 10.0 + float(hx % 22)
			py = 82.0 - float(hy % 8)
			w = 4.4
			h = 3.0
		elif band == 1:
			px = 71.0 + float(hx % 15)
			py = 82.0 - float(hy % 8)
			w = 4.2
			h = 2.8
		else:
			px = 30.0 + float(hx % 44)
			py = 84.0 + float(hy % 2)
			w = 3.4
			h = 2.4
		Canvas.ellipse(img, px, py, w, h, pal["white_mid"])
		Canvas.ellipse(img, px + w * 0.4, py - h * 0.5, w * 0.55, h * 0.55, pal["white"])
		Canvas.ellipse(img, px - w * 0.5, py + h * 0.3, w * 0.5, h * 0.5, pal["white_dark"])


## "Z"s de sono: sobem em diagonal a partir da cabeca, ficando maiores
## conforme `count` (1..3), com o ultimo em branco cheio.
static func _draw_sleep(img: Image, origin: Vector2, count: int, pal: Dictionary) -> void:
	for i in mini(count, 3):
		var s: float = 4.2 + float(i) * 1.4
		var p: Vector2 = origin + Vector2(7.0 + float(i) * 7.0, -3.0 - float(i) * 6.0)
		var col: Color = pal["white"] if i == count - 1 else pal["white_mid"]
		Canvas.line(img, p, p + Vector2(s, 0.0), col, 1.7)
		Canvas.line(img, p + Vector2(s, 0.0), p + Vector2(0.0, s), col, 1.7)
		Canvas.line(img, p + Vector2(0.0, s), p + Vector2(s, s), col, 1.7)


# ------------------------------------------------------------------ composicao

## Monta o quadro a partir de uma pose: cauda, pernas, tronco, cabeca,
## haste/broto, bracos e efeitos, e fecha com o contorno externo da paleta.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("flash", "")))
	var img := Canvas.new_image(FRAME_SIZE)
	var lean: float = Canvas.f(pose, "lean", 0.0)
	var bob: float = Canvas.f(pose, "bob", 0.0)
	var sink: float = Canvas.f(pose, "sink", 0.0)
	var crouch: float = Canvas.f(pose, "crouch", 0.0)
	var breathe: float = Canvas.f(pose, "breathe", 0.0)
	var squash: float = Canvas.f(pose, "squash", 0.0)
	var stretch: float = Canvas.f(pose, "stretch", 0.0)
	var tilt: float = Canvas.f(pose, "tilt", 0.0)
	var head_x: float = Canvas.f(pose, "head_x", 0.0)
	var head_y: float = Canvas.f(pose, "head_y", 0.0)
	var pole_ang: float = Canvas.f(pose, "pole_ang", -62.0)
	var pole_len: float = Canvas.f(pose, "pole_len", 38.0)
	var grip_at: float = Canvas.f(pose, "grip_at", -7.0)
	var shock: float = Canvas.f(pose, "shock", 0.0)
	var shoot_deg: float = Canvas.f(pose, "shoot_deg", -128.0)
	var shoot_len: float = Canvas.f(pose, "shoot_len", 11.0)
	var bites: int = int(pose.get("bites", 0))
	var bits: int = int(pose.get("bits", 0))
	var dust: int = int(pose.get("dust", 0))
	var sleep: int = int(pose.get("sleep", 0))
	var eyes: String = String(pose.get("eyes", "open"))
	var mouth: String = String(pose.get("mouth", "smile"))
	var ear: String = String(pose.get("ear", "up"))
	var grip: String = String(pose.get("grip", "shoot"))
	var two_hands: bool = bool(pose.get("two_hands", false))
	var pole_front: bool = bool(pose.get("pole_front", false))
	var pole_ground: bool = bool(pose.get("pole_ground", false))

	var bx: float = 55.0 + lean
	var rx: float = 20.0 - 0.6 * sink + 2.0 * squash - 1.6 * stretch
	var ry: float = 18.0 + 0.6 * breathe - 1.4 * crouch - 2.2 * sink - 2.0 * squash + 1.8 * stretch
	var by: float = 62.0 + bob + sink * 10.5 + crouch * 2.6
	var hx: float = bx - 12.0 + head_x - 1.5 * stretch + 1.0 * squash - 2.2 * sink
	var hy: float = by - 26.5 + tilt * 0.7 + head_y + sink * 4.0 + 2.0 * stretch - 1.5 * squash
	var splay: float = 1.2 * crouch + 2.0 * sink

	var pdir := Vector2(cos(deg_to_rad(pole_ang)), sin(deg_to_rad(pole_ang)))
	var pole_pivot := Vector2(bx + 9.0, by - 12.0 + Canvas.f(pose, "pole_pivot_dy", 0.0))
	var pole_base: Vector2 = pole_pivot - pdir * 14.0
	var pole_tip: Vector2 = pole_pivot + pdir * pole_len

	# cauda e perna distante (atras do tronco)
	Canvas.ellipse(img, bx + rx - 3.2, by + ry * 0.44, 4.2, 3.8, pal["white_mid"])
	Canvas.ellipse(img, bx + rx - 3.8, by + ry * 0.40, 2.8, 2.5, pal["white"])
	_draw_leg(img, Vector2(bx + 6.0, by + ry * 0.52), Vector2(bx - 18.0 - splay * 0.8, GROUND_Y - 3.4), true, pal)
	# haste atras do corpo (apoiada no ombro)
	if not pole_front and not pole_ground:
		_draw_pole(img, pole_base, pole_tip, pal)
	_draw_body(img, bx, by, rx, ry, pal)
	# perna proxima
	_draw_leg(img, Vector2(bx + 1.0, by + ry * 0.55), Vector2(bx - 9.0 - splay, GROUND_Y - 2.4), false, pal)
	# cabeca e rosto
	_draw_head(img, hx, hy, ear, pal)
	_draw_muzzle(img, hx, hy, mouth, pal)
	_draw_eyes(img, hx, hy, eyes, pal)
	# haste na frente (golpes) ou caida no chao (derrota)
	if pole_front:
		if pose.has("trail_from") and pose.has("trail_to"):
			_draw_trail(img, pole_pivot, pole_len, Canvas.f(pose, "trail_from", 0.0), Canvas.f(pose, "trail_to", 0.0), pal)
		_draw_pole(img, pole_base, pole_tip, pal)
	if pole_ground:
		_draw_pole(img, Vector2(bx + 11.0, GROUND_Y - 1.0), Vector2(bx - 39.0, GROUND_Y - 6.5), pal)
	# bracos
	var paw_near: Vector2
	if grip == "shoot":
		paw_near = Vector2(hx - 13.0, hy + 9.5)
	elif grip == "none":
		paw_near = Vector2(bx - 9.0, by + ry * 0.55)
	else:
		paw_near = pole_pivot + pdir * grip_at
	_draw_arm(img, Vector2(bx - 3.0, by - 6.0), paw_near, false, pal)
	if two_hands:
		var far_at: float = grip_at + (9.0 if grip_at < 0.0 else -9.0)
		_draw_arm(img, Vector2(bx + 8.0, by - 8.0), pole_pivot + pdir * far_at, true, pal)
	if grip == "shoot":
		_draw_shoot(img, paw_near + Vector2(-0.6, -0.6), shoot_deg, shoot_len, bites, pal)
	# efeitos
	if shock > 0.05:
		var origin: Vector2 = pole_tip
		if String(pose.get("shock_at", "tip")) == "ground":
			origin = Vector2(bx + Canvas.f(pose, "shock_dx", -6.0), GROUND_Y - 5.0)
		_draw_shock(img, origin, shock, seed_value, pal)
	if bits > 0:
		_draw_bits(img, bits, seed_value, Vector2(hx - 13.0, hy + 8.0), pal)
	if dust > 0:
		_draw_dust(img, dust, seed_value, pal)
	if sleep > 0:
		_draw_sleep(img, Vector2(hx + 3.0, hy - 8.0), sleep, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img

