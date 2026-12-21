class_name Npc
extends StaticBody2D
## Morador da cidade: fica parado no lugar e conversa quando o jogador chega
## perto, olha para ele e aperta E (acao "interact").
##
## As falas sao lineares (sem escolhas): a caixa de dialogo (dialog_box.gd)
## mostra uma por vez. Comerciantes tem um servico (`service`): depois das
## falas, main.gd abre a loja ou o hospital com o estoque de `stock`. Quem
## liga o sinal talk_requested a interface e' main.gd (_connect_region).

## Pedido de conversa (main.gd abre a caixa de dialogo).
signal talk_requested(npc: Npc)

const GROUP: StringName = &"npcs"
const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
const PLAYER_ANIMATOR_NODE: String = "Sprite"
## Servicos: loja de sementes e hospital (cura e pocoes).
const SERVICE_NONE: StringName = &""
const SERVICE_SHOP: StringName = &"shop"
const SERVICE_HOSPITAL: StringName = &"hospital"
## Centro de pesquisa: na primeira conversa abre a escolha do Lumon inicial.
const SERVICE_RESEARCH: StringName = &"research"

## Ferreiro (2026-12-21): melhora as ferramentas.
const SERVICE_SMITH: StringName = &"smith"

## Nome mostrado na caixa de dialogo.
@export var npc_name: String = "Morador"
## Falas, na ordem.
@export var lines: PackedStringArray = PackedStringArray()
## Falas depois que o servico de pesquisa ja foi usado (inicial escolhido);
## vazio = sempre as mesmas falas.
@export var lines_after: PackedStringArray = PackedStringArray()
## Servico aberto depois das falas (SERVICE_*); vazio = so' conversa.
@export var service: StringName = SERVICE_NONE
## Titulo do painel do servico (ex.: "Venda do Seu Lauro").
@export var service_title: String = ""
## Itens a venda no servico (ids de ItemData).
@export var stock: Array[StringName] = []
## Distancia maxima (px) ate o jogador; balconistas usam mais (balcao no meio).
@export var talk_range: float = 26.0
## Aparencia (folha do morador); vazio = a da cena base.
@export var frames: SpriteFrames

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _prompt: Label = $Prompt

var _player: Node2D
var _talking: bool = false


func _ready() -> void:
	add_to_group(GROUP)
	_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if frames != null:
		_sprite.sprite_frames = frames
	face(&"down")


func _physics_process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	_prompt.visible = not _talking and can_talk()


## True quando o jogador esta perto e olhando para o morador.
func can_talk() -> bool:
	if _player == null or not is_instance_valid(_player) or not _player.is_visible_in_tree():
		return false
	if _player.global_position.distance_to(global_position) > talk_range:
		return false
	var facing := _player_facing()
	if facing == Vector2.ZERO:
		return true
	return (global_position - _player.global_position).normalized().dot(facing) > 0.3


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(INTERACT_ACTION) or _talking or not can_talk():
		return
	get_viewport().set_input_as_handled()
	talk()


## Comeca a conversa: vira para o jogador e avisa main.gd.
func talk() -> void:
	if _player != null and is_instance_valid(_player):
		face_towards(_player.global_position)
	_talking = true
	talk_requested.emit(self)


## Chamado quando a caixa de dialogo (e o servico, se houver) fecha.
func end_talk() -> void:
	_talking = false


func is_talking() -> bool:
	return _talking


func has_service() -> bool:
	return service != SERVICE_NONE


## Vira o morador para um ponto do mundo.
func face_towards(point: Vector2) -> void:
	var d := point - global_position
	if absf(d.x) > absf(d.y):
		face(&"right" if d.x > 0.0 else &"left")
	else:
		face(&"down" if d.y > 0.0 else &"up")


func face(direction: StringName) -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	var anim := StringName("idle_" + String(direction))
	if _sprite.sprite_frames.has_animation(anim):
		_sprite.play(anim)


func get_facing() -> String:
	return String(_sprite.animation).trim_prefix("idle_") if _sprite != null else "down"


func _player_facing() -> Vector2:
	var animator := _player.get_node_or_null(PLAYER_ANIMATOR_NODE)
	if animator == null or not animator.has_method("get_facing"):
		return Vector2.ZERO
	match animator.get_facing():
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN
