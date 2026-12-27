class_name CaveStairs
extends Node2D
## Escada de um andar da caverna (2026-12-21).
##
## UP: arco no paredao com degraus subindo; comeca trancada (portao com
## cadeado) ate' o jogador achar a chave do andar. DOWN: buraco com degraus
## descendo, onde o jogador chega; leva de volta a' entrada da caverna.
## Perto dela (UP: olhando para cima) aparece o "E"; apertar E emite used. O
## andar (CaveFloor) decide o que acontece.

signal used(stairs: CaveStairs)

const Palette := preload("res://scripts/art/palette.gd")
const UP: StringName = &"up"
const DOWN: StringName = &"down"
const UP_TEXTURE := "res://art/farm/cave/stairs_up.png"
const DOWN_TEXTURE := "res://art/farm/cave/stairs_down.png"
const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
## Distancia maxima (px) entre os pes do jogador e o ponto de uso (a de
## chegada e' mais curta: o jogador surge a 22 px dela sem o "E" aparecer).
const INTERACT_RANGE := 28.0
const DOWN_RANGE := 19.0
## Ponto de uso em relacao ao no' (UP: logo abaixo do arco).
const UP_USE_OFFSET := Vector2(0, 8)

var direction: StringName = UP
var locked: bool = false:
	set(value):
		locked = value
		_refresh()

var _sprite: Sprite2D
var _prompt: Label
var _player: Node2D


## Monta a escada (chamado antes de entrar na arvore).
func setup(dir: StringName, is_locked: bool) -> void:
	direction = dir
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = load(UP_TEXTURE if dir == UP else DOWN_TEXTURE)
	_sprite.scale = FineSprite.SCALE
	if dir == UP:
		_sprite.hframes = 2
		_sprite.centered = false
		_sprite.offset = Vector2(-_sprite.texture.get_width() / 4.0, -_sprite.texture.get_height())
	else:
		# Buraco no chao, com colisao (nao se anda por cima).
		var body := StaticBody2D.new()
		body.name = "Body"
		body.collision_mask = 0
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(26, 18)
		shape.shape = rect
		body.add_child(shape)
		add_child(body)
	add_child(_sprite)
	_prompt = _make_prompt(-_sprite.texture.get_height() * FineSprite.SCALE.y * (0.62 if dir == UP else 0.9))
	add_child(_prompt)
	locked = is_locked


func _physics_process(_delta: float) -> void:
	if _prompt != null:
		_prompt.visible = can_interact()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(INTERACT_ACTION) or not can_interact():
		return
	get_viewport().set_input_as_handled()
	interact()


## Mesmo efeito da tecla E (os testes chamam direto).
func interact() -> void:
	used.emit(self)


## Ponto onde o jogador fica para usar a escada.
func use_point() -> Vector2:
	return global_position + (UP_USE_OFFSET if direction == UP else Vector2.ZERO)


func can_interact() -> bool:
	var player := _get_player()
	var reach := INTERACT_RANGE if direction == UP else DOWN_RANGE
	if player == null or Player.in_cutscene(player) or player.global_position.distance_to(use_point()) > reach:
		return false
	if direction == DOWN:
		return true
	var animator := player.get_node_or_null(^"Sprite")
	return animator == null or not animator.has_method("get_facing") or String(animator.call("get_facing")) == "up"


func _refresh() -> void:
	if _sprite != null and direction == UP:
		_sprite.frame = 1 if locked else 0


func _get_player() -> Node2D:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	return _player


func _make_prompt(top: float) -> Label:
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.visible = false
	prompt.offset_left = -20.0
	prompt.offset_top = top
	prompt.offset_right = 20.0
	prompt.offset_bottom = top + 14.0
	prompt.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	prompt.add_theme_color_override("font_outline_color", Palette.TEXT_OUTLINE)
	prompt.add_theme_constant_override("outline_size", 2)
	prompt.add_theme_font_size_override("font_size", 8)
	prompt.text = "E"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt.z_index = 2
	return prompt
