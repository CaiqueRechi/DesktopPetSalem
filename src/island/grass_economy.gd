extends Resource
class_name GrassEconomy

signal stockChanged(total: int, delta: int)

var grassStock := 0
var totalGrassCut := 0

func collect(amount: int) -> void:
	if amount <= 0:
		return
	grassStock += amount
	totalGrassCut += amount
	stockChanged.emit(grassStock, amount)

func applyDictionary(data: Dictionary) -> void:
	grassStock = maxi(0, int(data.get("grass_stock", grassStock)))
	totalGrassCut = maxi(grassStock, int(data.get("total_grass_cut", totalGrassCut)))
	stockChanged.emit(grassStock, 0)

func toDictionary() -> Dictionary:
	return {
		"grass_stock": grassStock,
		"total_grass_cut": totalGrassCut
	}
