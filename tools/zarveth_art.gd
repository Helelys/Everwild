extends RefCounted
## Arte procedural definitiva da Zarveth (96x96, 5 animacoes, 38 quadros).
##
## Salamandra elemental de fogo em perfil, olhando para a esquerda: corpo
## longo e baixo, cabeca estreita com focinho rombudo, olho ambar de palpebra
## caida (arrogante), quatro patas finas com tres garras, cauda comprida e
## grossa na base com a ponta SEMPRE em combustao, e a gola de membrana em
## leque ao redor do pescoco sustentada por espinhos finos. Sem asas e sem
## chifres (a silhueta e' reptiliana, nada de cachorro).
##
## Pele de carvao com veias de lava na lateral (`veins` decide quantas veias
## estao acesas: 0..1) e gola mais quente que o corpo. O ataque tem os DOIS
## golpes do conceito na mesma animacao (contrato de uma animacao `attack`):
## quadros 0-3 = abre a gola e solta a rajada de calor em leque para a
## esquerda; quadros 4-6 = arrancada em zigue-zague (`zig`/`dash`, riscos de
## velocidade) com a cauda em brasa chicoteando a frente (estrela de impacto
## + faiscas). A derrota segue a sequencia do conceito: veias apagam uma a uma,
## a gola murcha e fecha, a pele fica cinza e opaca (`ash` 0..3), o corpo
## deita com a barriga no chao (`flatten`), sai um fio de fumaca (`smoke`) e o
## ultimo quadro vira o rosto com expressao emburrada (`turn`).
##
## So' desenho + dados (quem grava e' tools/generate_creature_sheets_batch2.gd).
## Deterministico: Image + set_pixel, sem RNG e sem antialias.
## Cores: rampa do Varkhan (fogo, tools/generate_pixel_art.gd 66-72), cinzas
## de carvao da paleta (scripts/art/palette.gd: WOOD_*, TEXT_DISABLED,
## ROCK_MID/ROCK_LIGHT, UI_SLOT_BEVEL_DARK) e a brasa de `ffd166`. Nenhum hex
## novo. Arquivos fora de res://assets/.

const Canvas := preload("res://tools/creature_canvas.gd")

const FRAME_SIZE := 96
const SHEET_COLUMNS := 8
const SHEET_ROWS := 5
const ART_DIR := "res://art/zarveth/"
const SHEET_PATH := "res://art/zarveth/zarveth_sheet.png"
const FRAMES_PATH := "res://art/zarveth/zarveth_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"zarveth"

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 6.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 8, "fps": 14.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 7, "fps": 9.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const PAL := {
	"outline": Color("17100b"),    # UI_SLOT_BEVEL_DARK (contorno)
	"deep": Color("241a12"),       # UI_SLOT_BG
	"dark": Color("2b1f1a"),       # INK_DARK
	"mid": Color("34383d"),        # ROCK_OUTLINE (pele de carvao)
	"light": Color("6b6258"),      # TEXT_DISABLED (cinza quente)
	"highlight": Color("8d939b"),  # ROCK_MID (brilho frio do dorso)
	"ash_hi": Color("b0b6bd"),     # ROCK_LIGHT
	"btn": Color("4a3a2a"),        # BUTTON_DISABLED (cinza da pele apagada)
	"vein": Color("e8632a"),       # varkhan.mid (veia de lava)
	"flame": Color("f79a3c"),      # varkhan.light (chama/gola)
	"hot": Color("ffd166"),        # varkhan.highlight (brasa/olho)
	"core": Color("fff3b0"),       # varkhan.belly (nucleo da chama)
	"ember_red": Color("c23c1f"),  # varkhan.dark (brasa apagando)
	"dull": Color("a82a1a"),       # caldrak.dark (veia quase apagada)
}

# --------------------------------------------------------------------- poses
## Chaves das poses (opcionais; neutro = idle quadro 0):
##   lean        deslocamento horizontal (px, + = direita)
##   lift        sobe/desce o corpo (px, negativo sobe)
##   zig         -1..1 deslocamento vertical do zigue-zague (arrancada)
##   dash        0..1 arrancada para a esquerda (px)
##   tilt        inclinacao da cabeca (graus; negativo = focinho sobe)
##   breathe     0..1 respiracao das costelas
##   collar      0..1 gola aberta (0 = murcha/fechada)
##   ember       0..1 temperatura da gola e das brasas
##   veins       0..1 quantas veias de lava estao acesas
##   tail        -1..1.2 giro da cauda (negativo = para baixo/tras)
##   flame       0..1.2 tamanho da chama da ponta da cauda
##   fan         0..1 rajada de calor em leque (golpe 1)
##   impact      0..1 estrela de impacto na frente (chicotada)
##   flatten     0..1 corpo deitado com a barriga no chao (derrota)
##   turn        0..1 rosto virado para longe (emburrado)
##   ash         0..3 cinza/opacidade da pele (derrota)
##   smoke       0..1 fio de fumaca saindo do focinho
##   mound       0..1 monte de brasas na base (entrada)
##   sparks      faiscas voando (contagem)
##   streak      0..1 riscos de velocidade atras
##   eyes        arrogant|half|closed|shut|squint|sulk|focus|wide|x
##   mouth       smirk|open|flat|grit
##   flash       ""|half|full

