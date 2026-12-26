class_name MainQuest
extends RefCounted
## Missao principal, "O Coracao do Vale" (2026-12-23): so' regras, sem nos.
##
## Prologo: a arvore de pedra do sitio (TREE), a 1a pagina do diario na cabana
## (DIARY) e a conversa com a Iara (TELL). Depois, quatro capitulos iguais:
## a oferenda na arvore (OFFER), a pagina perdida (PAGE), o Guardiao (GUARDIAN)
## e a volta a' arvore (RETURN). No fim do 4o, DONE.
##
## O progresso fica em GameState (get_main_quest) e vai para o jogo salvo; o
## mapa (MainQuestYard), o diario (diary_panel.gd) e main.gd so' mostram.

enum Step { TREE, DIARY, TELL, OFFER, PAGE, GUARDIAN, RETURN, DONE }

const GRASS: StringName = &"grass"
const WATER: StringName = &"water"
const STONE: StringName = &"stone"
const FIRE: StringName = &"fire"

const TREE_NAME := "Árvore de pedra"
const DIARY_NAME := "Diário de Aurora"
const VOICE_NAME := "Voz da árvore"
const IARA_NAME := "Professora Iara"

const LINES_TREE := [
	"Uma árvore inteira de pedra... no meio do meu sítio?",
	"(Você encosta a mão no tronco.)",
	"Tum... ... ... Tum.",
	"Isso foi... um coração batendo?!",
	"Quem morava aqui antes devia saber de alguma coisa. Vou procurar na cabana.",
]
const LINES_TREE_WAIT_DIARY := ["Bem devagar, lá no fundo: tum... ... tum. Talvez haja alguma pista na cabana."]
const LINES_TREE_WAIT_IARA := ["A árvore continua quieta. A Professora Iara estuda o vale: ela precisa ver esta página."]
const LINES_IARA := [
	"Esta letra... é da Aurora! Ela cuidava do seu sítio. Sumiu há trinta anos, numa noite de tempestade.",
	"Ela jurava que o vale tem um coração, e que quatro Lumons antigos o mantêm batendo: os Guardiões.",
	"Um da floresta, um do mar, um da montanha e um do fogo. Um por um, eles adormeceram.",
	"Eu meço a terra todo ano, {nome}. Ela está enfraquecendo. Se nada mudar, um dia não nasce mais nada aqui.",
	"O diário dela tinha mais páginas. Se a árvore falou com você, leve a ela o que a sua terra dá. Acho que ela vai mostrar o caminho.",
]
const LINES_TREE_WAIT_PAGE := ["Tum... A árvore puxa o vento para longe. Falta achar a página perdida deste capítulo."]
const LINES_TREE_WAIT_GUARDIAN := ["Tum, tum... O galho espera pelo Guardião."]
const LINES_TREE_DONE := ["Tum-tum. Tum-tum.", "O vento passa nas folhas. Oi, Aurora."]
const PAGE_CHUNK := 150
const NOTICE_PAGE := "Página nova no diário. Aperte J para reler."
const NOTICE_FINISHED := "O Coração do Vale voltou a bater!"
const NOTICE_RUBY_HELD := "Baú de almas ocupado: a árvore guarda o rubi de %s para você."
const NOTICE_RUBY_GIVEN := "A árvore devolveu o rubi de %s!"
const ALTAR_SLEEPS := "O altar está frio. Quem dorme aqui ainda não ouve você."
const ALTAR_DONE := "O altar está morno. O Guardião está acordado e em paz."


# ------------------------------------------------------------------- etapa

static func step() -> Step:
	return int(GameState.get_main_quest().get("step", Step.TREE)) as Step


## Capitulo atual (0 a 3).
static func chapter() -> int:
	return int(GameState.get_main_quest().get("chapter", 0))


static func chapter_data(index: int = -1) -> Dictionary:
	return MainQuestConfig.shared().chapters[chapter() if index < 0 else index]


## Dados da batalha do Guardiao (o do mar e' o chefe do Anselmo).
static func boss(index: int = -1) -> Dictionary:
	var data: Dictionary = chapter_data(index)["boss"]
	return ThalassorQuest.BOSS if data["id"] == ThalassorQuest.BOSS["id"] else data


static func is_done() -> bool:
	return step() == Step.DONE


static func in_chapters() -> bool:
	return step() >= Step.OFFER


## Quantos Guardioes ja' voltaram a' arvore.
static func awakened_count() -> int:
	return MainQuestConfig.shared().chapters.size() if is_done() else chapter()


## True se o Guardiao `id` ja' voltou (a recompensa dele vale na fazenda).
static func is_awake(id: StringName) -> bool:
	for index in awakened_count():
		if MainQuestConfig.shared().chapters[index]["id"] == id:
			return true
	return false


## Passa para a etapa seguinte (depois de RETURN, o proximo capitulo ou o fim).
static func advance() -> void:
	var data := GameState.get_main_quest()
	var now := step()
	if now == Step.DONE:
		return
	if now != Step.RETURN:
		data["step"] = now + 1
	else:
		data["given"] = []
		if chapter() + 1 < MainQuestConfig.shared().chapters.size():
			data["chapter"] = chapter() + 1
			data["step"] = Step.OFFER
		else:
			data["step"] = Step.DONE
	GameState.set_main_quest(data)


