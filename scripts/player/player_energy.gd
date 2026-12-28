class_name PlayerEnergy
extends Node
## Energia (estamina) do jogador, mostrada na barra da HUD.
##
## Andar e correr nao gastam energia. Sistemas futuros (ferramentas, cortar
## arvores, minerar) chamam spend(); dormir chama refill() e desmaiar chama
## restore_after_pass_out(). Os numeros vem de EnergyConfig (assets/data/energy.tres).

## Emitido sempre que a energia muda (a HUD escuta).
signal energy_changed(current: int, maximum: int)

const DEFAULT_CONFIG_PATH := "res://assets/data/energy.tres"

## Regras da energia; sem config usa assets/data/energy.tres.
@export var config: EnergyConfig

var _energy: int = 0


func _init() -> void:
	if config == null:
		config = load(DEFAULT_CONFIG_PATH) as EnergyConfig
	if config == null:
		config = EnergyConfig.new()
	_energy = clampi(config.starting_energy, 0, get_max())


func get_energy() -> int:
	return _energy


func get_max() -> int:
	return maxi(1, config.max_energy)


## Fracao de 0 a 1 (usada pela barra).
func get_ratio() -> float:
	return float(_energy) / float(get_max())


func is_exhausted() -> bool:
	return _energy <= 0


## True quando ha energia para gastar `amount`.
func can_spend(amount: int) -> bool:
	return amount >= 0 and _energy >= amount


## Gasta energia; sem energia suficiente nao gasta nada e devolve false.
func spend(amount: int) -> bool:
	if not can_spend(amount):
		return false
	_set_energy(_energy - amount)
	return true


## Recupera energia (comida, por exemplo) sem passar do maximo.
func restore(amount: int) -> void:
	if amount > 0:
		_set_energy(_energy + amount)


## Barra cheia (dormir na cama).
func refill() -> void:
	_set_energy(get_max())


## Desmaio as 2:00: acorda com parte da energia (pass_out_restore_ratio).
func restore_after_pass_out() -> void:
	_set_energy(int(round(float(get_max()) * config.pass_out_restore_ratio)))


## Energia de um jogo salvo: se o maximo mudou desde entao, a barra volta com a
## mesma fracao cheia. saved_max 0 = salvo antigo, sem o maximo guardado.
func load_saved(value: int, saved_max: int) -> void:
	var from := saved_max if saved_max > 0 else config.old_save_max
	_set_energy(roundi(float(value) * get_max() / maxi(1, from)))


## Define a energia direto (partida nova, testes).
func set_energy(value: int) -> void:
	_set_energy(value)


func _set_energy(value: int) -> void:
	var clamped := clampi(value, 0, get_max())
	if clamped == _energy:
		return
	_energy = clamped
	energy_changed.emit(_energy, get_max())
