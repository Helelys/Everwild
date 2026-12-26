class_name ThalassorQuest
extends RefCounted
## Missao do pescador Anselmo (2026-12-22): so' regras e textos, sem nos.
##
## Etapas (GameState.get_thalassor_stage) e o dia marcado (get_thalassor_day):
##   NONE     ainda nao falou com ele;
##   STORY    1a conversa: a historia do Thalassor e de quando quase morreu;
##   YOUR_AGE 2a conversa: ele tinha a sua idade quando enfrentou o Thalassor;
##   ANNOYED  3a conversa: "me deixe em paz" (marca o dia);
##   SILENT   falou com ele num dia seguinte: so' reticencias (marca o dia);
##   LETTER   3 dias depois do silencio chega a carta "Venha me ver na praia";
##   BOAT     na praia, a cutscene dele consertando o barco: o barco fica livre
##            (usar pergunta se quer MESMO ir);
##   DONE     o Thalassor foi vencido (o rubi dele cai sempre).
## Quem conversa, entrega a carta, toca a cutscene e muda a etapa e' main.gd.

enum Stage { NONE, STORY, YOUR_AGE, ANNOYED, SILENT, LETTER, BOAT, DONE }

const FISHER_NAME := "Pescador Anselmo"
## Dias de silencio ate' a carta chegar.
const LETTER_DELAY_DAYS := 3

## Chefe da gruta: Thalassor no nivel 12, com mais vida e atributos, os golpes
## proprios (MoveCatalog, "golpes do chefe") e a furia na metade da vida.
const BOSS := {
	"id": &"thalassor",
	"level": 12,
	"hp_mult": 2.2,
	"stat_mult": 1.0,
	"def_mult": 0.65,
	"moves": [&"abyssal_tide", &"trident_lance", &"tide_roar", &"ocean_blessing"],
	"enrage_at": 0.5,
	"title": "CHEFE",
}

# ---------------------------------------------------------------- falas

const LINES_STORY := [
	"Hmpf. Tá espantando os peixes. Fala logo o que quer.",
	"...Lumon? Você tem cara de quem anda com Lumon.",
	"Já ouviu falar do Thalassor? O Lumon das marés. Raro como perola em concha vazia.",
	"Faz trinta anos que ninguém vê ele. Dizem que é lenda. Não é.",
	"Eu enfrentei ele. Na gruta da ilha, depois da névoa.",
	"Ele me puxou pro fundo. A água fechou em cima de mim, fria, escura...",
	"Quase morri. Acordei na areia, sem o meu Lumon e sem metade do barco.",
	"...Pronto, já contei. Agora some.",
]
const LINES_YOUR_AGE := [
	"Você de novo.",
	"Sabe... eu tinha a sua idade quando enfrentei o Thalassor.",
	"Achava que era invencível. Que o mar inteiro cabia na minha mão.",
	"O mar não cabe na mão de ninguém. Lembra disso.",
]
const LINES_LEAVE_ME := [
	"O que foi?! Você não cansa de me amolar?",
	"Eu já falei demais. Me deixe em paz.",
]
const LINES_STILL_ANNOYED := [
	"Hmpf. Já falei: me deixe em paz.",
]
## Fim da primeira conversa: a vara de pesca (2026-12-23).
const LINES_ROD := [
	"...Toma. Uma vara velha minha. Quem pesca fala menos.",
]
const NOTICE_ROD := "Você ganhou uma vara de pesca! Com ela na barra, use F de frente para a água."
const NOTICE_ROD_FULL := "Mochila cheia! Libere um espaço e volte a falar com o Anselmo."
const LINES_SILENT := ["..."]
const LINES_BOAT_READY := [
	"O barco tá pronto, no fim do pier. Vai quando tiver coragem.",
]
const LINES_DONE := [
	"Você... venceu o Thalassor? Com esses braços finos?",
	"Hmpf. Trinta anos esperando e quem consegue é um fazendeiro.",
	"...Obrigado. Agora me deixa pescar em paz.",
]

## Carta que chega de manha, 3 dias depois do silencio.
const LETTER_TITLE := "Carta do Anselmo"
const LETTER_LINES := [
	"(Um papel amassado, com cheiro de maresia e a letra tremida.)",
	"Venha me ver na praia. - Anselmo",
]

