extends RefCounted
## Arte procedural definitiva da Caldrak (96x96, 5 animacoes, 31 quadros).
##
## Roedor de fogo gigante, pesado e largo, de perfil 3/4 olhando para a
## esquerda: corpo baixo com barriga volumosa, pele grossa e enrugada em cinza
## de carvao, placas de rocha vulcanica nos ombros e nas costas, magma aceso
## nas dobras (pescoco, ombro, quadril, barriga), patas curtas e fortes com
## garras, cauda longa, grossa e sem pelos com a ponta em brasa, orelhas
## pequenas e dois DENTES FRONTAIS ENORMES para fora, incandescentes como
## ferro quente (a assinatura visual da criatura). Nada de porco, castor ou
## cachorro: focinho rombudo, sem presas laterais, sem cauda achatada.
##
## O ataque tem os TRES golpes do conceito na mesma animacao (contrato de uma
## animacao `attack`), todos lentos e pesados: quadros 0-3 = cava (o corpo
## afunda e a terra voa) e irrompe numa explosao de terra e magma; quadros 4-5
## = cabecada com os dentes aquecidos (estrela de impacto); quadros 6-7 = cospe
## bolas de magma pelo focinho, que voam e ficam queimando. A derrota segue a
## sequencia do conceito: o magma esfria (`glow` -> 0), a pele fica cinza e
## opaca (`ash` 0..3), o corpo desaba de lado (`collapse`), os dentes perdem o
## brilho, sai fumaca pelo focinho (`smoke`) e ele ainda tenta se arrastar
## devagar para a toca (`burrow`/`crawl`).
##
## So' desenho + dados (quem grava e' tools/generate_creature_sheets_batch2.gd).
## Deterministico: Image + set_pixel, sem RNG e sem antialias.
## Cores: rampa do Caldrak (fogo, tools/generate_pixel_art.gd 115-121), cinzas
## de carvao e rocha da paleta (scripts/art/palette.gd) e `ffd166` (brasa).
## Nenhum hex novo. Arquivos fora de res://assets/.

const Canvas := preload("res://tools/creature_canvas.gd")

const FRAME_SIZE := 96
const SHEET_COLUMNS := 8
const SHEET_ROWS := 5
const ART_DIR := "res://art/caldrak/"
const SHEET_PATH := "res://art/caldrak/caldrak_sheet.png"
const FRAMES_PATH := "res://art/caldrak/caldrak_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"caldrak"

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 4.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 8, "fps": 10.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 10.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 7, "fps": 7.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 9.0, "loop": false},
]

const PAL := {
	"outline": Color("17100b"),    # UI_SLOT_BEVEL_DARK
	"deep": Color("241a12"),       # UI_SLOT_BG
	"dark": Color("3a2a1c"),       # kaedron.outline
	"mid": Color("46301c"),        # WOOD_DEEP (pele grossa)
	"light": Color("6b6258"),      # TEXT_DISABLED
	"highlight": Color("8d939b"),  # ROCK_MID
	"rock_deep": Color("2b1f1a"),  # INK_DARK (placa vulcanica)
	"rock_dark": Color("34383d"),  # ROCK_OUTLINE
	"rock_mid": Color("6d737b"),   # ROCK_DARK
	"rock_light": Color("b0b6bd"), # ROCK_LIGHT
	"vein": Color("d64a24"),       # caldrak.mid (magma)
	"flame": Color("f07a34"),      # caldrak.light
	"hot": Color("ffc45c"),        # caldrak.highlight
	"core": Color("ffe9a8"),       # caldrak.belly (ferro quente)
	"dull": Color("a82a1a"),       # caldrak.dark (magma esfriando)
	"dirt_dark": Color("8a6444"),  # DIRT_SHADOW
	"dirt_mid": Color("b98f63"),   # DIRT_BASE
	"dirt_light": Color("cba277"), # DIRT_LIGHT
}

# --------------------------------------------------------------------- poses
## Chaves das poses (opcionais; neutro = idle quadro 0):
##   lean        deslocamento horizontal (px, + = direita)
##   lift        positivo afunda o corpo, negativo levanta
##   tilt        cabeca (graus; negativo = focinho sobe)
##   breathe     0..1 respiracao pesada (barriga)
##   glow        0..1 temperatura do magma e dos dentes (0 = frio/cinza)
##   teeth       0..1 dentes ainda mais quentes (cabecada)
##   ash         0..3 cinza/opacidade da pele (derrota)
##   tail        -1..1 giro lento da cauda
##   flame       0..1 brasa da ponta da cauda
##   ear         0..1 orelha mexendo
##   snout       0..1 focinho farejando
##   dig         0..1 cavando (corpo afunda e inclina)
##   burst       0..1 explosao de terra e magma
##   butt        0..1 cabecada (corpo avanca para a esquerda)
##   impact      0..1 estrela de impacto na frente
##   spit        0..1 bolas de magma voando para a esquerda
##   muzzle      0..1 bochecha inflada antes de cuspir
##   collapse    0..1 corpo desabando de lado (derrota)
##   crawl       0..1 arrastando-se para a toca (derrota)
##   burrow      0..1 toca aberta na base esquerda
##   mound       0..1 monte de terra na base (entrada)
##   shake       0..1 sacudindo a terra do corpo
##   smoke       0..1 fumaca pelo focinho (derrota)
##   plates      -3..3 vibracao das placas vulcanicas (dano)
##   dirt        pedras/terra voando (contagem)
##   ashbits     particulas de cinza (contagem)
##   eyes        grumpy|blink|focus|wide|closed|shut|squint|sulk
##   mouth       flat|open|grit|snarl
##   flash       ""|half|full

const IDLE_POSES: Array[Dictionary] = [
	{"glow": 0.60, "flame": 0.60, "breathe": 0.0},
	{"lift": -0.4, "breathe": 0.6, "glow": 0.70, "flame": 0.70, "tail": 0.30, "ear": 0.6},
	{"lift": -0.8, "breathe": 1.0, "glow": 0.80, "flame": 0.80, "tail": 0.50, "snout": 1.0},
	{"lift": -0.5, "breathe": 0.8, "glow": 0.65, "flame": 0.70, "tail": 0.20, "eyes": "blink",
		"ear": 1.0},
	{"lift": -0.2, "breathe": 0.4, "glow": 0.55, "flame": 0.65, "tail": -0.30, "snout": 0.5},
	{"lift": -0.1, "breathe": 0.2, "glow": 0.60, "flame": 0.60, "tail": -0.15},
]

