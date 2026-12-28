class_name FarmTotem
extends StaticBody2D
## Totem de plantacao: fincado no chao da fazenda, cria um campo 5x5 com o
## totem no meio (24 lotes ja' arados em volta, via FarmingField.add_plot).
## Desde 2026-12-22 e' feito na bancada de trabalho (assets/data/crafting.tres).
##
## No totem o jogador coloca o rubi (alma) de uma criatura e as sementes; a
## criatura cuida do campo sozinha conforme os elementos dela:
##   - Agua: planta e rega;
##   - Grama (Planta): planta e colhe - a colheita fica guardada no totem;
##   - Agua + Grama: faz tudo.
## Desde 2026-12-28 so' aceita Lumons desses dois elementos (rubis de outros,
## postos antes, continuam so' plantando ate' sair), e o Lumon do rubi anda pelo
## campo trabalhando (MapLumon). Os totens de escavacao e batalha (WorkTotem)
## herdam daqui.
## O que a criatura nao faz o jogador faz a mao (tecla E nos lotes).
## Ela trabalha na hora em que o rubi entra e toda manha (main.gd chama
## advance_day depois do crescimento da noite).
##
## Enquanto esta no totem, o rubi sai da lista de monstros; retirar devolve.
## O totem so' pode ser arrancado vazio (sem rubi, sementes ou colheita): o
## campo some e o totem volta para a mochila (quem faz isso e' main.gd).

## Emitido quando o jogador pede para abrir o totem (tecla E olhando para ele).
signal interaction_requested(totem: FarmTotem)
## Emitido quando rubi, sementes ou colheita mudam (o painel se atualiza).
signal changed

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")
const Plot := preload("res://scripts/farming/plot.gd")
const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")

const GROUP: StringName = &"farm_totems"
const INTERACT_ACTION: StringName = &"interact"
const PLAYER_GROUP: StringName = &"player"
const TEXTURE_PATH := "res://art/farm/buildings/farm_totem.png"
const TILE := 16
## Distancia maxima (pixels) entre os pes do jogador e o totem para interagir.
const INTERACT_RANGE: float = 24.0
## Encaixe do rubi no desenho do totem (pixels do mundo a partir do canto do sprite).
const GEM_RECT := Rect2(6, 11, 3, 2)
## Celulas do campo de cada lado do totem: 2 = area 5x5 (2026-12-22; era 3x3).
const RADIUS: int = 2
## Celulas do campo em volta do totem (o centro e' o proprio totem), linha a linha.
static var RING: Array[Vector2i] = _ring()


static func _ring() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in range(-RADIUS, RADIUS + 1):
		for x in range(-RADIUS, RADIUS + 1):
			if x != 0 or y != 0:
				cells.append(Vector2i(x, y))
	return cells


## Largura do campo em celulas (5).
static func side() -> int:
	return RADIUS * 2 + 1

## Cultura que o totem planta (as sementes guardadas sao desta cultura).
## 2026-12-22: muda para a das sementes postas quando o totem esta' sem
## sementes; so' planta na estacao da cultura; a criatura limpa plantas secas.
var crop_id: StringName = CropData.CARROT
var center_cell: Vector2i
var _field: Node2D
var _souls: SoulInventory
var _soul_id: StringName = &""
var _soul_look: int = 0
var _seeds: int = 0
## Colheita guardada: item -> quantidade (uma cultura por vez, todas as qualidades).
var _harvest: Dictionary = {}
var _sprite: Sprite2D
var _gem: ColorRect
var _prompt: Label
var _player: Node2D
## O Lumon do rubi andando em volta (so' visual, irmao do totem na cena).
var _worker: MapLumon


func _init() -> void:
	collision_layer = 1
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 6)
	shape.shape = rect
	shape.position = Vector2(0, 2)
	add_child(shape)
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture = load(TEXTURE_PATH)
	_sprite.centered = false
	_sprite.scale = FineSprite.SCALE
	_sprite.position = Vector2(-8, -26)
	add_child(_sprite)
	_gem = ColorRect.new()
	_gem.name = "Gem"
	_gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gem.position = _sprite.position + GEM_RECT.position
	_gem.size = GEM_RECT.size
	_gem.visible = false
	add_child(_gem)
	_prompt = Label.new()
	_prompt.name = "Prompt"
	_prompt.text = "[E]"
	_prompt.visible = false
	_prompt.position = Vector2(-10, -40)
	_prompt.size = Vector2(20, 10)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	_prompt.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	_prompt.add_theme_color_override("font_outline_color", Palette.INK_DARK)
	_prompt.add_theme_constant_override("outline_size", 2)
	add_child(_prompt)