const IDLE_POSES: Array[Dictionary] = [
	{"collar": 0.35, "ember": 0.45, "veins": 0.55, "flame": 0.70},
	{"lift": -0.6, "breathe": 0.6, "collar": 0.45, "ember": 0.55, "veins": 0.70, "tail": 0.25,
		"flame": 0.80},
	{"lift": -1.0, "breathe": 1.0, "tilt": -1.0, "collar": 0.62, "ember": 0.65, "veins": 0.90,
		"tail": 0.40, "flame": 0.90},
	{"lift": -0.8, "breathe": 0.8, "tilt": -0.5, "collar": 0.50, "ember": 0.55, "veins": 0.75,
		"tail": 0.10, "flame": 0.85, "eyes": "half"},
	{"lift": -0.4, "breathe": 0.4, "tilt": 0.8, "collar": 0.40, "ember": 0.50, "veins": 0.60,
		"tail": -0.30, "flame": 0.75},
	{"lift": -0.2, "breathe": 0.2, "collar": 0.35, "ember": 0.45, "veins": 0.50, "tail": -0.15,
		"flame": 0.70},
]

## Golpe 1 (0-3): abre a gola e dispara a rajada de calor em leque.
## Golpe 2 (4-7): arrancada em zigue-zague e chicotada da cauda em brasa.
const ATTACK_POSES: Array[Dictionary] = [
	{"lift": -2.0, "tilt": -3.0, "collar": 0.70, "ember": 0.80, "veins": 1.0, "flame": 1.0,
		"eyes": "focus", "mouth": "flat"},
	{"lift": -3.0, "tilt": -4.0, "collar": 0.95, "ember": 1.0, "veins": 1.0, "flame": 1.1,
		"eyes": "focus", "mouth": "open"},
	{"lift": -2.0, "tilt": -3.0, "collar": 1.0, "ember": 1.0, "veins": 1.0, "flame": 1.1, "fan": 0.80,
		"eyes": "focus", "mouth": "open", "flash": "half"},
	{"lift": -1.0, "tilt": -2.0, "collar": 0.90, "ember": 0.90, "veins": 0.85, "flame": 1.0, "fan": 0.45,
		"eyes": "focus", "mouth": "open", "sparks": 2},
	{"dash": 0.55, "zig": 1.0, "lift": -1.0, "collar": 0.50, "ember": 0.70, "veins": 0.90, "tail": 0.8,
		"flame": 1.0, "eyes": "focus", "mouth": "flat", "sparks": 3, "streak": 0.5},
	{"dash": 1.0, "zig": -1.0, "lift": -2.0, "collar": 0.40, "ember": 0.70, "veins": 1.0, "tail": 1.1,
		"flame": 1.2, "eyes": "focus", "mouth": "open", "sparks": 4, "streak": 1.0},
	{"dash": 0.25, "zig": 0.6, "lift": -1.0, "collar": 0.60, "ember": 0.85, "veins": 0.85, "tail": -1.3,
		"flame": 1.3, "eyes": "wide", "mouth": "open", "impact": 0.9, "sparks": 3},
	{"collar": 0.45, "ember": 0.60, "veins": 0.45, "tail": -0.4, "flame": 0.90, "eyes": "arrogant",
		"mouth": "smirk"},
]

const HIT_POSES: Array[Dictionary] = [
	{"lean": -4.0, "lift": 0.5, "tilt": 2.0, "collar": 0.05, "ember": 0.30, "veins": 1.0, "flame": 0.50,
		"eyes": "shut", "mouth": "open", "flash": "full", "sparks": 2},
	{"lean": -5.0, "lift": -1.0, "tilt": 1.0, "collar": 0.0, "ember": 0.25, "veins": 0.80, "flame": 0.40,
		"eyes": "shut", "mouth": "open", "flash": "half", "sparks": 3},
	{"lean": -2.5, "lift": 0.3, "tilt": 0.5, "collar": 0.15, "ember": 0.40, "veins": 0.55, "flame": 0.60,
		"eyes": "squint", "mouth": "flat"},
	{"lean": -0.8, "collar": 0.30, "ember": 0.45, "veins": 0.30, "flame": 0.65, "eyes": "sulk",
		"mouth": "flat"},
]

## Derrota: veias apagando (1 -> 0), gola murcha, pele cinza (ash 0 -> 3),
## corpo deitado (flatten), fumaca no focinho e rosto virado no fim.
const DEFEAT_POSES: Array[Dictionary] = [
	{"lean": -2.5, "lift": 0.5, "tilt": 1.5, "collar": 0.10, "ember": 0.35, "veins": 0.90,
		"flame": 0.50, "eyes": "shut", "mouth": "open", "flash": "half", "sparks": 2, "ash": 0},
	{"lean": -2.0, "lift": 1.5, "tilt": 1.0, "collar": 0.05, "ember": 0.25, "veins": 0.65,
		"flame": 0.35, "eyes": "shut", "mouth": "flat", "ash": 0, "smoke": 0.30},
	{"lean": -1.0, "lift": 2.5, "tilt": 0.5, "collar": 0.0, "ember": 0.15, "veins": 0.45,
		"flame": 0.20, "eyes": "closed", "mouth": "flat", "ash": 1, "smoke": 0.55, "flatten": 0.2},
	{"lift": 3.2, "tilt": 0.0, "collar": 0.0, "ember": 0.05, "veins": 0.25, "flame": 0.10,
		"eyes": "closed", "mouth": "flat", "ash": 1, "smoke": 0.75, "flatten": 0.5},
	{"lift": 3.8, "tilt": 0.0, "collar": 0.0, "ember": 0.0, "veins": 0.10, "flame": 0.0,
		"eyes": "closed", "mouth": "flat", "ash": 2, "smoke": 0.90, "flatten": 0.8},
	{"lift": 4.2, "tilt": -0.5, "collar": 0.0, "ember": 0.0, "veins": 0.0, "flame": 0.0,
		"eyes": "sulk", "mouth": "flat", "ash": 2, "smoke": 1.0, "flatten": 1.0, "turn": 0.5},
	{"lift": 4.4, "tilt": -0.5, "collar": 0.0, "ember": 0.0, "veins": 0.0, "flame": 0.0,
		"eyes": "sulk", "mouth": "flat", "ash": 3, "smoke": 0.80, "flatten": 1.0, "turn": 1.0},
]

