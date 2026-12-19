extends RefCounted
## Arte procedural definitiva da Nymbryalis (96x96, 5 animacoes, 30 quadros).
##
## Caranguejo elemental de agua, pequeno, de frente, com patas laterais
## desproporcionalmente grandes e duas pincas erguidas: carapaca robusta e
## segmentada (aro duro embaixo, tres arcos de segmento, crista central, sulcos
## laterais e brilho molhado de cima-esquerda), olhos grandes em haste que
## acompanham o ambiente (`gaze`), boca que infla antes do jato (`muzzle`),
## seis pernas laterais articuladas (quadril, joelho, ponta) e bolhas/gotas.
## Agitada e curiosa: no idle troca de passo para os lados, abre e fecha as
## pincas, olha em volta e solta bolhas.
##
## O ataque tem os DOIS golpes do conceito na mesma animacao (o contrato da
## batalha toca uma unica animacao `attack`): quadros 0-3 = investida lateral
## com fechada de pinca (estrela de impacto + gotas); quadros 4-7 = corpo infla,
## a boca faz um saco e dispara o jato de agua concentrado para a esquerda.
## A derrota e' carismatica: o corpo entra na concha (`tuck`), pernas e pincas
## recolhem, as hastes somem e o ultimo quadro e' a concha fechada com bolhas.
##
## So' desenho + dados (quem grava e' tools/generate_creature_sheets_batch2.gd).
## Deterministico: Image + set_pixel, sem RNG e sem antialias.
## Cores: rampa de agua do Elarion (tools/generate_pixel_art.gd 130-135) +
## ELEM_WATER (`7cc8ff`, scripts/art/palette.gd). Nenhum hex novo. Arquivos
## fora de res://assets/.

const Canvas := preload("res://tools/creature_canvas.gd")

const FRAME_SIZE := 96
const CENTER_X := 48
const SHEET_COLUMNS := 8
const SHEET_ROWS := 5
const ART_DIR := "res://art/nymbryalis/"
const SHEET_PATH := "res://art/nymbryalis/nymbryalis_sheet.png"
const FRAMES_PATH := "res://art/nymbryalis/nymbryalis_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"nymbryalis"

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 7.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 8, "fps": 12.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 6, "fps": 8.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const PAL := {
	"outline": Color("0f2a44"),    # elarion.outline
	"deep": Color("1b4a7a"),       # elarion.deep
	"dark": Color("26689e"),       # elarion.dark
	"mid": Color("3a8cc4"),        # elarion.mid (carapaca)
	"light": Color("62b4e4"),      # elarion.light
	"highlight": Color("b8ecff"),  # elarion.highlight
	"belly": Color("eafaff"),      # elarion.belly (bolhas/brilho)
	"eye": Color("102038"),        # elarion.eye (pupila/contorno do olho)
	"accent": Color("f5e6a0"),     # elarion.accent (areia/glint quente)
	"water": Color("7cc8ff"),      # Palette.ELEM_WATER (jato/gotas)
}

# --------------------------------------------------------------------- poses
## Chaves das poses (opcionais; neutro = idle quadro 0):
##   lean          deslocamento lateral do corpo (px, + = direita)
##   lift          deslocamento vertical (px, negativo sobe)
##   squash        >0 achata e alarga; <0 estica
##   crouch        0..1 encolhe as pernas para os lados (frenagem/entrada)
##   claw          0..1 pincas abertas
##   claw_lift     altura extra das pincas (px)
##   claw_fwd      pinca jogada para a frente e para baixo (fechada no golpe)
##   leg           0..1 agitacao das pernas (passo)
##   step          -1..1 alterna qual lado levanta as pernas
##   gaze          -1..1 direcao do olhar (pupila)
##   muzzle        0..1 saco da boca inflado (preparo do jato)
##   jet           0..1 jato de agua saindo da boca (para a esquerda)
##   bubbles       bolhas subindo (contagem)
##   droplets      gotas voando (impacto/frenagem)
##   splash        0..1 leque de agua na base (frenagem da entrada)
##   streak        0..1 riscos de velocidade atras (entrada)
##   impact        0..1 estrela de impacto na carapaca (dano/golpe fechado)
##   tuck          0..1 corpo entrando na concha (derrota)
##   eyes          open|blink|squint|wide|focus|shut|happy
##   mouth         smile|open|o|flat
##   flash         ""|half|full

