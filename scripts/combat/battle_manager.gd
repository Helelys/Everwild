class_name BattleManager
extends RefCounted
## Logica pura do combate por turnos (sem cenas nem interface).
##
## Recebe copias BattleMonster (nunca MonsterData), decide a ordem inicial pela
## velocidade, alterna os turnos e resolve as acoes Atacar/Defender. A cena de
## batalha (battle_scene.gd) apenas chama os metodos e exibe o estado; o
## adversario escolhe a acao por BattleAI. Reutilizavel nos encontros futuros.
##
## Regras desta etapa:
## - quem tem maior velocidade comeca; empate de velocidade: o jogador comeca;
## - dano: a conta do Pokemon Black & White (move_damage);
## - Defender reduz em 50% o proximo ataque recebido (arredondado para baixo,
##   minimo 1) e e' consumido nesse ataque; defender de novo nao acumula;
## - com HP 0 a batalha termina na hora (vitoria ou derrota) e nenhuma acao e'
##   aceita depois; nao ha recompensas, itens nem alteracoes de estado do jogo.
## - equipe (2026-12-22): o jogador pode trazer ate' 5 Lumons no banco. Trocar
##   gasta a vez (player_switch). Quando o Lumon em campo desmaia e ainda ha
##   alguem de pe' no banco, a batalha espera a escolha do proximo (troca de
##   graca, is_awaiting_switch); so' termina em derrota quando todos caem.

## Emitido quando o turno passa para o outro monstro.
signal turn_changed(actor: BattleMonster)
## Emitido uma unica vez quando a batalha termina.
signal battle_finished(outcome: int)

const ACTION_ATTACK: StringName = &"attack"
const ACTION_DEFEND: StringName = &"defend"
## Usar um item de cura (pocao): devolve vida ao monstro do jogador e passa o turno.
const ACTION_ITEM: StringName = &"item"
## Ataque de status (cura, defesa +, ataque -): os de dano voltam ACTION_ATTACK.
const ACTION_MOVE: StringName = &"move"
## Fugir da batalha (chance pela velocidade; ver ProgressionConfig.flee_min_chance).
const ACTION_FLEE: StringName = &"flee"
## Trocar de Lumon (equipe).
const ACTION_SWITCH: StringName = &"switch"
const SIDE_PLAYER: StringName = &"player"
const SIDE_OPPONENT: StringName = &"opponent"

## Reducao do proximo dano recebido quando o alvo esta se defendendo.
const DEFEND_DAMAGE_MULTIPLIER: float = 0.5
## Dano minimo de qualquer ataque (mesmo apos a defesa).
const MIN_DAMAGE: int = 1

## FLED: o jogador fugiu (sem vencedor, sem XP).
enum Outcome { ONGOING, PLAYER_VICTORY, PLAYER_DEFEAT, FLED }

var _player: BattleMonster
var _opponent: BattleMonster
## Lumons do jogador fora de campo (a equipe menos o que esta' lutando).
var _bench: Array[BattleMonster] = []
## Lumons do jogador que entraram em campo nesta batalha (dividem a XP).
var _participants: Array[BattleMonster] = []
## O Lumon do jogador desmaiou e ainda ha banco: falta escolher o proximo.
var _awaiting_switch: bool = false
## Lumons que o adversario ainda nao pos em campo (desafio dos moradores).
var _reserves: Array[BattleMonster] = []
## Nome do dono deles, para as mensagens.
var _rival_name: String = ""
var _current_side: StringName = &""
var _outcome: Outcome = Outcome.ONGOING
var _turn_count: int = 0
var _log: Array[String] = []
## Sorteio da fuga (os testes fixam a semente com set_rng_seed).
var _rng := RandomNumberGenerator.new()


## Fixa a semente do sorteio da fuga (testes deterministicos).
func set_rng_seed(seed_value: int) -> void:
	_rng.seed = seed_value


