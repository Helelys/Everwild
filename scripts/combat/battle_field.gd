extends Control
## Cenario da batalha (somente visual), na tela inteira, em pixel fino
## (2026-12-26): uma imagem por lugar (`style`), pintada em
## art_src/scenery/battle.mjs. Praia, gruta e vulcao tem uma faixa que se mexe
## (agua ou lava), desenhada por cima.
##
## As duas criaturas ficam frente a frente no centro, cada uma com sua sombra.
## Os pontos (ENEMY_SPOT / PLAYER_SPOT) sao lidos por battle_scene.gd para
## posicionar os sprites e por battle.mjs para deixar o chao livre: se mudarem
## aqui, mudar la' tambem.

const Palette := preload("res://scripts/art/palette.gd")

## Centro do sprite de cada criatura: o adversario um pouco acima e a direita,
## o jogador abaixo e a esquerda.
const ENEMY_SPOT := Vector2(404.0, 146.0)
const PLAYER_SPOT := Vector2(238.0, 212.0)
## Os pes ficam ~27 px abaixo do centro do sprite (mesma medida das folhas).
const FEET_OFFSET := 27.0
## Sombra sob cada criatura: raio (px da tela) e opacidade do meio e da beira.
const SHADOW_RADIUS := Vector2(23.0, 5.5)
const SHADOW_ALPHA := 0.45
const SHADOW_EDGE_ALPHA := 0.22

## Estilos do cenario.
const STYLE_FOREST: StringName = &"forest"
const STYLE_BEACH: StringName = &"beach"
const STYLE_CAVE: StringName = &"cave"
const STYLE_GROTTO: StringName = &"tidal_grotto"
const STYLE_VOLCANO: StringName = &"volcano"
const STYLE_CEMETERY: StringName = &"cemetery"
const STYLE_CRYPT: StringName = &"crypt"
## Regiao -> cenario; as outras lutam na clareira da floresta.
const REGION_STYLES := {
	&"beach": STYLE_BEACH,
	&"cave": STYLE_CAVE,
	&"tidal_grotto": STYLE_GROTTO,
	&"volcano": STYLE_VOLCANO,
	&"cemetery": STYLE_CEMETERY,
	&"crypt": STYLE_CRYPT,
}
const LIGHT_SHADER := preload("res://assets/shaders/battle_light.gdshader")
## A partir desta escuridao os vagalumes saem na clareira.
const FIREFLY_DARKNESS := 0.8
const DIR := "res://art/battle/"
## Parte que se mexe: quantos quadros, quadros por segundo e onde ela comeca
## (px de arte).
const MOVING := {
	STYLE_BEACH: {"frames": 8, "fps": 5.0, "at": Vector2.ZERO},
	STYLE_GROTTO: {"frames": 6, "fps": 5.0, "at": Vector2(480, 160)},
	STYLE_VOLCANO: {"frames": 6, "fps": 5.0, "at": Vector2.ZERO},
}

## Estilo do cenario (um dos STYLE_*).
var style: StringName = STYLE_FOREST:
	set(value):
		style = value
		_load_art()

## Luz da hora (null ou dia = cenario como foi pintado).
var light: BattleLight:
	set(value):
		light = value
		_apply_light()

var _picture: Texture2D
var _frames: Array[Texture2D] = []
var _frame: int = 0
var _time: float = 0.0


## Cenario da luta que comeca na regiao `region_id`.
static func style_for(region_id: StringName) -> StringName:
	return REGION_STYLES.get(region_id, STYLE_FOREST)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _picture == null:
		_load_art()
	# O motor religa o _process ao entrar na arvore, mesmo se o estilo veio antes.
	set_process(not _frames.is_empty())


func _process(delta: float) -> void:
	_time += delta
	var next := int(_time * float(MOVING[style]["fps"])) % _frames.size()
	if next != _frame:
		_frame = next
		queue_redraw()


## Imagem de fundo mostrada agora.
func get_picture() -> Texture2D:
	return _picture


## Quadros da faixa que se mexe (vazio = cenario parado).
func get_moving_frames() -> Array[Texture2D]:
	return _frames


func _apply_light() -> void:
	var lit := light != null and not light.is_day()
	material = null
	if lit:
		var paint := ShaderMaterial.new()
		paint.shader = LIGHT_SHADER
		paint.set_shader_parameter(&"field_light", Vector3(light.field.r, light.field.g, light.field.b))
		paint.set_shader_parameter(&"arena_light", Vector3(light.arena.r, light.arena.g, light.arena.b))
		paint.set_shader_parameter(&"lava", 1.0 if light.lava or style == STYLE_CEMETERY else 0.0) # os lampioes tambem nao
		material = paint
	var flies := get_node_or_null(^"Fireflies")
	var wanted := lit and style == STYLE_FOREST and light.darkness >= FIREFLY_DARKNESS
	if wanted and flies == null:
		add_child(BattleFireflies.new())
	elif not wanted and flies != null:
		flies.queue_free()


## Carregado antes do desenho: carregar dentro do _draw deixava as imagens
## brancas no primeiro quadro.
func _load_art() -> void:
	_picture = load("%s%s.png" % [DIR, style]) as Texture2D
	_frames.clear()
	_frame = 0
	_time = 0.0
	if MOVING.has(style):
		for i in int(MOVING[style]["frames"]):
			_frames.append(load("%s%s_%d.png" % [DIR, style, i]) as Texture2D)
	set_process(not _frames.is_empty())
	queue_redraw()


func _draw() -> void:
	# Tudo em pixels de arte: metade do tamanho na tela.
	draw_set_transform(Vector2.ZERO, 0.0, FineSprite.SCALE)
	draw_texture(_picture, Vector2.ZERO)
	if not _frames.is_empty():
		draw_texture(_frames[_frame], MOVING[style]["at"])
	for spot: Vector2 in [ENEMY_SPOT, PLAYER_SPOT]:
		var feet := (spot + Vector2(0, FEET_OFFSET)) / FineSprite.SCALE
		var radius := SHADOW_RADIUS / FineSprite.SCALE
		_ellipse(feet, radius, Color(Palette.CLIFF_OUTLINE, SHADOW_EDGE_ALPHA))
		_ellipse(feet, radius * 0.78, Color(Palette.CLIFF_OUTLINE, SHADOW_ALPHA))


## Elipse cheia, linha por linha (pixel art: sem antialias).
func _ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	for y in range(floori(center.y - radius.y), ceili(center.y + radius.y) + 1):
		var dy := (float(y) + 0.5 - center.y) / radius.y
		if absf(dy) > 1.0:
			continue
		var half := roundf(radius.x * sqrt(1.0 - dy * dy))
		draw_rect(Rect2(center.x - half, y, half * 2.0, 1), color)
