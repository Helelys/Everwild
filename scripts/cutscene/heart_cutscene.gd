class_name HeartCutscene
extends RefCounted
## Cenas da missao principal na arvore do sitio (2026-12-23), em passos do
## CutscenePlayer: o galho que floresce quando um Guardiao volta e o final com
## a Aurora.

const AURORA_FRAMES := "res://art/heart/aurora_frames.tres"
const LAURO_FRAMES := "res://assets/characters/npc/lauro_frames.tres"
const IARA_FRAMES := "res://assets/characters/npc/iara_frames.tres"
const ANSELMO_FRAMES := "res://art/beach/anselmo_frames.tres"

const AURORA: StringName = &"aurora"
const TREE := MainQuestYard.TREE_AT
const PLAYER_AT := TREE + Vector2(8, 30)
const AURORA_AT := TREE + Vector2(-24, 16)
const TRUNK_AT := TREE + Vector2(-4, 4)


## Um galho floresce. `bloom` troca o desenho e avanca a missao.
static func awaken(data: Dictionary, bloom: Callable) -> Array:
	var lines: Array = data["awaken"]
	return [
		{"do": "walk", "to": PLAYER_AT, "speed": 60.0},
		{"do": "face", "dir": Vector2.UP},
		{"do": "wait", "time": 0.4},
		{"do": "say", "speaker": MainQuest.VOICE_NAME, "lines": lines.slice(0, 1)},
		{"do": "call", "fn": bloom},
		{"do": "wait", "time": 1.0},
		{"do": "say", "speaker": MainQuest.VOICE_NAME, "lines": lines.slice(1)},
	]


## O ultimo Guardiao voltou: a Aurora aparece, se despede e a vila comemora.
static func finale(bloom: Callable, appear: Callable, vanish: Callable) -> Array:
	return [
		{"do": "fade", "alpha": 1.0},
		{"do": "region", "id": RegionCatalog.FARM_ID, "spawn": &"default", "facing": Vector2.UP},
		{"do": "move", "who": &"player", "to": PLAYER_AT, "time": 0.05},
		{"do": "spawn", "id": AURORA, "frames": AURORA_FRAMES, "at": AURORA_AT, "facing": Vector2.DOWN},
		{"do": "hide", "who": AURORA},
		{"do": "spawn", "id": &"iara", "frames": IARA_FRAMES, "at": Vector2(540, 412), "facing": Vector2.LEFT},
		{"do": "spawn", "id": &"anselmo", "frames": ANSELMO_FRAMES, "at": Vector2(564, 412), "facing": Vector2.LEFT},
		{"do": "spawn", "id": &"lauro", "frames": LAURO_FRAMES, "at": Vector2(588, 412), "facing": Vector2.LEFT},
		{"do": "fade", "alpha": 0.0},
		{"do": "say", "speaker": MainQuest.VOICE_NAME, "lines": ["Tum-tum. Tum-tum. Tum-tum.", "Estão todos em casa."]},
		{"do": "call", "fn": appear},
		{"do": "face", "dir": Vector2.LEFT},
		{"do": "say", "speaker": "{nome}", "lines": ["Você é... a Aurora?!"]},
		{"do": "say", "speaker": "Aurora", "lines": [
			"Trinta anos ouvindo o vale por dentro. É bom ver ele com os olhos de novo.",
			"Eu não fugi, {nome}. A árvore precisava de um coração até os Guardiões acordarem. Emprestei o meu.",
		]},
		{"do": "walk", "who": &"anselmo", "to": [Vector2(400, 412), TREE + Vector2(34, 40)], "speed": 70.0},
		{"do": "face", "who": &"anselmo", "dir": Vector2.LEFT},
		{"do": "face", "who": AURORA, "dir": Vector2.RIGHT},
		{"do": "say", "speaker": ThalassorQuest.FISHER_NAME, "lines": ["Aurora... Eu voltei para procurar você. Voltei todas as noites."]},
		{"do": "say", "speaker": "Aurora", "lines": [
			"Eu sei, seu teimoso. Eu ouvia os seus remos daqui.",
			"Você chegou à areia. Era só isso que eu queria.",
		]},
		{"do": "walk", "who": &"iara", "to": [Vector2(420, 412), TREE + Vector2(58, 48)], "speed": 80.0},
		{"do": "face", "who": &"iara", "dir": Vector2.LEFT},
		{"do": "walk", "who": &"lauro", "to": [Vector2(440, 412), TREE + Vector2(80, 44)], "speed": 80.0},
		{"do": "face", "who": &"lauro", "dir": Vector2.LEFT},
		{"do": "say", "speaker": MainQuest.IARA_NAME, "lines": ["As medições... a terra inteira está viva! Você conseguiu, {nome}!"]},
		{"do": "say", "speaker": "Aurora", "lines": [
			"Agora o vale bate sozinho. Já posso descansar.",
			"Cuide da {fazenda}. Quando ventar nas folhas, sou eu dizendo oi.",
		]},
		{"do": "walk", "who": AURORA, "to": TRUNK_AT, "speed": 24.0},
		{"do": "call", "fn": vanish},
		{"do": "call", "fn": bloom},
		{"do": "face", "dir": Vector2.UP},
		{"do": "wait", "time": 1.4},
		{"do": "say", "speaker": "Seu Lauro", "lines": ["Isso pede festa! Hoje a venda é por minha conta. ...Só hoje, hein!"]},
		{"do": "fade", "alpha": 1.0},
		{"do": "card", "text": "Naquela noite, a vila inteira dançou debaixo da árvore.", "time": 3.0},
		{"do": "card", "text": "E, pela primeira vez em trinta anos, o vale sonhou.", "time": 3.0},
	]