## Entrada: sai de um monte de brasas, levanta o corpo e abre a gola.
const ENTRANCE_POSES: Array[Dictionary] = [
	{"lift": 3.0, "tilt": 1.0, "collar": 0.0, "ember": 0.20, "veins": 0.20, "flame": 0.20,
		"eyes": "closed", "mound": 1.0},
	{"lift": 1.5, "tilt": 0.5, "collar": 0.10, "ember": 0.40, "veins": 0.50, "flame": 0.50,
		"eyes": "closed", "mound": 0.80, "sparks": 2},
	{"lift": -0.5, "tilt": -1.5, "collar": 0.45, "ember": 0.70, "veins": 0.80, "flame": 0.80,
		"eyes": "arrogant", "mound": 0.40, "sparks": 3},
	{"lift": -2.0, "tilt": -3.0, "collar": 0.95, "ember": 1.0, "veins": 1.0, "flame": 1.0,
		"eyes": "arrogant", "mouth": "smirk", "mound": 0.15, "sparks": 2},
	{"lift": -1.0, "tilt": -1.0, "collar": 0.70, "ember": 0.75, "veins": 0.70, "flame": 0.85,
		"eyes": "arrogant", "mouth": "smirk"},
	{"collar": 0.40, "ember": 0.50, "veins": 0.50, "flame": 0.70, "eyes": "arrogant", "mouth": "smirk"},
]

const POSES: Array = [IDLE_POSES, ATTACK_POSES, HIT_POSES, DEFEAT_POSES, ENTRANCE_POSES]
## Quadro representativo de cada animacao: idle 2 (gola semiaberta),
## attack 2 (rajada de calor), hit 0 (clarao), defeat 6 (cinza e emburrada),
## entrance 3 (gola aberta).
const KEY_FRAMES: Array[int] = [2, 2, 0, 6, 3]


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

## `flash` clareia a rampa (mesma regra do Varkhan e do Lote 1); `ash` 0..3
## apaga o fogo e deixa a pele cinza e opaca, na ordem do conceito de derrota.
static func _palette(flash: String, ash: int, ember: float) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if ash == 1:
		pal["vein"] = PAL["dull"]
		pal["flame"] = PAL["vein"]
		pal["hot"] = PAL["flame"]
		pal["core"] = PAL["hot"]
		pal["ember_red"] = PAL["dull"]
	elif ash == 2:
		pal["vein"] = PAL["dull"]
		pal["flame"] = PAL["light"]
		pal["hot"] = PAL["highlight"]
		pal["core"] = PAL["ash_hi"]
		pal["ember_red"] = PAL["dull"]
		pal["dark"] = PAL["btn"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["ash_hi"]
	elif ash >= 3:
		pal["vein"] = PAL["light"]
		pal["flame"] = PAL["light"]
		pal["hot"] = PAL["highlight"]
		pal["core"] = PAL["ash_hi"]
		pal["ember_red"] = PAL["light"]
		pal["deep"] = PAL["btn"]
		pal["dark"] = PAL["btn"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["ash_hi"]
	if ash < 1 and ember < 0.35:
		pal["core"] = PAL["hot"]
		pal["hot"] = PAL["flame"]
		pal["flame"] = PAL["ember_red"]
	if flash == "half":
		pal["deep"] = PAL["dark"]
		pal["dark"] = PAL["mid"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["ash_hi"]
		pal["vein"] = PAL["flame"]
		pal["flame"] = PAL["hot"]
		pal["hot"] = PAL["core"]
	elif flash == "full":
		pal["outline"] = PAL["hot"]
		pal["deep"] = PAL["flame"]
		pal["dark"] = PAL["flame"]
		pal["mid"] = PAL["hot"]
		pal["light"] = PAL["core"]
		pal["highlight"] = PAL["core"]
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

## Pata fina de salamandra: coxa, joelho, canela e pe com tres garras.
## `far` desenha a pata do outro lado (mais escura e deslocada para tras).
static func _draw_leg(img: Image, hip: Vector2, knee: Vector2, foot: Vector2, far: bool,
		pal: Dictionary) -> void:
	var base: Color = pal["deep"] if far else pal["dark"]
	var shine: Color = pal["dark"] if far else pal["light"]
	var mid_a: Vector2 = hip.lerp(knee, 0.5) + Vector2(-1.6, 0.4)
	var mid_b: Vector2 = knee.lerp(foot, 0.5) + Vector2(1.2, -0.6)
	Canvas.bezier_tube(img, hip, mid_a, knee, 2.5, 1.9, base, 8)
	Canvas.bezier_tube(img, hip + Vector2(0.4, -0.5), mid_a + Vector2(-0.4, -0.5), knee + Vector2(0.3, -0.4),
		0.9, 0.7, shine, 8)
	Canvas.bezier_tube(img, knee, mid_b, foot, 1.9, 1.4, base, 8)
	Canvas.bezier_tube(img, knee + Vector2(0.3, -0.3), mid_b + Vector2(0.6, -0.5), foot + Vector2(0.2, -0.3),
		0.7, 0.5, shine, 8)
	Canvas.ellipse(img, knee.x, knee.y, 2.2, 1.7, base)
	Canvas.ellipse(img, knee.x - 0.4, knee.y - 0.5, 1.0, 0.7, shine)
	# pe com tres garras finas apontando para a frente (esquerda)
	Canvas.ellipse(img, foot.x, foot.y, 2.3, 1.5, base)
	for i in 3:
		var deg: float = 152.0 + 20.0 * float(i)
		var dir := Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)))
		Canvas.line(img, foot + Vector2(-0.6, 0.4), foot + dir * 3.6, pal["light"] if not far else pal["dark"],
			1.5)


