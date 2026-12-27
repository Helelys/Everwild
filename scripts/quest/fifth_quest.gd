class_name FifthQuest
extends RefCounted
## Missao "O Quinto Guardiao" (2026-12-27): so' regras e textos, sem nos. Vem
## depois de O Coracao do Vale (MainQuest), sem prazo:
##   CALL     o Anselmo chama na praia;
##   GRAVE    a lapide da Aurora no cemiterio, com metade de uma pagina;
##   LAMPS    acender os tres lampioes, cada um guardado por um Lumon;
##   OFFER    um prato e uma colheita de ouro na porta da cripta;
##   GUARDIAN o Umbrax da cripta;
##   FAREWELL a despedida, de volta na lapide;
##   DONE     a Lamparina da Aurora e' do jogador.
##
## O progresso fica junto do da missao principal (GameState.get_main_quest,
## chave "fifth") e vai para o jogo salvo. O mapa e' com FifthQuestYard, a cena
## com FifthCutscene, os dados com FifthQuestConfig.

enum Step { CALL, GRAVE, LAMPS, OFFER, GUARDIAN, FAREWELL, DONE }

const KEY := "fifth"
const TITLE := "O Quinto Guardião"
const GRAVE_NAME := "Lápide da Aurora"
const PAGE_TITLE := "Página rasgada"
const LANTERN_NAME := "Lamparina da Aurora"

const LINES_CALL := [
	"Você. Chega aqui. Fala baixo.",
	"Trinta anos atrás eu pus uma pedra no cemitério, com o nome da Aurora. Sem nada embaixo. Só para ter onde brigar com ela.",
	"Desde que a árvore acordou, os três lampiões velhos de lá apagaram. E tem coisa uivando dentro da cripta.",
	"Eu fui até o portão. Só até o portão. Hmpf.",
	"Vai ver a pedra dela por mim, {nome}. Fica no lado leste, perto de um lampião.",
]
const LINES_WAIT := ["E então? ...Não me conta ainda. Termina primeiro, depois me conta."]
const LINES_AFTER := [
	"A pedra dela está limpa. Alguém deixou flor. Não fui eu. Hmpf.",
	"...Tá bom. Fui eu.",
]
const LINES_GRAVE := [
	"\"Aurora. Cuidou da terra. Volto já.\"",
	"(Atrás da pedra há meia página, dobrada bem pequena.)",
]
const LINES_GRAVE_AFTER := ["Os três lampiões da vigília... estão apagados. Talvez a porta da cripta escute se eles voltarem a arder."]
const LINES_GRAVE_WAIT := ["\"Aurora. Cuidou da terra. Volto já.\""]
const LINES_GRAVE_DONE := ["As flores da lua se abriram. Boa noite, Aurora."]

const NOTICE_START := "Nova missão: O Quinto Guardião."
const NOTICE_LAMP := "O lampião voltou a arder! Faltam %d."
const NOTICE_LAMP_LAST := "Os três lampiões ardem. Algo se moveu na porta da cripta."
const NOTICE_LAMP_LIT := "A chama fria não queima. Ela só ilumina."
const NOTICE_LAMP_COLD := "Um lampião velho, frio como a pedra. O pavio ainda está inteiro."
const NOTICE_OPEN := "A porta da cripta se abriu!"
const NOTICE_SLEEPS := "A pedra está morna. Quem dormia aqui está em paz."
const NOTICE_DONE := "Você ganhou a Lamparina da Aurora! Ela acende sozinha à noite."
const SUMMON := "A tampa se arrasta... o QUINTO GUARDIÃO desperta!"
const LANTERN_TEXT := "Acende sozinha à noite, ilumina à sua volta e empurra a névoa do cemitério para longe."


# ------------------------------------------------------------------- etapa

## Comeca quando O Coracao do Vale termina.
static func is_open() -> bool:
	return MainQuest.is_done()


static func step() -> Step:
	return int(_data().get("step", Step.CALL)) as Step


## Aberta e nesta etapa?
static func at_step(which: Step) -> bool:
	return is_open() and step() == which


static func is_done() -> bool:
	return at_step(Step.DONE)


static func has_lantern() -> bool:
	return is_done()


static func advance() -> void:
	if not is_open() or step() == Step.DONE:
		return
	var data := _data()
	data["step"] = step() + 1
	_store(data)


