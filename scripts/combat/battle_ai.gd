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
	# Vida baixa: reduz o proximo dano. Acima do limite prioriza atacar.
	if self_monster.get_hp_ratio() <= DEFEND_HP_RATIO:
		return ACTION_DEFEND
	return ACTION_ATTACK
