class_name PlayerLook
extends RefCounted
## Aparencia do protagonista escolhida na criacao de personagem (2026-12-21).
##
## Desde 2026-12-27 no estilo de 76 px (art_src/characters/novo/protagonista.mjs
## desenha uma folha por combinacao). Penteado e corpo escolhem a folha; pele,
## cabelo, camiseta e calca/saia sao cores trocadas por shader
## (assets/shaders/palette_swap.gdshader), sem gerar PNGs novos. As cores a
## escolher sao os tokens HERO_* da paleta.

const Palette := preload("res://scripts/art/palette.gd")
const SWAP_SHADER := preload("res://assets/shaders/palette_swap.gdshader")

const HAIR_IDS: Array[StringName] = [&"spiky", &"long", &"bun", &"ponytail"]
const HAIR_NAMES: Array[String] = ["Espetado", "Longo", "Coque", "Rabo de cavalo"]
## Ordem fixa: o jogo salvo guarda o indice (roupas novas entram no fim).
const BODY_IDS: Array[StringName] = [&"overall", &"skirt", &"jacket", &"dress", &"sweater", &"vest", &"coat", &"poncho"]
const BODY_NAMES: Array[String] = ["Macacão", "Jardineira", "Jaqueta", "Vestido", "Suéter", "Colete", "Casaco", "Poncho"]
## As primeiras sao da criacao de personagem; as outras vem do atelie (Wardrobe).
const STARTER_BODIES := 2
const PLAYER_DIR := "res://art/characters/player/"
## Quadro das folhas de andar e o recorte com o personagem (sem as sobras).
const CELL := Vector2i(64, 88)
const BODY_RECT := Rect2(12, 2, 40, 84)
## Da cabeca a cintura, para os retratinhos das telas.
const BUST_RECT := Rect2(16, 4, 32, 44)
const FACE_RECT := Rect2(19, 6, 26, 26)
## Opcoes de cada grupo: [nome, 5 tons do escuro ao claro]. A primeira e' a
## original da folha.
const OPTIONS := {
	&"skin": [
		["Clara", [Palette.HERO_SKIN_CLARA_1, Palette.HERO_SKIN_CLARA_2, Palette.HERO_SKIN_CLARA_3, Palette.HERO_SKIN_CLARA_4, Palette.HERO_SKIN_CLARA_5]],
		["Morena clara", [Palette.HERO_SKIN_MORENA_CLARA_1, Palette.HERO_SKIN_MORENA_CLARA_2, Palette.HERO_SKIN_MORENA_CLARA_3, Palette.HERO_SKIN_MORENA_CLARA_4, Palette.HERO_SKIN_MORENA_CLARA_5]],
		["Morena", [Palette.HERO_SKIN_MORENA_1, Palette.HERO_SKIN_MORENA_2, Palette.HERO_SKIN_MORENA_3, Palette.HERO_SKIN_MORENA_4, Palette.HERO_SKIN_MORENA_5]],
		["Escura", [Palette.HERO_SKIN_ESCURA_1, Palette.HERO_SKIN_ESCURA_2, Palette.HERO_SKIN_ESCURA_3, Palette.HERO_SKIN_ESCURA_4, Palette.HERO_SKIN_ESCURA_5]],
		["Retinta", [Palette.HERO_SKIN_RETINTA_1, Palette.HERO_SKIN_RETINTA_2, Palette.HERO_SKIN_RETINTA_3, Palette.HERO_SKIN_RETINTA_4, Palette.HERO_SKIN_RETINTA_5]],
	],
	&"hair": [
		["Castanho", [Palette.HERO_HAIR_CASTANHO_1, Palette.HERO_HAIR_CASTANHO_2, Palette.HERO_HAIR_CASTANHO_3, Palette.HERO_HAIR_CASTANHO_4, Palette.HERO_HAIR_CASTANHO_5]],
		["Preto", [Palette.HERO_HAIR_PRETO_1, Palette.HERO_HAIR_PRETO_2, Palette.HERO_HAIR_PRETO_3, Palette.HERO_HAIR_PRETO_4, Palette.HERO_HAIR_PRETO_5]],
		["Loiro", [Palette.HERO_HAIR_LOIRO_1, Palette.HERO_HAIR_LOIRO_2, Palette.HERO_HAIR_LOIRO_3, Palette.HERO_HAIR_LOIRO_4, Palette.HERO_HAIR_LOIRO_5]],
		["Ruivo", [Palette.HERO_HAIR_RUIVO_1, Palette.HERO_HAIR_RUIVO_2, Palette.HERO_HAIR_RUIVO_3, Palette.HERO_HAIR_RUIVO_4, Palette.HERO_HAIR_RUIVO_5]],
		["Grisalho", [Palette.HERO_HAIR_GRISALHO_1, Palette.HERO_HAIR_GRISALHO_2, Palette.HERO_HAIR_GRISALHO_3, Palette.HERO_HAIR_GRISALHO_4, Palette.HERO_HAIR_GRISALHO_5]],
		["Rosa", [Palette.HERO_HAIR_ROSA_1, Palette.HERO_HAIR_ROSA_2, Palette.HERO_HAIR_ROSA_3, Palette.HERO_HAIR_ROSA_4, Palette.HERO_HAIR_ROSA_5]],
		["Azul", [Palette.HERO_HAIR_AZUL_1, Palette.HERO_HAIR_AZUL_2, Palette.HERO_HAIR_AZUL_3, Palette.HERO_HAIR_AZUL_4, Palette.HERO_HAIR_AZUL_5]],
		["Roxo", [Palette.HERO_HAIR_ROXO_1, Palette.HERO_HAIR_ROXO_2, Palette.HERO_HAIR_ROXO_3, Palette.HERO_HAIR_ROXO_4, Palette.HERO_HAIR_ROXO_5]],
	],
	&"shirt": [
		["Vermelha", [Palette.HERO_SHIRT_VERMELHA_1, Palette.HERO_SHIRT_VERMELHA_2, Palette.HERO_SHIRT_VERMELHA_3, Palette.HERO_SHIRT_VERMELHA_4, Palette.HERO_SHIRT_VERMELHA_5]],
		["Verde", [Palette.HERO_SHIRT_VERDE_1, Palette.HERO_SHIRT_VERDE_2, Palette.HERO_SHIRT_VERDE_3, Palette.HERO_SHIRT_VERDE_4, Palette.HERO_SHIRT_VERDE_5]],
		["Amarela", [Palette.HERO_SHIRT_AMARELA_1, Palette.HERO_SHIRT_AMARELA_2, Palette.HERO_SHIRT_AMARELA_3, Palette.HERO_SHIRT_AMARELA_4, Palette.HERO_SHIRT_AMARELA_5]],
		["Azul", [Palette.HERO_SHIRT_AZUL_1, Palette.HERO_SHIRT_AZUL_2, Palette.HERO_SHIRT_AZUL_3, Palette.HERO_SHIRT_AZUL_4, Palette.HERO_SHIRT_AZUL_5]],
		["Branca", [Palette.HERO_SHIRT_BRANCA_1, Palette.HERO_SHIRT_BRANCA_2, Palette.HERO_SHIRT_BRANCA_3, Palette.HERO_SHIRT_BRANCA_4, Palette.HERO_SHIRT_BRANCA_5]],
		["Rosa", [Palette.HERO_SHIRT_ROSA_1, Palette.HERO_SHIRT_ROSA_2, Palette.HERO_SHIRT_ROSA_3, Palette.HERO_SHIRT_ROSA_4, Palette.HERO_SHIRT_ROSA_5]],
		["Laranja", [Palette.HERO_SHIRT_LARANJA_1, Palette.HERO_SHIRT_LARANJA_2, Palette.HERO_SHIRT_LARANJA_3, Palette.HERO_SHIRT_LARANJA_4, Palette.HERO_SHIRT_LARANJA_5]],
		["Roxa", [Palette.HERO_SHIRT_ROXA_1, Palette.HERO_SHIRT_ROXA_2, Palette.HERO_SHIRT_ROXA_3, Palette.HERO_SHIRT_ROXA_4, Palette.HERO_SHIRT_ROXA_5]],
	],
	&"pants": [
		["Jeans", [Palette.HERO_PANTS_JEANS_1, Palette.HERO_PANTS_JEANS_2, Palette.HERO_PANTS_JEANS_3, Palette.HERO_PANTS_JEANS_4, Palette.HERO_PANTS_JEANS_5]],
		["Marrom", [Palette.HERO_PANTS_MARROM_1, Palette.HERO_PANTS_MARROM_2, Palette.HERO_PANTS_MARROM_3, Palette.HERO_PANTS_MARROM_4, Palette.HERO_PANTS_MARROM_5]],
		["Verde", [Palette.HERO_PANTS_VERDE_1, Palette.HERO_PANTS_VERDE_2, Palette.HERO_PANTS_VERDE_3, Palette.HERO_PANTS_VERDE_4, Palette.HERO_PANTS_VERDE_5]],
		["Cinza", [Palette.HERO_PANTS_CINZA_1, Palette.HERO_PANTS_CINZA_2, Palette.HERO_PANTS_CINZA_3, Palette.HERO_PANTS_CINZA_4, Palette.HERO_PANTS_CINZA_5]],
		["Grafite", [Palette.HERO_PANTS_GRAFITE_1, Palette.HERO_PANTS_GRAFITE_2, Palette.HERO_PANTS_GRAFITE_3, Palette.HERO_PANTS_GRAFITE_4, Palette.HERO_PANTS_GRAFITE_5]],
		["Vermelha", [Palette.HERO_PANTS_VERMELHA_1, Palette.HERO_PANTS_VERMELHA_2, Palette.HERO_PANTS_VERMELHA_3, Palette.HERO_PANTS_VERMELHA_4, Palette.HERO_PANTS_VERMELHA_5]],
		["Roxa", [Palette.HERO_PANTS_ROXA_1, Palette.HERO_PANTS_ROXA_2, Palette.HERO_PANTS_ROXA_3, Palette.HERO_PANTS_ROXA_4, Palette.HERO_PANTS_ROXA_5]],
	],
}
const COLOR_GROUPS: Array[StringName] = [&"skin", &"hair", &"shirt", &"pants"]
## Cores que se trocam no atelie.
const CLOTHES_GROUPS: Array[StringName] = [&"shirt", &"pants"]