## Chance de fugir (0..1): mais rapido ou igual sempre foge; mais lento, a
## razao das velocidades (nunca abaixo de flee_min_chance).
static func flee_chance(runner: BattleMonster, chaser: BattleMonster) -> float:
	if runner == null or chaser == null:
		return 0.0
	if runner.speed >= chaser.speed:
		return 1.0
	return clampf(float(runner.speed) / float(maxi(1, chaser.speed)), LumonProgression.config().flee_min_chance, 1.0)


## Dano base, a conta do Pokemon Black & White (2026-12-28):
## (2 x nivel / 5 + 2) x poder x ataque / defesa / 50 + 2, com as divisoes
## arredondadas para baixo. O ataque e' dividido pela defesa, nao subtraido:
## uma defesa alta reduz o dano, mas nao o zera.
static func base_damage(level: int, power: float, attack: int, defense: int) -> int:
	var strength := floorf(2.0 * float(level) / 5.0 + 2.0)
	return int(floorf(strength * power * float(attack) / float(maxi(1, defense)) / 50.0)) + 2


## Dano apos o efeito de Defender: 50% do dano base, arredondado para baixo
## (nunca menor que 1).
static func defended_damage(damage: int) -> int:
	return maxi(MIN_DAMAGE, int(floor(float(damage) * DEFEND_DAMAGE_MULTIPLIER)))


## Dano final de um ataque (considera se o defensor esta se defendendo).
static func attack_damage(attacker: BattleMonster, defender: BattleMonster) -> int:
	return move_damage(attacker, defender, MoveCatalog.TACKLE)


## Dano de um ataque sem sorteio nem critico (o maior golpe comum): dano base
## (fisico: ATK e DEF; especial: ATK SP e DEF SP; com os estagios) x bonus do
## proprio elemento x vantagem elemental (com o reforco dos niveis a mais,
## LumonProgression.level_edge), minimo 1; depois a reducao de Defender.
static func move_damage(attacker: BattleMonster, defender: BattleMonster, move_id: StringName) -> int:
	if attacker == null or defender == null:
		return 0
	var special := MoveCatalog.is_special(move_id)
	var cfg := LumonProgression.config()
	var base := base_damage(attacker.level, cfg.power_base + float(MoveCatalog.move_power(move_id)) * cfg.power_scale,
		attacker.effective_sp_attack() if special else attacker.effective_attack(),
		defender.effective_sp_defense() if special else defender.effective_defense())
	var element := MoveCatalog.move_element(move_id)
	var advantage := LumonProgression.effectiveness(element, defender.get_elements())
	var multiplier: float = advantage * LumonProgression.level_edge(advantage, attacker.level, defender.level)
	if element in attacker.get_elements():
		multiplier *= cfg.same_element_bonus
	var damage: int = maxi(MIN_DAMAGE, int(round(float(base) * multiplier)))
	if defender.defending:
		return defended_damage(damage)
	return damage


## Sorteio do golpe: {damage, critical}. Varia de damage_roll_min a 100% do dano
## e as vezes sai um critico (os testes fixam a semente com set_rng_seed).
func roll_damage(damage: int) -> Dictionary:
	var cfg := LumonProgression.config()
	var critical := _rng.randf() < cfg.crit_chance
	var factor := _rng.randf_range(cfg.damage_roll_min, 1.0) * (cfg.crit_multiplier if critical else 1.0)
	return {"damage": maxi(MIN_DAMAGE, int(roundf(float(damage) * factor))), "critical": critical}