# -------------------------------------------------------------- corpo e cauda

## Tronco longo e baixo: dorso claro (luz de cima), barriga escura, costelas
## que acompanham a respiracao (`breathe`) e o brilho interno do calor na
## linha da barriga quando a brasa esta' alta.
static func _draw_body(img: Image, cx: float, cy: float, rx: float, ry: float, breathe: float,
		ember: float, pal: Dictionary) -> void:
	var clip: Image = Canvas.mask_ellipse(cx, cy, rx, ry)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx + rx * 0.06, cy + ry * 0.34, rx * 0.92, ry * 0.80), pal["light"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx - rx * 0.04, cy - ry * 0.26, rx * 0.90, ry * 0.74), pal["dark"])
	# dorso: faixa clara de cima (luz de cima-esquerda)
	Canvas.ellipse_in(img, clip, cx - rx * 0.10, cy - ry * 0.52, rx * 0.72, ry * 0.24, pal["highlight"])
	# barriga: sombra de baixo
	Canvas.ellipse_in(img, clip, cx - rx * 0.06, cy + ry * 0.66, rx * 0.74, ry * 0.26, pal["deep"])
	# costelas (respiracao)
	for i in 3:
		var k: float = -0.34 + 0.34 * float(i)
		var h: float = ry * (0.56 + 0.10 * breathe)
		Canvas.arc_in(img, clip, cx + rx * k, cy - ry * 0.06, rx * 0.20, h, 20.0, 160.0, pal["deep"], 1.3)
	# calor interno na linha da barriga
	if ember > 0.55:
		Canvas.arc_in(img, clip, cx, cy - ry * 0.20, rx * 0.86, ry * 0.70, 34.0, 146.0, pal["vein"], 1.5)


## Cauda comprida e grossa na base, afinando ate' a ponta, que queima sempre.
## `tail_deg` gira a cauda em torno da base; devolve a ponta.
static func _draw_tail(img: Image, base: Vector2, tail_deg: float, pal: Dictionary) -> Vector2:
	var t1: Vector2 = base + _rot(Vector2(10.0, 2.0), tail_deg)
	var t2: Vector2 = base + _rot(Vector2(17.0, -5.0), tail_deg)
	Canvas.bezier_tube(img, base, t1, t2, 6.2, 1.8, pal["dark"], 16)
	# luz no dorso da cauda e sombra na barriga
	Canvas.bezier_tube(img, base + _rot(Vector2(0.0, -1.6), tail_deg), t1 + _rot(Vector2(0.4, -1.4), tail_deg),
		t2 + _rot(Vector2(0.2, -0.8), tail_deg), 2.4, 0.8, pal["mid"], 14)
	Canvas.bezier_tube(img, base + _rot(Vector2(1.4, -2.2), tail_deg), t1 + _rot(Vector2(1.8, -2.0), tail_deg),
		t2 + _rot(Vector2(1.2, -1.2), tail_deg), 1.1, 0.4, pal["highlight"], 12)
	Canvas.bezier_tube(img, base + _rot(Vector2(1.0, 3.4), tail_deg), t1 + _rot(Vector2(1.4, 3.0), tail_deg),
		t2 + _rot(Vector2(0.8, 1.8), tail_deg), 1.8, 0.8, pal["deep"], 12)
	return t2


## Chama da ponta da cauda (sempre acesa, tremula com `seed`): lingua alta
## com nucleo claro e duas linguetas menores.
static func _draw_flame(img: Image, x: float, y: float, size: float, seed_value: int, pal: Dictionary) -> void:
	if size <= 0.05:
		return
	var h: float = 5.0 + 6.0 * size
	var w: float = 2.0 + 1.8 * size
	var wob: float = (float(Canvas.hash(1, 7, seed_value) % 5) - 2.0) * 0.6
	Canvas.polygon(img, [Vector2(x - w, y + 1.0), Vector2(x + w, y + 1.0),
		Vector2(x + wob, y - h)], pal["flame"])
	Canvas.polygon(img, [Vector2(x - w * 0.55, y + 0.6), Vector2(x + w * 0.55, y + 0.6),
		Vector2(x + wob * 0.5, y - h * 0.66)], pal["hot"])
	Canvas.polygon(img, [Vector2(x - w * 0.26, y + 0.2), Vector2(x + w * 0.26, y + 0.2),
		Vector2(x + wob * 0.2, y - h * 0.38)], pal["core"])
	# linguetas laterais
	var side: float = 1.0 if Canvas.hash(2, 11, seed_value) % 2 == 0 else -1.0
	Canvas.polygon(img, [Vector2(x + side * w * 0.8, y + 0.6),
		Vector2(x + side * (w + 2.2), y - h * 0.30), Vector2(x + side * w * 0.5, y - h * 0.22)],
		pal["flame"])


