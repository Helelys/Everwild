class_name Npc
extends StaticBody2D
## Morador da cidade: conversa quando o jogador chega perto, olha para ele e
## aperta E (acao "interact"). Quem tem `routine_id` anda pela cidade, senta nos
## bancos e volta para casa; TownLife (town_life.gd) manda e este script anda.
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
## Marceneira (2026-12-21): abre o painel da reforma da casa.
const SERVICE_CARPENTER: StringName = &"carpenter"
## Pescador da praia (2026-12-22): as falas mudam com a missao do Thalassor
## (ThalassorQuest), escolhidas por main.gd.
const SERVICE_FISHER: StringName = &"fisher"
## Fazendeiro da floresta (2026-12-22): vende os Lumons de criacao.
const SERVICE_RANCHER: StringName = &"rancher"
## Taverneiro (2026-12-23): vende as receitas do dia.
const SERVICE_TAVERN: StringName = &"tavern"
## Atelie: comprar e trocar de roupa.
const SERVICE_TAILOR: StringName = &"tailor"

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

## Animacao de trabalho enquanto ninguem conversa com ele, parado no lugar
## (ex.: &"fish_down", o Anselmo pescando); vazio = so' fica parado.
@export var work_animation: StringName = &""
## O que aparece so' durante o trabalho (ex.: a vara lancada na agua).
@export var work_prop: NodePath

## Morador de NpcSchedule que este no representa ("" = fica sempre parado aqui).
@export var routine_id: StringName = &""
## Velocidade da caminhada (px/s).
@export var walk_speed: float = 36.0

## Distancia (px) em que ele espera o jogador sair da frente, e por quanto tempo.
const WAIT_DISTANCE := 15.0
const WAIT_TIME := 2.0
## Quanto o aviso "E" sobe nos personagens de pixel fino, que sao mais altos.
const FINE_PROMPT_RISE := 13.0

## Lugar da rotina para onde ele foi mandado (TownLife).
var routine_spot: StringName = NpcSchedule.HOME
## Lugar dele dentro de casa: onde a cena o colocou.
var home_position: Vector2 = Vector2.ZERO

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _prompt: Label = $Prompt

var _player: Node2D
var _talking: bool = false
var _present: bool = true
var _route: PackedVector2Array = PackedVector2Array()
var _next: int = 0
var _on_arrive: Callable
var _waited: float = 0.0
var _seat: Dictionary = {}
var _facing: StringName = &"down"


func _ready() -> void:
	add_to_group(GROUP)
	home_position = global_position
	_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if frames != null:
		FineSprite.dress(_sprite, frames)
		if FineSprite.is_fine(frames):
			_prompt.position.y -= FINE_PROMPT_RISE
	face(&"down")


func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	_prompt.visible = not _talking and can_talk()
	if not _talking and is_walking():
		_step(delta)
	_refresh_work()
	_refresh_solid()


## True quando o jogador esta perto e olhando para o morador.
func can_talk() -> bool:
	if not _present or _player == null or not is_instance_valid(_player) or not _player.is_visible_in_tree() \
			or Player.in_cutscene(_player):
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
	if _seat.is_empty() and _player != null and is_instance_valid(_player):
		face_towards(_player.global_position)
	_talking = true
	talk_requested.emit(self)


## Chamado quando a caixa de dialogo (e o servico, se houver) fecha.
func end_talk() -> void:
	_talking = false


func is_talking() -> bool:
	return _talking


## True se esta' trabalhando: tem animacao de trabalho, esta' na regiao, parado
## no lugar e sem conversar.
func is_working() -> bool:
	return work_animation != &"" and _present and not _talking and not is_walking() and _seat.is_empty()


func _refresh_work() -> void:
	if work_animation == &"":
		return
	var working := is_working()
	if working and _sprite.animation != work_animation:
		_sprite.play(work_animation)
	var prop := get_node_or_null(work_prop) as CanvasItem
	if prop != null and prop.visible != working:
		prop.visible = working