## Inicia a batalha com as copias de trabalho. Devolve false se invalido.
## `reserves`: os proximos Lumons do adversario, em ordem; a batalha so' e'
## vencida quando todos caem.
func start(player: BattleMonster, opponent: BattleMonster, bench: Array[BattleMonster] = [],
		reserves: Array[BattleMonster] = [], rival_name: String = "") -> bool:
	if player == null or opponent == null:
		return false
	if player.is_defeated() or opponent.is_defeated():
		return false
	_player = player
	_opponent = opponent
	_bench = bench.duplicate()
	_reserves = reserves.duplicate()
	_rival_name = rival_name
	_participants = [player]
	_awaiting_switch = false
	_player.defending = false
	_player.last_action = &""
	_opponent.defending = false
	_opponent.last_action = &""
	_player.fortify_turns = 0
	_opponent.fortify_turns = 0
	_outcome = Outcome.ONGOING
	_turn_count = 0
	_log.clear()
	_add_message("Batalha iniciada: %s (jogador) x %s (adversário)." % [_player.display_name, _opponent.display_name])
	if _player.speed >= _opponent.speed:
		_current_side = SIDE_PLAYER
		if _player.speed == _opponent.speed:
			_add_message("Empate de velocidade (%d): %s começa." % [_player.speed, _player.display_name])
		else:
			_add_message("%s começa (velocidade %d contra %d)." % [_player.display_name, _player.speed, _opponent.speed])
	else:
		_current_side = SIDE_OPPONENT
		_add_message("%s começa (velocidade %d contra %d)." % [_opponent.display_name, _opponent.speed, _player.speed])
	turn_changed.emit(_get_side_monster(_current_side))
	return true


## Lumons do jogador no banco (copia; ordem da equipe).
func get_bench() -> Array[BattleMonster]:
	return _bench.duplicate()


## Lumons do jogador que entraram em campo (copia).
func get_participants() -> Array[BattleMonster]:
	return _participants.duplicate()


## True quando o Lumon em campo desmaiou e o jogador precisa escolher outro.
func is_awaiting_switch() -> bool:
	return _awaiting_switch and _outcome == Outcome.ONGOING


## True se o Lumon do banco nesse indice pode entrar.
func can_switch_to(bench_index: int) -> bool:
	if _outcome != Outcome.ONGOING or bench_index < 0 or bench_index >= _bench.size():
		return false
	if _bench[bench_index].is_defeated():
		return false
	return _awaiting_switch or is_player_turn()


## Troca o Lumon em campo pelo do banco. Por escolha, gasta a vez (o
## adversario age contra o que entrou); depois de um desmaio, e' de graca e o
## jogador age em seguida.
func player_switch(bench_index: int) -> Dictionary:
	if _outcome != Outcome.ONGOING:
		return _fail(SIDE_PLAYER, ACTION_SWITCH, &"battle_over", "A batalha já terminou.")
	if bench_index < 0 or bench_index >= _bench.size():
		return _fail(SIDE_PLAYER, ACTION_SWITCH, &"invalid_target", "Escolha um Lumon da equipe.")
	var incoming: BattleMonster = _bench[bench_index]
	if incoming.is_defeated():
		return _fail(SIDE_PLAYER, ACTION_SWITCH, &"fainted", "%s está sem forças." % incoming.display_name)
	var forced := _awaiting_switch
	if not forced and _current_side != SIDE_PLAYER:
		return _fail(SIDE_PLAYER, ACTION_SWITCH, &"not_your_turn", "Não é o turno do jogador.")
	var outgoing: BattleMonster = _player
	var messages: Array[String] = []
	if not forced:
		_tick_fortify(outgoing, messages)
	# Quem sai perde os efeitos de campo (estagios, defesa).
	outgoing.attack_stage = 0
	outgoing.defense_stage = 0
	outgoing.fortify_turns = 0
	outgoing.defending = false
	_bench[bench_index] = outgoing
	_player = incoming
	_player.defending = false
	_player.last_action = &""
	if not _participants.has(incoming):
		_participants.append(incoming)
	_awaiting_switch = false
	if forced:
		messages.append("Vai, %s!" % incoming.display_name)
		_current_side = SIDE_PLAYER
	else:
		messages.append("%s volta. Vai, %s!" % [outgoing.display_name, incoming.display_name])
		_current_side = SIDE_OPPONENT
		_turn_count += 1
	outgoing.last_action = ACTION_SWITCH
	for text: String in messages:
		_add_message(text)
	var result := {
		"performed": true, "side": SIDE_PLAYER, "action": ACTION_SWITCH, "forced": forced,
		"actor": incoming, "target": incoming, "outgoing": outgoing, "damage": 0,
		"messages": messages, "battle_over": false, "outcome": _outcome,
		"next_side": _current_side, "turn_count": _turn_count,
	}
	turn_changed.emit(_get_side_monster(_current_side))
	return result