var hair: int = 0
var body: int = 0
## Indice da opcao escolhida em OPTIONS, por grupo.
var colors: Dictionary = {&"skin": 0, &"hair": 0, &"shirt": 0, &"pants": 0}


## Folha de andar (swing = false) ou de golpes de um estilo.
static func sheet_path(hair_index: int, body_index: int, swing: bool = false) -> String:
	return PLAYER_DIR + "%s_%s%s.png" % [BODY_IDS[body_index], HAIR_IDS[hair_index], "_swing" if swing else ""]


## Recorte `rect` do quadro (coluna, linha) da folha de andar.
static func cell_region(rect: Rect2, column: int = 0, row: int = 0) -> Rect2:
	return Rect2(rect.position + Vector2(CELL * Vector2i(column, row)), rect.size)


## Os 5 tons (do escuro ao claro) de uma opcao: a troca exige cor exata.
static func ramp(group: StringName, index: int) -> Array[Color]:
	var tones: Array[Color] = []
	tones.assign((OPTIONS[group] as Array)[index][1])
	return tones


static func option_count(group: StringName) -> int:
	return (OPTIONS[group] as Array).size()


static func option_name(group: StringName, index: int) -> String:
	return String((OPTIONS[group] as Array)[index][0])


func duplicate_look() -> PlayerLook:
	var copy := PlayerLook.new()
	copy.from_dict(to_dict())
	return copy


