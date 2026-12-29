class_name SecondLumon
extends RefCounted
## O segundo Lumon (2026-12-28): depois das primeiras vitorias na floresta
## a Iara da' ao jogador um Lumon do elemento que vence a fraqueza do inicial.
## Com o inicial Normal, que quase nunca tem vantagem, o jogador escolhe.
##
## Numeros e Lumons em ProgressionConfig (gift_*); o andamento fica em
## GameState.second_lumon() ("vitorias" e "entregue") e vai para o jogo salvo.

const QUEST_TEXT := "A Professora Iara quer falar com você. Procure por ela na vila."
const LINE_START := "Que bom que você veio! Fiquei sabendo das vitórias de %s na floresta."
const LINE_WEAK := "Só que todo Lumon tem um ponto fraco: %s sofre contra os de %s. Por isso, é bom ter mais de um."
const LINE_GIFT := "Quero que %s vá com você. É de %s e leva vantagem contra %s."
const LINE_NORMAL := "Só que um Lumon Normal quase nunca leva vantagem. Por isso, é bom ter ao lado dele um de outro elemento."
const LINE_CHOOSE := "Cuidei destes três aqui. Qual deles vai com você?"
const LINE_FOREST := "Perto da porteira da floresta só andam Lumons Normais. Mais para o leste eles são de Grama, e mais fortes."


## Conta uma vitoria contra um selvagem da floresta. Devolve true na que faz a Iara chamar.
static func count_win() -> bool:
	var record := GameState.second_lumon()
	if record.get("entregue", false) or is_ready():
		return false
	record["vitorias"] = int(record.get("vitorias", 0)) + 1
	return is_ready()


## A Iara esta' esperando o jogador para entregar?
static func is_ready() -> bool:
	var record := GameState.second_lumon()
	return GameState.is_selection_confirmed() and not record.get("entregue", false) and not options().is_empty() \
		and int(record.get("vitorias", 0)) >= LumonProgression.config().gift_wins


## Lumons que o inicial da partida pode receber (mais de um = o jogador escolhe).
static func options() -> PackedStringArray:
	return LumonProgression.config().gift_options.get(GameState.get_starter_id(), PackedStringArray())


## Falas da entrega.
static func lines() -> PackedStringArray:
	var starter := MonsterCatalog.get_monster(GameState.get_starter_id())
	var out := PackedStringArray([LINE_START % starter.display_name])
	if options().size() > 1:
		out.append_array([LINE_NORMAL, LINE_FOREST, LINE_CHOOSE])
		return out
	var gift := MonsterCatalog.get_monster(StringName(options()[0]))
	out.append(LINE_WEAK % [starter.display_name, _weakness(starter)])
	out.append(LINE_FOREST)
	out.append(LINE_GIFT % [gift.display_name, gift.get_element_name(), _strengths(gift)])
	return out


## Botoes da escolha (vazio quando so' ha' um Lumon para receber).
static func choices() -> PackedStringArray:
	var out := PackedStringArray()
	if options().size() < 2:
		return out
	for id in options():
		var gift := MonsterCatalog.get_monster(StringName(id))
		out.append("%s (%s, vence %s)" % [gift.display_name, gift.get_element_name(), _strengths(gift)])
	return out


## Entrega o Lumon escolhido (-1 = o primeiro). Devolve o aviso ("" se nao era hora).
static func give(choice: int) -> String:
	if not is_ready():
		return ""
	var id := StringName(options()[clampi(choice, 0, options().size() - 1)])
	GameState.second_lumon()["entregue"] = true
	var gift := LumonInstance.create(id, LumonProgression.config().gift_level)
	var where := "entrou na sua equipe" if GameState.add_lumon(gift) else "foi para o computador (equipe cheia)"
	return "%s, nível %d, %s!" % [gift.get_display_name(), gift.level, where]


## Primeiro elemento que vence o Lumon.
static func _weakness(monster: MonsterData) -> String:
	for element: MonsterData.Element in LumonProgression.BEATS:
		if monster.element in LumonProgression.BEATS[element]:
			return MonsterData.element_name(element)
	return ""


static func _strengths(monster: MonsterData) -> String:
	return " e ".join(LumonProgression.BEATS[monster.element].map(MonsterData.element_name))