## True quando o Lumon do adversario caiu e ele ainda tem outro para mandar.
func is_opponent_switching() -> bool:
	return _outcome == Outcome.ONGOING and _opponent != null and _opponent.is_defeated() and not _reserves.is_empty()


## O adversario manda o proximo Lumon e age em seguida, como o jogador depois
## de um desmaio.
func send_next_opponent() -> Dictionary:
	if not is_opponent_switching():
		return _fail(SIDE_OPPONENT, ACTION_SWITCH, &"invalid_state", "O adversário não tem quem mandar.")
	var outgoing := _opponent
	_opponent = _reserves.pop_front()
	_current_side = SIDE_OPPONENT
	var messages: Array[String] = ["%s manda %s!" % [_rival_name if _rival_name != "" else "O adversário", _opponent.display_name]]
	_add_message(messages[0])
	turn_changed.emit(_opponent)
	return {
		"performed": true, "side": SIDE_OPPONENT, "action": ACTION_SWITCH, "forced": true,
		"actor": _opponent, "target": _opponent, "outgoing": outgoing, "damage": 0,
		"messages": messages, "battle_over": false, "outcome": _outcome,
		"next_side": _current_side, "turn_count": _turn_count,
	}


func _bench_has_able() -> bool:
	for member in _bench:
		if not member.is_defeated():
			return true
	return false


func has_started() -> bool:
	return _player != null and _opponent != null


func get_player() -> BattleMonster:
	return _player


func get_opponent() -> BattleMonster:
	return _opponent


## Monstro de um lado (&"player" ou &"opponent"), ou null.
func get_monster(side: StringName) -> BattleMonster:
	return _get_side_monster(side)


func get_current_side() -> StringName:
	return _current_side


## Monstro cujo turno esta ativo (depois do fim, o vencedor da ultima acao).
func get_current_actor() -> BattleMonster:
	return _get_side_monster(_current_side)


func get_outcome() -> Outcome:
	return _outcome


func is_finished() -> bool:
	return _outcome != Outcome.ONGOING


## True se o lado informado pode agir agora (batalha ativa e turno dele).
func can_act(side: StringName) -> bool:
	if _outcome != Outcome.ONGOING or _current_side != side:
		return false
	var monster: BattleMonster = _get_side_monster(side)
	return monster != null and not monster.is_defeated()


func is_player_turn() -> bool:
	return can_act(SIDE_PLAYER)


func is_enemy_turn() -> bool:
	return can_act(SIDE_OPPONENT)


## Acoes ja resolvidas (atacou ou defendeu) desde o inicio da batalha.
func get_turn_count() -> int:
	return _turn_count


## Copia do historico de mensagens da batalha.
func get_log() -> Array[String]:
	return _log.duplicate()


func get_winner() -> BattleMonster:
	if _outcome == Outcome.PLAYER_VICTORY:
		return _player
	if _outcome == Outcome.PLAYER_DEFEAT:
		return _opponent
	return null


func get_winner_side() -> StringName:
	if _outcome == Outcome.PLAYER_VICTORY:
		return SIDE_PLAYER
	if _outcome == Outcome.PLAYER_DEFEAT:
		return SIDE_OPPONENT
	return &""


## Turno do jogador: ataque basico. Bloqueado fora do turno ou apos o fim.
func player_attack() -> Dictionary:
	return perform_action(SIDE_PLAYER, ACTION_ATTACK)