const IDLE_POSES: Array[Dictionary] = [
	{"bubbles": 2},
	{"lean": 1.4, "lift": -0.6, "claw": 0.45, "leg": 0.5, "step": 1.0, "gaze": -0.6, "bubbles": 3},
	{"lean": 2.0, "lift": -1.0, "claw": 0.85, "leg": 0.7, "step": -0.6, "gaze": 0.5, "mouth": "smile",
		"bubbles": 2},
	{"lean": 1.0, "lift": -0.4, "claw": 0.35, "leg": 0.4, "step": 0.8, "gaze": 0.9, "eyes": "blink",
		"bubbles": 3},
	{"lean": -1.4, "lift": -0.8, "claw": 0.75, "leg": 0.6, "step": -1.0, "gaze": -0.9, "mouth": "o",
		"bubbles": 4},
	{"lean": -0.4, "lift": -0.3, "claw": 0.30, "leg": 0.3, "step": 0.4, "gaze": -0.2, "bubbles": 2},
]

## Golpe 1 (0-3): investida lateral com fechada de pinca.
## Golpe 2 (4-7): corpo infla, saco da boca e jato de agua.
const ATTACK_POSES: Array[Dictionary] = [
	{"lean": -3.0, "lift": -1.0, "squash": 0.30, "claw": 1.0, "claw_lift": 3.0, "leg": 0.6, "step": 1.0,
		"eyes": "focus", "gaze": -1.0, "mouth": "flat"},
	{"lean": 2.0, "lift": -2.6, "squash": -0.40, "claw": 1.0, "claw_lift": 5.0, "leg": 0.9, "step": -1.0,
		"eyes": "focus", "gaze": -1.0, "mouth": "open", "streak": 0.4},
	{"lean": 2.5, "lift": -1.5, "squash": 0.40, "crouch": 0.50, "claw": 0.05, "claw_lift": 1.0,
		"claw_fwd": 1.0, "leg": 0.8, "step": -1.0, "eyes": "wide", "gaze": -1.0, "mouth": "open",
		"flash": "half", "droplets": 3, "impact": 0.7},
	{"lean": 1.6, "lift": 0.0, "squash": 0.10, "crouch": 0.25, "claw": 0.25, "leg": 0.5, "eyes": "open",
		"gaze": -0.8, "mouth": "flat", "droplets": 2},
	{"lean": -2.4, "lift": -1.0, "squash": -0.30, "claw": 0.5, "claw_lift": 2.0, "leg": 0.5, "step": 0.8,
		"eyes": "focus", "gaze": -1.0, "mouth": "o", "muzzle": 0.75},
	{"lean": -3.0, "lift": -1.5, "squash": -0.50, "claw": 0.6, "claw_lift": 2.5, "leg": 0.6, "step": 0.6,
		"eyes": "focus", "gaze": -1.0, "muzzle": 1.0, "mouth": "o"},
	{"lean": -3.0, "lift": -1.0, "squash": 0.20, "claw": 0.5, "claw_lift": 1.0, "leg": 0.5,
		"eyes": "focus", "gaze": -1.0, "muzzle": 0.45, "mouth": "open", "jet": 1.0, "droplets": 2},
	{"lean": -1.6, "lift": -0.4, "squash": 0.05, "claw": 0.35, "leg": 0.3, "eyes": "open", "gaze": -0.6,
		"muzzle": 0.15, "jet": 0.35},
]

const HIT_POSES: Array[Dictionary] = [
	{"lean": -3.4, "lift": 0.5, "squash": 0.40, "crouch": 0.40, "claw": 1.0, "claw_lift": 4.0, "leg": 1.0,
		"step": 1.0, "eyes": "shut", "mouth": "o", "flash": "full", "droplets": 4},
	{"lean": -4.0, "lift": -1.5, "squash": -0.20, "crouch": 0.50, "claw": 0.9, "claw_lift": 5.0,
		"leg": 1.0, "step": -1.0, "eyes": "shut", "mouth": "o", "flash": "half", "droplets": 3,
		"impact": 0.8},
	{"lean": -2.0, "lift": 0.3, "squash": 0.30, "crouch": 0.25, "claw": 0.6, "claw_lift": 2.0, "leg": 0.7,
		"step": 0.6, "eyes": "squint", "mouth": "flat", "impact": 0.4},
	{"lean": -0.8, "lift": 0.0, "squash": 0.10, "claw": 0.30, "leg": 0.3, "step": -0.3, "eyes": "blink",
		"mouth": "smile"},
]

