class_name InteractSpot
extends StaticBody2D
## Objeto que faz algo ao ser usado (2026-12-22): o barco do pescador (vai e
## volta da gruta da ilha) e o pedestal do Thalassor. Perto dele, E (acao
## "interact") (ou o botao direito) e F (acao "use_tool") emitem `used`; quem
## decide o que acontece e' main.gd (_on_spot_used), pelo `kind`.

## Pedido de uso (main.gd responde conforme `kind`).
signal used(spot: InteractSpot)

const GROUP: StringName = &"interact_spots"
const ACTIONS: Array[StringName] = [&"interact", &"use_tool"]
const PLAYER_GROUP: StringName = &"player"
## Tipos usados por main.gd.
const KIND_BOAT: StringName = &"boat"
const KIND_ALTAR: StringName = &"altar"
## Computador dos Lumons (guarda quem esta' fora da equipe).
const KIND_COMPUTER: StringName = &"computer"
## Fogao da sala (pratos simples) e o da cozinha do Casarao (todos).
const KIND_STOVE: StringName = &"stove"
const KIND_KITCHEN: StringName = &"kitchen"
## Ninhos do galinheiro e latoes do celeiro (pegar os produtos).
const KIND_PRODUCTS: StringName = &"products"
## Cocho de racao dos predios de criacao.
const KIND_TROUGH: StringName = &"trough"
## Quadro dos projetos da vila (2026-12-23).
const KIND_PROJECTS: StringName = &"projects"
## Missao principal (2026-12-23): a arvore de pedra, a pagina do diario e o
## altar de um Guardiao.
const KIND_HEART_TREE: StringName = &"heart_tree"
const KIND_DIARY_PAGE: StringName = &"diary_page"
const KIND_GUARDIAN: StringName = &"guardian"
## O Quinto Guardiao (2026-12-27): a lapide da Aurora, um lampiao da vigilia, a
## porta da cripta e o sarcofago la' embaixo.
const KIND_AURORA_GRAVE: StringName = &"aurora_grave"
const KIND_VIGIL_LAMP: StringName = &"vigil_lamp"
const KIND_CRYPT_DOOR: StringName = &"crypt_door"
const KIND_SARCOPHAGUS: StringName = &"sarcophagus"
## Quadro dos Lumons da fazenda: ajudantes e expedicoes (2026-12-28).
const KIND_LUMON_BOARD: StringName = &"lumon_board"
## TEMPORARIO (2026-12-22): elevador de teste da fazenda direto ao vulcao.
const KIND_TEST_ELEVATOR: StringName = &"test_elevator"

## O que e' (KIND_*).
@export var kind: StringName = &""
## Para onde leva (barco): regiao e ponto de chegada.
@export var target_region: StringName = &""
@export var target_spawn: StringName = &""
## Distancia maxima (px) entre os pes do jogador e o pe' do objeto.
@export var interact_range: float = 30.0
## Desligado: sem o "E" e sem resposta (o barco antes da missao liberar).
@export var enabled: bool = true

var _player: Node2D
var _prompt: Label


func _ready() -> void:
	add_to_group(GROUP)
	_prompt = get_node_or_null(^"Prompt") as Label
	_update_prompt()


func _physics_process(_delta: float) -> void:
	_update_prompt()


func _unhandled_input(event: InputEvent) -> void:
	var pressed := false
	# O botao esquerdo tambem e' "use_tool", mas so' para ferramentas.
	if event is InputEventMouse:
		return
	for action in ACTIONS:
		pressed = pressed or event.is_action_pressed(action)
	if not pressed or not can_interact() or _npc_wants_talk():
		return
	# Antes de usar: a pagina do diario some do mapa ao ser lida, e fora da
	# arvore nao ha viewport.
	get_viewport().set_input_as_handled()
	use()


## Mesma resposta da tecla (os testes chamam direto).
func use() -> void:
	used.emit(self)


func can_interact() -> bool:
	if not enabled:
		return false
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	return _player != null and is_visible_in_tree() and _player.process_mode != Node.PROCESS_MODE_DISABLED \
		and not Player.in_cutscene(_player) \
		and _player.global_position.distance_to(global_position) <= interact_range


## Um morador ao alcance tem a vez: o E vai para a conversa, nao para o objeto.
func _npc_wants_talk() -> bool:
	for node in get_tree().get_nodes_in_group(Npc.GROUP):
		var npc := node as Npc
		if npc != null and npc.can_talk():
			return true
	return false


func _update_prompt() -> void:
	if _prompt != null:
		_prompt.visible = can_interact() and not _npc_wants_talk()