## Turno do jogador: usa um dos ataques que o Lumon conhece.
func player_use_move(move_id: StringName) -> Dictionary:
	return perform_move(SIDE_PLAYER, move_id)


## Turno do jogador: defesa (reduz o proximo dano recebido em 50%).
func player_defend() -> Dictionary:
	return perform_action(SIDE_PLAYER, ACTION_DEFEND)


## Turno do jogador: usa um item de cura (`heal` pontos de vida) e passa o
## turno. Recusa com a vida cheia (o item nao deve ser gasto a toa).
func player_use_item(item_name: String, heal: int) -> Dictionary:
	if _outcome != Outcome.ONGOING:
		return _fail(SIDE_PLAYER, ACTION_ITEM, &"battle_over", "A batalha já terminou.")
	if _current_side != SIDE_PLAYER:
		return _fail(SIDE_PLAYER, ACTION_ITEM, &"not_your_turn", "Não é o turno do jogador.")
	if _player == null or _player.is_defeated():
		return _fail(SIDE_PLAYER, ACTION_ITEM, &"invalid_state", "Estado da batalha inválido.")
	if heal <= 0 or _player.hp >= _player.max_hp:
		return _fail(SIDE_PLAYER, ACTION_ITEM, &"no_effect", "%s já está com a vida cheia." % _player.display_name)
	var before: int = _player.hp
	_player.hp = mini(_player.max_hp, _player.hp + heal)
	var healed: int = _player.hp - before
	var messages: Array[String] = []
	_tick_fortify(_player, messages)
	messages.append("%s usou %s e recuperou %d de vida." % [_player.display_name, item_name, healed])
	_current_side = SIDE_OPPONENT
	_turn_count += 1
	_player.last_action = ACTION_ITEM
	for text: String in messages:
		_add_message(text)
	var result := {
		"performed": true,
		"side": SIDE_PLAYER,
		"action": ACTION_ITEM,
		"actor": _player,
		"target": _player,
		"damage": 0,
		"healed": healed,
		"defended": false,
		"target_hp_before": before,
		"target_hp_after": _player.hp,
		"messages": messages,
		"battle_over": false,
		"outcome": _outcome,
		"next_side": _current_side,
		"turn_count": _turn_count,
	}
	turn_changed.emit(_get_side_monster(_current_side))
	return result


## Turno do jogador: tenta fugir. Conseguindo, a batalha acaba (Outcome.FLED,
## sem XP); falhando, o turno passa para o adversario. `sure`: desistir de um
## desafio, sem sorteio.
func player_flee(sure: bool = false) -> Dictionary:
	if _outcome != Outcome.ONGOING:
		return _fail(SIDE_PLAYER, ACTION_FLEE, &"battle_over", "A batalha já terminou.")
	if _current_side != SIDE_PLAYER:
		return _fail(SIDE_PLAYER, ACTION_FLEE, &"not_your_turn", "Não é o turno do jogador.")
	if _player == null or _opponent == null or _player.is_defeated():
		return _fail(SIDE_PLAYER, ACTION_FLEE, &"invalid_state", "Estado da batalha inválido.")
	var messages: Array[String] = []
	_tick_fortify(_player, messages)
	var chance := 1.0 if sure else flee_chance(_player, _opponent)
	var escaped: bool = chance >= 1.0 or _rng.randf() < chance
	if escaped:
		_outcome = Outcome.FLED
		messages.append("Você desistiu do desafio." if sure else "%s fugiu da batalha!" % _player.display_name)
	else:
		messages.append("%s tentou fugir, mas não conseguiu!" % _player.display_name)
		_current_side = SIDE_OPPONENT
	_turn_count += 1
	_player.last_action = ACTION_FLEE
	for text: String in messages:
		_add_message(text)
	var result := {
		"performed": true,
		"side": SIDE_PLAYER,
		"action": ACTION_FLEE,
		"escaped": escaped,
		"chance": chance,
		"actor": _player,
		"target": _opponent,
		"damage": 0,
		"messages": messages,
		"battle_over": is_finished(),
		"outcome": _outcome,
		"next_side": _current_side,
		"turn_count": _turn_count,
	}
	if escaped:
		battle_finished.emit(_outcome)
	else:
		turn_changed.emit(_get_side_monster(_current_side))
	return result