func is_default() -> bool:
	if hair != 0 or body != 0:
		return false
	for group: StringName in COLOR_GROUPS:
		if int(colors.get(group, 0)) != 0:
			return false
	return true


## Passa a escolha seguinte (step +1) ou anterior (-1) de um grupo de cores,
## do penteado (&"style_hair") ou do corpo (&"style_body"), dando a volta.
func cycle(group: StringName, step: int) -> void:
	match group:
		&"style_hair":
			hair = posmod(hair + step, HAIR_IDS.size())
		&"style_body":
			body = posmod(body + step, STARTER_BODIES)
		_:
			colors[group] = posmod(int(colors.get(group, 0)) + step, option_count(group))


## Pares [de, para] que mudam (as cores que ficam iguais nao entram).
func swap_pairs() -> Array[Array]:
	var pairs: Array[Array] = []
	for group: StringName in COLOR_GROUPS:
		var from := ramp(group, 0)
		var to := ramp(group, int(colors.get(group, 0)))
		for i in from.size():
			if not from[i].is_equal_approx(to[i]):
				pairs.append([from[i], to[i]])
	return pairs


## Material de troca de cores (null quando nada muda).
func make_material() -> ShaderMaterial:
	var pairs := swap_pairs()
	if pairs.is_empty():
		return null
	var from := PackedColorArray()
	var to := PackedColorArray()
	for pair: Array in pairs:
		from.append(pair[0])
		to.append(pair[1])
	var material := ShaderMaterial.new()
	material.shader = SWAP_SHADER
	material.set_shader_parameter(&"from_colors", from)
	material.set_shader_parameter(&"to_colors", to)
	material.set_shader_parameter(&"swap_count", pairs.size())
	return material