## O Thalassor pode ter sido vencido antes do capitulo do mar chegar nele.
## Devolve true se a etapa mudou.
static func settle() -> bool:
	if step() != Step.GUARDIAN or chapter_data()["id"] != WATER or GameState.get_thalassor_stage() != ThalassorQuest.Stage.DONE:
		return false
	advance()
	return true


## Objetivo na placa da tela.
static func quest_text() -> String:
	match step():
		Step.TREE:
			return "Examine a árvore de pedra, perto da sua cabana."
		Step.DIARY:
			return "Procure na cabana uma pista da antiga dona do sítio."
		Step.TELL:
			return "Mostre a página do diário à Professora Iara."
		Step.OFFER:
			return "Leve a oferenda até a árvore de pedra. (J: diário)"
		Step.PAGE:
			return chapter_data()["page_hint"]
		Step.GUARDIAN:
			if chapter_data()["id"] == WATER:
				var fisher := ThalassorQuest.quest_text(GameState.get_thalassor_stage())
				if not fisher.is_empty():
					return fisher
			return chapter_data()["guardian_hint"]
		Step.RETURN:
			return "O Guardião acordou! Volte à árvore de pedra."
	return ""


# ----------------------------------------------------------------- oferenda

static func needs(index: int = -1) -> Array:
	return chapter_data(index)["needs"]


static func delivered(index: int) -> int:
	if step() > Step.OFFER:
		return int(needs()[index]["amount"])
	var given: Array = GameState.get_main_quest().get("given", [])
	return mini(int(given[index]), int(needs()[index]["amount"])) if index < given.size() else 0


static func remaining(index: int) -> int:
	return int(needs()[index]["amount"]) - delivered(index)


static func next_amount(index: int, inventory: Inventory) -> int:
	var need: Dictionary = needs()[index]
	return mini(mini(int(need["step"]), remaining(index)), VillageProjects.owned(need, inventory, null))


## Motivo para nao entregar agora ("" = pode).
static func blocker(index: int, inventory: Inventory) -> String:
	if step() != Step.OFFER:
		return "A árvore não está recebendo oferendas."
	if remaining(index) <= 0:
		return "Já está completo."
	if next_amount(index, inventory) <= 0:
		return "Você não tem o que entregar."
	return ""


## Entrega um tanto do pedido. Devolve {performed, message, finished}.
static func deliver(index: int, inventory: Inventory) -> Dictionary:
	var reason := blocker(index, inventory)
	if not reason.is_empty():
		return {"performed": false, "message": reason, "finished": false}
	var taken := VillageProjects.take(needs()[index], next_amount(index, inventory), inventory, null)
	var data := GameState.get_main_quest()
	var given: Array = data.get("given", [])
	while given.size() < needs().size():
		given.append(0)
	given[index] = int(given[index]) + int(taken["amount"])
	data["given"] = given
	GameState.set_main_quest(data)
	for other in needs().size():
		if remaining(other) > 0:
			return {"performed": true, "message": "Entregue: %s." % taken["what"], "finished": false}
	advance()
	return {"performed": true, "message": "Oferenda completa!", "finished": true}


# ------------------------------------------------------------------- diario

## Paginas ja' achadas: [{"title", "text"}], na ordem.
static func pages() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var config := MainQuestConfig.shared()
	if step() >= Step.TELL:
		out.append({"title": "Primeira página", "text": config.first_page})
	for index in config.chapters.size():
		if index < awakened_count() or (index == chapter() and step() >= Step.GUARDIAN):
			out.append({"title": config.chapters[index]["name"], "text": config.chapters[index]["page"]})
	if is_done():
		out.append({"title": "Última página", "text": config.last_page})
	return out


## Texto de uma pagina em falas curtas para a caixa de dialogo.
static func page_lines(text: String) -> PackedStringArray:
	var out := PackedStringArray()
	for block in text.split("\n\n", false):
		var line := ""
		for part in block.replace(". ", ".|").replace("? ", "?|").replace(": ", ":|").split("|"):
			if not line.is_empty() and line.length() + part.length() > PAGE_CHUNK:
				out.append(line)
				line = ""
			line += ("" if line.is_empty() else " ") + part
		out.append(line)
	return out


# ------------------------------------------------------------------- rubis

## Guarda o rubi de um Guardiao que nao coube no bau de almas.
static func hold_ruby(id: StringName) -> void:
	var data := GameState.get_main_quest()
	var held: Array = data.get("rubies", [])
	if not String(id) in held:
		held.append(String(id))
	data["rubies"] = held
	GameState.set_main_quest(data)


## Entrega os rubis guardados que ja' cabem. Devolve de quem eram.
static func claim_rubies() -> Array[StringName]:
	var data := GameState.get_main_quest()
	var out: Array[StringName] = []
	var left: Array = []
	for id: String in data.get("rubies", []):
		var bag := GameState.get_soul_inventory()
		if not bag.has_soul(StringName(id)) and not bag.is_full() and bag.add_soul(StringName(id)):
			out.append(StringName(id))
		else:
			left.append(id)
	if not out.is_empty():
		data["rubies"] = left
		GameState.set_main_quest(data)
	return out
