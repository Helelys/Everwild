class_name LumonProgression
extends RefCounted
## Regras de progressao dos Lumons: atributos por nivel, XP, vantagem
## elemental, ataques aprendidos e o nivel dos selvagens. Funcoes puras: os
## numeros vem de ProgressionConfig (assets/data/progression.tres); os testes
## podem passar outra config por set_config().
##
## Vantagem elemental (revista em 2026-12-27): Fogo > Grama > Agua > Fogo;
## Pedra > Fogo; Agua e Grama > Pedra; Fantasma > Normal > Dark > Fantasma. Contra Lumon de dois elementos uma vantagem
## e uma desvantagem se anulam.

const DEFAULT_CONFIG_PATH := "res://assets/data/progression.tres"

## Quem cada elemento vence.
## Atacante -> elementos contra os quais ele e' super eficaz (o contrario e'
## pouco eficaz). Dois ciclos de tres, e a Pedra pendurada no primeiro.
const BEATS := {
	MonsterData.Element.FIRE: [MonsterData.Element.GRASS],
	MonsterData.Element.GRASS: [MonsterData.Element.WATER, MonsterData.Element.STONE],
	MonsterData.Element.WATER: [MonsterData.Element.FIRE, MonsterData.Element.STONE],
	MonsterData.Element.STONE: [MonsterData.Element.FIRE],
	MonsterData.Element.GHOST: [MonsterData.Element.NORMAL],
	MonsterData.Element.NORMAL: [MonsterData.Element.DARK],
	MonsterData.Element.DARK: [MonsterData.Element.GHOST],
}

static var _config: ProgressionConfig


static func config() -> ProgressionConfig:
	if _config == null:
		_config = load(DEFAULT_CONFIG_PATH) as ProgressionConfig
		if _config == null:
			_config = ProgressionConfig.new()
	return _config


## Troca a config (testes); null volta para a padrao.
static func set_config(value: ProgressionConfig) -> void:
	_config = value


static func max_level() -> int:
	return config().max_level


static func clamp_level(level: int) -> int:
	return clampi(level, 1, max_level())


# ---------------------------------------------------------------- atributos

## Atributo no nivel: base + floor(base * crescimento * (nivel - 1)).
static func stat_at(base: int, level: int) -> int:
	var lv := clamp_level(level)
	return maxi(1, base + int(floor(float(base) * config().stat_growth * float(lv - 1))))


static func max_hp_at(monster: MonsterData, level: int) -> int:
	return stat_at(monster.base_hp, level) if monster != null else 0


# ---------------------------------------------------------------- XP

## XP para sair do nivel (0 no nivel maximo).
static func xp_to_next(level: int) -> int:
	if level >= max_level():
		return 0
	return config().xp_base + config().xp_per_level * maxi(1, level)


## XP ganha ao vencer um Lumon do nivel informado.
static func xp_reward(enemy_level: int) -> int:
	return config().reward_base + config().reward_per_level * clamp_level(enemy_level)


# ---------------------------------------------------------------- elementos

## Multiplicador de um ataque do elemento `attack_element` contra os elementos
## do alvo (1.0 neutro, 2.0 vantagem, 0.5 desvantagem). Nos duplos, uma
## vantagem anula uma desvantagem e duas iguais se multiplicam.
static func effectiveness(attack_element: MonsterData.Element, target_elements: Array) -> float:
	var balance := 0
	for target: MonsterData.Element in target_elements:
		if target in BEATS.get(attack_element, []):
			balance += 1
		elif attack_element in BEATS.get(target, []):
			balance -= 1
	return pow(config().super_effective if balance > 0 else config().not_effective, absi(balance))


## Reforco da vantagem pelo nivel: quem tem vantagem e esta' acima do alvo bate
## mais forte (1.0 sem vantagem ou sem nivel a mais).
static func level_edge(multiplier: float, attacker_level: int, defender_level: int) -> float:
	if multiplier <= 1.0:
		return 1.0
	var gap := clampi(attacker_level - defender_level, 0, config().advantage_level_cap)
	return 1.0 + config().advantage_per_level * float(gap)


## Texto da batalha para o multiplicador ("" quando neutro).
static func effectiveness_text(multiplier: float) -> String:
	if multiplier > 1.0:
		return "É super eficaz!"
	if multiplier < 1.0:
		return "Não é muito eficaz..."
	return ""