## Veias de lava no flanco: cinco riscos que sobem em diagonal. `veins` 0..1
## acende as primeiras (na derrota elas apagam uma a uma).
static func _draw_veins(img: Image, cx: float, cy: float, rx: float, ry: float, veins: float,
		pal: Dictionary) -> void:
	var total: int = 4
	var lit: int = int(round(clampf(veins, 0.0, 1.0) * float(total)))
	for i in total:
		if i >= lit:
			break
		var t: float = float(i) / float(total - 1)
		var x0: float = cx - rx * 0.46 + rx * 0.86 * t
		var p0 := Vector2(x0, cy - ry * 0.26)
		var p1 := Vector2(x0 + 2.2, cy + ry * 0.06)
		var p2 := Vector2(x0 + 3.8, cy + ry * 0.42)
		Canvas.bezier_tube(img, p0, p1, p2, 1.2, 0.9, pal["vein"], 8)
		Canvas.bezier_tube(img, p0 + Vector2(0.3, 0.4), p1 + Vector2(0.3, 0.4), p2 + Vector2(-0.2, -0.2),
			0.7, 0.4, pal["hot"], 8)


# --------------------------------------------------------------------- gola

## Gola de membrana em leque ao redor do pescoco, sustentada por espinhos
## finos: abre com `collar` (0 = murcha, 1 = leque inteiro), a membrana fica
## mais quente que o corpo (`ember`) e as pontas tremulam como chamas.
static func _draw_collar(img: Image, nx: float, ny: float, collar: float, ember: float,
		seed_value: int, pal: Dictionary) -> void:
	var spread: float = 15.0 + 63.0 * collar
	var reach: float = 7.0 + 16.0 * collar
	var count: int = 7
	var base := Vector2(nx, ny)
	var pts: Array = [base]
	var tips: Array = []
	for i in count + 1:
		var a: float = 270.0 - spread + 2.0 * spread * float(i) / float(count)
		var deg: float = a - 270.0
		var rad: float = reach * (0.74 + 0.26 * cos(deg_to_rad(deg * 1.5)))
		var tip := Vector2(nx + cos(deg_to_rad(a)) * rad, ny + sin(deg_to_rad(a)) * rad * 0.94)
		tips.append(tip)
		pts.append(tip)
	Canvas.polygon(img, pts, pal["flame"] if ember > 0.35 else pal["vein"])
	var inner: Array = []
	for p: Vector2 in pts:
		inner.append(base.lerp(p, 0.64))
	Canvas.polygon(img, inner, pal["hot"] if ember > 0.50 else pal["flame"])
	# espinhos finos: um por ponta (a estrutura da gola)
	for i in tips.size():
		var tip: Vector2 = tips[i]
		Canvas.bezier_tube(img, base, base.lerp(tip, 0.5) + Vector2(0.0, -1.0), tip, 1.8, 0.8,
			pal["vein"], 8)
		Canvas.ellipse(img, tip.x, tip.y, 1.3, 1.3, pal["hot"] if ember > 0.40 else pal["flame"])
	# bordas tremulando como chamas
	for i in tips.size():
		if i % 2 == 0:
			var tip: Vector2 = tips[i]
			var wob: float = (float(Canvas.hash(i + 1, 5, seed_value) % 4) - 1.5) * 0.9
			Canvas.polygon(img, [Vector2(tip.x - 1.6, tip.y), Vector2(tip.x + 1.6, tip.y),
				Vector2(tip.x + wob, tip.y - 3.2 - 2.2 * ember)],
				pal["hot"] if ember > 0.50 else pal["flame"])


# ------------------------------------------------------------------ cabeca

## Cabeca estreita com focinho rombudo apontando para a esquerda. `tilt`
## levanta (negativo) ou abaixa o focinho.
static func _draw_head(img: Image, hx: float, hy: float, tilt: float, pal: Dictionary) -> void:
	var clip: Image = Canvas.mask_ellipse(hx, hy, 7.4, 5.6)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(hx + 0.8, hy + 2.0, 6.8, 4.3), pal["light"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(hx - 0.7, hy - 1.5, 6.6, 4.1), pal["dark"])
	Canvas.ellipse_in(img, clip, hx + 0.4, hy - 2.6, 4.4, 1.4, pal["highlight"])
	# focinho comprido e baixo (le' como reptil, nao como focinho de cachorro)
	var sn0 := Vector2(hx - 2.4, hy + 1.2)
	var sn1 := Vector2(hx - 7.6, hy + 1.9 + tilt * 0.5)
	var sn2 := Vector2(hx - 11.4, hy + 2.4 + tilt)
	Canvas.bezier_tube(img, sn0, sn1, sn2, 4.0, 2.6, pal["dark"], 10)
	Canvas.bezier_tube(img, sn0 + Vector2(0.0, -1.2), sn1 + Vector2(0.0, -1.0), sn2 + Vector2(0.3, -0.8),
		1.5, 0.9, pal["mid"], 10)
	Canvas.bezier_tube(img, sn0 + Vector2(0.3, 1.8), sn1 + Vector2(0.5, 1.6), sn2 + Vector2(0.7, 1.2),
		1.4, 0.9, pal["deep"], 10)
	Canvas.ellipse(img, sn2.x, sn2.y, 2.9, 2.3, pal["dark"])
	Canvas.ellipse(img, sn2.x - 0.3, sn2.y - 1.0, 1.6, 0.9, pal["light"])
	Canvas.ellipse(img, sn2.x - 0.7, sn2.y - 0.6, 0.8, 0.7, pal["outline"])