static func _data() -> Dictionary:
	return GameState.get_main_quest().get(KEY, {})


static func _store(data: Dictionary) -> void:
	var all := GameState.get_main_quest()
	all[KEY] = data
	GameState.set_main_quest(all)


## Objetivo na placa da tela ("" = nada a fazer).
static func quest_text() -> String:
	if not is_open():
		return ""
	match step():
		Step.CALL:
			return "O Anselmo mandou chamar você. Ele está na praia."
		Step.GRAVE:
			return "Ache a lápide da Aurora no cemitério, no lado leste."
		Step.LAMPS:
			return "Acenda os lampiões da vigília no cemitério (%d de %d)." % [lit_count(), lamp_count()]
		Step.OFFER:
			return "Deixe a oferenda na porta da cripta. (J: diário)"
		Step.GUARDIAN:
			return "Desça à cripta e enfrente o Quinto Guardião."
		Step.FAREWELL:
			return "Volte à lápide da Aurora."
	return ""


## Falas do Anselmo nesta altura da missao ([] = as de sempre).
static func fisher_lines() -> Array:
	if not is_open():
		return []
	return LINES_CALL if step() == Step.CALL else LINES_AFTER if step() == Step.DONE else LINES_WAIT


# ----------------------------------------------------------------- lampioes

static func lamp_count() -> int:
	return FifthQuestConfig.shared().lamps.size()


static func is_lit(index: int) -> bool:
	if not is_open():
		return false
	# O jogo salvo devolve os numeros como decimais.
	return step() > Step.LAMPS or (_data().get("lamps", []) as Array).any(func(lit: Variant) -> bool: return int(lit) == index)


static func lit_count() -> int:
	return range(lamp_count()).filter(is_lit).size()


## Primeiro lampiao ainda apagado (-1 = todos acesos).
static func next_lamp() -> int:
	for index in lamp_count():
		if not is_lit(index):
			return index
	return -1


## O Lumon do lampiao foi vencido. No ultimo, passa para a oferenda.
static func light_lamp(index: int) -> bool:
	if index < 0 or not at_step(Step.LAMPS) or is_lit(index):
		return false
	var data := _data()
	data["lamps"] = (data.get("lamps", []) as Array) + [index]
	_store(data)
	if next_lamp() < 0:
		advance()
	return true


# ----------------------------------------------------------------- oferenda
# Mesmos nomes de MainQuest: o diario usa um ou outro (diary_panel.gd).

static func needs() -> Array:
	return FifthQuestConfig.shared().needs


static func delivered(index: int) -> int:
	return int(needs()[index]["amount"]) if step() > Step.OFFER else QuestOffering.delivered(needs(), _given(), index)


static func remaining(index: int) -> int:
	return int(needs()[index]["amount"]) - delivered(index)


static func next_amount(index: int, inventory: Inventory) -> int:
	return QuestOffering.next_amount(needs(), _given(), index, inventory)


static func blocker(index: int, inventory: Inventory) -> String:
	return QuestOffering.blocker(needs(), _given(), index, inventory) if at_step(Step.OFFER) else "A porta não está recebendo oferendas."


## Entrega um tanto do pedido. Devolve {performed, message, finished}.
static func deliver(index: int, inventory: Inventory) -> Dictionary:
	var reason := blocker(index, inventory)
	if not reason.is_empty():
		return {"performed": false, "message": reason, "finished": false}
	var data := _data()
	var given := _given()
	var result := QuestOffering.give(needs(), given, index, inventory)
	data["given"] = given
	_store(data)
	if result["finished"]:
		advance()
	return {"performed": true, "message": "Oferenda completa!" if result["finished"] else "Entregue: %s." % result["what"],
		"finished": result["finished"]}


static func _given() -> Array:
	return _data().get("given", [])


# ------------------------------------------------------------------- diario

## Pagina da missao: metade na lapide, inteira depois da despedida ({} = nada ainda).
static func page() -> Dictionary:
	if not is_open() or step() <= Step.GRAVE:
		return {}
	var config := FifthQuestConfig.shared()
	return {"title": PAGE_TITLE, "text": config.page_torn + "\n\n" + (config.page_rest if is_done() else "(O resto foi rasgado.)")}


static func boss() -> Dictionary:
	return FifthQuestConfig.shared().boss
