extends Node

# Глобальные данные для обмена между сценами
var fish_caught = {
	"Лещ": 0,
	"Клоуняка": 0,
	"Тиляпия": 0,
	"Карп": 0,
	"Сом": 0,
	"Мегаладон": 0
}

var fish_prices = {
	"Лещ": 5,
	"Клоуняка": 8,
	"Тиляпия": 12,
	"Карп": 17,
	"Сом": 22,
	"Мегаладон": 26
}

var coins = 0

# Система улучшений
var rod_level = 0  # 0 - нет улучшений, 1 - первое, 2 - второе, 3 - третье
var rod_upgrade_prices = [20, 60, 100]  # Цены улучшений
var rod_upgrade_bonus = 15  # На сколько снижаем клики за улучшение

func _ready():
	print("=== GameData загружен ===")
	print("Монеты: ", coins)
	print("Уровень удочки: ", rod_level)
	print("Рыба: ", fish_caught)

# Функция для улучшения удочки
func upgrade_rod() -> bool:
	if rod_level >= 3:
		return false  # Максимальный уровень
	
	if coins >= rod_upgrade_prices[rod_level]:
		coins -= rod_upgrade_prices[rod_level]
		rod_level += 1
		print("Удочка улучшена до уровня ", rod_level)
		return true
	else:
		print("Недостаточно монет для улучшения")
		return false

# Функция для получения модифицированного количества кликов
func get_modified_clicks(base_clicks: int, fish_name: String) -> int:
	# Улучшения работают только для Карпа, Сома и Мегаладона
	var hard_fish = ["Карп", "Сом", "Мегаладон"]
	
	if fish_name in hard_fish and rod_level > 0:
		var bonus = rod_level * rod_upgrade_bonus
		var modified_clicks = base_clicks - bonus
		return max(modified_clicks, 10)  # Минимум 10 кликов
	else:
		return base_clicks