## Golpe 1 (0-3): cava e irrompe numa explosao de terra e magma.
## Golpe 2 (4-5): cabecada com os dentes aquecidos.
## Golpe 3 (6-7): cospe bolas de magma pelo focinho.
const ATTACK_POSES: Array[Dictionary] = [
	{"dig": 0.60, "lift": 1.5, "tilt": 1.5, "glow": 0.80, "flame": 0.70, "eyes": "focus",
		"mouth": "flat", "dirt": 3},
	{"dig": 1.0, "lift": 2.2, "tilt": 2.2, "glow": 0.90, "flame": 0.70, "eyes": "focus",
		"mouth": "grit", "dirt": 5},
	{"burst": 1.0, "lift": -3.0, "tilt": -3.0, "glow": 1.0, "flame": 1.0, "eyes": "wide",
		"mouth": "open", "dirt": 6, "flash": "half"},
	{"burst": 0.50, "lift": -1.5, "tilt": -2.0, "glow": 0.90, "flame": 0.90, "eyes": "focus",
		"mouth": "open", "dirt": 3},
	{"butt": 0.60, "lean": -1.5, "lift": -1.0, "tilt": 1.0, "glow": 1.0, "teeth": 1.0, "flame": 0.9,
		"eyes": "focus", "mouth": "grit"},
	{"butt": 1.0, "lean": -2.5, "lift": -1.5, "tilt": 1.5, "glow": 1.0, "teeth": 1.0, "flame": 1.0,
		"eyes": "focus", "mouth": "open", "impact": 0.9, "flash": "half", "dirt": 2},
	{"spit": 0.70, "lean": -1.0, "lift": -0.5, "tilt": -1.0, "glow": 0.90, "flame": 0.9,
		"eyes": "focus", "mouth": "open", "muzzle": 1.0},
	{"spit": 1.0, "lean": -0.5, "lift": 0.0, "tilt": -0.5, "glow": 0.80, "flame": 0.8, "eyes": "grumpy",
		"mouth": "open", "muzzle": 0.35},
]

const HIT_POSES: Array[Dictionary] = [
	{"lean": -3.0, "lift": 1.0, "tilt": 2.0, "glow": 0.80, "flame": 0.50, "plates": 2.0,
		"eyes": "shut", "mouth": "open", "flash": "full", "ashbits": 4},
	{"lean": -4.0, "lift": 0.5, "tilt": 1.0, "glow": 0.70, "flame": 0.45, "plates": -2.0,
		"eyes": "shut", "mouth": "open", "flash": "half", "ashbits": 3},
	{"lean": -2.0, "lift": 0.8, "tilt": 0.5, "glow": 0.65, "flame": 0.55, "plates": 1.0,
		"eyes": "squint", "mouth": "flat", "ashbits": 2},
	{"lean": -0.6, "lift": 0.2, "glow": 0.60, "flame": 0.60, "eyes": "grumpy", "mouth": "flat",
		"ashbits": 1},
]

## Derrota: magma esfria, pele fica cinza, desaba de lado, dentes perdem o
## brilho, fumaca no focinho e ele ainda tenta voltar para a toca.
const DEFEAT_POSES: Array[Dictionary] = [
	{"lean": -2.0, "lift": 0.5, "tilt": 1.0, "glow": 0.60, "flame": 0.50, "eyes": "shut",
		"mouth": "open", "flash": "half", "dirt": 3},
	{"lean": -1.0, "lift": 1.5, "tilt": 1.0, "glow": 0.40, "flame": 0.35, "ash": 1, "eyes": "shut",
		"mouth": "flat", "smoke": 0.30},
	{"lift": 2.5, "tilt": 1.5, "glow": 0.25, "flame": 0.2, "ash": 1, "eyes": "closed", "mouth": "flat",
		"smoke": 0.50, "collapse": 0.30},
	{"lift": 3.5, "tilt": 2.0, "glow": 0.15, "flame": 0.1, "ash": 2, "eyes": "closed", "smoke": 0.70,
		"collapse": 0.60, "burrow": 0.40},
	{"lift": 4.2, "tilt": 2.5, "glow": 0.08, "ash": 2, "smoke": 0.85, "collapse": 0.85, "burrow": 0.80,
		"crawl": 0.30},
	{"lift": 4.5, "tilt": 2.5, "glow": 0.0, "ash": 3, "smoke": 1.0, "collapse": 1.0, "burrow": 1.0,
		"crawl": 0.70, "eyes": "sulk", "mouth": "flat"},
	{"lift": 4.8, "tilt": 2.0, "glow": 0.0, "ash": 3, "smoke": 0.70, "collapse": 1.0, "burrow": 1.0,
		"crawl": 1.0, "eyes": "sulk", "mouth": "flat"},
]

## Entrada: surge de uma toca (monte de terra), sacode a terra, levanta a
## cabeca mostrando os dentes e assume a postura territorial.
const ENTRANCE_POSES: Array[Dictionary] = [
	{"lift": 2.6, "tilt": 1.2, "glow": 0.30, "flame": 0.30, "eyes": "closed", "mound": 1.0},
	{"lift": 1.4, "tilt": 0.8, "glow": 0.45, "flame": 0.45, "eyes": "closed", "mound": 0.80,
		"dirt": 2},
	{"lift": 0.0, "tilt": -1.0, "glow": 0.60, "flame": 0.6, "eyes": "squint", "mound": 0.50,
		"shake": 1.0, "dirt": 4},
	{"lift": -2.0, "tilt": -3.0, "glow": 0.80, "flame": 0.8, "eyes": "focus", "mouth": "grit",
		"mound": 0.25, "shake": 0.4, "teeth": 0.6},
	{"lift": -1.0, "tilt": -1.5, "glow": 0.70, "flame": 0.7, "eyes": "grumpy", "mouth": "flat",
		"mound": 0.10},
	{"glow": 0.60, "flame": 0.60, "eyes": "grumpy", "mouth": "flat"},
]

const POSES: Array = [IDLE_POSES, ATTACK_POSES, HIT_POSES, DEFEAT_POSES, ENTRANCE_POSES]
## Quadro representativo de cada animacao: idle 2 (respira e mostra os dentes),
## attack 5 (cabecada), hit 0 (clarao), defeat 6 (cinza na toca), entrance 3
## (dentes e postura territorial).
const KEY_FRAMES: Array[int] = [2, 5, 0, 6, 3]