## Derrota: o corpo entra na concha (tuck 0 -> 1), pernas e pincas recolhem,
## as hastes somem e o ultimo quadro e' a concha fechada com bolhas.
const DEFEAT_POSES: Array[Dictionary] = [
	{"lean": -3.0, "lift": 0.5, "squash": 0.30, "crouch": 0.35, "claw": 0.8, "claw_lift": 2.0, "leg": 0.6,
		"eyes": "squint", "mouth": "o", "flash": "half", "tuck": 0.15, "droplets": 3},
	{"lean": -2.0, "lift": 1.0, "squash": 0.55, "crouch": 0.30, "claw": 0.6, "claw_lift": 0.5, "leg": 0.7,
		"eyes": "shut", "mouth": "flat", "tuck": 0.35, "bubbles": 2},
	{"lift": 1.4, "squash": 0.80, "crouch": 0.20, "claw": 0.4, "leg": 0.8, "eyes": "shut", "mouth": "flat",
		"tuck": 0.55, "bubbles": 3},
	{"lift": 1.6, "squash": 1.00, "claw": 0.25, "leg": 0.9, "eyes": "happy", "tuck": 0.75, "bubbles": 3},
	{"lift": 1.8, "squash": 1.10, "claw": 0.15, "leg": 1.0, "tuck": 0.90, "bubbles": 4},
	{"lift": 1.8, "squash": 1.15, "claw": 0.10, "leg": 1.0, "tuck": 1.0, "bubbles": 5},
]

## Entrada: entra rapido pelo lado direito (riscos + leque de agua), freia
## de forma exagerada (achata e espirra) e ergue as pincas em posicao de luta.
const ENTRANCE_POSES: Array[Dictionary] = [
	{"lean": 5.0, "lift": -2.0, "squash": -0.40, "crouch": 0.65, "claw": 0.20, "leg": 1.0, "step": 1.0,
		"eyes": "wide", "gaze": -1.0, "splash": 1.0, "streak": 1.0, "bubbles": 5},
	{"lean": 3.0, "lift": -2.5, "squash": -0.30, "crouch": 0.55, "claw": 0.35, "leg": 1.0, "step": -1.0,
		"eyes": "wide", "gaze": -1.0, "splash": 0.8, "streak": 0.7, "bubbles": 4},
	{"lean": 1.2, "lift": 0.5, "squash": 0.80, "crouch": 0.20, "claw": 0.80, "leg": 1.0, "step": 1.0,
		"eyes": "squint", "mouth": "o", "splash": 1.0, "droplets": 4, "bubbles": 3},
	{"lean": -1.0, "lift": -1.0, "squash": -0.20, "claw": 1.0, "claw_lift": 6.0, "leg": 0.5,
		"eyes": "wide", "mouth": "open", "droplets": 2, "bubbles": 2},
	{"lean": -0.5, "lift": -1.4, "squash": -0.10, "claw": 0.9, "claw_lift": 5.0, "leg": 0.4,
		"eyes": "open", "mouth": "smile", "bubbles": 2},
	{"claw": 0.40, "claw_lift": 1.5, "leg": 0.2, "eyes": "open", "mouth": "smile", "bubbles": 2},
]

const POSES: Array = [IDLE_POSES, ATTACK_POSES, HIT_POSES, DEFEAT_POSES, ENTRANCE_POSES]
## Quadro representativo de cada animacao (tira de estados e capturas):
## idle 2 (pincas abertas), attack 6 (jato de agua), hit 1 (impacto),
## defeat 5 (concha fechada), entrance 3 (pincas erguidas).
const KEY_FRAMES: Array[int] = [2, 6, 1, 5, 3]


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


# ------------------------------------------------------------ clarao de impacto