## Animacoes de `base` com as folhas do estilo no lugar das originais. No
## estilo padrao devolve `base` sem copiar.
func build_frames(base: SpriteFrames) -> SpriteFrames:
	if hair == 0 and body == 0:
		return base
	var walk := load(sheet_path(hair, body)) as Texture2D
	var swing := load(sheet_path(hair, body, true)) as Texture2D
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	if FineSprite.is_fine(base):
		frames.set_meta(FineSprite.META_OFFSET, base.get_meta(FineSprite.META_OFFSET))
	for anim: StringName in base.get_animation_names():
		frames.add_animation(anim)
		frames.set_animation_speed(anim, base.get_animation_speed(anim))
		frames.set_animation_loop(anim, base.get_animation_loop(anim))
		for i in base.get_frame_count(anim):
			var texture := base.get_frame_texture(anim, i)
			var atlas := texture as AtlasTexture
			if atlas != null and atlas.atlas != null:
				var copy := AtlasTexture.new()
				copy.region = atlas.region
				var source_path := atlas.atlas.resource_path
				copy.atlas = swing if source_path == sheet_path(0, 0, true) else (walk if source_path == sheet_path(0, 0) else atlas.atlas)
				texture = copy
			frames.add_frame(anim, texture, base.get_frame_duration(anim, i))
	return frames


## Aplica a aparencia a um sprite animado. `base` sao as animacoes originais
## (as do player_frames.tres).
func apply(sprite: AnimatedSprite2D, base: SpriteFrames) -> void:
	var animation := sprite.animation
	FineSprite.dress(sprite, build_frames(base))
	sprite.material = make_material()
	if sprite.sprite_frames.has_animation(animation):
		sprite.animation = animation


func to_dict() -> Dictionary:
	# "penteado"/"corpo": "hair" ja' e' a chave da cor do cabelo.
	var out := {"penteado": hair, "corpo": body}
	for group: StringName in COLOR_GROUPS:
		out[String(group)] = int(colors.get(group, 0))
	return out


func from_dict(data: Dictionary) -> void:
	hair = clampi(int(data.get("penteado", 0)), 0, HAIR_IDS.size() - 1)
	body = clampi(int(data.get("corpo", 0)), 0, BODY_IDS.size() - 1)
	for group: StringName in COLOR_GROUPS:
		colors[group] = clampi(int(data.get(String(group), 0)), 0, option_count(group) - 1)