## Olho ambar de palpebra caida + boca do focinho. `turn` empurra o olhar para
## longe (rosto virado, emburrado) e a boca desce.
static func _draw_face(img: Image, hx: float, hy: float, tilt: float, turn: float, eyes: String,
		mouth: String, pal: Dictionary) -> void:
	var ex: float = hx - 1.8 + turn * 1.6
	var ey: float = hy - 1.2 - turn * 1.0
	var r: float = 3.1
	var rim: Color = pal["outline"]
	match eyes:
		"closed":
			Canvas.arc(img, ex, ey, r + 0.4, r * 0.8, 20.0, 160.0, rim, 1.8)
		"shut":
			Canvas.line(img, Vector2(ex - r, ey - r * 0.7), Vector2(ex + r * 0.2, ey + 0.6), rim, 1.8)
			Canvas.line(img, Vector2(ex - r, ey + r * 0.7), Vector2(ex + r * 0.2, ey + 0.6), rim, 1.8)
		"x":
			Canvas.line(img, Vector2(ex - r * 0.8, ey - r * 0.8), Vector2(ex + r * 0.8, ey + r * 0.8), rim, 1.8)
			Canvas.line(img, Vector2(ex + r * 0.8, ey - r * 0.8), Vector2(ex - r * 0.8, ey + r * 0.8), rim, 1.8)
		_:
			# globo ambar com pupila em fenda
			Canvas.ellipse(img, ex, ey, r, r, pal["hot"])
			Canvas.ellipse(img, ex + 0.4, ey + 0.4, r * 0.86, r * 0.86, pal["flame"])
			Canvas.ellipse(img, ex + 0.4 + turn * 0.9, ey + 0.2, r * 0.30, r * 0.62, rim)
			Canvas.rect(img, int(ex - 1.0), int(ey - r * 0.7), 2, 2, pal["core"])
			var lid: float = 0.38
			match eyes:
				"arrogant":
					lid = 0.36
				"half":
					lid = 0.52
				"squint":
					lid = 0.48
				"focus":
					lid = 0.30
				"sulk":
					lid = 0.46
				"wide":
					lid = 0.12
			# palpebra: cobre a parte de cima do globo com a cor da pele
			if lid > 0.15:
				Canvas.ellipse(img, ex, ey - r * (1.0 - lid * 0.6) - 1.2, r + 0.8, r * (lid + 0.55),
					pal["mid"])
				Canvas.line(img, Vector2(ex - r - 0.6, ey - r * (1.0 - lid) - 0.4),
					Vector2(ex + r + 0.6, ey - r * (1.0 - lid) - 0.4), rim, 1.6)
			# sobrancelha: inclinada para a frente (arrogante) ou caida no canto
			if eyes == "sulk":
				Canvas.line(img, Vector2(ex + r * 0.9, ey - r - 1.6), Vector2(ex - r * 0.9, ey - r - 0.2),
					pal["deep"], 2.0)
			elif eyes != "wide":
				Canvas.line(img, Vector2(ex - r * 1.2, ey - r - 1.8), Vector2(ex + r * 0.8, ey - r - 0.6),
					pal["deep"], 2.0)
	# boca no focinho
	var mx: float = hx - 7.0
	var my: float = hy + 2.9 + tilt * 0.7
	match mouth:
		"open":
			Canvas.polygon(img, [Vector2(mx + 3.6, my - 1.4), Vector2(mx - 4.6, my + 1.4),
				Vector2(mx + 1.2, my + 3.2)], rim)
			Canvas.polygon(img, [Vector2(mx + 1.6, my - 0.8), Vector2(mx - 2.6, my + 1.2),
				Vector2(mx + 0.8, my + 2.0)], pal["vein"])
		"flat":
			Canvas.line(img, Vector2(mx + 4.0, my + 0.2), Vector2(mx - 4.6, my + 1.6), rim, 1.8)
		"grit":
			Canvas.line(img, Vector2(mx + 4.0, my + 0.2), Vector2(mx - 4.6, my + 1.6), rim, 2.2)
			for i in 3:
				Canvas.line(img, Vector2(mx + 2.6 - 2.6 * float(i), my + 0.6 + 0.5 * float(i)),
					Vector2(mx + 2.6 - 2.6 * float(i), my + 2.0 + 0.5 * float(i)), pal["core"], 1.0)
		_:
			# sorriso de canto levantado (arrogante)
			Canvas.line(img, Vector2(mx + 4.2, my + 0.6), Vector2(mx - 3.4, my + 1.4), rim, 1.8)
			Canvas.line(img, Vector2(mx + 4.2, my + 0.6), Vector2(mx + 5.0, my - 0.6), rim, 1.6)


