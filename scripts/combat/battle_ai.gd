class_name BattleAI
extends RefCounted
## Inteligencia simples e deterministica do monstro adversario.
##
## Regra unica: ataca na maior parte do tempo e so' se defende quando a propria
## vida esta baixa. Nao usa aleatoriedade (os testes conseguem prever cada
## decisao) e nunca repete um efeito que ja esta ativo. As acoes devolvidas
## (&"attack" / &"defend") sao os mesmos codigos de battle_manager.gd.

## Fracao de vida (<=) a partir da qual o adversario prefere Defender.
const DEFEND_HP_RATIO: float = 0.35

## Codigos de acao (devem coincidir com BattleManager.ACTION_ATTACK/DEFEND).
const ACTION_ATTACK: StringName = &"attack"
const ACTION_DEFEND: StringName = &"defend"


## Acao escolhida para este turno (&"attack", &"defend" ou &"" se invalido).
static func choose_action(self_monster: BattleMonster, opponent: BattleMonster) -> StringName:
	if self_monster == null or self_monster.is_defeated():
		return &""
	if opponent == null or opponent.is_defeated():
		return &""
	# Defender de novo nao teria efeito (o efeito nao acumula): ataca.
	if self_monster.defending:
		return ACTION_ATTACK
	# Nao repete a acao anterior: depois de Defender, volta a atacar.
	if self_monster.last_action == ACTION_DEFEND:
		return ACTION_ATTACK
	# Vida baixa: quem sabe curar cura (choose_move); os outros se defendem.
	if self_monster.get_hp_ratio() <= DEFEND_HP_RATIO:
		if _find_heal(self_monster) != &"" and self_monster.last_action != ACTION_MOVE:
			return ACTION_ATTACK
		return ACTION_DEFEND
	return ACTION_ATTACK


## Codigo dos ataques de status (igual a BattleManager.ACTION_MOVE).
const ACTION_MOVE: StringName = &"move"


## Qual ataque usar quando choose_action devolve "attack" (deterministico):
## cura com a vida baixa; um ataque de status na primeira acao (vida cheia e
## estagio ainda em 0); no resto, o de maior dano contra o adversario.
static func choose_move(self_monster: BattleMonster, opponent: BattleMonster) -> StringName:
	if self_monster == null or self_monster.moves.is_empty():
		return MoveCatalog.TACKLE
	var heal := _find_heal(self_monster)
	if heal != &"" and self_monster.get_hp_ratio() <= DEFEND_HP_RATIO and self_monster.last_action != ACTION_MOVE:
		return heal
	# Defensores: ergue a defesa de 5 turnos sempre que ela nao esta ativa.
	var fortify := _find_kind(self_monster, MoveCatalog.Kind.FORTIFY)
	if fortify != &"" and not self_monster.is_fortified() and self_monster.last_action != ACTION_MOVE:
		return fortify
	if self_monster.hp == self_monster.max_hp and self_monster.last_action == &"":
		var weaken := _find_kind(self_monster, MoveCatalog.Kind.WEAKEN)
		if weaken != &"" and opponent != null and opponent.attack_stage == 0:
			return weaken
		var guard := _find_kind(self_monster, MoveCatalog.Kind.GUARD)
		if guard != &"" and self_monster.defense_stage == 0:
			return guard
	var best := &""
	var best_damage := -1
	for move_id: StringName in self_monster.moves:
		if not MoveCatalog.is_damage(move_id):
			continue
		var damage := BattleManager.move_damage(self_monster, opponent, move_id)
		if damage > best_damage:
			best_damage = damage
			best = move_id
	return best if best != &"" else self_monster.moves[0]


## Ataque de cura que ainda pode ser usado.
static func _find_heal(monster: BattleMonster) -> StringName:
	return _find_kind(monster, MoveCatalog.Kind.HEAL) if monster.heals_left != 0 else &""


static func _find_kind(monster: BattleMonster, kind: MoveCatalog.Kind) -> StringName:
	for move_id: StringName in monster.moves:
		if MoveCatalog.move_kind(move_id) == kind:
			return move_id
	return &""