## Cutscene na praia: ele consertando o barco e contando o caminho.
const REPAIR_HAMMER := ["*toc* *toc* *toc*...", "*TOC*! ...Ai, meu dedo. Hmpf."]
const REPAIR_LINES := [
	"Chegou. Achei que não vinha mais.",
	"Passei esses dias remendando esse barco velho. Não me olha assim.",
	"Você não desistiu de mim. Eu também nunca desisti dele... só fiquei velho.",
	"Escuta bem. Lá no alto-mar, depois da névoa, tem uma ilha de pedra negra.",
	"No meio dela, uma caverna inundada: a Gruta das Marés. É lá que o Thalassor dorme.",
	"Ele é implacável. Não tem piedade, não cansa, não perdoa. A água obedece a ele.",
	"Dentro da gruta tem um pedestal. Encosta nele, e as águas acordam.",
	"O barco é seu. Quando tiver certeza, pega ele no fim do pier.",
	"E... volta vivo. Eu não tenho outro barco. Hmpf.",
]

## Alerta de missao no barco.
const CONFIRM_TITLE := "Alerta de missão"
const CONFIRM_TEXT := "Ir para a Gruta das Marés enfrentar o Thalassor? O Anselmo disse que ele é implacável."
const CONFIRM_YES := "Sim, ir"
const CONFIRM_NO := "Ainda não"

const NOTICE_STARTED := "Nova missão: o pescador e o Thalassor."
const NOTICE_LETTER := "Chegou uma carta do Anselmo!"
const NOTICE_BOAT := "O barco do Anselmo está pronto no fim do pier."
const NOTICE_DONE := "Missão cumprida: o Thalassor foi vencido!"
const ALTAR_SILENT := "O pedestal está em silêncio. As águas da gruta dormem."
const BOSS_RETRY := "O Thalassor voltou ao fundo da gruta. Pegue o barco de novo quando estiver pronto."
const BOSS_RISING := "As águas da gruta se agitam... o THALASSOR desperta!"
const BACK_TO_BEACH := "De volta ao pier do Anselmo."
## Viagem de barco (cutscene da praia ate' a gruta; ainda nao ligada ao "Sim").
const SAIL_FISHER_LINE := ["Hmpf. Rema firme e não me afunda esse barco.", "E volta inteiro, ouviu?"]
const SAIL_CARDS := ["Mar adentro, a névoa engole a praia...", "Uma ilha surge entre as ondas. Na rocha, a boca de uma gruta."]
const ARRIVE_LINES := ["Que lugar... a água aqui dentro brilha.", "Aquele pedestal... deve ser o que o Anselmo falou."]


# ---------------------------------------------------------------- regras

static func stage() -> int:
	return GameState.get_thalassor_stage()


## Falas do pescador na etapa atual (`day` = hoje, `marked` = dia marcado).
static func lines_for(current: int, day: int, marked: int) -> PackedStringArray:
	var source: Array = LINES_DONE
	match current:
		Stage.NONE:
			source = LINES_STORY
		Stage.STORY:
			source = LINES_YOUR_AGE
		Stage.YOUR_AGE:
			source = LINES_LEAVE_ME
		Stage.ANNOYED:
			source = LINES_SILENT if day > marked else LINES_STILL_ANNOYED
		Stage.SILENT, Stage.LETTER:
			source = LINES_SILENT
		Stage.BOAT:
			source = LINES_BOAT_READY
	return PackedStringArray(source)


## Etapa e dia marcado depois da conversa: {"stage", "day"}.
static func after_talk(current: int, day: int, marked: int) -> Dictionary:
	match current:
		Stage.NONE:
			return {"stage": Stage.STORY, "day": marked}
		Stage.STORY:
			return {"stage": Stage.YOUR_AGE, "day": marked}
		Stage.YOUR_AGE:
			return {"stage": Stage.ANNOYED, "day": day}
		Stage.ANNOYED:
			if day > marked:
				return {"stage": Stage.SILENT, "day": day}
	return {"stage": current, "day": marked}


## A carta chega de manha quando ja' passaram 3 dias desde o silencio.
static func letter_due(current: int, day: int, marked: int) -> bool:
	return current == Stage.SILENT and day >= marked + LETTER_DELAY_DAYS


## Texto da missao na tela ("" = sem missao do pescador ativa).
static func quest_text(current: int) -> String:
	match current:
		Stage.STORY, Stage.YOUR_AGE:
			return "Converse mais com o pescador Anselmo, na praia."
		Stage.ANNOYED:
			return "O Anselmo quer ficar em paz. Tente falar com ele outro dia."
		Stage.SILENT:
			return "O Anselmo só responde com silêncio. Dê um tempo a ele."
		Stage.LETTER:
			return "Vá até a praia: o Anselmo quer ver você."
		Stage.BOAT:
			return "Pegue o barco do Anselmo, no fim do pier."
	return ""


## O barco so' fica livre depois da cutscene do conserto.
static func can_sail(current: int) -> bool:
	return current >= Stage.BOAT


## O pedestal so' chama o Thalassor com o barco liberado e a missao em aberto.
static func can_summon(current: int) -> bool:
	return current == Stage.BOAT
