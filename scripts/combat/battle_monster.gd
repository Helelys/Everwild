class_name BattleMonster
extends RefCounted
## Copia de trabalho de um monstro durante uma batalha.
##
## Guarda os valores que mudam no combate (HP atual e efeito de defesa) sem
## nunca alterar o MonsterData original do catalogo: todos os atributos sao
## copiados na criacao por from_monster_data(). A logica de turnos e dano fica
## em battle_manager.gd; a exibicao fica em battle_scene.gd.

## Identificador do monstro no catalogo.
var monster_id: StringName = &""
## Pasta da arte: a da especie ou a de outra aparencia dela (MonsterData.art_id).
var art_id: StringName = &""
## Nome exibido ao jogador.
var display_name: String = ""
## Elemento principal da criatura (usado para exibicao/cor).
var element: MonsterData.Element = MonsterData.Element.NORMAL
## True quando a criatura tem um segundo elemento (copia de MonsterData).
var has_secondary_element: bool = false
## Elemento secundario (so vale quando has_secondary_element for true).
var secondary_element: MonsterData.Element = MonsterData.Element.NORMAL
## Sprite 32x32 do catalogo.
var sprite: Texture2D
## Vida maxima da batalha (copia de MonsterData.base_hp).
var max_hp: int = 1
## Vida atual da batalha.
var hp: int = 1
## Ataque fisico (copia de MonsterData.base_attack).
var attack: int = 1
## Ataque especial (copia de MonsterData.base_sp_attack).
var sp_attack: int = 1
## Defesa fisica (copia de MonsterData.base_defense).
var defense: int = 1
## Defesa especial (copia de MonsterData.base_sp_defense).
var sp_defense: int = 1
## Velocidade (copia de MonsterData.base_speed): define quem comeca.
var speed: int = 1
## Nivel do Lumon (1..20): os atributos acima ja vem escalados pelo nivel.
var level: int = 1
## Ataques que o Lumon leva para a batalha (ids de MoveCatalog, ate 4).
var moves: Array[StringName] = []
## Estagios dos ataques de status (-2..+2): multiplicam ataque e defesa.
var attack_stage: int = 0
var defense_stage: int = 0
## Turnos restantes da defesa de 5 turnos (FORTIFY); 0 = sem efeito.
var fortify_turns: int = 0
## True enquanto o efeito de Defender estiver ativo (proximo dano reduzido).
var defending: bool = false
## Ultima acao executada (&"", &"attack" ou &"defend"): a IA nao repete Defender.
var last_action: StringName = &""
## Chefe (2026-12-22): com a vida nesta fracao ou menos ele se enfurece uma vez
## (+1 estagio de ataque e de defesa). 0 = nunca (Lumons comuns).
var enrage_at: float = 0.0
## True depois que a furia do chefe ja' foi ativada.
var enraged: bool = false
## Quantas curas ainda pode usar (-1 = sem limite). O chefe tem poucas: com
## muita vida, curar sem parar deixaria a batalha sem fim.
var heals_left: int = -1


## Cria a copia de batalha a partir dos dados do catalogo (o recurso original
## nunca e' modificado), no nivel informado: atributos escalados por
## LumonProgression e, sem `known_moves`, os ataques que ele sabe no nivel.
## Devolve null se os dados forem invalidos.
static func from_monster_data(data: MonsterData, at_level: int = 1,
		known_moves: Array[StringName] = [], look: int = 0) -> BattleMonster:
	if data == null:
		return null
	var monster := BattleMonster.new()
	monster.monster_id = data.id
	monster.art_id = data.art_id(look)
	monster.display_name = data.display_name
	monster.element = data.element
	monster.has_secondary_element = data.is_dual_element()
	monster.secondary_element = data.secondary_element
	monster.sprite = data.sprite
	monster.level = LumonProgression.clamp_level(at_level)
	monster.max_hp = LumonProgression.stat_at(maxi(1, data.base_hp), monster.level)
	monster.hp = monster.max_hp
	monster.attack = LumonProgression.stat_at(maxi(1, data.base_attack), monster.level)
	monster.defense = LumonProgression.stat_at(maxi(1, data.base_defense), monster.level)
	monster.sp_attack = LumonProgression.stat_at(maxi(1, data.base_sp_attack), monster.level)
	monster.sp_defense = LumonProgression.stat_at(maxi(1, data.base_sp_defense), monster.level)
	monster.speed = LumonProgression.stat_at(maxi(1, data.base_speed), monster.level)
	if known_moves.is_empty():
		monster.moves = LumonProgression.moves_at(data, monster.level)
	else:
		monster.moves = known_moves.duplicate()
	monster.defending = false
	return monster


## Soma o bonus do prato do dia (um atributo) do Lumon da equipe.
func apply_meal(member: LumonInstance) -> void:
	match member.meal_stat:
		&"hp":
			max_hp = member.with_meal(&"hp", max_hp)
		&"attack", &"sp_attack", &"defense", &"sp_defense", &"speed":
			set(member.meal_stat, member.with_meal(member.meal_stat, int(get(member.meal_stat))))


func is_dual_element() -> bool:
	return has_secondary_element and secondary_element != element


## Elementos da copia na ordem: principal e, se houver, o secundario.
func get_elements() -> Array[MonsterData.Element]:
	var elements: Array[MonsterData.Element] = [element]
	if is_dual_element():
		elements.append(secondary_element)
	return elements


## Nomes dos elementos em portugues (ex.: ["Fogo"] ou ["Agua", "Grama"]).
func get_element_names() -> Array[String]:
	var names: Array[String] = []
	for value: MonsterData.Element in get_elements():
		names.append(MonsterData.element_name(value))
	return names


func get_element_name() -> String:
	return " / ".join(get_element_names())


## Ataque com o estagio aplicado (minimo 1).
func effective_attack() -> int:
	return maxi(1, int(round(float(attack) * LumonProgression.stage_multiplier(attack_stage))))


## Defesa com o estagio e a defesa de 5 turnos aplicados (minimo 1).
func effective_defense() -> int:
	return maxi(1, int(round(float(defense) * LumonProgression.stage_multiplier(defense_stage) * _fortify_factor())))


## Ataque especial com o estagio de ataque aplicado (minimo 1).
func effective_sp_attack() -> int:
	return maxi(1, int(round(float(sp_attack) * LumonProgression.stage_multiplier(attack_stage))))


## Defesa especial com o estagio e a defesa de 5 turnos aplicados (minimo 1).
func effective_sp_defense() -> int:
	return maxi(1, int(round(float(sp_defense) * LumonProgression.stage_multiplier(defense_stage) * _fortify_factor())))


func is_fortified() -> bool:
	return fortify_turns > 0


func _fortify_factor() -> float:
	return LumonProgression.config().fortify_multiplier if fortify_turns > 0 else 1.0


func is_defeated() -> bool:
	return hp <= 0


## Fracao da vida restante (0.0 a 1.0), usada pela IA e pela barra de vida.
func get_hp_ratio() -> float:
	if max_hp <= 0:
		return 0.0
	return clampf(float(hp) / float(max_hp), 0.0, 1.0)


## Aplica dano no HP atual (nunca fica negativo). Devolve o HP restante.
func take_damage(amount: int) -> int:
	if amount > 0:
		hp = maxi(0, hp - amount)
	return hp


## Ativa o efeito de Defender. Nao acumula: continua sendo uma unica reducao.
func start_defending() -> void:
	defending = true


## Consome o efeito de Defender ao receber um ataque. Devolve true se havia efeito.
func consume_defense() -> bool:
	var had_defense: bool = defending
	defending = false
	return had_defense