func has_service() -> bool:
	return service != SERVICE_NONE


## Vira o morador para um ponto do mundo.
func face_towards(point: Vector2) -> void:
	face(_direction_name(point - global_position))


func face(direction: StringName) -> void:
	_facing = direction
	_play("idle_")


func get_facing() -> String:
	return String(_facing)


# ------------------------------------------------------------------ rotina

## Aparece ou some desta regiao (esta' em casa ou na rua).
func set_present(present: bool) -> void:
	if not present:
		stop()
		_talking = false
	_present = present
	visible = present
	_refresh_solid()


func is_present() -> bool:
	return _present


## Anda pelos pontos de `route` e chama `on_arrive` no fim. Sem caminho, chega
## na hora.
func walk(route: PackedVector2Array, on_arrive: Callable) -> void:
	leave_seat()
	_route = route
	_next = 0
	_waited = 0.0
	_on_arrive = on_arrive
	if route.is_empty():
		_finish_walk()


func is_walking() -> bool:
	return _next < _route.size()


## Para onde estiver, sem avisar a chegada.
func stop() -> void:
	leave_seat()
	_route = PackedVector2Array()
	_next = 0
	_on_arrive = Callable()


## Senta num assento de Seating. False se ele ja' tiver dono.
func take_seat(seat: Dictionary) -> bool:
	if not Seating.occupy(seat, self):
		return false
	_seat = seat
	global_position = seat["position"]
	_sprite.position.y = -float(seat["lift"])
	var facing: Vector2 = seat["facing"]
	_facing = _direction_name(facing)
	_play("sit_")
	return true


func leave_seat() -> void:
	if _seat.is_empty():
		return
	Seating.release(_seat)
	_seat = {}
	_sprite.position.y = 0.0
	face(_facing)


func is_sitting() -> bool:
	return not _seat.is_empty()


func _step(delta: float) -> void:
	var goal := _route[_next]
	var to_goal := goal - global_position
	if _player_in_way(to_goal) and _waited < WAIT_TIME:
		_waited += delta
		_play("idle_")
		return
	var distance := walk_speed * delta
	if to_goal.length() <= distance:
		global_position = goal
		_next += 1
		if not is_walking():
			_finish_walk()
		return
	if to_goal.length() > 1.0:
		_facing = _direction_name(to_goal)
	global_position += to_goal.normalized() * distance
	_play("walk_")


## O jogador esta' logo a frente? (O morador espera um pouco e depois passa.)
func _player_in_way(direction: Vector2) -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	var to_player := _player.global_position - global_position
	if to_player.length() > WAIT_DISTANCE:
		_waited = 0.0
		return false
	return to_player.normalized().dot(direction.normalized()) > 0.5


func _finish_walk() -> void:
	_route = PackedVector2Array()
	_next = 0
	_play("idle_")
	var done := _on_arrive
	_on_arrive = Callable()
	if done.is_valid():
		done.call()


## So' e' solido parado: andando ele atravessa, para nunca prender o jogador, e
## so' volta a ser solido quando o jogador nao esta' em cima dele.
func _refresh_solid() -> void:
	var shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape == null:
		return
	var solid := _present and not is_walking() and _seat.is_empty()
	if solid and shape.disabled and _player != null and is_instance_valid(_player) \
			and _player.global_position.distance_to(global_position) < WAIT_DISTANCE:
		return
	if shape.disabled == solid:
		shape.set_deferred("disabled", not solid)


func _play(prefix: String) -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	var anim := StringName(prefix + String(_facing))
	if _sprite.sprite_frames.has_animation(anim) and (_sprite.animation != anim or not _sprite.is_playing()):
		_sprite.play(anim)


static func _direction_name(d: Vector2) -> StringName:
	if absf(d.x) > absf(d.y):
		return &"right" if d.x > 0.0 else &"left"
	return &"down" if d.y > 0.0 else &"up"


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