## `half` clareia a rampa; `full` deixa o corpo quase creme (mesma regra do
## Varkhan e do Lote 1).
static func _palette(flash: String) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if flash == "half":
		pal["deep"] = PAL["dark"]
		pal["dark"] = PAL["mid"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["belly"]
		pal["water"] = PAL["belly"]
	elif flash == "full":
		pal["outline"] = PAL["highlight"]
		pal["deep"] = PAL["light"]
		pal["dark"] = PAL["light"]
		pal["mid"] = PAL["highlight"]
		pal["light"] = PAL["belly"]
		pal["highlight"] = PAL["belly"]
		pal["water"] = PAL["belly"]
		pal["accent"] = PAL["belly"]
	return pal


## Gira `v` por `deg` graus (horario na tela).
static func _rot(v: Vector2, deg: float) -> Vector2:
	var rad: float = deg_to_rad(deg)
	return Vector2(v.x * cos(rad) - v.y * sin(rad), v.x * sin(rad) + v.y * cos(rad))


# ------------------------------------------------------------------- pernas

## Perna lateral de caranguejo: quadril largo, joelho visivel e ponta afilada.
## E' a parte "desproporcionalmente grande" da silhueta.
static func _draw_leg(img: Image, hip: Vector2, knee: Vector2, foot: Vector2, pal: Dictionary) -> void:
	var mid_a: Vector2 = hip.lerp(knee, 0.5) + Vector2(0.0, -1.8)
	var mid_b: Vector2 = knee.lerp(foot, 0.5) + Vector2(0.0, -1.2)
	Canvas.bezier_tube(img, hip, mid_a, knee, 4.0, 3.0, pal["deep"], 8)
	Canvas.bezier_tube(img, hip + Vector2(0.0, -0.8), mid_a + Vector2(0.0, -1.2), knee + Vector2(0.0, -0.7),
		1.6, 1.1, pal["dark"], 8)
	Canvas.bezier_tube(img, knee, mid_b, foot, 3.2, 1.7, pal["deep"], 8)
	Canvas.bezier_tube(img, knee + Vector2(0.0, -0.5), mid_b + Vector2(0.0, -1.0), foot + Vector2(0.0, -0.4),
		1.3, 0.7, pal["dark"], 8)
	Canvas.ellipse(img, knee.x, knee.y, 3.6, 2.9, pal["deep"])
	Canvas.ellipse(img, knee.x, knee.y - 0.9, 1.8, 1.2, pal["mid"])
	Canvas.ellipse(img, foot.x, foot.y + 0.4, 2.0, 1.7, pal["deep"])
	Canvas.ellipse(img, foot.x, foot.y - 0.2, 1.0, 0.8, pal["light"])


## As seis pernas laterais, em tres alturas: o joelho sobe acima do quadril e
## desce ate' a ponta, entao cada perna le' como um "V" invertido que sai para
## o lado (e' o que faz a silhueta de caranguejo). `leg` agita o passo, `step`
## alterna os lados, `crouch` encolhe o alcance e `tuck` recolhe as pernas
## para dentro da concha (derrota).
static func _draw_legs(img: Image, cx: float, cy: float, rx: float, ry: float, leg: float, step: float,
		crouch: float, tuck: float, pal: Dictionary) -> void:
	var reach: float = (1.0 - 0.45 * crouch) * (1.0 - 0.82 * tuck)
	var ag: float = clampf(leg, 0.0, 1.4)
	var drop: float = 1.0 + 4.0 * tuck
	for side: float in [-1.0, 1.0]:
		var side_step: float = step * side
		# par da frente: joelho acima do corpo, ponta na lateral
		var lift_a: float = maxf(0.0, ag * (0.6 + side_step * 0.8)) * 2.6
		_draw_leg(img,
			Vector2(cx + side * rx * 0.56, cy - ry * 0.34 + drop * 0.2),
			Vector2(cx + side * (rx + 8.0) * reach, cy - ry * 0.76 - lift_a + tuck * 6.0),
			Vector2(cx + side * (rx + 13.0) * reach, cy + ry * 0.92 - lift_a * 0.5 + drop), pal)
		# par do meio: joelho na altura do centro, ponta mais aberta e mais baixa
		var lift_b: float = maxf(0.0, ag * (0.6 - side_step * 0.8)) * 2.4
		_draw_leg(img,
			Vector2(cx + side * rx * 0.74, cy + ry * 0.06 + drop * 0.3),
			Vector2(cx + side * (rx + 11.0) * reach, cy - ry * 0.12 - lift_b + tuck * 6.0),
			Vector2(cx + side * (rx + 14.5) * reach, cy + ry * 1.34 - lift_b * 0.5 + drop), pal)
		# par de tras: mais curto, joelho baixo e ponta no chao
		_draw_leg(img,
			Vector2(cx + side * rx * 0.52, cy + ry * 0.56 + drop * 0.3),
			Vector2(cx + side * (rx + 9.5) * reach, cy + ry * 0.52 + tuck * 5.0),
			Vector2(cx + side * (rx + 12.0) * reach, cy + ry * 1.68 + drop * 0.8), pal)


# ------------------------------------------------------------------- pincas

## Pinca erguida: braco curto (ombro -> cotovelo), palma pequena e dois dedos
## longos em "C" abrindo para cima. O dedo de dentro e' fixo e aponta para o
## de fora; o de fora gira com `open` em torno da propria base (0 = fechada,
## com as duas pontas encostadas; 1 = aberta em V). `lift` levanta a pinca e
## `fwd` a joga para a frente e para baixo (fechada, no golpe de investida).
static func _draw_claw(img: Image, cx: float, cy: float, rx: float, ry: float, side: float, open: float,
		lift: float, fwd: float, pal: Dictionary) -> void:
	var shoulder := Vector2(cx + side * rx * 0.72, cy - ry * 0.06)
	var elbow := Vector2(cx + side * (rx + 4.0 + 1.5 * fwd), cy - ry * 0.16 - lift * 0.50 + 6.0 * fwd)
	Canvas.bezier_tube(img, shoulder, Vector2(cx + side * (rx + 2.0), cy - ry * 0.14 - lift * 0.20),
		elbow, 4.4, 3.6, pal["deep"], 8)
	Canvas.bezier_tube(img, shoulder + Vector2(0.0, -0.8),
		Vector2(cx + side * (rx + 2.0), cy - ry * 0.14 - lift * 0.20 - 0.9), elbow + Vector2(0.0, -0.7),
		1.6, 1.2, pal["dark"], 8)
	Canvas.ellipse(img, elbow.x, elbow.y - 1.0, 2.8, 2.3, pal["mid"])
	# palma: massa de "mao" grande (e' o que faz ler pinca de caranguejo)
	var palm := Vector2(elbow.x + side * (1.2 + 1.5 * fwd), elbow.y - 10.0 - lift * 0.85 + 4.0 * fwd)
	var tilt: float = side * (34.0 - 30.0 * fwd)
	Canvas.rot_ellipse(img, palm.x, palm.y, 7.4, 6.2, tilt, pal["deep"])
	Canvas.rot_ellipse(img, palm.x - 0.6, palm.y - 0.8, 5.8, 4.8, tilt, pal["mid"])
	Canvas.rot_ellipse(img, palm.x - 1.8, palm.y - 2.0, 2.8, 2.2, tilt, pal["light"])
	Canvas.rot_ellipse(img, palm.x - 2.6, palm.y - 2.8, 1.2, 1.1, tilt, pal["highlight"])
	# dedos em cunha: um em cima e um embaixo, abrindo em leque com `open`
	var len_f: float = 9.5 - 2.5 * fwd
	var dir_up: Vector2 = _rot(Vector2(side * 0.72, -1.0).normalized(),
		side * (-30.0 * open + 10.0 - 16.0 * fwd))
	var dir_dn: Vector2 = _rot(Vector2(side * 0.72, -1.0).normalized(),
		side * (24.0 + 34.0 * open - 16.0 * fwd))
	var base_up: Vector2 = palm + _rot(Vector2(side * 4.0, -3.4), tilt)
	var base_dn: Vector2 = palm + _rot(Vector2(side * 4.0, 2.4), tilt)
	var tip_up: Vector2 = base_up + dir_up * len_f
	var tip_dn: Vector2 = base_dn + dir_dn * len_f
	Canvas.bezier_tube(img, base_up, base_up + dir_up * len_f * 0.55 +
		_rot(Vector2(side * 0.8, 0.0), 0.0), tip_up, 3.0, 1.0, pal["deep"], 8)
	Canvas.bezier_tube(img, base_up + Vector2(0.0, -0.6),
		base_up + dir_up * len_f * 0.55 + Vector2(0.0, -0.7), tip_up + Vector2(0.0, -0.5),
		1.2, 0.5, pal["dark"], 8)
	Canvas.bezier_tube(img, base_dn, base_dn + dir_dn * len_f * 0.55, tip_dn, 3.0, 1.0, pal["deep"], 8)
	Canvas.bezier_tube(img, base_dn + Vector2(0.0, -0.6), base_dn + dir_dn * len_f * 0.55 + Vector2(0.0, -0.6),
		tip_dn + Vector2(0.0, -0.5), 1.2, 0.5, pal["dark"], 8)
	# pontas claras (quitina molhada)
	Canvas.ellipse(img, tip_up.x, tip_up.y, 1.7, 1.5, pal["light"])
	Canvas.ellipse(img, tip_dn.x, tip_dn.y, 1.7, 1.5, pal["light"])


# ------------------------------------------------------------------ carapaca

## Carapaca robusta: elipse com aro duro embaixo, tres arcos de segmento,
## crista central, dois sulcos laterais, brilho molhado de cima-esquerda e
## pintas. Com `tuck` > 0 o dorso fecha como uma tampa (derrota).
static func _draw_shell(img: Image, cx: float, cy: float, rx: float, ry: float, tuck: float,
		pal: Dictionary) -> void:
	var clip: Image = Canvas.mask_ellipse(cx, cy, rx, ry)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx + rx * 0.14, cy + ry * 0.18, rx * 0.90, ry * 0.88), pal["light"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx - rx * 0.12, cy - ry * 0.14, maxf(2.0, rx * 0.86), maxf(2.0, ry * 0.82)),
		pal["dark"])
	# aro duro junto a borda de baixo (le' como casco, nao como pele)
	Canvas.arc_in(img, clip, cx, cy - 1.0, rx - 1.2, ry - 1.2, 20.0, 160.0, pal["deep"], 3.0)
	# segmentos da carapaca
	for i in 3:
		var k: float = 0.40 + 0.20 * float(i)
		Canvas.arc_in(img, clip, cx, cy + ry * 0.26, rx * k, ry * (0.50 + 0.14 * float(i)), 20.0, 160.0,
			pal["dark"], 1.3)
	# crista central e sulcos laterais
	Canvas.line(img, Vector2(cx, cy - ry * 0.86), Vector2(cx, cy + ry * 0.34), pal["deep"], 1.8)
	for side: float in [-1.0, 1.0]:
		Canvas.bezier_tube(img, Vector2(cx + side * rx * 0.44, cy - ry * 0.92),
			Vector2(cx + side * rx * 0.72, cy - ry * 0.10), Vector2(cx + side * rx * 0.54, cy + ry * 0.62),
			0.9, 0.9, pal["deep"], 10)
	# brilho molhado e pintas
	Canvas.ellipse_in(img, clip, cx - rx * 0.42, cy - ry * 0.46, rx * 0.32, ry * 0.20, pal["highlight"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.64, cy - ry * 0.08, 1.8, 2.8, pal["belly"])
	Canvas.ellipse_in(img, clip, cx + rx * 0.30, cy - ry * 0.52, 1.6, 1.2, pal["belly"])
	Canvas.ellipse_in(img, clip, cx + rx * 0.58, cy + ry * 0.10, 1.4, 1.2, pal["light"])
	if tuck > 0.05:
		Canvas.arc_in(img, clip, cx, cy - ry * 0.28, rx * 0.92, ry * 0.62, 200.0, 340.0, pal["deep"],
			1.4 + 1.6 * tuck)


# ---------------------------------------------------------- olhos, boca, jato

static func _draw_eye_stalk(img: Image, base: Vector2, tip: Vector2, pal: Dictionary) -> void:
	var mid: Vector2 = base.lerp(tip, 0.5) + Vector2(0.0, -1.2)
	Canvas.bezier_tube(img, base, mid, tip, 3.0, 2.4, pal["deep"], 8)
	Canvas.bezier_tube(img, base + Vector2(-0.6, 0.0), mid + Vector2(-0.8, -1.3), tip + Vector2(-0.6, 0.0),
		1.2, 0.9, pal["dark"], 8)


## Olho grande e expressivo: esclera azul-clara, pupila que anda com `gaze`,
## brilho e pestanas/sobrancelhas por expressao.
static func _draw_eye(img: Image, ex: float, ey: float, r: float, gaze: float, eyes: String,
		pal: Dictionary) -> void:
	var rim: Color = pal["eye"]
	match eyes:
		"blink":
			Canvas.arc(img, ex, ey - r * 0.2, r * 0.95, r * 0.70, 20.0, 160.0, rim, 1.8)
		"shut":
			Canvas.line(img, Vector2(ex - r, ey - r * 0.8), Vector2(ex + r * 0.2, ey), rim, 1.9)
			Canvas.line(img, Vector2(ex - r, ey + r * 0.8), Vector2(ex + r * 0.2, ey), rim, 1.9)
		"x":
			Canvas.line(img, Vector2(ex - r * 0.8, ey - r * 0.8), Vector2(ex + r * 0.8, ey + r * 0.8), rim, 1.8)
			Canvas.line(img, Vector2(ex + r * 0.8, ey - r * 0.8), Vector2(ex - r * 0.8, ey + r * 0.8), rim, 1.8)
		"happy":
			Canvas.arc(img, ex, ey + r * 0.30, r * 0.90, r * 0.80, 200.0, 340.0, rim, 1.9)
		_:
			Canvas.ellipse(img, ex, ey, r, r, pal["light"])
			Canvas.ellipse(img, ex + gaze * r * 0.34, ey + r * 0.16, r * 0.56, r * 0.62, rim)
			Canvas.rect(img, int(ex + gaze * r * 0.34 - 1.6), int(ey - r * 0.30), 2, 2, pal["belly"])
			if eyes == "squint":
				Canvas.line(img, Vector2(ex - r, ey - r * 0.55), Vector2(ex + r, ey - r * 0.85),
					pal["deep"], 1.8)
				Canvas.line(img, Vector2(ex - r, ey + r * 0.55), Vector2(ex + r, ey + r * 0.85),
					pal["deep"], 1.8)
			elif eyes == "focus":
				Canvas.line(img, Vector2(ex - r * 1.1, ey - r * 0.95), Vector2(ex + r * 1.1, ey - r * 0.35),
					pal["deep"], 2.0)
			elif eyes == "wide":
				Canvas.ellipse(img, ex + gaze * r * 0.34 - r * 0.30, ey - r * 0.36, r * 0.22, r * 0.22,
					pal["belly"])


## Boca na frente da carapaca: saco que infla (`muzzle`) antes do jato.
static func _draw_mouth(img: Image, mx: float, my: float, muzzle: float, mouth: String,
		pal: Dictionary) -> void:
	if muzzle > 0.05:
		Canvas.ellipse(img, mx, my + 1.0, 4.0 + 4.4 * muzzle, 3.0 + 3.6 * muzzle, pal["deep"])
		Canvas.ellipse(img, mx - 0.4, my + 0.2, 3.1 + 3.6 * muzzle, 2.2 + 2.8 * muzzle, pal["light"])
		Canvas.ellipse(img, mx - 1.2, my - 0.6, 1.6 + 1.6 * muzzle, 1.0 + 1.2 * muzzle, pal["highlight"])
	match mouth:
		"o":
			Canvas.ellipse(img, mx, my + 1.2, 2.6, 2.4, pal["deep"])
			Canvas.ellipse(img, mx, my + 1.4, 1.5, 1.4, pal["eye"])
		"open":
			Canvas.ellipse(img, mx, my + 1.6, 3.8, 3.2, pal["deep"])
			Canvas.ellipse(img, mx, my + 1.8, 2.4, 2.0, pal["eye"])
			Canvas.ellipse(img, mx, my + 2.8, 1.8, 1.0, pal["accent"])
		"flat":
			Canvas.line(img, Vector2(mx - 4.2, my + 1.0), Vector2(mx + 4.2, my + 1.0), pal["deep"], 2.0)
		_:
			Canvas.arc(img, mx, my - 1.0, 5.0, 3.4, 26.0, 154.0, pal["deep"], 2.2)
			Canvas.ellipse(img, mx, my + 3.2, 1.6, 1.2, pal["accent"])


## Jato de agua concentrado saindo da boca para a esquerda (segundo golpe).
static func _draw_jet(img: Image, mx: float, my: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var reach: float = 9.0 + 25.0 * amount
	Canvas.bezier_tube(img, Vector2(mx - 2.0, my + 1.0), Vector2(mx - reach * 0.50, my + 1.4),
		Vector2(mx - reach, my + 3.0 + reach * 0.16), 3.4, 1.1, pal["water"], 14)
	Canvas.bezier_tube(img, Vector2(mx - 2.5, my + 0.2), Vector2(mx - reach * 0.50, my - 0.4),
		Vector2(mx - reach * 0.90, my + 1.6), 1.5, 0.8, pal["belly"], 12)
	for i in 4:
		var t: float = 0.52 + 0.15 * float(i)
		var dx: float = mx - reach * t - 2.0
		var dy: float = my + 4.0 + reach * 0.16 * t + float(i % 2) * 2.4
		Canvas.ellipse(img, dx, dy, 1.9, 1.6, pal["water"])
		Canvas.ellipse(img, dx - 0.5, dy - 0.5, 0.9, 0.8, pal["belly"])


## Bolhas subindo acima da concha (idle/derrota): posicoes por hash.
static func _draw_bubbles(img: Image, cx: float, cy: float, count: int, seed_value: int,
		pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 1, 17, seed_value)
		var hy: int = Canvas.hash(i + 1, 53, seed_value)
		var fx: float = float(hx % 100) / 100.0 * 2.0 - 1.0
		var fy: float = float(hy % 100) / 100.0
		var r: float = 1.6 + float(hx % 3) * 0.7
		var bx: float = cx + fx * 30.0
		var by: float = cy - 34.0 - fy * 16.0
		Canvas.ellipse(img, bx, by, r, r, pal["water"])
		Canvas.ellipse(img, bx - r * 0.35, by - r * 0.35, r * 0.45, r * 0.45, pal["belly"])


## Gotas voando (impacto, frenagem, jato).
static func _draw_droplets(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 1, 71, seed_value)
		var hy: int = Canvas.hash(i + 1, 97, seed_value)
		var x: float = 10.0 + float(hx % 76)
		var y: float = 12.0 + float(hy % 30)
		Canvas.ellipse(img, x, y, 1.8, 2.2, pal["water"])
		Canvas.ellipse(img, x - 0.4, y - 0.6, 0.9, 1.0, pal["belly"])


## Leque de agua na base: frenagem exagerada da entrada (dois leques laterais).
static func _draw_splash(img: Image, cx: float, foot_y: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	for side: float in [-1.0, 1.0]:
		for i in 4:
			var deg: float = -90.0 + side * (26.0 + 13.0 * float(i))
			var reach: float = (5.0 + 6.0 * amount) * (0.7 + 0.16 * float(i))
			var dir := Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)))
			var base := Vector2(cx + side * 13.0, foot_y - 1.0)
			Canvas.line(img, base + dir * 2.0, base + dir * reach, pal["water"], 1.8)
			Canvas.ellipse(img, base.x + dir.x * (reach + 1.4), base.y + dir.y * (reach + 1.4), 1.7, 1.6,
				pal["belly"])