## Turno automatico do adversario (acao escolhida por BattleAI).
func enemy_take_turn() -> Dictionary:
	if _outcome != Outcome.ONGOING:
		return _fail(SIDE_OPPONENT, &"", &"battle_over", "A batalha já terminou.")
	if _current_side != SIDE_OPPONENT:
		return _fail(SIDE_OPPONENT, &"", &"not_your_turn", "Não é o turno do adversário.")
	var action: StringName = BattleAI.choose_action(_opponent, _player)
	if action == ACTION_ATTACK:
		return perform_move(SIDE_OPPONENT, BattleAI.choose_move(_opponent, _player))
	return perform_action(SIDE_OPPONENT, action)


## Resolve uma acao do lado informado. So aceita o lado do turno atual.
## Devolve um dicionario com o resultado (performed, action, damage, messages...).
func perform_action(side: StringName, action: StringName) -> Dictionary:
	if _outcome != Outcome.ONGOING:
		return _fail(side, action, &"battle_over", "A batalha já terminou.")
	if side != SIDE_PLAYER and side != SIDE_OPPONENT:
		return _fail(side, action, &"invalid_side", "Lado inválido.")
	if side != _current_side:
		return _fail(side, action, &"not_your_turn", "Não é o turno deste monstro.")
	if action != ACTION_ATTACK and action != ACTION_DEFEND:
		return _fail(side, action, &"invalid_action", "Ação inválida.")
	if action == ACTION_ATTACK:
		# "Atacar" sem escolher: o ataque basico (Investida, se ele souber).
		return perform_move(side, _basic_move(_get_side_monster(side)))
	return _resolve(side, action, &"")


## Usa um ataque do Lumon do lado informado (precisa ser um que ele conhece).
func perform_move(side: StringName, move_id: StringName) -> Dictionary:
	if _outcome != Outcome.ONGOING:
		return _fail(side, ACTION_ATTACK, &"battle_over", "A batalha já terminou.")
	if side != SIDE_PLAYER and side != SIDE_OPPONENT:
		return _fail(side, ACTION_ATTACK, &"invalid_side", "Lado inválido.")
	if side != _current_side:
		return _fail(side, ACTION_ATTACK, &"not_your_turn", "Não é o turno deste Lumon.")
	var user: BattleMonster = _get_side_monster(side)
	if user == null or not MoveCatalog.has_move(move_id) \
			or (not user.moves.is_empty() and not user.moves.has(move_id)):
		return _fail(side, ACTION_ATTACK, &"invalid_move", "Ataque desconhecido.")
	var action: StringName = ACTION_ATTACK if MoveCatalog.is_damage(move_id) else ACTION_MOVE
	return _resolve(side, action, move_id)


func _basic_move(monster: BattleMonster) -> StringName:
	if monster == null or monster.moves.is_empty() or monster.moves.has(MoveCatalog.TACKLE):
		return MoveCatalog.TACKLE
	for move_id: StringName in monster.moves:
		if MoveCatalog.is_damage(move_id):
			return move_id
	return monster.moves[0]


