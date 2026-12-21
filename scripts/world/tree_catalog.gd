class_name TreeCatalog
extends RefCounted
## Arvores por estacao (2026-12-20). O jogo ainda nao tem estacoes: hoje a
## fazenda e a floresta usam sempre o carvalho verde (props/tree.png e
## props/tree_big.png) e o pinheiro (props/pine.png). As outras arvores ja'
## estao prontas em assets/environment/trees/ e ficam guardadas aqui para o
## sistema de estacoes trocar a copa das arvores quando ele existir.
##
## Escolhas (o outono foi pedido pelo usuario; as demais seguem a cor da copa):
##   - primavera: cerejeira rosa, jacaranda roxo e betula verde-clara;
##   - verao: carvalho escuro e salgueiro;
##   - outono: bordo laranja;
##   - inverno: arvore de geada azul.
## O pinheiro e o carvalho verde servem em qualquer estacao.

const SPRING := &"spring"
const SUMMER := &"summer"
const AUTUMN := &"autumn"
const WINTER := &"winter"
const SEASONS: Array[StringName] = [SPRING, SUMMER, AUTUMN, WINTER]

const ALL_SEASONS_TREES: Array[String] = [
	"res://assets/environment/props/tree.png",
	"res://assets/environment/props/pine.png",
]

const BY_SEASON := {
	SPRING: [
		"res://assets/environment/trees/spring_cherry.png",
		"res://assets/environment/trees/spring_jacaranda.png",
		"res://assets/environment/trees/spring_birch.png",
	],
	SUMMER: [
		"res://assets/environment/trees/summer_oak.png",
		"res://assets/environment/trees/summer_willow.png",
	],
	AUTUMN: [
		"res://assets/environment/trees/autumn_maple.png",
	],
	WINTER: [
		"res://assets/environment/trees/winter_frost.png",
	],
}


## Texturas das arvores proprias de uma estacao (vazio para estacao desconhecida).
static func textures_for(season: StringName) -> Array[String]:
	var paths: Array[String] = []
	for path: String in BY_SEASON.get(season, []):
		paths.append(path)
	return paths