## Riscos de velocidade atras do corpo (entrada rapida pelo lado).
static func _draw_streaks(img: Image, cx: float, cy: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	for i in 3:
		var y: float = cy - 10.0 + 9.0 * float(i)
		var x0: float = cx + 16.0
		var length: float = (8.0 + 5.0 * float(i)) * amount
		Canvas.line(img, Vector2(x0, y), Vector2(x0 + length, y),
			pal["highlight"] if i == 1 else pal["water"], 1.8)


## Estrela de impacto na carapaca (dano/golpe fechado) com lascas de agua.
static func _draw_impact(img: Image, x: float, y: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var reach: float = 4.0 + 5.0 * amount
	for deg: float in [-160.0, -120.0, -70.0, -20.0, 20.0]:
		var rad: float = deg_to_rad(deg)
		var dir := Vector2(cos(rad), sin(rad))
		Canvas.line(img, Vector2(x, y) + dir * 2.4, Vector2(x, y) + dir * (2.4 + reach), pal["highlight"], 1.7)
	Canvas.ellipse(img, x, y, 3.4 + 1.6 * amount, 3.0 + 1.4 * amount, pal["belly"])
	Canvas.ellipse(img, x, y, 1.8, 1.6, pal["water"])


# -------------------------------------------------------------------- quadro

## Monta um quadro: riscos -> bolhas -> pernas -> leque -> concha -> boca ->
## hastes e olhos -> pincas -> jato -> impacto -> gotas -> contorno externo.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("flash", "")))
	var img := Canvas.new_image(FRAME_SIZE)
	var lean: float = Canvas.f(pose, "lean", 0.0)
	var lift: float = Canvas.f(pose, "lift", 0.0)
	var squash: float = Canvas.f(pose, "squash", 0.0)
	var crouch: float = Canvas.f(pose, "crouch", 0.0)
	var claw: float = Canvas.f(pose, "claw", 0.35)
	var claw_lift: float = Canvas.f(pose, "claw_lift", 0.0)
	var claw_fwd: float = Canvas.f(pose, "claw_fwd", 0.0)
	var leg: float = Canvas.f(pose, "leg", 0.0)
	var step: float = Canvas.f(pose, "step", 0.0)
	var gaze: float = Canvas.f(pose, "gaze", 0.0)
	var muzzle: float = Canvas.f(pose, "muzzle", 0.0)
	var jet: float = Canvas.f(pose, "jet", 0.0)
	var tuck: float = Canvas.f(pose, "tuck", 0.0)
	var splash: float = Canvas.f(pose, "splash", 0.0)
	var streak: float = Canvas.f(pose, "streak", 0.0)
	var impact: float = Canvas.f(pose, "impact", 0.0)
	var bubbles: int = int(pose.get("bubbles", 0))
	var droplets: int = int(pose.get("droplets", 0))
	var eyes: String = String(pose.get("eyes", "open"))
	var mouth: String = String(pose.get("mouth", "smile"))

	var cx: float = float(CENTER_X) + lean
	var cy: float = 58.0 + lift + 3.0 * crouch
	var rx: float = 20.0 + 2.0 * squash
	var ry: float = 13.5 - 1.6 * squash
	var foot_y: float = cy + ry * 1.30 + 9.0
	var mouth_y: float = cy + ry * 0.70

	if streak > 0.05:
		_draw_streaks(img, cx, cy, streak, pal)
	if bubbles > 0:
		_draw_bubbles(img, cx, cy, bubbles, seed_value, pal)
	_draw_legs(img, cx, cy, rx, ry, leg, step, crouch, tuck, pal)
	if splash > 0.05:
		_draw_splash(img, cx, foot_y, splash, pal)
	_draw_shell(img, cx, cy, rx, ry, tuck, pal)
	# boca (saco inflado) na frente da carapaca, junto a borda de baixo
	_draw_mouth(img, cx, mouth_y, muzzle, mouth, pal)
	# hastes e olhos: recolhem junto com o corpo (`tuck`)
	if tuck < 0.86:
		var retract: float = 1.0 - 0.72 * tuck
		var eye_r: float = 5.0 * (1.0 - 0.25 * tuck)
		for side: float in [-1.0, 1.0]:
			var base := Vector2(cx + side * rx * 0.36, cy - ry * 0.80)
			var tip := Vector2(cx + side * (rx * 0.46) + gaze * 0.8, cy - ry * 0.80 - 14.5 * retract)
			_draw_eye_stalk(img, base, tip, pal)
			_draw_eye(img, tip.x, tip.y - 1.6, eye_r, gaze, eyes, pal)
	# pincas por cima da concha (recolhem por completo quando o corpo entra)
	if tuck < 0.80:
		var claw_amount: float = 1.0 - 0.55 * tuck
		for side: float in [-1.0, 1.0]:
			_draw_claw(img, cx, cy, rx, ry, side, claw, claw_lift * claw_amount, claw_fwd, pal)
	if jet > 0.05:
		_draw_jet(img, cx, mouth_y, jet, pal)
	if impact > 0.05:
		_draw_impact(img, cx + rx * 0.22, cy - ry * 0.34, impact, pal)
	if droplets > 0:
		_draw_droplets(img, droplets, seed_value, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img