## Multiplicador de ataque/defesa do estagio (-2..+2).
static func stage_multiplier(stage: int) -> float:
	var table := config().stage_multipliers
	var index := clampi(stage + 2, 0, table.size() - 1)
	return table[index] if table.size() > 0 else 1.0


# ---------------------------------------------------------------- ataques

## Ataques que o Lumon tem ao chegar no nivel (aprendendo em ordem e soltando
## o mais fraco quando passa do limite).
static func moves_at(monster: MonsterData, level: int) -> Array[StringName]:
	var moves: Array[StringName] = []
	for entry: Array in MoveCatalog.learnset(monster):
		if int(entry[0]) > level:
			break
		learn(moves, entry[1])
	return moves


## Todos os ataques que o Lumon sabe no nivel, na ordem da ficha: primeiro os
## que vao para a batalha (os mesmos de moves_at), depois a reserva, em ordem
## de nivel.
static func known_moves_at(monster: MonsterData, level: int) -> Array[StringName]:
	var known := moves_at(monster, level)
	for entry: Array in MoveCatalog.learnset(monster):
		if int(entry[0]) > level:
			break
		var move_id: StringName = entry[1]
		if not known.has(move_id) and MoveCatalog.has_move(move_id):
			known.append(move_id)
	return known


## Aprende um ataque na lista da ficha (nenhum ataque e' esquecido; os
## max_moves primeiros sao os da batalha). Com vaga na batalha ele entra nela;
## sem vaga, toma o lugar do mais fraco da batalha se nao for mais fraco que
## ele (mesma regra de learn) e o que saiu vai para o 1o lugar da reserva; se
## for mais fraco, fica no fim da reserva. Devolve o ataque que saiu da batalha
## (&"" se nenhum).
static func learn_known(known: Array[StringName], move_id: StringName) -> StringName:
	if known.has(move_id) or not MoveCatalog.has_move(move_id):
		return &""
	var slots := config().max_moves
	if known.size() < slots:
		known.append(move_id)
		return &""
	var weakest := 0
	for i in range(1, slots):
		if MoveCatalog.move_rank(known[i]) < MoveCatalog.move_rank(known[weakest]):
			weakest = i
	if MoveCatalog.move_rank(move_id) < MoveCatalog.move_rank(known[weakest]):
		known.append(move_id)
		return &""
	var benched := known[weakest]
	known[weakest] = move_id
	known.insert(slots, benched)
	return benched


## Ataques novos ao passar de `from_level` para `to_level` (exclusivo/inclusivo).
static func moves_learned_between(monster: MonsterData, from_level: int, to_level: int) -> Array[StringName]:
	var learned: Array[StringName] = []
	for entry: Array in MoveCatalog.learnset(monster):
		var lv := int(entry[0])
		if lv > from_level and lv <= to_level:
			learned.append(entry[1])
	return learned


## Coloca o ataque na lista; se passar do limite, tira o de menor rank (o mais
## antigo no empate). Devolve o ataque que saiu (&"" se nenhum).
static func learn(moves: Array[StringName], move_id: StringName) -> StringName:
	if moves.has(move_id) or not MoveCatalog.has_move(move_id):
		return &""
	moves.append(move_id)
	if moves.size() <= config().max_moves:
		return &""
	var weakest := 0
	for i in range(1, moves.size()):
		if MoveCatalog.move_rank(moves[i]) < MoveCatalog.move_rank(moves[weakest]):
			weakest = i
	var dropped := moves[weakest]
	moves.remove_at(weakest)
	return dropped


# ---------------------------------------------------------------- selvagens

## Faixa de nivel dos selvagens: a da regiao ou, sem uma, a da floresta.
static func wild_levels(region: StringName, night: bool) -> Vector2i:
	return config().region_levels.get(region, config().wild_night_levels if night else config().wild_day_levels)


## Nivel de um Lumon selvagem da regiao, de dia ou de noite.
static func roll_wild_level(rng: RandomNumberGenerator, night: bool, region: StringName = &"") -> int:
	var span := wild_levels(region, night)
	return clamp_level(rng.randi_range(mini(span.x, span.y), maxi(span.x, span.y)))
