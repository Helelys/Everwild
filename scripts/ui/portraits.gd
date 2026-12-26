class_name Portraits
extends RefCounted
## Retratos da caixa de dialogo (2026-12-26), pelo nome de quem fala. Quem nao
## esta' na tabela conversa sem retrato. Sao pinturas de 480x576
## (4x SIZE), feitas em art_src/portraits/painted: node <nome>.mjs <saida.png>.

## Tamanho na tela, em pixels da interface.
const SIZE := Vector2(120, 144)
const BY_SPEAKER: Dictionary[String, Texture2D] = {
	ThalassorQuest.FISHER_NAME: preload("res://art/portraits/anselmo.png"),
	MainQuest.IARA_NAME: preload("res://art/portraits/iara.png"),
	"Seu Lauro": preload("res://art/portraits/lauro.png"),
	"Mestre Bras": preload("res://art/portraits/bras.png"),
	"Enfermeira Clara": preload("res://art/portraits/clara.png"),
	"Lia": preload("res://art/portraits/lia.png"),
	"Moveleira Lena": preload("res://art/portraits/lena.png"),
	"Marceneira Dalva": preload("res://art/portraits/dalva.png"),
	"Dona Rosa": preload("res://art/portraits/rosa.png"),
	"Tito": preload("res://art/portraits/tito.png"),
	"Seu Joca": preload("res://art/portraits/joca.png"),
	"Taverneiro Nilo": preload("res://art/portraits/nilo.png"),
	"Fazendeiro Tião": preload("res://art/portraits/tiao.png"),
	"Mascate Zuri": preload("res://art/portraits/zuri.png"),
	"Aurora": preload("res://art/portraits/aurora.png"),
}


## Retrato de `speaker`, ou null.
static func of(speaker: String) -> Texture2D:
	return BY_SPEAKER.get(speaker)
