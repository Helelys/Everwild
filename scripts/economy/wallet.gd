class_name Wallet
extends RefCounted
## Carteira de moedas: guarda o saldo e nunca permite valor negativo.
##
## Separada de economy.gd para que a regra monetaria (adicionar/remover sem
## ficar negativo) possa ser reutilizada e testada isoladamente.

## Emitido quando o saldo muda.
signal changed(coins: int)

var _coins: int = 0


func _init(starting_coins: int = 0) -> void:
	# Saldo inicial configuravel; valores negativos sao tratados como zero.
	_coins = maxi(0, starting_coins)


func get_coins() -> int:
	return _coins


func can_afford(amount: int) -> bool:
	return amount > 0 and _coins >= amount


## Adiciona moedas (apenas valores positivos). Devolve true se aplicou.
func add_coins(amount: int) -> bool:
	if amount <= 0:
		return false
	_coins += amount
	changed.emit(_coins)
	return true


## Remove moedas. Devolve false se o valor for invalido ou maior que o saldo.
func remove_coins(amount: int) -> bool:
	if amount <= 0 or amount > _coins:
		return false
	_coins -= amount
	changed.emit(_coins)
	return true