extends Control

@onready var sell_button = $"."
@onready var update_button = $"../update"
@onready var result_label = $"../Player/Camera2D2/ResultLabel"
@onready var dialog_sound = $"../DialogSound"
@onready var seller_sound = $"../SellerSound"

func _ready():
	# Подключаем кнопки
	if sell_button:
		sell_button.pressed.connect(_on_sell_button_pressed)
	
	if update_button:
		update_button.pressed.connect(_on_update_button_pressed)
		update_button.text = "Улучшить удочку"
	else:
		print("Ошибка: кнопка улучшения не найдена!")
	
	# Создаем лейбл для сообщений если его нет
	if not result_label:
		result_label = Label.new()
		result_label.name = "ResultLabel"
		add_child(result_label)
		result_label.position = Vector2(200, 200)
		result_label.add_theme_font_size_override("font_size", 32)
	
	# Создаем AudioStreamPlayer узлы если их нет
	if not dialog_sound:
		dialog_sound = AudioStreamPlayer.new()
		dialog_sound.name = "DialogSound"
		add_child(dialog_sound)
		# Загружаем звук dialog
		var dialog_stream = load("res://sounds/dialog.ogg")  # или .wav, .mp3
		if dialog_stream:
			dialog_sound.stream = dialog_stream
		else:
			print("Ошибка: звук dialog не найден!")
	
	if not seller_sound:
		seller_sound = AudioStreamPlayer.new()
		seller_sound.name = "SellerSound"
		add_child(seller_sound)
		# Загружаем звук seller
		var seller_stream = load("res://sounds/seller.ogg")  # или .wav, .mp3
		if seller_stream:
			seller_sound.stream = seller_stream
		else:
			print("Ошибка: звук seller не найден!")
	
	update_upgrade_button_text()

func _on_update_button_pressed():
	print("Кнопка улучшения нажата!")
	# Проигрываем звук seller при улучшении
	if seller_sound:
		seller_sound.play()
	upgrade_rod()

func upgrade_rod():
	if not get_tree().root.has_node("GameData"):
		print("Ошибка: GameData не найден!")
		show_message("Ошибка данных!", Color.RED)
		return
	
	var game_data = get_tree().root.get_node("GameData")
	
	# Проверяем максимальный уровень
	if game_data.rod_level >= 3:
		show_message("Удочка уже максимального уровня!", Color.GOLD)
		return
	
	# Получаем цену текущего улучшения
	var upgrade_price = game_data.rod_upgrade_prices[game_data.rod_level]
	
	# Проверяем достаточно ли монет
	if game_data.coins < upgrade_price:
		show_message("Недостаточно монет!\nНужно: %d монет" % upgrade_price, Color.RED)
		return
	
	# Улучшаем удочку
	if game_data.upgrade_rod():
		var new_level = game_data.rod_level
		var bonus = new_level * game_data.rod_upgrade_bonus
		
		var message = "Удочка улучшена!\nУровень: %d/3\nБонус: -%d кликов\nОсталось монет: %d" % [new_level, bonus, game_data.coins]
		show_message(message, Color.GREEN)
		
		# Обновляем текст кнопки
		update_upgrade_button_text()
	else:
		show_message("Ошибка улучшения!", Color.RED)

func update_upgrade_button_text():
	if update_button and get_tree().root.has_node("GameData"):
		var game_data = get_tree().root.get_node("GameData")
		
		if game_data.rod_level >= 3:
			update_button.text = "Макс. уровень"
			update_button.disabled = true
		else:
			var upgrade_price = game_data.rod_upgrade_prices[game_data.rod_level]
			update_button.text = "Улучшить (%d монет)" % upgrade_price
			update_button.disabled = false

func _on_sell_button_pressed():
	# Проигрываем звук dialog при продаже
	if dialog_sound:
		dialog_sound.play()
	sell_all_fish()

func sell_all_fish():
	if not get_tree().root.has_node("GameData"):
		show_message("Ошибка данных!", Color.RED)
		return
	
	var game_data = get_tree().root.get_node("GameData")
	
	var total_income = 0
	var sold_fish = 0
	
	# Считаем общий доход
	for fish_name in game_data.fish_caught:
		var count = game_data.fish_caught[fish_name]
		if count > 0:
			var price = game_data.fish_prices[fish_name]
			var fish_income = count * price
			total_income += fish_income
			sold_fish += count
	
	if sold_fish == 0:
		show_message("Нечего продавать!\nСначала поймай рыбу!", Color.ORANGE)
		return
	
	# Добавляем монеты и обнуляем счетчик рыбы
	game_data.coins += total_income
	
	# Показываем результат продажи
	var message = "Продано %d рыб!\n+%d монет!\n\nВсего монет: %d" % [sold_fish, total_income, game_data.coins]
	show_message(message, Color.GOLD)
	
	# Обнуляем всю пойманную рыбу
	for fish_name in game_data.fish_caught:
		game_data.fish_caught[fish_name] = 0
	
	# Обновляем кнопку улучшения после продажи
	update_upgrade_button_text()

func show_message(text: String, color: Color):
	result_label.text = text
	result_label.add_theme_color_override("font_color", color)
	result_label.visible = true
	
	var timer = get_tree().create_timer(3.0)
	await timer.timeout
	result_label.visible = false
