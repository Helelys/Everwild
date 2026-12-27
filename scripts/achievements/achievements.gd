class_name Achievements
extends RefCounted
## Conquistas (2026-12-20): catalogo + registro do que ja' foi desbloqueado.
##
## Estado estatico, como GameState: qualquer sistema chama
## Achievements.unlock(&"id") no momento em que a acao acontece; a primeira
## vez devolve true e avisa os ouvintes (main.gd mostra o aviso na HUD). As
## conquistas nao tem progresso parcial: cada uma e' um marco unico.
## Sem salvamento ainda: o registro dura a sessao (reset() numa partida nova).

## Ordem em que aparecem na aba de conquistas.
const ORDER: Array[StringName] = [
	&"first_lumon", &"first_totem", &"totem_keeper", &"first_harvest", &"first_sale",
	&"first_purchase", &"first_victory", &"night_victory", &"first_soul", &"full_chest",
	&"level_5", &"first_flee", &"first_potion", &"hospital_heal", &"first_sleep",
	&"first_guardian", &"valley_heart", &"fifth_guardian",
]

## Titulo e descricao de cada conquista.
const CATALOG := {
	&"first_lumon": {"title": "Parceiro de Jornada", "description": "Receba seu primeiro Lumon da Professora Iara."},
	&"first_totem": {"title": "Raízes Firmes", "description": "Finque seu primeiro totem de plantação."},
	&"totem_keeper": {"title": "Guardião da Roca", "description": "Coloque o rubi de um Lumon em um totem."},
	&"first_harvest": {"title": "Primeira Colheita", "description": "Colha sua primeira cenoura."},
	&"first_sale": {"title": "Primeira Venda", "description": "Venda algo na caixa de venda da fazenda."},
	&"first_purchase": {"title": "Freguês da Vila", "description": "Compre algo na Venda do Lauro."},
	&"first_victory": {"title": "Primeira Vitória", "description": "Venca sua primeira batalha."},
	&"night_victory": {"title": "Cria da Noite", "description": "Venca uma batalha depois das 20:00."},
	&"first_soul": {"title": "Caçador de Rubis", "description": "Ganhe o rubi de um Lumon selvagem."},
	&"full_chest": {"title": "Baú Cheio", "description": "Junte 5 rubis de Lumons ao mesmo tempo."},
	&"level_5": {"title": "Crescendo Juntos", "description": "Leve seu Lumon ao nível 5."},
	&"first_flee": {"title": "Fuga Estratégica", "description": "Fuja de uma batalha."},
	&"first_potion": {"title": "Primeiros Socorros", "description": "Use uma poção no seu Lumon."},
	&"hospital_heal": {"title": "Em Boas Mãos", "description": "Cure seu Lumon no hospital da vila."},
	&"first_sleep": {"title": "Bons Sonhos", "description": "Durma na sua cama e comece um novo dia."},
	&"first_guardian": {"title": "O Primeiro Galho", "description": "Traga um Guardião de volta à árvore de pedra."},
	&"valley_heart": {"title": "O Coração do Vale", "description": "Acorde os quatro Guardiões."},
	&"fifth_guardian": {"title": "Boa Noite, Aurora", "description": "Leve o Quinto Guardião até quem ele esperava."},
}

static var _unlocked: Dictionary = {}
static var _listeners: Array[Callable] = []


## Desbloqueia `id`. True so' na primeira vez (id desconhecido: false).
static func unlock(id: StringName) -> bool:
	if not CATALOG.has(id) or _unlocked.has(id):
		return false
	_unlocked[id] = true
	for listener: Callable in _listeners.duplicate():
		if listener.is_valid():
			listener.call(id)
		else:
			_listeners.erase(listener)
	return true


static func is_unlocked(id: StringName) -> bool:
	return _unlocked.has(id)


static func unlocked_count() -> int:
	return _unlocked.size()


static func total() -> int:
	return ORDER.size()


static func title(id: StringName) -> String:
	return String((CATALOG.get(id, {}) as Dictionary).get("title", ""))


static func description(id: StringName) -> String:
	return String((CATALOG.get(id, {}) as Dictionary).get("description", ""))


## Ouvinte chamado com o id de cada conquista nova (ex.: aviso da HUD).
static func add_listener(listener: Callable) -> void:
	if not _listeners.has(listener):
		_listeners.append(listener)


static func remove_listener(listener: Callable) -> void:
	_listeners.erase(listener)


## Partida nova (e testes): zera o que foi desbloqueado.
static func reset() -> void:
	_unlocked.clear()


## Conquistas desbloqueadas, para o jogo salvo.
static func to_save() -> Array:
	var out: Array = []
	for id: StringName in _unlocked:
		out.append(String(id))
	return out


## Restaura sem avisar os ouvintes (nao e' conquista nova).
static func load_save(ids: Array) -> void:
	_unlocked.clear()
	for id: Variant in ids:
		_unlocked[StringName(str(id))] = true
