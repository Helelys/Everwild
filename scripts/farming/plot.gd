extends StaticBody2D
## Lote de plantio: maquina de estados do solo e da cultura.
##
## Ciclo do solo:
##   UNPREPARED -> PREPARED (cultivar) -> PLANTED (plantar) -> MATURE -> PREPARED (colher)
## O crescimento so avanca enquanto o lote esta regado; ao concluir cada
## estagio a agua e' consumida e o solo seca (e' preciso regar de novo).
## Todos os dados de cultura/tempo vem de crop_data.gd.
##
## 2026-12-22: culturas que dao de novo (morango, tomate, berinjela, uva) voltam
## ao broto depois de colher; na troca de estacao, a planta fora de epoca
## murcha (WITHERED) e a tecla E limpa o lote.

const CropData = preload("res://scripts/farming/crop_data.gd")

## Emitido sempre que o estado do lote muda (util para HUD/sons futuros).
signal state_changed(plot: StaticBody2D)

## WITHERED fica no fim por causa dos jogos salvos (o estado vai como numero).
enum State { UNPREPARED, PREPARED, PLANTED, MATURE, WITHERED }

@export var crop_id: StringName = CropData.CARROT

var state: State = State.UNPREPARED
var watered: bool = false
var growth_stage: int = CropData.Stage.SEED
var growth_elapsed: float = 0.0

@onready var _soil: Sprite2D = $Soil
@onready var _crop: Sprite2D = $Crop


## Grupo de todos os lotes (main.gd faz a roca crescer ao dormir).
const GROUP: StringName = &"plots"


func _ready() -> void:
	add_to_group(GROUP)
	_refresh_visuals()


## Passa uma noite (chamado por main.gd ao dormir ou desmaiar): a planta regada
## anda um dia de crescimento e, de manha, o solo esta seco de novo - e' preciso
## regar todo dia.
func advance_day() -> void:
	advance_time(1.0)
	if state == State.PLANTED and watered:
		watered = false
		_refresh_visuals()
		state_changed.emit(self)


## Avanca o crescimento em `delta` dias (duracoes em CropData). Chamado por
## advance_day e pelos testes.
func advance_time(delta: float) -> void:
	if state != State.PLANTED or not watered:
		return
	growth_elapsed += delta
	var duration: float = CropData.stage_duration(crop_id, growth_stage)
	if duration <= 0.0 or growth_elapsed < duration:
		return
	growth_elapsed -= duration
	# A agua e' consumida ao concluir o estagio: o solo seca.
	watered = false
	growth_stage += 1
	if growth_stage >= CropData.Stage.MATURE:
		growth_stage = CropData.Stage.MATURE
		state = State.MATURE
	_refresh_visuals()
	state_changed.emit(self)


## Acao contextual da tecla de interacao: cultiva, planta, rega ou colhe.
func interact() -> Dictionary:
	match state:
		State.UNPREPARED:
			return prepare()
		State.PREPARED:
			return plant(crop_id)
		State.PLANTED:
			if watered:
				return _fail("A cultura já está crescendo.")
			return water()
		State.MATURE:
			return harvest()
		State.WITHERED:
			return clear_withered()
	return _fail("Estado inválido.")


## A planta murcha (troca de estacao). So' muda lotes com planta.
func wither() -> bool:
	if state != State.PLANTED and state != State.MATURE:
		return false
	state = State.WITHERED
	watered = false
	_refresh_visuals()
	state_changed.emit(self)
	return true


## Tira a planta seca: o lote volta a ficar preparado.
func clear_withered() -> Dictionary:
	if state != State.WITHERED:
		return _fail("Não há planta seca aqui.")
	state = State.PREPARED
	watered = false
	growth_stage = CropData.Stage.SEED
	growth_elapsed = 0.0
	_refresh_visuals()
	state_changed.emit(self)
	return _ok(&"clear", "Planta seca removida.")


