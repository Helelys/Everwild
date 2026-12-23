class_name RanchConfig
extends Resource
## Valores de um predio de criacao (2026-12-22): galinheiro (assets/data/coop.tres)
## e celeiro (assets/data/barn.tres). Um predio novo = um .tres novo, a sala
## (RanchInterior) e uma linha em Ranch.HOUSES.
##
## Produtos de cada manha = moradores que comeram * products_per_lumon, ate'
## encher (slots). O que nao cabe nao e' produzido.

## Id do predio (o mesmo da regiao).
@export var id: StringName = &""
@export var house_name: String = ""

@export_group("Obra")
@export var build_coins: int = 1500
@export var build_wood: int = 60
@export var build_stone: int = 20
## Casas da grade que o predio ocupa, com a fileira livre na frente da porta.
@export var cells: Vector2i = Vector2i(5, 4)
## Desenho do predio pronto (a previa na fazenda).
@export var exterior: Texture2D

@export_group("Lumons")
@export var lumon_name: String = ""
## Folha do mapa: walk_down, walk_side (olhando para a esquerda), walk_up, peck e sleep.
@export var lumon_frames: SpriteFrames
## Quantos cabem aqui e o preco de cada um no fazendeiro.
@export var capacity: int = 3
@export var lumon_price: int = 400
@export var walk_speed: float = 14.0
## Pausa entre dois passeios (s): minimo e maximo.
@export var rest_time: Vector2 = Vector2(1.0, 3.5)
## Distancia (px) entre os lugares onde dois deles param.
@export var personal_space: float = 30.0

@export_group("Produto")
@export var product: StringName = &""
@export var products_per_lumon: int = 1
## Maximo de produtos esperando.
@export var slots: int = 6
@export var notice_one: String = ""
## Com %d no lugar da quantidade.
@export var notice_many: String = ""
@export var notice_empty: String = ""

@export_group("Ração")
## Racoes que cabem no cocho (cada morador come uma por noite).
@export var trough_size: int = 9

@export_group("Sala")
## Piso livre de moveis, onde eles passeiam.
@export var wander_area: Rect2 = Rect2()
## Lugares para dormir, em cima da palha.
@export var beds: PackedVector2Array = PackedVector2Array()
@export var day_art: Texture2D
@export var night_art: Texture2D
