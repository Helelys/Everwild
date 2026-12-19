extends RefCounted
## Arte procedural definitiva do Myrthalis (96x96, 5 animacoes, 31 quadros).
##
## Sapo samurai dos brejos (elemento Agua + Grama): corpo baixo e largo em
## teal, cabeca larga com olhos salientes, papo claro que infla no coaxo,
## boca de sapo e pes com natatorias. Armadura de lirio: kasa de folha de
## lirio (com entalhe, nervuras e a flor rosa na aba), ombreira e saia de
## placas de lirio; cinto de cipo com no' e pontas soltas que balancam.
## Arma: espada de bambu com lamina de agua (crescente azul na borda de
## corte) e gotas escorrendo da ponta. Ataque = corte vertical descendente
## + varredura ascendente, com rastro de agua, onda de choque e respingo;
## derrota = ajoelha apoiado na espada fincada, a poca d'agua cresce e
## sobem bolhas; entrada = pulo do alto com aterrissagem respingando.
##
## Paleta 100% derivada de MONSTER_ART["myrthalis"] em tools/generate_pixel_art.gd
## (rampa teal/agua, belly, eye, accent rosa) + ancoras de folha/bambu de
## scripts/art/palette.gd (FOREST_LEAF_*, MOSS*, LEAF_DARK, LEAF_HIGHLIGHT,
## FLOWER_PINK, FLOWER_PINK_CENTER, ELEM_WATER); nenhum hex novo.
##
## Contrato (o mesmo de tools/ravok_art.gd):
## - `const ANIMATIONS: Array[Dictionary]` com "name", "row", "frames", "fps", "loop"
## - `static func anim_index(anim_name) -> int`
## - `static func frame_count(index) -> int`
## - `static func frame(index, frame_index) -> Image`
## - determinismo total: Image + Canvas.set_pixel, sem RNG, sem antialias

const Canvas := preload("res://tools/creature_canvas.gd")

const FRAME_SIZE := 96
const SHEET_COLUMNS := 8
const SHEET_ROWS := 5
const ART_DIR := "res://art/myrthalis/"
const SHEET_PATH := "res://art/myrthalis/myrthalis_sheet.png"
const FRAMES_PATH := "res://art/myrthalis/myrthalis_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"myrthalis"
const GROUND_Y := 84.5

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 6.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 8, "fps": 12.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 7, "fps": 9.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const KEY_FRAMES: Array[int] = [2, 3, 0, 6, 4]

# Paleta: rampa MONSTER_ART["myrthalis"] (teal/agua/rosa) + folhas e flor de
# scripts/art/palette.gd (FOREST_LEAF_*, MOSS*, FLOWER_PINK_CENTER, ELEM_WATER).
const PAL := {
	"outline": Color("102a2a"),
	"eye": Color("0e2020"),
	"teal_deep": Color("1d4f52"),
	"teal_dark": Color("27706e"),
	"teal_mid": Color("3a938a"),
	"teal_light": Color("62b8a8"),
	"teal_hi": Color("b0e8d8"),
	"belly": Color("e8fff4"),
	"accent": Color("f0a8c0"),
	"pink": Color("e87ba6"),
	"gold": Color("ffd95e"),
	"leaf_deep": Color("1f4529"),
	"leaf_dark": Color("2a5e35"),
	"leaf_mid": Color("377a42"),
	"leaf_light": Color("4f9a52"),
	"leaf_hi": Color("74b968"),
	"bamboo_dark": Color("2b5a30"),
	"bamboo_mid": Color("4d8a3f"),
	"bamboo_light": Color("66a84f"),
	"bamboo_hi": Color("74bd5c"),
	"water": Color("7cc8ff"),
	"water_hi": Color("b0e8d8"),
	"water_white": Color("e8fff4"),
}


