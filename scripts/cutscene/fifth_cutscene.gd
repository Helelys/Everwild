class_name FifthCutscene
extends RefCounted
## Despedida da missao "O Quinto Guardiao" (2026-12-27), na lapide da Aurora, em
## passos do CutscenePlayer. Ela vai embora com o Umbrax e nao volta.

const UMBRAX: StringName = &"umbrax"
const UMBRAX_FRAMES := "res://art/umbrax/umbrax_frames.tres"
const LANTERN_ART := "res://art/farm/cemetery/aurora_lamp_small.png"

const GRAVE := FifthQuestYard.GRAVE_AT
const PLAYER_AT := GRAVE + Vector2(-20, 24)
const AURORA_AT := GRAVE + Vector2(26, 14)
const UMBRAX_AT := GRAVE + Vector2(66, 26)
const ANSELMO_FROM := GRAVE + Vector2(-130, 34)
const ANSELMO_AT := GRAVE + Vector2(-44, 34)


## `appear` e `vanish`: a Aurora surge e some; `leave`: o Umbrax some com ela.
static func farewell(appear: Callable, vanish: Callable, leave: Callable) -> Array:
	return [
		{"do": "fade", "alpha": 1.0},
		{"do": "move", "who": &"player", "to": PLAYER_AT, "time": 0.05},
		{"do": "face", "dir": Vector2.RIGHT},
		{"do": "spawn", "id": HeartCutscene.AURORA, "frames": HeartCutscene.AURORA_FRAMES, "at": AURORA_AT, "facing": Vector2.LEFT},
		{"do": "hide", "who": HeartCutscene.AURORA},
		{"do": "spawn", "id": &"anselmo", "frames": HeartCutscene.ANSELMO_FRAMES, "at": ANSELMO_FROM, "facing": Vector2.RIGHT},
		{"do": "lumon", "id": UMBRAX, "frames": UMBRAX_FRAMES, "at": UMBRAX_AT},
		{"do": "fade", "alpha": 0.0},
		{"do": "say", "speaker": "{nome}", "lines": ["Ele veio atrás de mim. Está quieto. Parece... esperar alguém."]},
		{"do": "call", "fn": appear},
		{"do": "say", "speaker": "Aurora", "lines": [
			"Trinta anos na porta, com frio, porque eu disse \"volto já\". Desculpa, meu amigo.",
			"Quatro guardam o vale acordado. Ele guarda quem já dormiu. Só faltava eu.",
		]},
		{"do": "walk", "who": &"anselmo", "to": [ANSELMO_AT], "speed": 60.0},
		{"do": "face", "who": &"anselmo", "dir": Vector2.RIGHT},
		{"do": "say", "speaker": ThalassorQuest.FISHER_NAME, "lines": [
			"Passei do portão. Hmpf.",
			"Fica, Aurora. Só mais um pouco.",
		]},
		{"do": "say", "speaker": "Aurora", "lines": [
			"O pouco já foi trinta anos, seu teimoso. E eu ouvi cada briga sua com esta pedra.",
			"Rema devagar. Não tenha pressa de me encontrar.",
		]},
		{"do": "say", "speaker": ThalassorQuest.FISHER_NAME, "lines": ["...Boa noite, Aurora."]},
		{"do": "prop", "id": &"lantern", "texture": LANTERN_ART, "at": GRAVE + Vector2(4, 24), "fine": true},
		{"do": "say", "speaker": "Aurora", "lines": [
			"{nome}, fica com a minha lamparina. Eu a acendia para achar o caminho de casa.",
			"Eu já achei. Agora ela é sua.",
		]},
		{"do": "face", "who": HeartCutscene.AURORA, "dir": Vector2.RIGHT},
		{"do": "call", "fn": leave},
		{"do": "call", "fn": vanish},
		{"do": "wait", "time": 1.4},
		{"do": "say", "speaker": ThalassorQuest.FISHER_NAME, "lines": ["Entrou areia no meu olho. ...No cemitério. Hmpf. Vamos para casa."]},
		{"do": "fade", "alpha": 1.0},
		{"do": "card", "text": "A Aurora não voltou mais. Não precisava.", "time": 3.0},
		{"do": "card", "text": "E os três lampiões nunca mais se apagaram.", "time": 3.0},
	]
