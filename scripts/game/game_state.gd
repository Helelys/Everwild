class_name GameState
extends RefCounted
## Estado global da partida (mantido em memoria durante a sessao).
##
## Guarda a escolha do monstro inicial feita na tela de selecao e, a partir da
## Etapa 7, o bau de almas (SoulInventory) e o progresso simples de nivel do
## jogador (XP ganho vencendo criaturas selvagens, usado como bonus na chance
## de recompensa). Por ser estado estatico de classe, sobrevive a troca da cena
## de selecao para a cena principal e a todas as transicoes entre regioes
## (fazenda/floresta), sem recriar nada. Ainda nao existe salvamento em disco:
## tudo vale para a sessao atual.

## XP necessaria para subir do nivel 1 para o 2 (cada nivel custa BASE * nivel).
const XP_PER_LEVEL: int = 30
## Nivel maximo do jogador (o bonus de chance para de crescer aqui).
const MAX_PLAYER_LEVEL: int = 6

static var _selected_monster_id: StringName = &""
static var _selection_confirmed: bool = false
static var _soul_inventory: SoulInventory = SoulInventory.new()
static var _player_level: int = 1
static var _player_xp: int = 0


## Registra o monstro escolhido pelo jogador (chamado pela selecao inicial).
static func confirm_monster_selection(monster_id: StringName) -> bool:
	if not MonsterCatalog.has_monster(monster_id):
		push_warning("GameState: monstro desconhecido '%s'." % monster_id)
		return false
	_selected_monster_id = monster_id
	_selection_confirmed = true
	return true


## True depois da confirmacao da escolha em uma nova partida.
static func is_selection_confirmed() -> bool:
	return _selection_confirmed


## Id do monstro escolhido (&"" se a selecao ainda nao foi confirmada).
static func get_selected_monster_id() -> StringName:
	return _selected_monster_id if _selection_confirmed else &""


## Dados completos do monstro escolhido (null se nada foi confirmado).
static func get_selected_monster() -> MonsterData:
	var monster_id := get_selected_monster_id()
	if monster_id.is_empty():
		return null
	return MonsterCatalog.get_monster(monster_id)


## Limpa a escolha (usado ao iniciar uma nova partida e nos testes).
static func clear_selection() -> void:
	_selected_monster_id = &""
	_selection_confirmed = false


## Bau de almas da partida (capacidade 5); fonte unica para paineis e testes.
static func get_soul_inventory() -> SoulInventory:
	return _soul_inventory


## Esvazia o bau de almas (nova partida/testes).
static func clear_souls() -> void:
	_soul_inventory.clear()


## Nivel atual do jogador (1 no inicio da partida).
static func get_player_level() -> int:
	return _player_level


## XP acumulada dentro do nivel atual (0 .. xp_to_next - 1).
static func get_player_xp() -> int:
	return _player_xp


## XP necessaria para o proximo nivel (0 no nivel maximo).
static func get_xp_to_next_level() -> int:
	if _player_level >= MAX_PLAYER_LEVEL:
		return 0
	return XP_PER_LEVEL * _player_level


## Soma XP de batalha e sobe de nivel quantas vezes couber. Devolve os niveis ganhos.
static func add_battle_xp(amount: int) -> int:
	if amount <= 0 or _player_level >= MAX_PLAYER_LEVEL:
		return 0
	var levels_gained: int = 0
	_player_xp += amount
	while _player_level < MAX_PLAYER_LEVEL:
		var needed: int = get_xp_to_next_level()
		if _player_xp < needed:
			break
		_player_xp -= needed
		_player_level += 1
		levels_gained += 1
	if _player_level >= MAX_PLAYER_LEVEL:
		_player_xp = 0
	return levels_gained


## Volta nivel e XP ao inicio (usado pelos testes).
static func reset_progress() -> void:
	_player_level = 1
	_player_xp = 0