func _resolve(side: StringName, action: StringName, move_id: StringName) -> Dictionary:
	var actor: BattleMonster = _get_side_monster(side)
	var target: BattleMonster = _get_side_monster(_other_side(side))
	if actor == null or target == null or actor.is_defeated() or target.is_defeated():
		return _fail(side, action, &"invalid_state", "Estado da batalha inválido.")

	var messages: Array[String] = []
	var damage: int = 0
	var defended: bool = false
	var target_hp_before: int = target.hp
	var actor_had_defense: bool = actor.defending
	var multiplier: float = 1.0
	var critical: bool = false
	var healed: int = 0
	# A defesa de 5 turnos conta um turno a cada acao do proprio Lumon (usar de
	# novo renova o efeito em _apply_status).
	_tick_fortify(actor, messages)
	if action == ACTION_ATTACK:
		var roll := roll_damage(move_damage(actor, target, move_id))
		damage = roll["damage"]
		critical = roll["critical"]
		multiplier = LumonProgression.effectiveness(MoveCatalog.move_element(move_id), target.get_elements())
		# O efeito de Defender do alvo e' consumido por este unico ataque.
		defended = target.consume_defense()
		target.take_damage(damage)
		if defended:
			messages.append("%s estava se defendendo: dano reduzido em 50%%." % target.display_name)
		if move_id == MoveCatalog.TACKLE:
			messages.append("%s ataca %s e causa %d de dano!" % [actor.display_name, target.display_name, damage])
		else:
			messages.append("%s usa %s em %s e causa %d de dano!" % [actor.display_name,
				MoveCatalog.move_name(move_id), target.display_name, damage])
		if critical:
			messages.append("Golpe crítico!")
		var note := LumonProgression.effectiveness_text(multiplier)
		if note != "":
			messages.append(note)
		_check_enrage(target, messages)
	elif action == ACTION_MOVE:
		healed = _apply_status(actor, target, move_id, messages)
	else:
		# Defender apenas ativa o efeito (nao cura e nao acumula).
		actor.start_defending()
		if actor_had_defense:
			messages.append("%s continua se defendendo (o efeito não acumula)." % actor.display_name)
		else:
			messages.append("%s está se defendendo: o próximo dano recebido será reduzido em 50%%." % actor.display_name)

	if target.is_defeated() and side == SIDE_OPPONENT and _bench_has_able():
		# O Lumon do jogador desmaiou, mas a equipe ainda tem quem lute.
		messages.append("%s desmaiou! Escolha o próximo Lumon." % target.display_name)
		_awaiting_switch = true
		_current_side = SIDE_PLAYER
	elif side == SIDE_PLAYER and is_opponent_switching():
		# Falta alguem do adversario: ele entra em send_next_opponent().
		messages.append("%s desmaiou!" % target.display_name)
		_current_side = SIDE_OPPONENT
	elif target.is_defeated():
		# Fim imediato: o turno nao passa para o derrotado.
		_outcome = Outcome.PLAYER_VICTORY if side == SIDE_PLAYER else Outcome.PLAYER_DEFEAT
		messages.append("%s foi derrotado!" % target.display_name)
		if _outcome == Outcome.PLAYER_VICTORY:
			messages.append("Vitória! %s venceu a batalha." % actor.display_name)
		else:
			messages.append("Derrota... %s venceu a batalha." % actor.display_name)
	else:
		_current_side = _other_side(side)

	_turn_count += 1
	actor.last_action = action
	for text: String in messages:
		_add_message(text)

	var result := {
		"performed": true,
		"side": side,
		"action": action,
		"move": move_id,
		"effectiveness": multiplier,
		"critical": critical,
		"healed": healed,
		"actor": actor,
		"target": target,
		"damage": damage,
		"defended": defended,
		"target_hp_before": target_hp_before,
		"target_hp_after": target.hp,
		"messages": messages,
		"battle_over": is_finished(),
		"outcome": _outcome,
		"next_side": _current_side,
		"turn_count": _turn_count,
	}
	if is_finished():
		battle_finished.emit(_outcome)
	else:
		turn_changed.emit(_get_side_monster(_current_side))
	return result


