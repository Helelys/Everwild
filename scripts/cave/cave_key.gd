class_name CaveKey
extends Node2D
## Chave do andar (2026-12-21): pula da pedra quebrada, fica pairando e e'
## pega quando o jogador encosta. Nao vai para a mochila: so' destranca a
## escada deste andar (sinal collected, ligado pelo CaveFloor).

signal collected

const TEXTURE := "res://art/farm/cave/key.png"
const PLAYER_GROUP: StringName = &"player"
## Distancia (px) dos pes do jogador para pegar.
const PICK_RANGE := 14.0
## Altura do pulo ao sair da pedra e balanço enquanto espera.
const HOP := 14.0
const BOB := 2.0

var _sprite: Sprite2D
var _ready_to_pick := false
var _taken := false
var _time := 0.0


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = load(TEXTURE)
	_sprite.scale = FineSprite.SCALE
	_sprite.offset = Vector2(0, -10) / FineSprite.SCALE
	add_child(_sprite)
	var hop := create_tween()
	hop.tween_property(_sprite, "position:y", -HOP, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	hop.tween_property(_sprite, "position:y", 0.0, 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	hop.tween_callback(func() -> void: _ready_to_pick = true)


func _process(delta: float) -> void:
	if _taken:
		return
	if _ready_to_pick:
		_time += delta
		_sprite.position.y = sin(_time * 4.0) * BOB
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if _ready_to_pick and player != null and player.global_position.distance_to(global_position) <= PICK_RANGE:
		pick()


## Pega a chave (os testes chamam direto).
func pick() -> void:
	if _taken:
		return
	_taken = true
	collected.emit()
	var fade := create_tween()
	fade.tween_property(_sprite, "position:y", -20.0, 0.25)
	fade.parallel().tween_property(self, "modulate:a", 0.0, 0.25)
	fade.tween_callback(queue_free)


func is_taken() -> bool:
	return _taken