func _ready() -> void:
	add_to_group(GROUP)


func _exit_tree() -> void:
	_drop_worker()


# ------------------------------------------------------------------ o tipo do totem (WorkTotem troca)

## Item que ele vira ao ser arrancado.
func item_id() -> StringName:
	return ItemData.FARM_TOTEM


func title() -> String:
	return "Totem de plantação"


## False nos totens sem lotes.
func grows_crops() -> bool:
	return true


## Elementos dos Lumons que ele aceita.
func accepted_elements() -> Array:
	return [MonsterData.Element.WATER, MonsterData.Element.GRASS]


func needs_text() -> String:
	return "de Água ou de Grama"


func accepts(monster: MonsterData) -> bool:
	return monster != null and accepted_elements().any(monster.has_element)


## O que a criatura do rubi faz aqui.
func job_text(monster: MonsterData) -> String:
	return "Cuida do campo: %s." % describe_abilities(monster)


## Uma linha com o que rende (so' os totens sem lotes usam).
func yield_text() -> String:
	return ""


## Lotes do campo, em volta do totem.
func field_cells() -> Array[Vector2i]:
	return RING


# ------------------------------------------------------------------ o Lumon andando

func get_worker() -> MapLumon:
	return _worker if is_instance_valid(_worker) else null


func _drop_worker() -> void:
	if is_instance_valid(_worker):
		_worker.queue_free()
	_worker = null


func _sync_worker() -> void:
	_drop_worker()
	if not has_soul() or get_parent() == null or MapLumon.frames_of(_soul_id, _soul_look) == null:
		return
	_worker = MapLumon.new()
	_worker.name = "Worker_%s" % name
	_worker.setup(_soul_id, _soul_look, global_position + Vector2(14, 12))
	_worker.spots = _worker_spots
	_dress_worker(_worker)
	get_parent().add_child.call_deferred(_worker)


func _worker_spots() -> Array[Vector2]:
	var places: Array[Vector2] = []
	for plot in get_plots():
		places.append(plot.global_position + Vector2(0, 5))
	return places


func _dress_worker(worker: MapLumon) -> void:
	worker.fx = ToolFx.KIND_WATER if abilities_for(get_monster())["water"] else ToolFx.KIND_LEAF


## Finca o totem na celula `cell` do canteiro `field` e cria os 8 lotes arados.
func setup(field: Node2D, cell: Vector2i, souls: SoulInventory = null) -> void:
	_field = field
	_souls = souls if souls != null else GameState.get_soul_inventory()
	center_cell = cell
	global_position = Vector2(cell * TILE) + Vector2(TILE, TILE) * 0.5
	for offset in field_cells():
		_field.call("add_plot", cell + offset)


## True se a casa e' um dos lotes deste totem.
func covers(field: Node, cell: Vector2i) -> bool:
	return field == _field and cell - center_cell in field_cells()


## Estado do totem para o jogo salvo (a posicao vem de center_cell).
func save_state() -> Dictionary:
	return {"x": center_cell.x, "y": center_cell.y, "cultura": String(crop_id), "rubi": String(_soul_id), "rubi_aparencia": _soul_look,
		"sementes": _seeds, "colheitas": _harvest.duplicate()}


## Restaura depois de setup(): o rubi volta direto (ja' saiu da lista ao ser posto).
func load_state(data: Dictionary) -> void:
	crop_id = StringName(str(data.get("cultura", String(crop_id))))
	_soul_id = StringName(str(data.get("rubi", "")))
	_soul_look = int(data.get("rubi_aparencia", 0))
	if _soul_id != &"" and MonsterCatalog.get_monster(_soul_id) == null:
		_soul_id = &""
	_seeds = int(data.get("sementes", 0))
	_harvest.clear()
	var saved: Dictionary = data.get("colheitas", {})
	if int(data.get("colheita", 0)) > 0:
		# Jogo salvo antes das qualidades: uma quantidade so'.
		saved = {data.get("item_colheita", String(crop_id)): data["colheita"]}
	for id: Variant in saved:
		_harvest[StringName(str(id))] = int(saved[id])
	_refresh_gem()
	changed.emit()


## Lotes do campo (24, na ordem de RING).
func get_plots() -> Array[Node2D]:
	var plots: Array[Node2D] = []
	if _field == null:
		return plots
	for offset in field_cells():
		var plot: Node2D = _field.call("get_plot_at", center_cell + offset)
		if plot != null:
			plots.append(plot)
	return plots


