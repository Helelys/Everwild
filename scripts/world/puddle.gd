class_name Puddle
extends Sprite2D
## Poca d'agua da praia (2026-12-22): o jogador anda por cima (sem colisao) e
## aparece refletido nela. Os encontros com os Lumons de Agua nao sao daqui: o
## GrassEncounter da regiao usa as celulas das pocas como "manchas".
##
## Reflexo: um Sprite2D filho copia, a cada quadro, o quadro atual do sprite do
## jogador, virado de cabeca para baixo a partir dos pes. Este no usa
## clip_children, entao o reflexo so' aparece dentro do formato da poca (os
## pixels transparentes da textura cortam o resto).

const GROUP: StringName = &"puddles"
const REFLECTION_SHADER := preload("res://assets/shaders/reflection.gdshader")
const LOOK_PARAMETERS: Array[StringName] = [&"from_colors", &"to_colors", &"swap_count"]

## Opacidade do reflexo (0 = invisivel, 1 = igual ao jogador).
@export_range(0.0, 1.0, 0.01) var reflection_alpha: float = 0.75
## Quanto o reflexo puxa para a cor da agua (0 = cores do jogador).
@export_range(0.0, 1.0, 0.01) var reflection_tint: float = 0.25

var _reflection: Sprite2D
var _player: Node2D
## Material do jogador ja' copiado para o reflexo.
var _look: ShaderMaterial


func _ready() -> void:
	add_to_group(GROUP)
	centered = false
	clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_reflection = Sprite2D.new()
	_reflection.name = "Reflection"
	_reflection.flip_v = true
	_reflection.visible = false
	var water := Color.WHITE
	if texture != null:
		var img := texture.get_image()
		water = img.get_pixel(img.get_width() / 2, img.get_height() / 2)
	_reflection.material = ShaderMaterial.new()
	(_reflection.material as ShaderMaterial).shader = REFLECTION_SHADER
	_reflection.modulate = Color.WHITE.lerp(water, reflection_tint)
	_reflection.modulate.a = reflection_alpha
	add_child(_reflection)


func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as Node2D
	var sprite := _player.get_node_or_null("Sprite") as AnimatedSprite2D if _player != null else null
	if sprite == null or sprite.sprite_frames == null or not _overlaps(_player.global_position):
		_reflection.visible = false
		return
	_reflection.visible = true
	_reflection.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	_reflection.flip_h = sprite.flip_h
	_copy_look(sprite.material as ShaderMaterial)
	# Pixel fino: no mundo o reflexo tem a escala do sprite, qualquer que seja a da
	# poca, e a onda conta em pixels do mundo.
	_reflection.scale = sprite.scale / scale
	(_reflection.material as ShaderMaterial).set_shader_parameter(&"grain", 1.0 / sprite.scale.y)
	# Espelho na linha dos pes: o sprite sobe `-offset.y` a partir dos pes,
	# o reflexo desce o mesmo tanto.
	_reflection.position = (to_local(_player.global_position)).round()
	_reflection.offset = Vector2(sprite.offset.x, -sprite.offset.y)


## As cores escolhidas na criacao do personagem sao trocadas pelo material do
## sprite: sem copiar, o reflexo teria o cabelo e a roupa da folha original.
func _copy_look(look: ShaderMaterial) -> void:
	if look == _look:
		return
	_look = look
	var material := _reflection.material as ShaderMaterial
	material.set_shader_parameter(&"swap_count", 0)
	if look != null:
		for parameter in LOOK_PARAMETERS:
			material.set_shader_parameter(parameter, look.get_shader_parameter(parameter))


## True se o reflexo de quem esta' nos pes `feet` cai em cima da poca.
func _overlaps(feet: Vector2) -> bool:
	if texture == null:
		return false
	var local := to_local(feet) * scale
	var size := world_size()
	return local.x > -10.0 and local.x < size.x + 10.0 and local.y > -26.0 and local.y < size.y + 2.0


## Tamanho da poca em pixels do mundo (a arte fina tem o dobro).
func world_size() -> Vector2:
	return texture.get_size() * scale


## True enquanto o reflexo esta' visivel (usado pelos testes).
func is_reflecting() -> bool:
	return _reflection != null and _reflection.visible
