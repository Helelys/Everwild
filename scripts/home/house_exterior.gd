class_name HouseExterior
extends StaticBody2D
## A casa do jogador vista da fazenda (2026-12-21): troca o desenho e a
## colisao conforme o nivel da casa (HouseUpgrades). A porta fica sempre no
## mesmo lugar, no meio da base. Refaz-se quando a marceneira termina uma
## reforma (grupo HouseUpgrades.VIEWS_GROUP).

## Desenho de cada nivel (0 = cabana). Gerados por tools/generate_home_upgrade.gd.
const LEVEL_ART: Array[String] = ["res://assets/objects/cabin.png", "res://assets/objects/house_level1.png",
	"res://assets/objects/house_level2.png"]
## Colisao de cada nivel (largura, altura a partir da base).
const LEVEL_BODY: Array[Vector2] = [Vector2(88, 40), Vector2(116, 44), Vector2(116, 48)]

var _shown_level: int = -1

@onready var _sprite: Sprite2D = $Sprite
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	add_to_group(HouseUpgrades.VIEWS_GROUP)
	refresh_house()


## Aplica o desenho e a colisao do nivel atual.
func refresh_house() -> void:
	var index := clampi(HouseUpgrades.level(), 0, LEVEL_ART.size() - 1)
	var texture := load(LEVEL_ART[index]) as Texture2D
	_shown_level = index
	if not (FineNature.applies_to(self) and FineNature.dress(_sprite, texture.resource_path, 0.0)):
		_sprite.texture = texture
		_sprite.offset = Vector2(0, -texture.get_height() * 0.5)
	var box := RectangleShape2D.new()
	box.size = LEVEL_BODY[index]
	_shape.shape = box
	_shape.position = Vector2(0, -box.size.y * 0.5)


## Nivel que esta' desenhado agora (para os testes).
func get_shown_level() -> int:
	return _shown_level