# ------------------------------------------------------------------ rubi

func get_soul_id() -> StringName:
	return _soul_id


## Aparencia do Lumon do rubi.
func get_soul_look() -> int:
	return _soul_look


func has_soul() -> bool:
	return _soul_id != &""


func get_monster() -> MonsterData:
	return MonsterCatalog.get_monster(_soul_id) if has_soul() else null


## O que a criatura faz no campo: {"plant", "water", "harvest"}.
static func abilities_for(monster: MonsterData) -> Dictionary:
	if monster == null:
		return {"plant": false, "water": false, "harvest": false}
	return {
		"plant": true,
		"water": monster.has_element(MonsterData.Element.WATER),
		"harvest": monster.has_element(MonsterData.Element.GRASS),
	}


## Frase curta com o trabalho da criatura (ex.: "planta e rega").
static func describe_abilities(monster: MonsterData) -> String:
	var a := abilities_for(monster)
	if not a["plant"]:
		return ""
	if a["water"] and a["harvest"]:
		return "planta, rega e colhe"
	if a["water"]:
		return "planta e rega"
	if a["harvest"]:
		return "planta e colhe"
	return "só planta"


## Coloca o rubi da criatura (sai da lista de monstros) e ela ja' trabalha.
func insert_soul(monster_id: StringName) -> Dictionary:
	if has_soul():
		return _fail("O totem já tem um rubi.")
	if _souls == null or not _souls.has_soul(monster_id):
		return _fail("Você não tem esse rubi.")
	if MonsterCatalog.get_monster(monster_id) == null:
		return _fail("Criatura desconhecida.")
	if not accepts(MonsterCatalog.get_monster(monster_id)):
		return _fail("Este totem precisa de um Lumon %s." % needs_text())
	_soul_look = _souls.variant_of(monster_id)
	_souls.remove_soul(monster_id)
	_soul_id = monster_id
	Achievements.unlock(&"totem_keeper")
	_refresh_gem()
	work()
	changed.emit()
	var monster := get_monster()
	return _ok("%s começou a trabalhar." % monster.display_name)


## Devolve o rubi para a lista de monstros.
func remove_soul() -> Dictionary:
	if not has_soul():
		return _fail("O totem está sem rubi.")
	if _souls == null or _souls.is_full():
		return _fail("Sua lista de Lumons está cheia.")
	var name := get_monster().display_name
	if _souls.has_soul(_soul_id):
		return _fail("Você já tem um rubi de %s." % name)
	_souls.add_soul(_soul_id, _soul_look)
	_soul_id = &""
	_refresh_gem()
	changed.emit()
	return _ok("Rubi de %s retirado." % name)


# ------------------------------------------------------------------ sementes e colheita

func get_seed_count() -> int:
	return _seeds


## Guarda `amount` sementes de `crop` (padrao: a cultura atual). Com sementes
## de outra cultura dentro, recusa (devolve false).
func add_seeds(amount: int, crop: StringName = &"") -> bool:
	if amount <= 0:
		return false
	if crop == &"":
		crop = crop_id
	if _seeds > 0 and crop != crop_id:
		return false
	crop_id = crop
	_seeds += amount
	work()
	changed.emit()
	return true


## Item das sementes guardadas (o da cultura do totem).
func get_seed_item() -> StringName:
	return CropData.seed_item(crop_id)


## Tira todas as sementes do totem e devolve quantas eram.
func take_seeds() -> int:
	var taken := _seeds
	_seeds = 0
	if taken > 0:
		changed.emit()
	return taken


func get_harvest_count() -> int:
	var total := 0
	for id: StringName in _harvest:
		total += int(_harvest[id])
	return total


## Colheita guardada, sem a qualidade (a da cultura do totem enquanto nada foi colhido).
func get_harvest_item() -> StringName:
	return CropData.harvest_item(crop_id) if _harvest.is_empty() else CropQuality.base_of(_harvest.keys()[0])


## Tira a colheita guardada: {item: quantidade}.
func take_harvest() -> Dictionary:
	var taken := _harvest
	_harvest = {}
	if not taken.is_empty():
		changed.emit()
	return taken


## Devolve ao totem a colheita que nao coube na mochila.
func restore_harvest(item: StringName, amount: int) -> void:
	if amount > 0:
		_harvest[item] = int(_harvest.get(item, 0)) + amount
		changed.emit()


## Devolve ao totem sementes que nao couberam na mochila (sem trabalhar).
func restore_seeds(amount: int) -> void:
	if amount > 0:
		_seeds += amount
		changed.emit()