## Cultiva o solo (UNPREPARED -> PREPARED).
func prepare() -> Dictionary:
	if state != State.UNPREPARED:
		return _fail("O solo já está cultivado.")
	state = State.PREPARED
	watered = false
	_refresh_visuals()
	state_changed.emit(self)
	return _ok(&"prepare", "Solo preparado.")


## Planta uma cultura (PREPARED -> PLANTED). Bloqueado em solo nao cultivado.
func plant(new_crop_id: StringName = crop_id) -> Dictionary:
	if state == State.UNPREPARED:
		return _fail("Prepare o solo antes de plantar.")
	if state != State.PREPARED:
		return _fail("Já existe uma cultura neste lote.")
	if not CropData.has_crop(new_crop_id):
		return _fail("Cultura desconhecida: %s." % new_crop_id)
	crop_id = new_crop_id
	state = State.PLANTED
	growth_stage = CropData.Stage.SEED
	growth_elapsed = 0.0
	_refresh_visuals()
	state_changed.emit(self)
	return _ok(&"plant", "%s plantada." % CropData.display_name(crop_id))


## Rega o lote (solo ou cultura). A agua impulsiona o crescimento.
func water() -> Dictionary:
	if state == State.UNPREPARED:
		return _fail("Prepare o solo antes de regar.")
	if state == State.MATURE:
		return _fail("A cultura já está pronta para colher.")
	if state == State.WITHERED:
		return _fail("A planta secou. Limpe o lote com E.")
	if watered:
		return _fail("O solo já está molhado.")
	watered = true
	_refresh_visuals()
	state_changed.emit(self)
	return _ok(&"water", "Solo regado.")


## Colhe a cultura madura (MATURE -> PREPARED) e devolve o item colhido.
func harvest() -> Dictionary:
	if state != State.MATURE:
		return _fail("A cultura ainda não está madura.")
	var amount: int = CropData.harvest_amount(crop_id)
	var item_name: String = CropData.display_name(crop_id)
	var item: StringName = CropData.harvest_item(crop_id)
	var regrow: int = CropData.regrow_days(crop_id)
	watered = false
	if regrow > 0:
		# Da de novo: volta ao broto, faltando `regrow` dias regados.
		state = State.PLANTED
		growth_stage = CropData.Stage.GROWING
		growth_elapsed = maxf(0.0, CropData.stage_duration(crop_id, CropData.Stage.GROWING) - regrow)
	else:
		# Depois da colheita o lote volta a ficar preparado (pode ser reutilizado).
		state = State.PREPARED
		growth_stage = CropData.Stage.SEED
		growth_elapsed = 0.0
	_refresh_visuals()
	state_changed.emit(self)
	var result := _ok(&"harvest", "Colheu %s x%d." % [item_name, amount])
	result["item"] = item
	result["amount"] = amount
	return result


func is_mature() -> bool:
	return state == State.MATURE


func _refresh_visuals() -> void:
	if _soil == null:
		return
	_soil.frame = _soil_frame()
	var show_crop: bool = state == State.PLANTED or state == State.MATURE or state == State.WITHERED
	_crop.visible = show_crop
	if not show_crop:
		return
	if state == State.WITHERED:
		_set_crop_texture(CropData.WITHERED_TEXTURE, 1)
		_crop.frame = 0
		return
	_set_crop_texture(CropData.stages_texture_path(crop_id), 3)
	_crop.frame = CropData.stage_frame(crop_id, growth_stage)


func _set_crop_texture(path: String, frames: int) -> void:
	if _crop.texture == null or _crop.texture.resource_path != path:
		_crop.texture = load(path) as Texture2D
	_crop.hframes = frames


func _soil_frame() -> int:
	# Quadros de plot_tiles.png: 0 = nao cultivado, 1 = seco, 2 = molhado.
	if state == State.UNPREPARED:
		return 0
	return 2 if watered else 1


func _ok(action: StringName, message: String) -> Dictionary:
	return {"performed": true, "action": action, "message": message}


func _fail(message: String) -> Dictionary:
	return {"performed": false, "action": &"", "message": message}
