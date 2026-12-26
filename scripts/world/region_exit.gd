extends StaticBody2D
## Ponto de passagem entre regioes. Dois jeitos de usar:
##
## - Portas do lado de fora (casas e lojas): o jogador se aproxima olhando para
##   a porta e pressiona E (acao "interact") para entrar.
## - walk_through: sem desenho nem colisao; um Area2D invisivel troca de regiao
##   assim que o jogador encosta nele. Usado nas bordas dos mapas abertos
##   (2026-12-20) e na porta de dentro das casas e lojas, para sair so' andando
##   (2026-12-21).
##
## O script apenas anuncia o pedido pelo sinal transition_requested; quem troca
## de regiao e reposiciona o jogador e' o RegionManager. O destino e'
## configurado por export (regiao + ponto de entrada), entao a mesma cena serve
## a qualquer ligacao entre regioes.

## Emitido ao interagir: regiao destino e ponto de entrada onde o jogador surge.
signal transition_requested(target_region: StringName, target_spawn: StringName)

const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
const PLAYER_ANIMATOR_NODE: String = "Sprite"
## Distancia maxima (pixels) entre os pes do jogador e a porteira para interagir.
const INTERACT_RANGE: float = 34.0

## Regiao de destino da transicao (id do catalogo de regioes).
@export var target_region: StringName = &""
## Ponto de entrada (Marker2D em "Spawns") usado ao chegar na regiao destino.
@export var target_spawn: StringName = &""
## Textura opcional da porteira (a cena usa a porteira da fazenda por padrao).
@export var sprite_texture: Texture2D
## Saida de passagem (borda de mapa ou porta de dentro): troca ao encostar.
@export var walk_through: bool = false
## Tamanho (px) da faixa de gatilho, centrada na posicao da saida.
@export var trigger_size: Vector2 = Vector2(16, 64)

## Camada fisica do jogador (player.tscn: collision_layer = 2).
const PLAYER_LAYER: int = 2
## Intervalo minimo (s) entre duas trocas pela mesma saida.
const WALK_COOLDOWN: float = 0.5

var _trigger: Area2D
var _last_walk: float = -100.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _prompt: Label = $Prompt

var _player: Node2D


func _ready() -> void:
	if sprite_texture != null:
		_sprite.texture = sprite_texture
	_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if walk_through:
		_setup_walk_through()
	_update_prompt()


## Esconde a porteira, tira a colisao e cria a faixa de gatilho na borda.
func _setup_walk_through() -> void:
	_sprite.visible = false
	var solid := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if solid != null:
		solid.disabled = true
	_trigger = Area2D.new()
	_trigger.name = "EdgeTrigger"
	_trigger.collision_layer = 0
	_trigger.collision_mask = PLAYER_LAYER
	_trigger.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = trigger_size
	shape.shape = rect
	_trigger.add_child(shape)
	add_child(_trigger)
	_trigger.body_entered.connect(_on_trigger_body_entered)


func _on_trigger_body_entered(body: Node) -> void:
	if not body.is_in_group(PLAYER_GROUP) or target_region.is_empty() or not is_visible_in_tree():
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_walk < WALK_COOLDOWN:
		return
	_last_walk = now
	# Deferido: a troca de regiao mexe na arvore fora do passo de fisica.
	transition_requested.emit.call_deferred(target_region, target_spawn)


## Retangulo (coordenadas globais) da faixa de gatilho de uma saida de borda.
func get_trigger_rect() -> Rect2:
	return Rect2(global_position - trigger_size * 0.5, trigger_size)


func _physics_process(_delta: float) -> void:
	_update_prompt()


## Indica se o jogador esta perto o bastante da porteira.
func is_player_in_range() -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	return _player.global_position.distance_to(global_position) <= INTERACT_RANGE


## So responde quando o jogador esta em alcance E olhando para a porteira
## (evita disparo acidental ao passar de costas perto dela).
func can_interact() -> bool:
	if walk_through or not is_player_in_range() or Player.in_cutscene(_player) or target_region.is_empty():
		return false
	var facing: Vector2 = _player_facing()
	if facing == Vector2.ZERO:
		# Sem animator/direcao conhecida: considera apenas a proximidade.
		return true
	var to_gate: Vector2 = (global_position - _player.global_position).normalized()
	return to_gate.dot(facing) > 0.0


func _unhandled_input(event: InputEvent) -> void:
	if walk_through or not event.is_action_pressed(INTERACT_ACTION):
		return
	if not can_interact():
		return
	get_viewport().set_input_as_handled()
	transition_requested.emit(target_region, target_spawn)


func _update_prompt() -> void:
	if _prompt != null:
		_prompt.visible = can_interact()


func _player_facing() -> Vector2:
	if _player == null or not is_instance_valid(_player):
		return Vector2.ZERO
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
		"down":
			return Vector2.DOWN
	return Vector2.ZERO