# ------------------------------------------------------- efeitos do ataque etc

## Rajada de calor em leque (golpe 1): raios de fogo abrindo para a esquerda a
## partir da boca, com arcos de calor entre eles.
static func _draw_fan(img: Image, ox: float, oy: float, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var reach: float = 7.0 + 8.0 * amount
	var base := Vector2(ox, oy)
	for i in 5:
		var deg: float = 180.0 - 36.0 + 18.0 * float(i)
		var dir := Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)))
		var wob: float = (float(Canvas.hash(i + 1, 23, seed_value) % 4) - 1.5) * 1.0
		var tip: Vector2 = base + dir * (reach * (0.78 + 0.10 * float(i % 3))) + Vector2(0.0, wob)
		Canvas.bezier_tube(img, base, base.lerp(tip, 0.5), tip, 2.4, 0.8, pal["flame"], 10)
		Canvas.ellipse(img, tip.x, tip.y, 1.7, 1.5, pal["hot"])
	for k in 2:
		var rr: float = reach * (0.46 + 0.30 * float(k))
		Canvas.arc(img, base.x, base.y, rr, rr, 150.0, 210.0, pal["core"] if k == 0 else pal["hot"], 1.6)


## Faiscas voando (ataque, dano, entrada): losangos quentes por hash.
static func _draw_sparks(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 1, 31, seed_value)
		var hy: int = Canvas.hash(i + 1, 67, seed_value)
		var x: float = 12.0 + float(hx % 72)
		var y: float = 14.0 + float(hy % 34)
		Canvas.polygon(img, [Vector2(x, y - 2.6), Vector2(x + 1.6, y), Vector2(x, y + 2.6),
			Vector2(x - 1.6, y)], pal["flame"])
		Canvas.rect(img, int(x) - 1, int(y) - 1, 2, 2, pal["core"])


## Fio de fumaca saindo do focinho (derrota): bolinhas cinzas subindo.
static func _draw_smoke(img: Image, x: float, y: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var puffs: int = 1 + int(round(amount * 3.0))
	for i in puffs:
		var t: float = float(i) / 3.0
		var px: float = x - 2.0 + t * 7.0 + sin(t * 4.0) * 1.6
		var py: float = y - 3.0 - t * (9.0 + 8.0 * amount)
		var r: float = 1.6 + 1.5 * t
		Canvas.ellipse(img, px, py, r, r, pal["light"])
		Canvas.ellipse(img, px - r * 0.3, py - r * 0.3, r * 0.5, r * 0.5, pal["highlight"])


## Monte de brasas na base (entrada): o bicho sai da toca quente.
static func _draw_mound(img: Image, cx: float, amount: float, seed_value: int, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var rx: float = 18.0 + 12.0 * amount
	var ry: float = 3.0 + 2.8 * amount
	var cy: float = 80.5
	Canvas.ellipse(img, cx + 2.0, cy, rx, ry, pal["deep"])
	Canvas.ellipse(img, cx, cy - 1.2, rx - 3.0, ry - 1.0, pal["dark"])
	var count: int = 6 + int(round(4.0 * amount))
	for i in count:
		var hx: int = Canvas.hash(i + 1, 13, seed_value)
		var hy: int = Canvas.hash(i + 1, 41, seed_value)
		var fx: float = float(hx % 100) / 100.0 * 2.0 - 1.0
		var fy: float = float(hy % 100) / 100.0
		var px: float = cx + fx * (rx - 4.0)
		var py: float = cy - 1.0 - fy * (ry + 2.4)
		var r: float = 1.6 + float(hx % 3) * 0.5
		Canvas.ellipse(img, px, py, r, r * 0.8, pal["flame"] if hx % 2 == 0 else pal["vein"])
		Canvas.ellipse(img, px - 0.3, py - 0.3, r * 0.45, r * 0.4, pal["hot"])


## Estrela de impacto da chicotada da cauda (frente do corpo) com lascas.
static func _draw_impact(img: Image, x: float, y: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var reach: float = 4.0 + 5.0 * amount
	for deg: float in [-160.0, -115.0, -70.0, -25.0, 20.0]:
		var rad: float = deg_to_rad(deg)
		var dir := Vector2(cos(rad), sin(rad))
		Canvas.line(img, Vector2(x, y) + dir * 2.2, Vector2(x, y) + dir * (2.2 + reach), pal["hot"], 1.7)
	Canvas.ellipse(img, x, y, 3.4 + 1.6 * amount, 3.0 + 1.4 * amount, pal["core"])
	Canvas.ellipse(img, x, y, 1.8, 1.6, pal["flame"])


## Riscos de velocidade atras do corpo (arrancada em zigue-zague).
static func _draw_streaks(img: Image, cx: float, cy: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	for i in 3:
		var y: float = cy - 6.0 + 7.0 * float(i)
		var x0: float = cx + 14.0
		var length: float = (8.0 + 5.0 * float(i)) * amount
		Canvas.line(img, Vector2(x0, y), Vector2(x0 + length, y),
			pal["core"] if i == 1 else pal["flame"], 1.8)


# -------------------------------------------------------------------- quadro

## Monta um quadro: riscos -> monte de brasas -> patas de tras -> cauda ->
## tronco -> veias -> patas da frente -> gola -> cabeca -> rosto -> rajada ->
## impacto -> faiscas -> fumaca -> chama da cauda -> contorno externo.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var ash: int = int(pose.get("ash", 0))
	var ember: float = Canvas.f(pose, "ember", 0.45)
	var pal: Dictionary = _palette(String(pose.get("flash", "")), ash, ember)
	var img := Canvas.new_image(FRAME_SIZE)

	var lean: float = Canvas.f(pose, "lean", 0.0)
	var lift: float = Canvas.f(pose, "lift", 0.0)
	var zig: float = Canvas.f(pose, "zig", 0.0)
	var dash: float = Canvas.f(pose, "dash", 0.0)
	var tilt: float = Canvas.f(pose, "tilt", 0.0)
	var breathe: float = Canvas.f(pose, "breathe", 0.0)
	var collar: float = Canvas.f(pose, "collar", 0.35)
	var veins: float = Canvas.f(pose, "veins", 0.55)
	var tail: float = Canvas.f(pose, "tail", 0.0)
	var flame: float = Canvas.f(pose, "flame", 0.70)
	var fan: float = Canvas.f(pose, "fan", 0.0)
	var impact: float = Canvas.f(pose, "impact", 0.0)
	var flatten: float = Canvas.f(pose, "flatten", 0.0)
	var turn: float = Canvas.f(pose, "turn", 0.0)
	var smoke: float = Canvas.f(pose, "smoke", 0.0)
	var mound: float = Canvas.f(pose, "mound", 0.0)
	var streak: float = Canvas.f(pose, "streak", 0.0)
	var sparks: int = int(pose.get("sparks", 0))
	var eyes: String = String(pose.get("eyes", "arrogant"))
	var mouth: String = String(pose.get("mouth", "smirk"))

	var bx: float = 55.0 + lean - dash * 4.0
	var by: float = 68.0 + lift + zig * 2.6 + flatten * 3.4
	var body_rx: float = 16.0
	var body_ry: float = 7.6 - flatten * 1.8 + 0.6 * breathe
	var ground: float = 81.5
	var hx: float = bx - 21.0 + turn * 4.5
	var hy: float = by - 2.2 + tilt * 0.8 - turn * 1.6
	var tail_base := Vector2(bx + 13.0, by - 1.0)
	var collar_base := Vector2(bx - 10.0, by - 3.4)

	if streak > 0.05:
		_draw_streaks(img, bx, by, streak, pal)
	_draw_mound(img, bx - 2.0, mound, seed_value, pal)
	# patas do lado oposto (mais escuras, um pouco atras)
	var splay: float = flatten * 4.0
	_draw_leg(img, Vector2(bx - 7.0 + 2.4, by + 3.6), Vector2(bx - 10.4 + 2.4 - splay * 0.6, by + 7.6),
		Vector2(bx - 12.0 + 2.0 - splay, ground - 1.0), true, pal)
	_draw_leg(img, Vector2(bx + 9.6, by + 3.6), Vector2(bx + 14.0 + splay * 0.6, by + 7.6),
		Vector2(bx + 15.6, ground - 1.0), true, pal)
	# cauda (atras do tronco)
	var tail_tip: Vector2 = _draw_tail(img, tail_base, tail * 26.0, pal)
	# tronco e veias
	_draw_body(img, bx, by, body_rx, body_ry, breathe, ember, pal)
	_draw_veins(img, bx, by, body_rx, body_ry, veins, pal)
	# patas da frente (lado visivel)
	_draw_leg(img, Vector2(bx - 8.6, by + 4.2), Vector2(bx - 11.6 - splay * 0.8, by + 8.2),
		Vector2(bx - 13.6 - splay, ground), false, pal)
	_draw_leg(img, Vector2(bx + 7.6, by + 4.2), Vector2(bx + 11.4 + splay * 0.8, by + 8.2),
		Vector2(bx + 13.6 + splay, ground), false, pal)
	# gola em leque (atras da cabeca, por cima do ombro)
	_draw_collar(img, collar_base.x, collar_base.y, collar, ember, seed_value, pal)
	# pescoco e cabeca
	Canvas.bezier_tube(img, Vector2(bx - 13.0, by - 0.4), Vector2(bx - 16.5, by - 1.4),
		Vector2(hx + 3.6, hy + 0.8), 4.4, 3.6, pal["dark"], 10)
	Canvas.bezier_tube(img, Vector2(bx - 13.0, by - 1.6), Vector2(bx - 16.5, by - 2.6),
		Vector2(hx + 3.6, hy - 0.4), 1.8, 1.3, pal["mid"], 10)
	_draw_head(img, hx, hy, tilt, pal)
	_draw_face(img, hx, hy, tilt, turn, eyes, mouth, pal)
	# rajada de calor (golpe 1) sai da boca
	if fan > 0.05:
		_draw_fan(img, hx - 12.0, hy + 4.0 + tilt * 0.7, fan, seed_value, pal)
	if impact > 0.05:
		_draw_impact(img, tail_tip.x - 1.0, tail_tip.y - 1.0, impact, pal)
	if sparks > 0:
		_draw_sparks(img, sparks, seed_value, pal)
	if smoke > 0.05:
		_draw_smoke(img, hx - 10.0, hy + 2.0, smoke, pal)
	_draw_flame(img, tail_tip.x, tail_tip.y, flame, seed_value, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img