# ------------------------------------------------------------------ consulta

static func anim_index(anim_name: StringName) -> int:
	for i in ANIMATIONS.size():
		if ANIMATIONS[i]["name"] == anim_name:
			return i
	return 0


static func frame_count(index: int) -> int:
	return int((ANIMATIONS[clampi(index, 0, ANIMATIONS.size() - 1)] as Dictionary)["frames"])


static func key_frame(index: int) -> int:
	return KEY_FRAMES[clampi(index, 0, KEY_FRAMES.size() - 1)]


## Quadro `frame_index` da animacao `index` (Image 96x96 RGBA8, transparente).
static func frame(index: int, frame_index: int) -> Image:
	var poses: Array = POSES[clampi(index, 0, POSES.size() - 1)]
	var pose: Dictionary = poses[clampi(frame_index, 0, poses.size() - 1)]
	return _draw_pose(pose, index * 100 + frame_index)


## Folha completa: SHEET_COLUMNS x SHEET_ROWS quadros de 96x96.
static func sheet() -> Image:
	var out := Image.create_empty(FRAME_SIZE * SHEET_COLUMNS, FRAME_SIZE * SHEET_ROWS, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for a in ANIMATIONS.size():
		for f in frame_count(a):
			out.blit_rect(frame(a, f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, a * FRAME_SIZE))
	return out


## Faixa horizontal de uma animacao (frames x 96), para previas e capturas.
static func strip(index: int) -> Image:
	var count: int = frame_count(index)
	var out := Image.create_empty(FRAME_SIZE * count, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for f in count:
		out.blit_rect(frame(index, f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, 0))
	return out


# ------------------------------------------------- paleta (clarao + cinza)

## `flash` clareia a rampa (mesma regra do Lote 1); `ash` 0..3 tira a cor e o
## brilho (magma esfriando, pele cinza) e `glow` 0..1 apaga o magma aos poucos.
static func _palette(flash: String, ash: int, glow: float) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if glow < 0.15 and ash < 1:
		pal["vein"] = PAL["dull"]
		pal["flame"] = PAL["dull"]
		pal["hot"] = PAL["rock_mid"]
		pal["core"] = PAL["rock_light"]
	elif glow < 0.35 and ash < 1:
		pal["hot"] = PAL["flame"]
		pal["core"] = PAL["hot"]
	if ash == 1:
		pal["vein"] = PAL["dull"]
		pal["flame"] = PAL["dull"]
		pal["hot"] = PAL["rock_mid"]
		pal["core"] = PAL["rock_light"]
	elif ash == 2:
		pal["vein"] = PAL["dull"]
		pal["flame"] = PAL["rock_mid"]
		pal["hot"] = PAL["rock_light"]
		pal["core"] = PAL["highlight"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["dark"] = PAL["rock_dark"]
	elif ash >= 3:
		pal["vein"] = PAL["rock_mid"]
		pal["flame"] = PAL["rock_mid"]
		pal["hot"] = PAL["rock_light"]
		pal["core"] = PAL["highlight"]
		pal["deep"] = PAL["rock_dark"]
		pal["dark"] = PAL["rock_dark"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["rock_light"]
	if flash == "half":
		pal["deep"] = PAL["dark"]
		pal["dark"] = PAL["mid"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["rock_light"]
		pal["rock_dark"] = PAL["rock_mid"]
		pal["rock_mid"] = PAL["rock_light"]
	elif flash == "full":
		pal["outline"] = PAL["hot"]
		pal["deep"] = PAL["flame"]
		pal["dark"] = PAL["flame"]
		pal["mid"] = PAL["hot"]
		pal["light"] = PAL["core"]
		pal["highlight"] = PAL["core"]
		pal["rock_deep"] = PAL["flame"]
		pal["rock_dark"] = PAL["flame"]
		pal["rock_mid"] = PAL["hot"]
		pal["rock_light"] = PAL["core"]
		pal["vein"] = PAL["core"]
		pal["flame"] = PAL["core"]
		pal["hot"] = PAL["core"]
		pal["core"] = PAL["core"]
	return pal


## Gira `v` por `deg` graus (horario na tela).
static func _rot(v: Vector2, deg: float) -> Vector2:
	var rad: float = deg_to_rad(deg)
	return Vector2(v.x * cos(rad) - v.y * sin(rad), v.x * sin(rad) + v.y * cos(rad))


# ------------------------------------------------------------------- pernas

## Pata curta e forte de roedor: coxa grossa, joelho baixo e pe largo com tres
## garras. `far` desenha a pata do lado oposto (mais escura).
static func _draw_leg(img: Image, hip: Vector2, knee: Vector2, foot: Vector2, far: bool,
		pal: Dictionary) -> void:
	var base: Color = pal["deep"] if far else pal["dark"]
	var shine: Color = pal["dark"] if far else pal["light"]
	var mid_a: Vector2 = hip.lerp(knee, 0.5) + Vector2(-1.8, 0.4)
	var mid_b: Vector2 = knee.lerp(foot, 0.5) + Vector2(1.0, -0.4)
	Canvas.bezier_tube(img, hip, mid_a, knee, 4.4, 3.4, base, 8)
	Canvas.bezier_tube(img, hip + Vector2(0.6, -0.8), mid_a + Vector2(-0.4, -0.8), knee + Vector2(0.4, -0.6),
		1.4, 1.0, shine, 8)
	Canvas.bezier_tube(img, knee, mid_b, foot, 3.2, 2.6, base, 8)
	Canvas.bezier_tube(img, knee + Vector2(0.4, -0.5), mid_b + Vector2(0.6, -0.6), foot + Vector2(0.3, -0.4),
		1.0, 0.7, shine, 8)
	Canvas.ellipse(img, knee.x, knee.y, 3.6, 2.8, base)
	Canvas.ellipse(img, knee.x - 0.6, knee.y - 0.8, 1.8, 1.2, shine)
	# pe largo com tres garras curtas
	Canvas.ellipse(img, foot.x, foot.y, 4.2, 2.4, base)
	Canvas.ellipse(img, foot.x - 0.8, foot.y - 0.8, 2.2, 1.2, shine)
	for i in 3:
		var off: float = -2.4 + 2.4 * float(i)
		Canvas.line(img, Vector2(foot.x + off, foot.y + 1.6), Vector2(foot.x + off - 1.8, foot.y + 3.8),
			pal["light"] if not far else pal["dark"], 1.5)


# -------------------------------------------------------------- corpo e placas

## Tronco largo e pesado com barriga volumosa: luz em cima-esquerda, barriga
## clara e sombra embaixo, rugas da pele grossa e as dobras onde o magma
## aparece (ombro, quadril e linha da barriga). `roll` gira o tronco na queda.
static func _draw_body(img: Image, cx: float, cy: float, rx: float, ry: float, breathe: float,
		glow: float, roll: float, pal: Dictionary) -> void:
	var clip: Image
	if absf(roll) < 0.5:
		clip = Canvas.mask_ellipse(cx, cy, rx, ry)
	else:
		clip = Canvas.mask_rot_ellipse(cx, cy, rx, ry, roll)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx + rx * 0.08, cy + ry * 0.32, rx * 0.92, ry * 0.82), pal["light"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx - rx * 0.06, cy - ry * 0.18, rx * 0.88, ry * 0.74), pal["dark"])
	# barriga volumosa (massa mais clara) e sombra de baixo
	Canvas.ellipse_in(img, clip, cx + rx * 0.04, cy + ry * 0.56, rx * 0.74, ry * 0.36, pal["light"])
	Canvas.ellipse_in(img, clip, cx + rx * 0.02, cy + ry * 0.88, rx * 0.68, ry * 0.18, pal["deep"])
	# rugas da pele grossa
	for i in 4:
		var t: float = -0.50 + 0.32 * float(i)
		Canvas.arc_in(img, clip, cx + rx * t, cy + ry * 0.10, rx * 0.15,
			ry * (0.54 + 0.07 * breathe), 24.0, 156.0, pal["deep"], 1.4)
	for i in 2:
		Canvas.arc_in(img, clip, cx + rx * (-0.18 + 0.34 * float(i)), cy + ry * 0.36, rx * 0.22,
			ry * 0.16, 200.0, 340.0, pal["deep"], 1.2)
	# dobras com magma (ombro, quadril e linha da barriga)
	if glow > 0.15:
		Canvas.bezier_tube(img, Vector2(cx - rx * 0.54, cy - ry * 0.24),
			Vector2(cx - rx * 0.46, cy + ry * 0.10), Vector2(cx - rx * 0.58, cy + ry * 0.46),
			1.3, 0.9, pal["vein"], 8)
		Canvas.bezier_tube(img, Vector2(cx + rx * 0.52, cy - ry * 0.10),
			Vector2(cx + rx * 0.46, cy + ry * 0.24), Vector2(cx + rx * 0.50, cy + ry * 0.52),
			1.3, 0.9, pal["vein"], 8)
		Canvas.arc_in(img, clip, cx, cy - ry * 0.10, rx * 0.84, ry * 0.74, 40.0, 140.0, pal["vein"], 1.4)
		if glow > 0.7:
			Canvas.arc_in(img, clip, cx, cy - ry * 0.16, rx * 0.80, ry * 0.70, 52.0, 128.0, pal["hot"], 1.0)


## Placas de rocha vulcanica nos ombros e nas costas: tres blocos encaixados,
## com fundo escuro, luz fria em cima e o veio de magma na fenda entre eles.
## `jitter` treme as placas no dano.
static func _draw_plates(img: Image, cx: float, cy: float, rx: float, ry: float, jitter: float,
		glow: float, pal: Dictionary) -> void:
	var specs: Array[Dictionary] = [
		{"dx": -0.46, "dy": -0.64, "rx": 7.4, "ry": 5.0, "deg": -18.0},
		{"dx": 0.00, "dy": -0.78, "rx": 8.2, "ry": 5.4, "deg": 4.0},
		{"dx": 0.46, "dy": -0.60, "rx": 7.0, "ry": 4.6, "deg": 24.0},
	]
	for i in specs.size():
		var spec: Dictionary = specs[i]
		var px: float = cx + rx * float(spec["dx"]) + jitter * (1.0 if i % 2 == 0 else -1.0)
		var py: float = cy + ry * float(spec["dy"]) - absf(jitter) * 0.4
		var prx: float = float(spec["rx"])
		var pry: float = float(spec["ry"])
		var deg: float = float(spec["deg"])
		Canvas.rot_ellipse(img, px, py + 1.6, prx, pry, deg, pal["rock_deep"])
		Canvas.rot_ellipse(img, px - 0.4, py - 0.4, prx - 1.2, pry - 1.0, deg, pal["rock_dark"])
		Canvas.rot_ellipse(img, px - 1.2, py - 1.2, prx - 3.0, pry - 2.2, deg, pal["rock_mid"])
		Canvas.rot_ellipse(img, px - 2.0, py - 1.8, (prx - 3.0) * 0.52, (pry - 2.2) * 0.44, deg,
			pal["rock_light"])
		# fenda com magma entre a placa e a pele (quando a brasa esta' alta)
		if glow > 0.35:
			Canvas.line(img, Vector2(px + prx * 0.30, py + pry * 0.58),
				Vector2(px + prx * 0.86, py + pry * 1.02), pal["vein"], 1.4)
			Canvas.line(img, Vector2(px - prx * 0.70, py + pry * 0.72),
				Vector2(px - prx * 0.22, py + pry * 0.94), pal["hot"], 1.1)


## Cauda longa, grossa e sem pelos, com a ponta em brasa. `deg` gira a cauda
## em torno da base; devolve a ponta.
static func _draw_tail(img: Image, base: Vector2, deg: float, flame: float, pal: Dictionary) -> Vector2:
	var t1: Vector2 = base + _rot(Vector2(5.0, 1.4), deg)
	var t2: Vector2 = base + _rot(Vector2(10.5, -3.0), deg)
	Canvas.bezier_tube(img, base, t1, t2, 5.8, 2.8, pal["dark"], 14)
	Canvas.bezier_tube(img, base + _rot(Vector2(0.0, -1.8), deg), t1 + _rot(Vector2(0.4, -1.4), deg),
		t2 + _rot(Vector2(0.2, -0.8), deg), 2.2, 0.9, pal["mid"], 12)
	Canvas.bezier_tube(img, base + _rot(Vector2(1.4, -2.6), deg), t1 + _rot(Vector2(1.8, -2.0), deg),
		t2 + _rot(Vector2(1.2, -1.2), deg), 1.1, 0.5, pal["highlight"], 12)
	Canvas.bezier_tube(img, base + _rot(Vector2(1.0, 3.2), deg), t1 + _rot(Vector2(1.4, 2.8), deg),
		t2 + _rot(Vector2(0.8, 1.8), deg), 1.8, 0.8, pal["deep"], 12)
	# aneis da cauda sem pelos
	for i in 2:
		var k: float = 0.34 + 0.30 * float(i)
		var p: Vector2 = base.lerp(t2, k)
		Canvas.ellipse(img, p.x, p.y - 0.6, 1.0, 2.6, pal["deep"])
	# ponta em brasa
	if flame > 0.05:
		Canvas.ellipse(img, t2.x, t2.y - 0.6, 3.0 + 1.6 * flame, 2.8 + 1.4 * flame, pal["flame"])
		Canvas.ellipse(img, t2.x - 0.2, t2.y - 0.8, 1.8 + 1.0 * flame, 1.6 + 0.8 * flame, pal["hot"])
		Canvas.ellipse(img, t2.x - 0.4, t2.y - 1.0, 0.9 + 0.5 * flame, 0.8 + 0.4 * flame, pal["core"])
	return t2


# ------------------------------------------------------------------ cabeca

## Cabeca robusta de roedor: cranio largo, orelha pequena e redonda, focinho
## rombudo (sem focinho de cachorro) e bochecha. `tilt` levanta o focinho.
static func _draw_head(img: Image, hx: float, hy: float, tilt: float, ear: float,
		pal: Dictionary) -> void:
	# orelha pequena no topo-direita do cranio (mole, mexe com `ear`)
	var wob: float = -2.0 * ear
	Canvas.ellipse(img, hx + 6.0, hy - 8.6 + wob, 3.6, 3.4, pal["dark"])
	Canvas.ellipse(img, hx + 5.6, hy - 8.8 + wob, 2.4, 2.2, pal["mid"])
	Canvas.ellipse(img, hx + 5.0, hy - 9.4 + wob, 1.0, 0.9, pal["light"])
	# cranio
	var clip: Image = Canvas.mask_ellipse(hx, hy, 12.0, 10.0)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(hx + 1.2, hy + 3.0, 11.0, 8.2), pal["light"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(hx - 1.0, hy - 2.0, 10.6, 7.6), pal["dark"])
	Canvas.ellipse_in(img, clip, hx + 0.6, hy - 5.6, 7.4, 1.8, pal["highlight"])
	# rugas da testa
	Canvas.arc_in(img, clip, hx + 2.0, hy - 3.2, 5.0, 3.2, 200.0, 340.0, pal["deep"], 1.3)
	# focinho rombudo apontando para a esquerda
	var sn0 := Vector2(hx - 4.0, hy + 2.4)
	var sn1 := Vector2(hx - 9.0, hy + 2.6 + tilt * 0.5)
	var sn2 := Vector2(hx - 12.2, hy + 2.6 + tilt)
	Canvas.bezier_tube(img, sn0, sn1, sn2, 7.6, 6.0, pal["dark"], 10)
	Canvas.bezier_tube(img, sn0 + Vector2(0.0, -2.0), sn1 + Vector2(0.0, -1.8), sn2 + Vector2(0.4, -1.6),
		2.8, 2.0, pal["mid"], 10)
	Canvas.bezier_tube(img, sn0 + Vector2(0.4, 3.4), sn1 + Vector2(0.6, 3.0), sn2 + Vector2(0.8, 2.6),
		2.4, 1.8, pal["deep"], 10)
	Canvas.ellipse(img, sn2.x - 0.4, sn2.y - 1.0, 1.5, 1.2, pal["outline"])
	# bochecha
	Canvas.ellipse(img, hx - 2.6, hy + 5.6, 6.6, 4.2, pal["dark"])
	Canvas.ellipse(img, hx - 3.6, hy + 4.6, 4.2, 2.4, pal["mid"])


## Os dois DENTES FRONTAIS ENORMES para fora, incandescentes como ferro quente:
## sao a assinatura da criatura. `hot` 0..1 aumenta o brilho (cabecada) e
## `glow` baixa apaga (derrota: os dentes perdem o brilho).
static func _draw_teeth(img: Image, mx: float, my: float, glow: float, hot: float,
		len_k: float, pal: Dictionary) -> void:
	for i in 2:
		var ox: float = mx - 1.6 + 5.4 * float(i)
		var tip_x: float = ox - 2.6
		var tip_y: float = my + 12.0 * len_k + 0.6 * hot
		if glow > 0.2:
			# halo quente atras do dente (brilho desenhado, sem alpha)
			Canvas.polygon(img, [Vector2(ox - 3.4, my - 2.0), Vector2(ox + 3.4, my - 2.0),
				Vector2(tip_x - 1.4, tip_y + 1.4), Vector2(tip_x + 0.6, tip_y + 1.4)], pal["vein"])
		Canvas.polygon(img, [Vector2(ox - 2.8, my - 2.2), Vector2(ox + 2.8, my - 2.2),
			Vector2(ox - 0.8, tip_y), Vector2(tip_x - 0.6, tip_y)], pal["hot"])
		Canvas.polygon(img, [Vector2(ox - 1.6, my - 1.4), Vector2(ox + 1.6, my - 1.4),
			Vector2(ox - 0.8, tip_y - 2.4), Vector2(tip_x + 0.4, tip_y - 2.4)], pal["core"])
		# raiz do dente (gengiva quente)
		Canvas.line(img, Vector2(ox - 2.8, my - 2.0), Vector2(ox + 2.8, my - 2.0), pal["vein"], 1.6)
		if hot > 0.4:
			Canvas.ellipse(img, tip_x - 0.6, tip_y - 1.0, 2.2, 2.0, pal["core"])
			Canvas.ellipse(img, tip_x - 1.2, tip_y - 2.0, 1.2, 1.0, pal["core"])


## Rosto: olho pequeno e mal-humorado com sobrancelha pesada, bigodes curtos e
## a boca (a boca fica sobre o focinho, acima dos dentes).
static func _draw_face(img: Image, hx: float, hy: float, tilt: float, eyes: String, mouth: String,
		muzzle: float, pal: Dictionary) -> void:
	var ex: float = hx - 2.2
	var ey: float = hy - 2.6
	var rim: Color = pal["outline"]
	match eyes:
		"blink":
			Canvas.line(img, Vector2(ex - 2.6, ey), Vector2(ex + 2.4, ey + 0.4), rim, 1.8)
		"closed":
			Canvas.arc(img, ex, ey + 0.4, 2.8, 2.0, 20.0, 160.0, rim, 1.8)
		"shut":
			Canvas.line(img, Vector2(ex - 2.6, ey - 1.8), Vector2(ex + 2.0, ey + 0.2), rim, 1.8)
			Canvas.line(img, Vector2(ex - 2.6, ey + 1.8), Vector2(ex + 2.0, ey + 0.2), rim, 1.8)
		"x":
			Canvas.line(img, Vector2(ex - 2.2, ey - 2.2), Vector2(ex + 2.2, ey + 2.2), rim, 1.8)
			Canvas.line(img, Vector2(ex + 2.2, ey - 2.2), Vector2(ex - 2.2, ey + 2.2), rim, 1.8)
		_:
			# olho pequeno: pupila escura com brilho quente
			Canvas.ellipse(img, ex, ey, 2.6, 2.4, rim)
			Canvas.ellipse(img, ex - 0.4, ey - 0.4, 1.4, 1.2, pal["vein"] if eyes != "wide" else pal["hot"])
			Canvas.rect(img, int(ex - 1.6), int(ey - 1.6), 2, 2, pal["core"])
			# sobrancelha pesada (mal-humorado) ou erguida (surpreso)
			if eyes == "wide":
				Canvas.line(img, Vector2(ex - 3.2, ey - 4.2), Vector2(ex + 2.6, ey - 4.6), pal["deep"], 2.0)
			elif eyes == "focus":
				Canvas.line(img, Vector2(ex - 3.4, ey - 3.4), Vector2(ex + 2.6, ey - 4.8), pal["deep"], 2.2)
			elif eyes == "sulk":
				Canvas.line(img, Vector2(ex + 3.4, ey - 2.6), Vector2(ex - 2.6, ey - 4.4), pal["deep"], 2.0)
			else:
				# grumpy: a sobrancelha desce para o centro do focinho
				Canvas.line(img, Vector2(ex + 3.0, ey - 3.0), Vector2(ex - 2.8, ey - 4.6), pal["deep"], 2.2)
				Canvas.line(img, Vector2(ex + 3.0, ey - 3.0), Vector2(ex + 4.4, ey - 1.6), pal["deep"], 1.8)
	# bigodes curtos saindo do focinho
	for i in 2:
		var by: float = hy + 4.4 + 2.4 * float(i) + tilt * 0.6
		Canvas.line(img, Vector2(hx - 8.0, by), Vector2(hx - 13.0, by - 1.0 + 2.2 * float(i)),
			pal["highlight"], 1.0)
	# boca (bochecha inflada quando vai cuspir)
	var mx: float = hx - 7.4
	var my: float = hy + 5.4 + tilt * 0.7
	if muzzle > 0.05:
		Canvas.ellipse(img, mx + 1.0, my - 1.0, 4.6 + 2.6 * muzzle, 3.8 + 2.2 * muzzle, pal["dark"])
		Canvas.ellipse(img, mx + 0.8, my - 1.4, 3.4 + 2.0 * muzzle, 2.6 + 1.6 * muzzle, pal["mid"])
		Canvas.ellipse(img, mx + 0.2, my - 2.2, 1.6 + 1.0 * muzzle, 1.2 + 0.8 * muzzle, pal["light"])
	match mouth:
		"open":
			Canvas.ellipse(img, mx, my, 3.6, 2.8, rim)
			Canvas.ellipse(img, mx - 0.2, my + 0.4, 2.2, 1.6, pal["vein"])
		"grit":
			Canvas.line(img, Vector2(mx + 4.0, my - 0.6), Vector2(mx - 4.0, my + 0.6), rim, 2.2)
			Canvas.line(img, Vector2(mx + 2.6, my + 0.2), Vector2(mx - 2.6, my + 0.8), pal["core"], 1.2)
		"snarl":
			Canvas.line(img, Vector2(mx + 4.4, my - 1.4), Vector2(mx - 2.0, my + 0.4), rim, 2.0)
			Canvas.line(img, Vector2(mx - 2.0, my + 0.4), Vector2(mx - 4.4, my - 0.8), rim, 2.0)
		_:
			Canvas.line(img, Vector2(mx + 4.2, my - 0.4), Vector2(mx - 4.2, my + 0.6), rim, 2.0)
			Canvas.line(img, Vector2(mx - 4.2, my + 0.6), Vector2(mx - 5.0, my + 2.0), rim, 1.6)


# ------------------------------------------------------------- terra e magma

## Pedacos de terra voando (cavar, explosao, tremor da entrada).
static func _draw_dirt(img: Image, cx: float, amount: int, radius: float, seed_value: int,
		pal: Dictionary) -> void:
	for i in amount:
		var hx: int = Canvas.hash(i + 1, 19, seed_value)
		var hy: int = Canvas.hash(i + 1, 47, seed_value)
		var fx: float = float(hx % 100) / 100.0 * 2.0 - 1.0
		var fy: float = float(hy % 100) / 100.0
		var px: float = cx + fx * radius
		var py: float = 80.0 - fy * (14.0 + radius * 0.5)
		var r: float = 1.5 + float(hx % 3) * 0.7
		Canvas.ellipse(img, px, py, r, r * 0.8, pal["dirt_dark"])
		Canvas.ellipse(img, px - 0.3, py - 0.3, r * 0.62, r * 0.48, pal["dirt_mid"])
		Canvas.ellipse(img, px - 0.5, py - 0.5, r * 0.28, r * 0.22, pal["dirt_light"])


## Explosao de terra e magma (golpe 1): lascas de rocha, terra e raios de
## magma saindo da base em leque, com claridade no centro.
static func _draw_burst(img: Image, cx: float, amount: float, seed_value: int, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var reach: float = 12.0 + 14.0 * amount
	var base := Vector2(cx, 82.0)
	for i in 7:
		var deg: float = 200.0 + 140.0 * float(i) / 6.0
		var dir := Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)) * 0.8)
		var r: float = reach * (0.72 + 0.24 * float(i % 3)) * amount
		var tip: Vector2 = base + dir * r
		if i % 2 == 0:
			# raio de magma
			Canvas.bezier_tube(img, base, base.lerp(tip, 0.5), tip, 2.6, 0.8, pal["vein"], 10)
			Canvas.bezier_tube(img, base, base.lerp(tip, 0.5) + Vector2(0.0, -1.0), tip, 1.2, 0.5,
				pal["hot"], 8)
			Canvas.ellipse(img, tip.x, tip.y, 1.8, 1.6, pal["core"])
		else:
			# lasca de rocha
			var rn := Vector2(-dir.y, dir.x)
			Canvas.polygon(img, [tip + dir * 2.2, tip + rn * 2.4, tip - dir * 2.4, tip - rn * 2.0],
				pal["rock_dark"])
			Canvas.polygon(img, [tip + dir * 1.4 + rn * 0.6, tip + rn * 1.4, tip - dir * 1.0 - rn * 0.4],
				pal["rock_mid"])
	Canvas.ellipse(img, cx, 82.0, 9.0 + 6.0 * amount, 4.2 + 2.4 * amount, pal["dirt_dark"])
	Canvas.ellipse(img, cx - 1.0, 81.0, 6.4 + 4.0 * amount, 2.6 + 1.6 * amount, pal["dirt_mid"])
	Canvas.ellipse(img, cx, 80.4, 3.4 + 2.0 * amount, 1.6 + 1.0 * amount, pal["vein"])


## Bolas de magma cuspidas pelo focinho (golpe 3): voam para a esquerda,
## deixando rastro, e a ultima fica grudada queimando no chao.
static func _draw_magma_balls(img: Image, ox: float, oy: float, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	for i in 3:
		var t: float = clampf(amount * (1.0 + 0.35 * float(i)) - 0.30 * float(i), 0.0, 1.0)
		if t <= 0.05:
			continue
		var px: float = ox - 2.0 - t * (4.5 + 1.6 * float(i))
		var py: float = oy + 1.0 + 3.2 * float(i) - 2.0 * t * (1.0 - float(i) * 0.4)
		var r: float = 2.0 + 1.2 * t
		Canvas.bezier_tube(img, Vector2(ox, oy + 1.0 + 2.0 * float(i)), Vector2(px + 4.0, py),
			Vector2(px, py), 1.6, 0.8, pal["vein"], 8)
		Canvas.ellipse(img, px, py, r, r, pal["flame"])
		Canvas.ellipse(img, px - 0.3, py - 0.4, r * 0.62, r * 0.62, pal["hot"])
		Canvas.ellipse(img, px - 0.5, py - 0.7, r * 0.30, r * 0.30, pal["core"])
		# gota que cai e fica queimando no chao
		if i == 2 and t > 0.6:
			Canvas.ellipse(img, px - 1.0, 83.0, 2.6, 1.4, pal["vein"])
			Canvas.ellipse(img, px - 1.2, 82.6, 1.4, 0.8, pal["hot"])


## Particulas de cinza saindo do corpo (dano).
static func _draw_ash_bits(img: Image, cx: float, cy: float, amount: int, seed_value: int,
		pal: Dictionary) -> void:
	for i in amount:
		var hx: int = Canvas.hash(i + 1, 29, seed_value)
		var hy: int = Canvas.hash(i + 1, 71, seed_value)
		var fx: float = float(hx % 100) / 100.0 * 2.0 - 1.0
		var fy: float = float(hy % 100) / 100.0
		var px: float = cx + fx * 30.0
		var py: float = cy - 6.0 - fy * 22.0
		var r: float = 1.2 + float(hx % 3) * 0.5
		Canvas.ellipse(img, px, py, r, r, pal["light"])
		Canvas.ellipse(img, px - 0.3, py - 0.3, r * 0.5, r * 0.5, pal["highlight"])


## Fumaca saindo do focinho (derrota): bolinhas cinzas subindo devagar.
static func _draw_smoke(img: Image, x: float, y: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var puffs: int = 1 + int(round(amount * 3.0))
	for i in puffs:
		var t: float = float(i) / 3.0
		var px: float = x - 2.0 + t * 6.0 + sin(t * 4.0) * 1.4
		var py: float = y - 3.0 - t * (9.0 + 8.0 * amount)
		var r: float = 1.8 + 1.6 * t
		Canvas.ellipse(img, px, py, r, r, pal["light"])
		Canvas.ellipse(img, px - r * 0.3, py - r * 0.3, r * 0.5, r * 0.5, pal["highlight"])


## Monte de terra na base (entrada): ele acabou de sair da toca.
static func _draw_mound(img: Image, cx: float, amount: float, seed_value: int, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var rx: float = 20.0 + 12.0 * amount
	var ry: float = 2.8 + 2.6 * amount
	var cy: float = 81.5
	Canvas.ellipse(img, cx + 2.0, cy, rx, ry, pal["dirt_dark"])
	Canvas.ellipse(img, cx, cy - 1.0, rx - 3.0, ry - 0.8, pal["dirt_mid"])
	var count: int = 5 + int(round(3.0 * amount))
	for i in count:
		var hx: int = Canvas.hash(i + 1, 11, seed_value)
		var hy: int = Canvas.hash(i + 1, 37, seed_value)
		var fx: float = float(hx % 100) / 100.0 * 2.0 - 1.0
		var fy: float = float(hy % 100) / 100.0
		var px: float = cx + fx * (rx - 4.0)
		var py: float = cy - 1.4 - fy * (ry + 2.0)
		Canvas.ellipse(img, px, py, 1.5, 1.2, pal["dirt_light"])


## Toca na base esquerda (derrota): buraco escuro com a borda de terra; e' para
## la' que ele tenta voltar.
static func _draw_burrow(img: Image, cx: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var rx: float = 5.0 + 4.5 * amount
	var ry: float = 2.2 + 2.0 * amount
	Canvas.ellipse(img, cx, 82.0, rx + 2.4, ry + 1.4, pal["dirt_dark"])
	Canvas.ellipse(img, cx - 0.6, 81.4, rx + 1.0, ry + 0.4, pal["dirt_mid"])
	Canvas.ellipse(img, cx, 82.2, rx, ry, pal["outline"])
	Canvas.ellipse(img, cx - 0.8, 81.6, rx * 0.62, ry * 0.6, pal["deep"])


## Estrela de impacto da cabecada (dentes aquecidos) com lascas.
static func _draw_impact(img: Image, x: float, y: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var reach: float = 4.0 + 5.0 * amount
	for deg: float in [-155.0, -110.0, -60.0, -15.0, 35.0]:
		var rad: float = deg_to_rad(deg)
		var dir := Vector2(cos(rad), sin(rad))
		Canvas.line(img, Vector2(x, y) + dir * 2.4, Vector2(x, y) + dir * (2.4 + reach), pal["hot"], 1.8)
	Canvas.ellipse(img, x, y, 3.6 + 1.8 * amount, 3.2 + 1.6 * amount, pal["core"])
	Canvas.ellipse(img, x, y, 1.9, 1.7, pal["flame"])


# -------------------------------------------------------------------- quadro

## Monta um quadro: toca -> monte de terra -> terra voando -> patas de tras ->
## cauda -> tronco -> placas -> patas da frente -> cabeca -> dentes -> rosto ->
## bolas de magma -> explosao -> impacto -> cinza -> fumaca -> contorno externo.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var ash: int = int(pose.get("ash", 0))
	var glow: float = Canvas.f(pose, "glow", 0.60)
	var pal: Dictionary = _palette(String(pose.get("flash", "")), ash, glow)
	var img := Canvas.new_image(FRAME_SIZE)

	var lean: float = Canvas.f(pose, "lean", 0.0)
	var lift: float = Canvas.f(pose, "lift", 0.0)
	var tilt: float = Canvas.f(pose, "tilt", 0.0)
	var breathe: float = Canvas.f(pose, "breathe", 0.0)
	var tail: float = Canvas.f(pose, "tail", 0.0)
	var flame: float = Canvas.f(pose, "flame", 0.60)
	var ear: float = Canvas.f(pose, "ear", 0.0)
	var dig: float = Canvas.f(pose, "dig", 0.0)
	var burst: float = Canvas.f(pose, "burst", 0.0)
	var impact: float = Canvas.f(pose, "impact", 0.0)
	var spit: float = Canvas.f(pose, "spit", 0.0)
	var muzzle: float = Canvas.f(pose, "muzzle", 0.0)
	var collapse: float = Canvas.f(pose, "collapse", 0.0)
	var crawl: float = Canvas.f(pose, "crawl", 0.0)
	var burrow: float = Canvas.f(pose, "burrow", 0.0)
	var mound: float = Canvas.f(pose, "mound", 0.0)
	var shake: float = Canvas.f(pose, "shake", 0.0)
	var smoke: float = Canvas.f(pose, "smoke", 0.0)
	var plates: float = Canvas.f(pose, "plates", 0.0)
	var hot: float = Canvas.f(pose, "teeth", 0.0)
	var dirt: int = int(pose.get("dirt", 0))
	var ashbits: int = int(pose.get("ashbits", 0))
	var eyes: String = String(pose.get("eyes", "grumpy"))
	var mouth: String = String(pose.get("mouth", "flat"))

	var bx: float = 55.0 + lean - crawl * 6.0
	var by: float = 65.0 + lift + collapse * 3.0 + dig * 2.0 - shake * 1.6
	var roll: float = -collapse * 12.0 + dig * 3.0
	var body_rx: float = 23.0
	var body_ry: float = 16.5 + 0.9 * breathe
	var ground: float = 84.0
	var hx: float = bx - 22.0 - collapse * 3.0
	var hy: float = minf(by + 1.5 + tilt * 0.9 + collapse * 3.6, 69.5)
	var tail_base := Vector2(bx + 20.0, by + 4.0 - collapse * 2.0)

	if burrow > 0.05:
		_draw_burrow(img, 17.0, burrow, pal)
	if mound > 0.05:
		_draw_mound(img, bx - 4.0, mound, seed_value, pal)
	if dirt > 0:
		_draw_dirt(img, bx - 2.0, dirt, 26.0, seed_value, pal)
	# patas do lado oposto (mais escuras)
	_draw_leg(img, Vector2(bx - 12.0, by + 11.0), Vector2(bx - 14.0 - collapse * 2.0, by + 14.0),
		Vector2(bx - 15.0 - collapse * 4.0, ground - 1.0), true, pal)
	_draw_leg(img, Vector2(bx + 18.0, by + 9.0), Vector2(bx + 21.0 + collapse * 2.0, by + 12.0),
		Vector2(bx + 23.0, ground - 1.0), true, pal)
	# cauda (atras do tronco)
	var tail_tip: Vector2 = _draw_tail(img, tail_base, tail * 16.0, flame, pal)
	# tronco, placas e patas da frente
	_draw_body(img, bx, by, body_rx, body_ry, breathe, glow, roll, pal)
	_draw_plates(img, bx, by, body_rx, body_ry, plates, glow, pal)
	var crawl_kick: float = 2.6 * crawl
	_draw_leg(img, Vector2(bx - 18.0, by + 10.0), Vector2(bx - 21.0 - collapse * 2.0, by + 14.0),
		Vector2(bx - 22.0 - collapse * 4.0 - crawl_kick, ground), false, pal)
	_draw_leg(img, Vector2(bx + 14.0, by + 11.0), Vector2(bx + 18.0 + collapse * 2.0, by + 14.0),
		Vector2(bx + 19.0 + collapse * 3.0, ground), false, pal)
	# cabeca, dentes e rosto
	_draw_head(img, hx, hy, tilt, ear, pal)
	_draw_teeth(img, hx - 10.0, hy + 6.2 + tilt * 0.8, glow, hot, 1.0 - 0.55 * collapse, pal)
	_draw_face(img, hx, hy, tilt, eyes, mouth, muzzle, pal)
	if spit > 0.05:
		_draw_magma_balls(img, hx - 12.0, hy + 5.0 + tilt * 0.7, spit, seed_value, pal)
	if burst > 0.05:
		_draw_burst(img, bx - 2.0, burst, seed_value, pal)
	if impact > 0.05:
		_draw_impact(img, hx - 12.0, hy + 1.0, impact, pal)
	if ashbits > 0:
		_draw_ash_bits(img, bx, by - 6.0, ashbits, seed_value, pal)
	if smoke > 0.05:
		_draw_smoke(img, hx - 11.0, hy + 2.0, smoke, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img