extends Control
## Painel de rubis de almas (Etapa 7).
##
## Mostra os 5 espacos do bau de almas (SoulInventory): cada alma aparece
## dentro de um rubi, com o sprite e o nome da criatura e os seus elementos.
## O painel so le o inventario (fonte: GameState.get_soul_inventory()); nada
## aqui altera o bau. Espacos livres aparecem como "vazio".

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const ROW_HEIGHT := 16
const RUBY_TEXTURE_PATH := "res://assets/ui/ruby.png"

@onready var _list: VBoxContainer = $Frame/SoulsList
@onready var _capacity_label: Label = $Frame/CapacityLabel
@onready var _message: Label = $Frame/MessageLabel
@onready var _close_button: Button = $Frame/CloseButton

var _inventory: SoulInventory
var _ruby_texture: Texture2D


func _ready() -> void:
	visible = false
	theme = UiTheme.shared()
	_ruby_texture = _load_ruby_texture()
	UiTheme.style_button(_close_button, UiTheme.FONT_SIZE_SMALL)
	_close_button.pressed.connect(close)
	_rebuild()


## Liga o painel ao bau de almas (feito por game_ui.gd).
func bind(soul_inventory: SoulInventory) -> void:
	if _inventory != null and _inventory.changed.is_connected(_on_inventory_changed):
		_inventory.changed.disconnect(_on_inventory_changed)
	_inventory = soul_inventory
	if _inventory != null:
		_inventory.changed.connect(_on_inventory_changed)
	_rebuild()


func open() -> void:
	visible = true
	_message.text = ""
	_rebuild()


func close() -> void:
	visible = false


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func is_open() -> bool:
	return visible


## Capacidade total do bau (5 mesmo antes do bind).
func get_capacity() -> int:
	if _inventory == null:
		return SoulInventory.CAPACITY
	return _inventory.get_capacity()


## Quantidade de almas guardadas.
func get_soul_count() -> int:
	if _inventory == null:
		return 0
	return _inventory.count()


## Quantidade de linhas exibidas (sempre igual a capacidade).
func get_slot_count() -> int:
	if _list == null:
		return 0
	return _list.get_child_count()


## Texto do contador de espacos ("2/5").
func get_capacity_text() -> String:
	if _capacity_label == null:
		return ""
	return _capacity_label.text


## Texto da mensagem de recompensa ("" quando nada foi exibido).
func get_message_text() -> String:
	if _message == null:
		return ""
	return _message.text


## Mensagem exibida apos uma batalha (ex.: rubi encontrado ou bau cheio).
func show_message(text: String, success: bool = true) -> void:
	if _message == null:
		return
	_message.text = text
	_message.add_theme_color_override("font_color", Palette.TEXT_GOLD if success else Palette.TEXT_DIM)


## Nomes exibidos em cada espaco ("" nos espacos vazios), na ordem.
func get_slot_names() -> Array[String]:
	var names: Array[String] = []
	if _list == null:
		return names
	for row in _list.get_children():
		var label := row.get_node_or_null("NameLabel") as Label
		names.append(label.text if label != null else "")
	return names


func _on_inventory_changed() -> void:
	_rebuild()


func _rebuild() -> void:
	if _list == null:
		return
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var capacity: int = get_capacity()
	var souls: Array[SoulData] = []
	if _inventory != null:
		souls = _inventory.get_souls()
	for index in capacity:
		var soul: SoulData = souls[index] if index < souls.size() else null
		_list.add_child(_create_row(index, soul))
	_capacity_label.text = "%d/%d" % [souls.size(), capacity]


func _create_row(index: int, soul: SoulData) -> Control:
	var row := HBoxContainer.new()
	row.name = "Slot_%d" % (index + 1)
	row.add_theme_constant_override("separation", 4)
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT)

	var slot_label := Label.new()
	slot_label.name = "SlotLabel"
	slot_label.text = "%d." % (index + 1)
	slot_label.custom_minimum_size = Vector2(12, 0)
	slot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	slot_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	slot_label.add_theme_color_override("font_color", Palette.TEXT_DIM)
	row.add_child(slot_label)

	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_BODY)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if soul == null:
		name_label.text = ""
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		var empty_label := Label.new()
		empty_label.name = "EmptyLabel"
		empty_label.text = "vazio"
		empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
		empty_label.add_theme_color_override("font_color", Palette.TEXT_DIM)
		row.add_child(empty_label)
		return row

	# expand_mode ignora o tamanho nativo da textura (32x32): a linha respeita
	# ROW_HEIGHT e os 5 espacos cabem dentro do painel.
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = _ruby_texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.custom_minimum_size = Vector2(12, 12)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)

	var sprite := TextureRect.new()
	sprite.name = "Sprite"
	sprite.texture = soul.sprite
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.custom_minimum_size = Vector2(16, 16)
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(sprite)

	name_label.text = soul.display_name
	name_label.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)

	var element_label := Label.new()
	element_label.name = "ElementLabel"
	element_label.text = soul.get_element_name()
	element_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	element_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	element_label.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	row.add_child(element_label)
	return row


func _load_ruby_texture() -> Texture2D:
	if ResourceLoader.exists(RUBY_TEXTURE_PATH):
		return load(RUBY_TEXTURE_PATH) as Texture2D
	return null