const POSES := [
	# idle: respira, o papo infla no coaxo, os olhos piscam, gotas escorrem
	[
		{},
		{"breathe": 0.5, "bob": -0.5, "tilt": -0.4, "sac": 0.25, "sword_ang": -56.0, "drops": 1},
		{"breathe": 1.0, "bob": -0.9, "tilt": -0.8, "sac": 1.0, "eyes": "happy", "mouth": "open", "sword_ang": -54.0, "hat_tilt": 2.0, "drops": 1},
		{"breathe": 0.6, "bob": -0.4, "sac": 0.3, "eyes": "closed", "sword_ang": -58.0, "hat_tilt": -1.0},
		{"breathe": 0.2, "bob": 0.3, "tilt": 0.6, "eyes": "open", "sword_ang": -60.0, "hat_tilt": -2.0, "drops": 1},
		{"tilt": 0.2, "sac": 0.15, "sword_ang": -57.0},
	],
	# attack: corte vertical descendente + varredura ascendente, rastro e respingo
	[
		{"crouch": 0.35, "lean": 1.0, "sword_ang": -72.0, "sword_len": 26.0, "eyes": "focus", "mouth": "flat", "hat_tilt": 1.5, "far_dx": -18.0, "far_dy": -2.0},
		{"crouch": 0.55, "lean": 1.8, "sword_ang": -104.0, "sword_len": 28.0, "eyes": "focus", "mouth": "grit", "hat_tilt": 2.5, "far_dx": -20.0, "far_dy": -4.0, "drops": 1},
		{"crouch": 0.15, "lean": -2.2, "sword_ang": -190.0, "sword_front": true, "sword_len": 34.0, "trail_from": -112.0, "trail_to": -192.0, "eyes": "focus", "mouth": "open", "hat_tilt": -2.0, "far_dx": -10.0, "far_dy": 14.0, "drops": 2},
		{"lean": -3.0, "crouch": 0.5, "sword_ang": -208.0, "sword_front": true, "sword_len": 34.0, "trail_from": -172.0, "trail_to": -206.0, "shock": 1.0, "shock_at": "ground", "shock_dx": -26.0, "splash": 3, "drops": 3, "squash": 0.3, "eyes": "focus", "mouth": "grit", "far_dx": -18.0, "far_dy": 2.0},
		{"lean": -2.0, "crouch": 0.3, "bob": -0.6, "sword_ang": -204.0, "sword_front": true, "sword_len": 34.0, "trail_from": -212.0, "trail_to": -198.0, "shock": 0.35, "shock_at": "ground", "shock_dx": -26.0, "splash": 2, "drops": 2, "eyes": "open", "mouth": "open", "far_dx": -14.0, "far_dy": 8.0},
		{"crouch": 0.45, "lean": 1.2, "sword_ang": -86.0, "sword_len": 26.0, "eyes": "focus", "mouth": "flat", "hat_tilt": 2.0, "far_dx": -20.0, "far_dy": -2.0},
		{"lean": -2.6, "crouch": 0.2, "sword_ang": -196.0, "sword_front": true, "sword_len": 34.0, "trail_from": -98.0, "trail_to": -200.0, "shock": 0.9, "shock_at": "ground", "shock_dx": -24.0, "splash": 3, "drops": 3, "squash": 0.25, "eyes": "focus", "mouth": "grit", "far_dx": -12.0, "far_dy": 10.0},
		{"crouch": 0.15, "lean": 0.4, "bob": -0.5, "stretch": 0.1, "sword_ang": -62.0, "sword_len": 34.0, "eyes": "happy", "mouth": "smile", "splash": 1, "drops": 1, "far_dx": -14.0, "far_dy": 6.0},
	],
	# hit: recua com o corpo, a kasa voa para tras, gotas e cipos chicoteiam
	[
		{"lean": 3.4, "bob": -1.8, "tilt": -2.0, "crouch": 0.3, "sword_ang": -38.0, "sword_len": 24.0, "eyes": "shut", "mouth": "yell", "hat_tilt": -7.0, "flash": "full", "drops": 3, "vine": -1.0, "far_dx": -16.0, "far_dy": -8.0},
		{"lean": 4.2, "bob": -0.8, "tilt": -1.0, "crouch": 0.45, "sword_ang": -44.0, "sword_len": 24.0, "eyes": "shut", "mouth": "open", "hat_tilt": -5.0, "flash": "half", "drops": 2, "vine": -0.6, "far_dx": -14.0, "far_dy": -4.0},
		{"lean": 2.2, "crouch": 0.2, "sword_ang": -50.0, "sword_len": 28.0, "eyes": "squint", "mouth": "flat", "hat_tilt": -2.5, "drops": 1, "vine": 0.4, "far_dx": -8.0, "far_dy": 6.0},
		{"lean": 0.8, "sword_ang": -54.0, "sword_len": 32.0, "eyes": "open", "hat_tilt": 0.0, "drops": 1, "far_dx": -4.0, "far_dy": 10.0},
	],
	# defeat: ajoelha apoiado na espada fincada; o papo esvazia, poe a poca e bolhas
	[
		{"lean": 2.0, "sink": 0.15, "tilt": 2.0, "sword_ang": -30.0, "sword_len": 26.0, "eyes": "shut", "mouth": "open", "hat_tilt": 4.0, "flash": "half", "splash": 1, "far_dx": -10.0, "far_dy": 12.0},
		{"lean": 2.6, "sink": 0.32, "tilt": 3.0, "sword_ang": -14.0, "sword_len": 22.0, "eyes": "shut", "mouth": "open", "hat_tilt": 6.0, "drops": 2, "far_dx": -12.0, "far_dy": 14.0},
		{"lean": 2.0, "sink": 0.55, "tilt": 2.6, "sword_plant": true, "plant_dx": -34.0, "sword_ang": 96.0, "sword_len": 28.0, "eyes": "shut", "mouth": "flat", "hat_tilt": 8.0, "puddle": 0.4, "far_dx": -14.0, "far_dy": 16.0},
		{"lean": 1.6, "sink": 0.72, "tilt": 3.0, "sword_plant": true, "plant_dx": -34.0, "sword_ang": 94.0, "sword_len": 28.0, "eyes": "closed", "mouth": "flat", "hat_tilt": 9.0, "puddle": 0.6, "bubbles": 1, "far_dx": -14.0, "far_dy": 17.0},
		{"lean": 1.2, "sink": 0.86, "tilt": 3.4, "breathe": 0.5, "sword_plant": true, "plant_dx": -34.0, "sword_ang": 93.0, "sword_len": 28.0, "eyes": "closed", "mouth": "open", "hat_tilt": 10.0, "puddle": 0.75, "bubbles": 2, "drops": 1, "far_dx": -15.0, "far_dy": 18.0},
		{"lean": 0.8, "sink": 0.96, "tilt": 3.6, "bob": 0.4, "breathe": 1.0, "sword_plant": true, "plant_dx": -34.0, "sword_ang": 92.0, "sword_len": 28.0, "eyes": "closed", "mouth": "open", "hat_tilt": 10.5, "puddle": 0.9, "bubbles": 2, "far_dx": -15.0, "far_dy": 18.0},
		{"lean": 0.6, "sink": 1.0, "tilt": 3.8, "bob": 0.7, "breathe": 0.6, "sword_plant": true, "plant_dx": -34.0, "sword_ang": 92.0, "sword_len": 28.0, "eyes": "closed", "mouth": "smile", "hat_tilt": 11.0, "puddle": 1.0, "bubbles": 3, "far_dx": -15.0, "far_dy": 18.0},
	],
	# entrance: pula do alto com a espada erguida, aterrissa respingando e assenta
	[
		{"bob": -8.0, "stretch": 0.18, "crouch": 0.6, "sword_ang": -78.0, "sword_len": 30.0, "eyes": "wide", "mouth": "open", "hat_tilt": -3.0, "far_dx": -10.0, "far_dy": -14.0, "drops": 1},
		{"bob": -4.0, "stretch": 0.1, "crouch": 0.35, "sword_ang": -72.0, "sword_len": 32.0, "eyes": "wide", "mouth": "open", "hat_tilt": -2.0, "far_dx": -12.0, "far_dy": -10.0},
		{"squash": 0.36, "crouch": 0.6, "sword_ang": -86.0, "sword_len": 26.0, "sword_front": true, "eyes": "shut", "mouth": "flat", "hat_tilt": 2.0, "splash": 4, "shock": 0.6, "shock_at": "ground", "puddle": 0.35, "drops": 2, "far_dx": -16.0, "far_dy": 10.0},
		{"bob": -1.2, "stretch": 0.14, "crouch": -0.15, "sword_ang": -78.0, "sword_len": 34.0, "sword_front": true, "eyes": "happy", "mouth": "open", "hat_tilt": -1.0, "splash": 1, "puddle": 0.2, "far_dx": -16.0, "far_dy": 2.0},
		{"crouch": -0.05, "squash": 0.08, "sword_ang": -66.0, "sword_len": 36.0, "sword_front": true, "eyes": "happy", "mouth": "smile", "puddle": 0.1, "far_dx": -10.0, "far_dy": 6.0},
		{"sword_ang": -58.0, "sword_len": 34.0, "tilt": 0.2, "eyes": "open", "drops": 1},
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
		pal["teal_deep"] = PAL["teal_dark"]
		pal["teal_dark"] = PAL["teal_mid"]
		pal["teal_mid"] = PAL["teal_light"]
		pal["teal_light"] = PAL["teal_hi"]
		pal["leaf_deep"] = PAL["leaf_dark"]
		pal["leaf_dark"] = PAL["leaf_mid"]
		pal["leaf_mid"] = PAL["leaf_light"]
	elif flash == "full":
		pal["outline"] = PAL["belly"]
		pal["teal_deep"] = PAL["teal_mid"]
		pal["teal_dark"] = PAL["teal_mid"]
		pal["teal_mid"] = PAL["teal_hi"]
		pal["teal_light"] = PAL["teal_hi"]
		pal["leaf_deep"] = PAL["leaf_mid"]
		pal["leaf_dark"] = PAL["leaf_mid"]
		pal["leaf_mid"] = PAL["leaf_hi"]
		pal["leaf_light"] = PAL["leaf_hi"]
		pal["bamboo_mid"] = PAL["bamboo_hi"]
		pal["bamboo_light"] = PAL["bamboo_hi"]
		pal["accent"] = PAL["belly"]
		pal["pink"] = PAL["belly"]
		pal["water"] = PAL["water_hi"]
	return pal


static func _rot(p: Vector2, origin: Vector2, deg: float) -> Vector2:
	var rad: float = deg_to_rad(deg)
	var cos_a: float = cos(rad)
	var sin_a: float = sin(rad)
	var d: Vector2 = p - origin
	return Vector2(origin.x + d.x * cos_a - d.y * sin_a, origin.y + d.x * sin_a + d.y * cos_a)


# -------------------------------------------------------------- folhas e flor

## Folha de lirio: disco achatado com sombra, aba clara, nervuras radiais e o
## entalhe em V apontando para `notch_deg` (graus na tela).
static func _lily_pad(img: Image, c: Vector2, r: float, flat: float, notch_deg: float,
		pal: Dictionary) -> void:
	Canvas.ellipse(img, c.x, c.y, r, r * flat, pal["leaf_mid"])
	Canvas.ellipse(img, c.x + r * 0.10, c.y + r * flat * 0.46, r * 0.86, r * flat * 0.56, pal["leaf_dark"])
	Canvas.arc(img, c.x, c.y, r - r * 0.12, r * flat - r * flat * 0.14, 192.0, 330.0, pal["leaf_light"], maxf(1.0, r * 0.20))
	Canvas.arc(img, c.x, c.y, r - r * 0.32, r * flat - r * flat * 0.32, 202.0, 322.0, pal["leaf_hi"], maxf(0.8, r * 0.13))
	for i in 4:
		var a: float = deg_to_rad(notch_deg + 48.0 + float(i) * 68.0)
		var p: Vector2 = c + Vector2(cos(a) * r * 0.92, sin(a) * r * flat * 0.92)
		Canvas.line(img, c, p, pal["leaf_dark"], 0.9)
	var na: float = deg_to_rad(notch_deg)
	Canvas.polygon(img, [
		c,
		c + Vector2(cos(na - 0.28), sin(na - 0.28) * flat) * r * 1.06,
		c + Vector2(cos(na + 0.28), sin(na + 0.28) * flat) * r * 1.06,
	], pal["leaf_deep"])


## Flor de lirio rosa (5 petalas em volta do miolo dourado).
static func _flower(img: Image, c: Vector2, r: float, seed_value: int, pal: Dictionary) -> void:
	for i in 5:
		var a: float = deg_to_rad(-92.0 + float(i) * 72.0 + float(seed_value % 3) * 4.0)
		var p: Vector2 = c + Vector2(cos(a), sin(a) * 0.72) * r * 0.62
		Canvas.ellipse(img, p.x, p.y, r * 0.46, r * 0.34, pal["accent"])
		Canvas.ellipse(img, p.x - r * 0.10, p.y - r * 0.10, r * 0.24, r * 0.16, pal["pink"])
	Canvas.ellipse(img, c.x, c.y, r * 0.34, r * 0.30, pal["gold"])


## Kasa de folha de lirio: cone achatado sobre a cabeca, aba clara com
## nervuras, entalhe na frente e a flor rosa na aba direita.
static func _draw_kasa(img: Image, c: Vector2, r: float, tilt_deg: float, pal: Dictionary) -> void:
	var apex_u: Vector2 = c + Vector2(-r * 0.10, -r * 0.84)
	var left_u: Vector2 = c + Vector2(-r, 0.02 * r)
	var right_u: Vector2 = c + Vector2(r * 0.98, -0.10 * r)
	var apex: Vector2 = _rot(apex_u, c, tilt_deg)
	var left: Vector2 = _rot(left_u, c, tilt_deg)
	var right: Vector2 = _rot(right_u, c, tilt_deg)
	# parte de baixo (sombra)
	Canvas.ellipse(img, c.x, c.y, r, r * 0.30, pal["leaf_deep"])
	# cone
	Canvas.polygon(img, [apex, left, _rot(c + Vector2(-r * 0.50, r * 0.22), c, tilt_deg),
		_rot(c + Vector2(r * 0.18, r * 0.28), c, tilt_deg), right], pal["leaf_mid"])
	Canvas.polygon(img, [apex,
		_rot(apex_u.lerp(left_u, 0.62) + Vector2(0.0, -1.0), c, tilt_deg),
		_rot(c + Vector2(-r * 0.34, r * 0.04), c, tilt_deg)], pal["leaf_light"])
	Canvas.polygon(img, [apex,
		_rot(apex_u.lerp(left_u, 0.40) + Vector2(1.2, 0.0), c, tilt_deg),
		_rot(c + Vector2(-r * 0.46, -r * 0.20), c, tilt_deg)], pal["leaf_hi"])
	# nervuras
	for i in 5:
		var t: float = 0.16 + float(i) * 0.17
		var rim_u: Vector2 = left_u.lerp(right_u, t) + Vector2(0.0, r * 0.20)
		Canvas.line(img, apex, _rot(rim_u, c, tilt_deg), pal["leaf_dark"], 1.0)
	# aba clara da frente
	Canvas.arc(img, c.x, c.y, r - r * 0.06, r * 0.28, 14.0, 166.0, pal["leaf_light"], maxf(1.2, r * 0.14))
	Canvas.arc(img, c.x, c.y, r - r * 0.26, r * 0.20, 26.0, 152.0, pal["leaf_hi"], maxf(0.9, r * 0.09))
	# entalhe do lirio na frente esquerda
	Canvas.polygon(img, [
		_rot(c + Vector2(-r * 0.56, r * 0.16), c, tilt_deg),
		_rot(c + Vector2(-r * 0.34, r * 0.34), c, tilt_deg),
		_rot(c + Vector2(-r * 0.18, r * 0.20), c, tilt_deg),
	], pal["leaf_deep"])
	# flor na aba
	_flower(img, _rot(c + Vector2(r * 0.50, r * 0.06), c, tilt_deg), maxf(4.6, r * 0.38), 0, pal)


# ------------------------------------------------------------ espada de agua

## Espada de bambu com lamina de agua: cabo enrolado, tsuba, haste de bambu
## com nos e crescente azul na borda de corte (`-perp`). `pivot` = mao.
static func _draw_sword(img: Image, pivot: Vector2, deg: float, blade_len: float,
		pal: Dictionary) -> void:
	var rad: float = deg_to_rad(deg)
	var dir := Vector2(cos(rad), sin(rad))
	var perp: Vector2 = dir.orthogonal()
	var pommel: Vector2 = pivot - dir * 6.5
	var guard: Vector2 = pivot + dir * 2.5
	var tip: Vector2 = guard + dir * maxf(6.0, blade_len)
	# cabo enrolado
	Canvas.line(img, pommel, guard, pal["teal_deep"], 4.4)
	Canvas.line(img, pommel, guard, pal["teal_dark"], 3.0)
	for i in 3:
		var cp: Vector2 = pommel.lerp(guard, 0.20 + float(i) * 0.29)
		Canvas.line(img, cp - perp * 1.9, cp + perp * 1.9, pal["teal_mid"], 1.0)
	Canvas.ellipse(img, pommel.x, pommel.y, 2.3, 2.3, pal["teal_hi"])
	# haste de bambu
	Canvas.line(img, guard, tip, pal["bamboo_dark"], 4.4)
	Canvas.line(img, guard, tip, pal["bamboo_light"], 3.2)
	Canvas.line(img, guard + perp * 0.9, tip + perp * 0.9, pal["bamboo_mid"], 1.8)
	Canvas.line(img, guard - perp * 0.9, tip - perp * 0.9, pal["bamboo_hi"], 1.2)
	var nodes: int = maxi(2, int(blade_len / 8.0))
	for i in range(1, nodes + 1):
		var np: Vector2 = guard.lerp(tip, float(i) / float(nodes + 1))
		Canvas.line(img, np - perp * 2.2, np + perp * 2.2, pal["bamboo_dark"], 1.4)
	# lamina de agua (crescente na borda de corte)
	var mid: Vector2 = guard.lerp(tip, 0.55)
	Canvas.polygon(img, [guard + dir * 1.2 - perp * 1.6, mid - perp * 5.2, tip, mid - perp * 1.4],
		pal["water"])
	Canvas.polygon(img, [guard + dir * 3.2 - perp * 1.8, mid - perp * 4.2, tip - dir * 1.4,
		mid - perp * 2.2], pal["water_hi"])
	Canvas.line(img, guard + dir * 2.0 - perp * 2.6, mid - perp * 4.4, pal["water_hi"], 1.1)
	Canvas.line(img, mid - perp * 4.6, tip, pal["water_white"], 1.1)
	# tsuba (guarda)
	Canvas.line(img, guard - perp * 3.8, guard + perp * 3.8, pal["teal_deep"], 3.2)
	Canvas.line(img, guard - perp * 3.8, guard + perp * 3.8, pal["teal_mid"], 1.4)


## Rastro de agua do golpe: arcos grossos em camadas + gotas soltas.
static func _draw_trail(img: Image, pivot: Vector2, radius: float, deg_from: float,
		deg_to: float, pal: Dictionary) -> void:
	Canvas.arc(img, pivot.x, pivot.y, radius, radius, deg_from, deg_to, pal["water"], 4.6)
	Canvas.arc(img, pivot.x, pivot.y, radius - 1.4, radius - 1.4, deg_from + 5.0, deg_to - 5.0,
		pal["water_hi"], 2.8)
	Canvas.arc(img, pivot.x, pivot.y, radius + 1.6, radius + 1.6, deg_from + 9.0, deg_to - 8.0,
		pal["water_white"], 1.2)
	for i in 4:
		var t: float = (float(i) + 0.5) / 4.0
		var a: float = deg_to_rad(lerpf(deg_from, deg_to, t))
		var reach: float = radius - 6.4 - float(i % 2) * 4.4
		var px: float = clampf(pivot.x + cos(a) * reach, 6.0, 89.0)
		var py: float = clampf(pivot.y + sin(a) * reach, 6.0, 90.0)
		Canvas.ellipse(img, px, py, 1.8, 1.8, pal["water"])
		Canvas.ellipse(img, px - 0.5, py - 0.5, 0.8, 0.8, pal["water_hi"])


## Onda de choque d'agua no impacto: dois pares de arcos + gotas lancadas.
static func _draw_shock(img: Image, origin: Vector2, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	var radius: float = 6.0 + 9.0 * amount
	# dois aneis achatados de onda na poça (metade de cima e metade de baixo)
	Canvas.arc(img, origin.x, origin.y, radius, radius * 0.34, 188.0, 352.0, pal["water"], 2.2)
	Canvas.arc(img, origin.x, origin.y, radius, radius * 0.34, 8.0, 172.0, pal["water"], 2.0)
	Canvas.arc(img, origin.x, origin.y, radius * 0.56, radius * 0.20, 194.0, 346.0, pal["water_hi"], 1.9)
	Canvas.arc(img, origin.x, origin.y, radius * 0.56, radius * 0.20, 14.0, 166.0, pal["water_hi"], 1.7)
	# linguas d'agua subindo do impacto
	for i in 4:
		var hx: int = Canvas.hash(i + 2, 37, seed_value)
		var px: float = clampf(origin.x - radius * 0.62 + float(hx % 9) * radius * 0.16, 7.0, 88.0)
		var py: float = clampf(origin.y - 3.0 - float(hx % 4) * 2.2 - float(i % 2) * 1.6, 8.0, 88.0)
		Canvas.ellipse(img, px, py, 1.7, 2.4, pal["water"])
		Canvas.ellipse(img, px - 0.5, py - 0.7, 0.8, 0.9, pal["water_hi"])


## Poca d'agua que cresce no chao durante a derrota.
static func _draw_puddle(img: Image, bx: float, amount: float, pal: Dictionary) -> void:
	var rx: float = 14.0 + 11.0 * amount
	var ry: float = 2.6 + 1.5 * amount
	Canvas.ellipse(img, bx - 2.0, GROUND_Y - 1.2, rx, ry, pal["teal_mid"])
	Canvas.ellipse(img, bx - 4.0, GROUND_Y - 1.8, rx * 0.84, ry * 0.68, pal["teal_light"])
	Canvas.ellipse(img, bx - 8.0, GROUND_Y - 2.4, rx * 0.46, ry * 0.36, pal["water_hi"])
	Canvas.arc(img, bx - 2.0, GROUND_Y - 1.2, rx * 0.90, ry * 0.90, 198.0, 342.0, pal["water_hi"], 1.2)
	Canvas.arc(img, bx - 2.0, GROUND_Y - 1.2, rx * 0.56, ry * 0.62, 212.0, 330.0, pal["water"], 1.0)


## Gotas escorrendo da ponta da lamina.
static func _draw_drops(img: Image, count: int, tip: Vector2, seed_value: int,
		pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 11, 29, seed_value)
		var px: float = clampf(tip.x - 2.4 + float(hx % 7) * 0.9 + float(i) * 1.6, 6.0, 89.0)
		var py: float = clampf(tip.y + 3.0 + float(i) * 4.2 + float(hx % 3), 6.0, 90.0)
		Canvas.ellipse(img, px, py, 1.5, 2.1, pal["water"])
		Canvas.ellipse(img, px - 0.4, py - 0.7, 0.7, 0.8, pal["water_hi"])


## Respingo rasante no chao: gotas e linguas d'agua espalhadas para os lados.
static func _draw_splash(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 5, 23, seed_value)
		var side: int = hx % 2
		var px: float = (16.0 + float(hx % 20)) if side == 0 else (74.0 + float(hx % 14))
		var py: float = 85.0 - float((hx >> 3) % 13)
		var s: float = 1.5 + float((hx >> 5) % 3) * 0.5
		Canvas.polygon(img, [Vector2(px, py - s * 1.9), Vector2(px - s * 0.9, py + s * 0.6),
			Vector2(px + s * 0.9, py + s * 0.6)], pal["water"])
		Canvas.ellipse(img, px, py + s * 0.4, s * 0.9, s * 0.8, pal["water"])
		Canvas.ellipse(img, px - s * 0.3, py - s * 0.4, s * 0.4, s * 0.5, pal["water_hi"])
		if i % 3 == 0:
			Canvas.ellipse(img, clampf(px + (4.0 if side == 0 else -4.0), 7.0, 88.0), py + 2.4,
				1.4, 1.2, pal["water_hi"])


## Bolhas subindo do papo na derrota (ate' 3), com brilho.
static func _draw_bubbles(img: Image, origin: Vector2, count: int, seed_value: int,
		pal: Dictionary) -> void:
	for i in mini(count, 3):
		var r: float = 2.0 + float(i) * 0.8
		var px: float = clampf(origin.x - 8.0 - float(i) * 5.0 - float((seed_value + i * 3) % 4), 7.0, 88.0)
		var py: float = clampf(origin.y - 2.0 - float(i) * 7.0, 7.0, 89.0)
		Canvas.ring(img, px, py, r + 0.8, r + 0.8, 1.3, pal["water_hi"])
		Canvas.ellipse(img, px, py, r, r, pal["water"])
		Canvas.ellipse(img, px - r * 0.35, py - r * 0.35, 0.8, 0.8, pal["water_white"])


# -------------------------------------------------------------- corpo do sapo

## Braco curto de sapo: tubo teal com luz no topo e mao arredondada.
static func _draw_arm(img: Image, shoulder: Vector2, paw: Vector2, far: bool,
		pal: Dictionary) -> void:
	var skin: Color = pal["teal_dark"] if far else pal["teal_light"]
	var skin_hi: Color = pal["teal_mid"] if far else pal["teal_hi"]
	var delta: Vector2 = paw - shoulder
	var length: float = maxf(1.0, delta.length())
	var perp: Vector2 = delta.orthogonal() / length
	var bend: float = 2.0 if far else 2.6
	var ctrl: Vector2 = shoulder.lerp(paw, 0.5) + perp * bend
	var r0: float = 3.8 if far else 4.6
	if not far:
		# sombra por baixo: separa o braco do tronco teal
		Canvas.bezier_tube(img, shoulder + Vector2(0.4, 1.5), ctrl + Vector2(0.4, 1.6),
			paw + Vector2(0.4, 1.3), r0 + 0.5, r0 * 0.86, pal["teal_dark"])
	Canvas.bezier_tube(img, shoulder, ctrl, paw, r0, r0 * 0.82, skin)
	Canvas.bezier_tube(img, shoulder + Vector2(-0.4, -1.0), ctrl + Vector2(-0.4, -1.1),
		paw + Vector2(-0.3, -0.8), r0 * 0.40, r0 * 0.30, skin_hi)
	Canvas.ellipse(img, paw.x, paw.y, r0 * 0.95, r0 * 0.88, skin)
	Canvas.ellipse(img, paw.x - 0.8, paw.y - 1.0, r0 * 0.44, r0 * 0.34, skin_hi)


## Perna de sapo: coxa volumosa, canela e pe' com natatoria (3 dedos + membrana).
static func _draw_leg(img: Image, hip: Vector2, foot: Vector2, far: bool,
		pal: Dictionary) -> void:
	var skin: Color = pal["teal_deep"] if far else pal["teal_dark"]
	var skin_hi: Color = pal["teal_dark"] if far else pal["teal_mid"]
	var web: Color = pal["teal_dark"] if far else pal["teal_light"]
	var knee: Vector2 = hip.lerp(foot, 0.52) + Vector2(3.4, -1.8)
	var ankle: Vector2 = Vector2(foot.x + 2.4, foot.y - 1.0)
	Canvas.bezier_tube(img, hip, knee, ankle, 5.4, 3.4, skin)
	Canvas.bezier_tube(img, hip + Vector2(-0.6, -1.6), knee + Vector2(-0.6, -1.6),
		ankle + Vector2(-0.4, -1.2), 3.2, 1.6, skin_hi)
	Canvas.ellipse(img, hip.x, hip.y, 7.8, 6.4, skin)
	Canvas.ellipse(img, hip.x - 1.4, hip.y - 1.8, 4.2, 2.6, skin_hi)
	# pe' com natatoria: membrana primeiro, dedos por cima
	var tips: Array[Vector2] = []
	for i in 3:
		var a: float = deg_to_rad(148.0 + float(i) * 30.0)
		tips.append(Vector2(foot.x + cos(a) * 6.8, foot.y + sin(a) * 3.4 + 0.8))
	Canvas.polygon(img, [Vector2(foot.x - 1.6, foot.y - 1.4), tips[0], tips[1], tips[2]], web)
	Canvas.ellipse(img, foot.x, foot.y, 6.4, 2.9, skin)
	for i in 3:
		Canvas.line(img, Vector2(foot.x - 1.6, foot.y), tips[i], skin, 2.0)
		Canvas.ellipse(img, tips[i].x, tips[i].y, 1.5, 1.4, skin)
		Canvas.ellipse(img, tips[i].x - 0.3, tips[i].y - 0.4, 0.7, 0.6, skin_hi)
	Canvas.ellipse(img, foot.x + 0.6, foot.y - 0.8, 4.4, 1.5, skin_hi)


## Torso: elipse teal com dorso escuro, barriga clara (peito/garganta) e luz.
static func _draw_body(img: Image, bx: float, by: float, rx: float, ry: float,
		pal: Dictionary) -> void:
	var clip := Canvas.mask_ellipse(bx, by, rx, ry)
	Canvas.paint_in(img, clip, pal["teal_mid"])
	Canvas.ellipse_in(img, clip, bx + rx * 0.44, by + ry * 0.28, rx * 0.88, ry * 0.94, pal["teal_dark"])
	Canvas.ellipse_in(img, clip, bx + rx * 0.84, by - ry * 0.12, rx * 0.42, ry * 0.82, pal["teal_deep"])
	Canvas.ellipse_in(img, clip, bx - rx * 0.40, by + ry * 0.12, rx * 0.64, ry * 0.82, pal["belly"])
	Canvas.ellipse_in(img, clip, bx - rx * 0.44, by + ry * 0.64, rx * 0.52, ry * 0.26, pal["teal_hi"])
	Canvas.ellipse_in(img, clip, bx - rx * 0.08, by - ry * 0.74, rx * 0.58, ry * 0.24, pal["teal_light"])
	Canvas.arc_in(img, clip, bx, by, rx * 0.94, ry * 0.94, 200.0, 330.0, pal["teal_light"], 1.4)


## Saia de placas de lirio (kusazuri): tres folhas redondas com entalhe.
static func _draw_skirt(img: Image, bx: float, by: float, ry: float, wave: float,
		pal: Dictionary) -> void:
	var y: float = by + ry * 0.54
	_lily_pad(img, Vector2(bx + 12.4, y - 1.0), 6.6, 0.86, 8.0, pal)
	_lily_pad(img, Vector2(bx + 0.4, y + 3.0), 7.2, 0.88, 96.0, pal)
	_lily_pad(img, Vector2(bx - 12.2, y + 0.6 + wave * 0.8), 6.8, 0.86, 190.0, pal)


## Cinto de cipo com no' e duas pontas soltas que balancam.
static func _draw_vine(img: Image, bx: float, by: float, rx: float, ry: float, wave: float,
		pal: Dictionary) -> void:
	var a := Vector2(bx - rx * 0.88, by + ry * 0.08)
	var b := Vector2(bx + rx * 0.66, by + ry * 0.24)
	var ctrl := Vector2(bx - rx * 0.10, by + ry * 0.38)
	Canvas.bezier_tube(img, a, ctrl, b, 2.1, 1.7, pal["leaf_dark"])
	Canvas.bezier_tube(img, a + Vector2(0.0, -0.8), ctrl + Vector2(0.0, -0.8),
		b + Vector2(0.0, -0.7), 0.9, 0.8, pal["leaf_light"])
	var knot := Vector2(bx - rx * 0.34, by + ry * 0.30)
	for i in 2:
		var base_p := knot + Vector2(-1.4 - float(i) * 2.2, 1.8)
		var sway: float = wave * (3.6 + float(i) * 1.6) + float(i) * 1.2
		var end_p := base_p + Vector2(-2.6 - float(i) * 1.4 + sway, 9.0 + float(i) * 3.0)
		var tctrl := base_p.lerp(end_p, 0.5) + Vector2(sway * 0.5 + 1.4, 0.0)
		Canvas.bezier_tube(img, base_p, tctrl, end_p, 1.7, 1.0, pal["leaf_dark"])
		Canvas.bezier_tube(img, base_p + Vector2(-0.5, 0.2), tctrl + Vector2(-0.5, 0.2),
			end_p + Vector2(-0.4, 0.2), 0.7, 0.5, pal["leaf_light"])
	Canvas.ellipse(img, knot.x, knot.y, 3.2, 2.8, pal["leaf_mid"])
	Canvas.ellipse(img, knot.x - 0.6, knot.y - 0.7, 1.6, 1.2, pal["leaf_hi"])


# ------------------------------------------------------------- cabeca do sapo

## Cabeca larga de sapo: papo claro que infla no coaxo, boca rasgada e pele em
## camadas. Os olhos ficam por fora (desenhados depois da kasa).
static func _draw_head(img: Image, hx: float, hy: float, mouth: String, sac: float,
		pal: Dictionary) -> void:
	# papo (saco vocal) por baixo da boca; infla no coaxo
	var sw: float = 9.0 + 1.0 * sac
	var sh: float = 4.6 + 4.0 * sac
	Canvas.ellipse(img, hx - 5.6, hy + 11.6 + 2.4 * sac, sw, sh, pal["belly"])
	Canvas.ellipse(img, hx - 5.2, hy + 13.6 + 3.2 * sac, sw * 0.84, sh * 0.56, pal["teal_hi"])
	Canvas.ellipse(img, hx - 8.6, hy + 8.6 + 1.4 * sac, 3.6, 1.8 + 0.8 * sac, pal["belly"])
	# cabeca
	var clip := Canvas.mask_ellipse(hx, hy, 16.5, 11.0)
	Canvas.paint_in(img, clip, pal["teal_mid"])
	Canvas.ellipse_in(img, clip, hx + 5.4, hy + 6.4, 15.0, 8.0, pal["teal_dark"])
	Canvas.ellipse_in(img, clip, hx + 12.4, hy - 0.6, 6.0, 9.0, pal["teal_deep"])
	Canvas.ellipse_in(img, clip, hx - 4.4, hy - 3.0, 14.0, 8.2, pal["teal_light"])
	Canvas.ellipse_in(img, clip, hx - 8.4, hy - 5.0, 6.2, 2.6, pal["teal_hi"])
	# boca aberta: interior escuro + lingua, antes da linha do labio
	if mouth == "open" or mouth == "yell" or mouth == "grit":
		var drop: float = 2.2 if mouth == "open" else (4.2 if mouth == "yell" else 1.3)
		Canvas.ellipse_in(img, clip, hx - 1.0, hy + 2.4 + drop * 0.6, 11.6, 1.5 + drop, pal["eye"])
		Canvas.ellipse_in(img, clip, hx - 2.0, hy + 3.4 + drop, 6.6, 1.1 + drop * 0.5, pal["pink"])
		if mouth == "grit":
			Canvas.ellipse_in(img, clip, hx - 1.0, hy + 1.4, 9.6, 1.5, pal["belly"])
	# linha do labio (arco largo de canto a canto)
	Canvas.arc_in(img, clip, hx - 1.0, hy - 10.0, 24.0, 12.0, 56.0, 124.0, pal["teal_deep"], 1.8)
	Canvas.arc_in(img, clip, hx - 1.0, hy - 9.2, 22.6, 11.0, 64.0, 116.0, pal["teal_dark"], 1.0)
	if mouth == "smile":
		Canvas.arc_in(img, clip, hx - 1.0, hy - 7.6, 23.4, 13.4, 62.0, 118.0, pal["teal_deep"], 1.8)
	if mouth == "flat":
		Canvas.arc_in(img, clip, hx - 1.0, hy - 10.6, 23.4, 11.0, 58.0, 122.0, pal["teal_deep"], 1.4)
	# narina
	Canvas.ellipse_in(img, clip, hx - 13.4, hy - 3.6, 1.3, 0.9, pal["teal_deep"])


## Olhos de sapo: domos salientes (aro escuro, pele clara e esclera). "focus"
## fecha a palpebra; "happy"/"closed"/"shut"/"squint" desenham so' o traco.
static func _draw_eyes(img: Image, hx: float, hy: float, eyes: String,
		pal: Dictionary) -> void:
	for side in 2:
		var c: Vector2 = Vector2(hx - 4.6, hy - 8.4) if side == 0 else Vector2(hx + 8.0, hy - 9.0)
		var r: float = 5.3 if side == 0 else 4.7
		Canvas.ellipse(img, c.x, c.y, r + 1.7, r + 1.7, pal["teal_dark"])
		Canvas.ellipse(img, c.x - 0.4, c.y - 0.5, r + 0.7, r + 0.7, pal["teal_light"])
		Canvas.ellipse(img, c.x - 1.2, c.y - 1.4, r * 0.52, r * 0.44, pal["teal_hi"])
		if eyes == "happy":
			Canvas.arc(img, c.x, c.y + 1.6, r - 1.6, r - 1.4, 202.0, 338.0, pal["teal_deep"], 1.8)
		elif eyes == "closed":
			Canvas.arc(img, c.x, c.y - 0.6, r - 1.6, r - 1.4, 22.0, 158.0, pal["teal_deep"], 1.8)
		elif eyes == "shut":
			Canvas.line(img, c + Vector2(-r * 0.52, -r * 0.52), c + Vector2(r * 0.52, r * 0.52), pal["teal_deep"], 1.8)
			Canvas.line(img, c + Vector2(r * 0.52, -r * 0.52), c + Vector2(-r * 0.52, r * 0.52), pal["teal_deep"], 1.8)
		elif eyes == "squint":
			Canvas.line(img, c + Vector2(-r * 0.62, 0.6), c + Vector2(r * 0.62, -0.6), pal["teal_deep"], 1.8)
		else:
			var pr: float = 2.4
			if eyes == "wide":
				pr = 3.0
			elif eyes == "focus":
				pr = 2.2
			elif eyes == "sad":
				pr = 2.3
			Canvas.ellipse(img, c.x, c.y + 0.5, r - 0.9, r - 1.1, pal["belly"])
			Canvas.ellipse(img, c.x - 0.5, c.y + 0.5, r - 2.1, r - 2.3, pal["teal_light"])
			Canvas.ellipse(img, c.x - 0.5, c.y + 0.6, pr * 0.66, pr * 0.80, pal["eye"])
			Canvas.ellipse(img, c.x - 1.5, c.y - 0.9, 0.9, 0.8, pal["belly"])
			if eyes == "focus":
				Canvas.polygon(img, [
					Vector2(c.x - r - 0.8, c.y - r - 0.4), Vector2(c.x + r + 0.8, c.y - r - 0.4),
					Vector2(c.x + r + 0.6, c.y - 1.8), Vector2(c.x - r - 0.6, c.y - 0.8),
				], pal["teal_mid"])
				Canvas.line(img, Vector2(c.x - r * 0.9, c.y - 1.8), Vector2(c.x + r * 0.9, c.y - 2.8),
					pal["teal_deep"], 1.6)
			elif eyes == "sad":
				Canvas.line(img, Vector2(c.x - r * 0.7, c.y - 4.4), Vector2(c.x + r * 0.8, c.y - 2.8),
					pal["teal_deep"], 1.4)


# ------------------------------------------------------------------ composicao

## Monta um quadro do Myrthalis a partir de uma pose esparsa.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("flash", "")))
	var img := Canvas.new_image(FRAME_SIZE)
	var lean: float = Canvas.f(pose, "lean", 0.0)
	var bob: float = Canvas.f(pose, "bob", 0.0)
	var sink: float = Canvas.f(pose, "sink", 0.0)
	var crouch: float = Canvas.f(pose, "crouch", 0.0)
	var breathe: float = Canvas.f(pose, "breathe", 0.15)
	var squash: float = Canvas.f(pose, "squash", 0.0)
	var stretch: float = Canvas.f(pose, "stretch", 0.0)
	var tilt: float = Canvas.f(pose, "tilt", 0.0)
	var head_x: float = Canvas.f(pose, "head_x", 0.0)
	var head_y: float = Canvas.f(pose, "head_y", 0.0)
	var sac: float = Canvas.f(pose, "sac", 0.0)
	var hat_tilt: float = Canvas.f(pose, "hat_tilt", 0.0)
	var wave: float = Canvas.f(pose, "vine", 0.0)
	var puddle: float = Canvas.f(pose, "puddle", 0.0)
	var shock: float = Canvas.f(pose, "shock", 0.0)
	var sword_ang: float = Canvas.f(pose, "sword_ang", -57.0)
	var sword_len: float = Canvas.f(pose, "sword_len", 34.0)
	var grip_at: float = Canvas.f(pose, "grip_at", 0.0)
	var far_dx: float = Canvas.f(pose, "far_dx", -3.0)
	var far_dy: float = Canvas.f(pose, "far_dy", 12.0)
	var plant_dx: float = Canvas.f(pose, "plant_dx", -34.0)
	var paw_dx: float = Canvas.f(pose, "paw_dx", -14.0)
	var paw_dy: float = Canvas.f(pose, "paw_dy", 6.0)
	var sword_front: bool = bool(pose.get("sword_front", false))
	var sword_plant: bool = bool(pose.get("sword_plant", false))
	var eyes: String = String(pose.get("eyes", "open"))
	var mouth: String = String(pose.get("mouth", "smile"))
	var drops: int = int(pose.get("drops", 0))
	var splash: int = int(pose.get("splash", 0))
	var bubbles: int = int(pose.get("bubbles", 0))

	# corpo: sapo baixo e largo; afunda (sink) e achata (squash) ao ajoelhar
	var bx: float = 56.0 + lean
	var rx: float = 18.5 - 0.5 * sink + 2.2 * squash - 1.6 * stretch
	var ry: float = 15.0 + 0.8 * breathe - 1.2 * crouch - 2.0 * sink - 2.0 * squash + 1.6 * stretch
	var by: float = 63.0 + bob + sink * 9.5 + crouch * 2.4
	var hx: float = bx - 10.0 + head_x - 1.2 * stretch + 0.8 * squash - 2.2 * sink
	var hy: float = by - 20.5 + tilt * 0.7 + head_y + sink * 3.6 + 1.8 * stretch - 1.4 * squash
	var splay: float = 1.0 + 1.3 * crouch + 1.6 * sink

	# espada: pendurada no ombro, na frente (golpe) ou fincada no chao
	var srad: float = deg_to_rad(sword_ang)
	var sdir := Vector2(cos(srad), sin(srad))
	var pivot := Vector2(bx + 7.0, by - 9.0)
	if sword_plant:
		pivot = Vector2(bx + plant_dx, GROUND_Y - 1.0) - sdir * (2.5 + sword_len)
	var tip: Vector2 = pivot + sdir * (2.5 + sword_len)

	# perna distante e espada apoiada no ombro (atras do corpo)
	_draw_leg(img, Vector2(bx + 5.0, by + ry * 0.58), Vector2(bx - 17.0 - splay * 0.9, GROUND_Y - 3.4), true, pal)
	if not sword_front and not sword_plant:
		_draw_sword(img, pivot, sword_ang, sword_len, pal)
	# tronco e braco distante
	_draw_body(img, bx, by, rx, ry, pal)
	_draw_arm(img, Vector2(bx + 8.0, by - 7.0), Vector2(bx + 8.0 + far_dx, by - 7.0 + far_dy), true, pal)
	# perna proxima, depois a saia de lirio sobre a coxa e o cinto de cipo
	_draw_leg(img, Vector2(bx + 1.0, by + ry * 0.62), Vector2(bx - 9.0 - splay, GROUND_Y - 2.6), false, pal)
	_draw_skirt(img, bx, by, ry, wave, pal)
	_draw_vine(img, bx, by, rx, ry, wave, pal)
	# poca d'agua em volta: o sapo fica sentado dentro dela
	if puddle > 0.02:
		_draw_puddle(img, bx, puddle, pal)
	# cabeca, kasa de folha de lirio e olhos por cima da aba
	_draw_head(img, hx, hy, mouth, sac, pal)
	_draw_kasa(img, Vector2(hx + 1.2, hy - 12.4), 17.6, hat_tilt, pal)
	_draw_eyes(img, hx, hy, eyes, pal)
	# espada na frente (golpe) ou fincada no chao (derrota)
	if sword_front:
		if pose.has("trail_from") and pose.has("trail_to"):
			_draw_trail(img, pivot, 2.5 + sword_len, Canvas.f(pose, "trail_from", 0.0),
				Canvas.f(pose, "trail_to", 0.0), pal)
		_draw_sword(img, pivot, sword_ang, sword_len, pal)
	if sword_plant:
		_draw_sword(img, pivot, sword_ang, sword_len, pal)
	# braco proximo: segura o cabo (ou descansa no chao na derrota)
	var paw: Vector2 = Vector2(bx + paw_dx, by + paw_dy) if sword_plant else pivot + sdir * grip_at
	_draw_arm(img, Vector2(bx - 3.0, by - 5.0), paw, false, pal)
	# efeitos
	if shock > 0.05:
		var origin: Vector2 = tip
		if String(pose.get("shock_at", "tip")) == "ground":
			origin = Vector2(bx + Canvas.f(pose, "shock_dx", -6.0), GROUND_Y - 5.0)
		_draw_shock(img, origin, shock, seed_value, pal)
	if drops > 0 and not sword_plant:
		_draw_drops(img, drops, tip, seed_value, pal)
	if splash > 0:
		_draw_splash(img, splash, seed_value, pal)
	if bubbles > 0:
		_draw_bubbles(img, Vector2(hx - 9.0, hy + 5.0), bubbles, seed_value, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img