## Furia do chefe: na primeira vez que a vida cai ate' `enrage_at`, o ataque
## sobe um estagio (com aviso no registro da batalha). A defesa nao sobe: como o
## dano e' ataque menos defesa, o chefe ficaria quase imune.
func _check_enrage(monster: BattleMonster, messages: Array[String]) -> void:
	if monster.enrage_at <= 0.0 or monster.enraged or monster.is_defeated() \
			or monster.get_hp_ratio() > monster.enrage_at:
		return
	monster.enraged = true
	monster.attack_stage = mini(2, monster.attack_stage + 1)
	messages.append("%s se enfurece! Seus golpes ficam mais fortes!" % monster.display_name)


## Ataques de status. Devolve a vida curada (0 nos outros).
func _apply_status(actor: BattleMonster, target: BattleMonster, move_id: StringName, messages: Array[String]) -> int:
	var move_name := MoveCatalog.move_name(move_id)
	match MoveCatalog.move_kind(move_id):
		MoveCatalog.Kind.HEAL:
			var amount := maxi(1, int(round(float(actor.max_hp) * LumonProgression.config().heal_ratio)))
			var before := actor.hp
			actor.heals_left = maxi(-1, actor.heals_left - 1)
			actor.hp = mini(actor.max_hp, actor.hp + amount)
			if actor.hp > before:
				messages.append("%s usa %s e recupera %d de vida." % [actor.display_name, move_name, actor.hp - before])
			else:
				messages.append("%s usa %s, mas a vida já está cheia." % [actor.display_name, move_name])
			return actor.hp - before
		MoveCatalog.Kind.GUARD:
			if actor.defense_stage >= 2:
				messages.append("%s usa %s, mas a defesa não sobe mais." % [actor.display_name, move_name])
			else:
				actor.defense_stage += 1
				messages.append("%s usa %s: a defesa subiu!" % [actor.display_name, move_name])
		MoveCatalog.Kind.FORTIFY:
			var renewed := actor.is_fortified()
			actor.fortify_turns = LumonProgression.config().fortify_turns
			if renewed:
				messages.append("%s usa %s de novo: a defesa reforcada vale mais %d turnos." % [actor.display_name,
					move_name, actor.fortify_turns])
			else:
				messages.append("%s usa %s: a defesa subiu por %d turnos!" % [actor.display_name, move_name,
					actor.fortify_turns])
		MoveCatalog.Kind.WEAKEN:
			if target.attack_stage <= -2:
				messages.append("%s usa %s, mas o ataque de %s não cai mais." % [actor.display_name, move_name, target.display_name])
			else:
				target.attack_stage -= 1
				messages.append("%s usa %s: o ataque de %s caiu!" % [actor.display_name, move_name, target.display_name])
	return 0


## Conta um turno da defesa de 5 turnos do Lumon que esta agindo.
func _tick_fortify(monster: BattleMonster, messages: Array[String]) -> void:
	if monster == null or monster.fortify_turns <= 0:
		return
	monster.fortify_turns -= 1
	if monster.fortify_turns == 0:
		messages.append("A defesa reforcada de %s acabou." % monster.display_name)


## Mensagem extra no historico (ex.: XP e nivel no fim da batalha).
func add_note(text: String) -> void:
	_add_message(text)


func _other_side(side: StringName) -> StringName:
	return SIDE_OPPONENT if side == SIDE_PLAYER else SIDE_PLAYER


func _get_side_monster(side: StringName) -> BattleMonster:
	if side == SIDE_PLAYER:
		return _player
	if side == SIDE_OPPONENT:
		return _opponent
	return null


func _add_message(text: String) -> void:
	_log.append(text)


func _fail(side: StringName, action: StringName, reason: StringName, text: String) -> Dictionary:
	return {
		"performed": false,
		"side": side,
		"action": action,
		"reason": reason,
		"message": text,
		"damage": 0,
		"messages": [] as Array[String],
		"battle_over": is_finished(),
		"outcome": _outcome,
		"next_side": _current_side,
		"turn_count": _turn_count,
	}