## Totem vazio (sem rubi, sementes ou colheita) pode ser arrancado.
func can_pull() -> bool:
	return not has_soul() and _seeds == 0 and _harvest.is_empty()


## Arranca o totem: os 8 lotes somem (o chao volta ao normal). Quem devolve o
## item para a mochila e libera o no e' main.gd.
func pull() -> bool:
	if not can_pull():
		return false
	for offset in field_cells():
		_field.call("remove_plot", center_cell + offset)
	return true


# ------------------------------------------------------------------ trabalho

## A criatura passa pelo campo: colhe (Grama), planta (todas, se houver
## sementes) e rega (Agua). Devolve o que fez: {"harvested", "planted", "watered"}.
func work() -> Dictionary:
	var done := {"harvested": 0, "planted": 0, "watered": 0}
	var monster := get_monster()
	if monster == null:
		return done
	var a := abilities_for(monster)
	var in_season := CropData.grows_in(crop_id, Season.current())
	for plot: Node2D in get_plots():
		var state: int = int(plot.get("state"))
		if state == Plot.State.WITHERED:
			plot.call("clear_withered")
			state = int(plot.get("state"))
		# So' guarda um tipo de colheita por vez: outra cultura madura fica para o jogador.
		var item: StringName = CropData.harvest_item(StringName(plot.get("crop_id")))
		if a["harvest"] and state == Plot.State.MATURE and (_harvest.is_empty() or item == get_harvest_item()):
			var result: Dictionary = plot.call("harvest")
			if result.get("performed", false):
				var made: StringName = result["item"]
				_harvest[made] = int(_harvest.get(made, 0)) + int(result["amount"])
				done["harvested"] += int(result.get("amount", 0))
				state = int(plot.get("state"))
		if state == Plot.State.PREPARED and _seeds > 0 and in_season:
			var planted: Dictionary = plot.call("plant", crop_id)
			if planted.get("performed", false):
				_seeds -= 1
				done["planted"] += 1
				state = int(plot.get("state"))
		if a["water"] and state == Plot.State.PLANTED and not bool(plot.get("watered")):
			if bool(plot.call("water").get("performed", false)):
				done["watered"] += 1
	if done["harvested"] + done["planted"] + done["watered"] > 0:
		changed.emit()
	return done


## Manha seguinte (main.gd chama depois que os lotes cresceram).
func advance_day() -> Dictionary:
	return work()


# ------------------------------------------------------------------ interacao

func is_player_in_range() -> bool:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if _player == null:
		return false
	return _player.global_position.distance_to(global_position) <= INTERACT_RANGE


func can_interact() -> bool:
	if not is_player_in_range() or Player.in_cutscene(_player):
		return false
	var animator := _player.get_node_or_null("Sprite")
	if animator == null or not animator.has_method("get_facing"):
		return true
	var facing := Vector2.DOWN
	match String(animator.call("get_facing")):
		"up":
			facing = Vector2.UP
		"left":
			facing = Vector2.LEFT
		"right":
			facing = Vector2.RIGHT
	var to_totem: Vector2 = global_position - _player.global_position
	if to_totem.length() < 4.0:
		return true
	return to_totem.normalized().dot(facing) > 0.3


func _physics_process(_delta: float) -> void:
	_prompt.visible = can_interact()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(INTERACT_ACTION) or not can_interact():
		return
	interaction_requested.emit(self)
	get_viewport().set_input_as_handled()


## Encaixe aceso com a cor do elemento principal quando ha' rubi.
func _refresh_gem() -> void:
	var monster := get_monster()
	_gem.visible = monster != null
	if monster != null:
		_gem.color = ELEMENT_COLORS.get(monster.element, Palette.RUBY_LIGHT)
	_sync_worker()


## Cor do rubi aceso, pelo elemento principal da criatura.
const ELEMENT_COLORS := {
	MonsterData.Element.FIRE: Palette.ELEM_FIRE,
	MonsterData.Element.GRASS: Palette.ELEM_GRASS,
	MonsterData.Element.WATER: Palette.ELEM_WATER,
	MonsterData.Element.NORMAL: Palette.ELEM_NORMAL,
	MonsterData.Element.STONE: Palette.ROCK_LIGHT,
	MonsterData.Element.GHOST: Palette.BUSH_BERRY_LIGHT,
	MonsterData.Element.DARK: Palette.ORE_VIOLET_MID,
}


func _ok(message: String) -> Dictionary:
	return {"performed": true, "message": message}


func _fail(message: String) -> Dictionary:
	return {"performed": false, "message": message}
