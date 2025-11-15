extends Control

var score = 0
var time_left = 0
var target_score = 0
var game_active = false
var current_case = 0
var showing_result = false

var cases = [
	["Лещ", 15, 25, "Просто попробуй!"],
	["Клоуняка", 12, 40, "Уже интереснее"],
	["Тиляпия", 10, 60, "Нужно постараться"],
	["Карп", 8, 85, "Серьезный вызов"],
	["Сом", 6, 110, "Для самых быстрых"],
	["Мегаладон", 5, 130, "Почти невозможно!"]
]

@onready var score_label = $VBoxContainer/ScoreLabel
@onready var time_label = $VBoxContainer/TimeLabel
@onready var case_label = $VBoxContainer/CaseLabel
@onready var click_button = $VBoxContainer/ClickButton
@onready var result_label = $VBoxContainer/ResultLabel
@onready var case_buttons = $VBoxContainer/CaseButtons
@onready var fish_counter_label = $VBoxContainer/FishCounterLabel
@onready var coins_label = $VBoxContainer/CoinsLabel

func _ready():
	setup_text_styles()
	create_case_buttons()
	create_game_button()
	load_game_data()
	show_start_screen()

func setup_text_styles():
	set_label_style(score_label, 48)
	set_label_style(time_label, 36)
	set_label_style(case_label, 32)
	set_label_style(result_label, 42)
	set_label_style(fish_counter_label, 28)
	set_label_style(coins_label, 32)
	
	click_button.add_theme_font_size_override("font_size", 36)
	click_button.custom_minimum_size = Vector2(300, 100)

func set_label_style(label: Label, font_size: int):
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.BLACK)
	label.add_theme_color_override("font_outline_color", Color.WHITE)
	label.add_theme_constant_override("outline_size", 2)

func create_game_button():
	var game_button = Button.new()
	game_button.text = "Перейти в игру"
	game_button.custom_minimum_size = Vector2(250, 60)
	game_button.add_theme_font_size_override("font_size", 24)
	game_button.add_theme_color_override("font_color", Color.WHITE)
	game_button.add_theme_color_override("font_hover_color", Color.LIGHT_BLUE)
	
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color.BLUE
	normal_style.corner_radius_top_left = 10
	normal_style.corner_radius_top_right = 10
	normal_style.corner_radius_bottom_right = 10
	normal_style.corner_radius_bottom_left = 10
	
	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = Color.DARK_BLUE
	hover_style.corner_radius_top_left = 10
	hover_style.corner_radius_top_right = 10
	hover_style.corner_radius_bottom_right = 10
	hover_style.corner_radius_bottom_left = 10
	
	game_button.add_theme_stylebox_override("normal", normal_style)
	game_button.add_theme_stylebox_override("hover", hover_style)
	game_button.add_theme_stylebox_override("pressed", hover_style)
	
	game_button.pressed.connect(_on_game_button_pressed)
	case_buttons.add_child(game_button)

func _on_game_button_pressed():
	save_game_data()
	if ResourceLoader.exists("res://scenes/Game.tscn"):
		get_tree().change_scene_to_file("res://scenes/Game.tscn")
	elif ResourceLoader.exists("res://Game.tscn"):
		get_tree().change_scene_to_file("res://Game.tscn")
	else:
		result_label.text = "Ошибка: сцена Game не найдена!"
		result_label.visible = true

func _input(event):
	if game_active and event.is_action_pressed("ui_accept"):
		handle_click()
		get_viewport().set_input_as_handled()
	elif showing_result and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()

func create_case_buttons():
	for i in range(cases.size()):
		var button = Button.new()
		var fish_name = cases[i][0]
		button.text = fish_name
		button.custom_minimum_size = Vector2(200, 60)
		button.add_theme_font_size_override("font_size", 24)
		button.add_theme_color_override("font_color", Color.BLACK)
		button.pressed.connect(_on_case_button_pressed.bind(i))
		case_buttons.add_child(button)

func show_start_screen():
	game_active = false
	showing_result = false
	click_button.visible = false
	result_label.visible = false
	case_buttons.visible = true
	fish_counter_label.visible = true
	update_coins_display()
	update_fish_counter_display()
	case_label.text = "Разна рыба хороша, коль удочку нашла:"

func update_coins_display():
	if get_tree().root.has_node("GameData"):
		var game_data = get_tree().root.get_node("GameData")
		coins_label.text = "Монеты: %d" % game_data.coins

func update_fish_counter_display():
	if get_tree().root.has_node("GameData"):
		var game_data = get_tree().root.get_node("GameData")
		var counter_text = "Поймано рыбы:\n"
		var total_fish = 0
		
		# Добавляем информацию об улучшении удочки
		counter_text += "Удочка: ур. %d/3\n" % game_data.rod_level
		if game_data.rod_level > 0:
			counter_text += "Бонус: -%d кликов\n" % (game_data.rod_level * game_data.rod_upgrade_bonus)
		counter_text += "\n"
		
		for fish_name in game_data.fish_caught:
			var count = game_data.fish_caught[fish_name]
			total_fish += count
			if count > 0:
				var price = game_data.fish_prices[fish_name]
				counter_text += "%s: %d (%d монет)\n" % [fish_name, count, price]
		
		if total_fish == 0:
			counter_text = "Удочка: ур. %d/3\n\n" % game_data.rod_level
			counter_text += "Еще не поймано ни одной рыбы!\nНачни ловить!"
		else:
			counter_text += "\nВсего: %d рыб" % total_fish
		
		fish_counter_label.text = counter_text

func start_case(case_index):
	current_case = case_index
	var case = cases[case_index]
	var fish_name = case[0]
	var base_clicks = case[2]
	
	# Получаем модифицированное количество кликов с учетом улучшений
	if get_tree().root.has_node("GameData"):
		var game_data = get_tree().root.get_node("GameData")
		target_score = game_data.get_modified_clicks(base_clicks, fish_name)
	else:
		target_score = base_clicks
	
	time_left = case[1]
	score = 0
	game_active = true
	showing_result = false
	
	case_buttons.visible = false
	click_button.visible = true
	result_label.visible = false
	fish_counter_label.visible = false
	
	update_ui()
	
	# Показываем информацию о бонусе улучшений
	var bonus_text = ""
	if get_tree().root.has_node("GameData"):
		var game_data = get_tree().root.get_node("GameData")
		if game_data.rod_level > 0 and fish_name in ["Карп", "Сом", "Мегаладон"]:
			var bonus = game_data.rod_level * game_data.rod_upgrade_bonus
			bonus_text = "\nБонус удочки: -%d кликов" % bonus
	
	case_label.text = "Рыба: %s\n%s\nНужно кликов: %d%s\nВремя: %d сек" % [case[0], case[3], target_score, bonus_text, case[1]]
	
	start_timer()

func start_timer():
	while time_left > 0 and game_active:
		await get_tree().create_timer(1.0).timeout
		if game_active:
			time_left -= 1
			update_ui()
	
	if game_active:
		end_game()

func _on_click_button_pressed():
	handle_click()

func handle_click():
	if game_active:
		score += 1
		update_ui()
		animate_click()
		
		if score >= target_score:
			victory()

func _on_case_button_pressed(case_index):
	start_case(case_index)

func update_ui():
	score_label.text = "Кликов: %d/%d" % [score, target_score]
	time_label.text = "Время: %d сек" % time_left
	
	var progress = float(score) / float(target_score)
	if progress < 0.3:
		score_label.add_theme_color_override("font_color", Color.RED)
	elif progress < 0.7:
		score_label.add_theme_color_override("font_color", Color.ORANGE)
	else:
		score_label.add_theme_color_override("font_color", Color.GREEN)

func animate_click():
	var tween = create_tween()
	tween.tween_property(click_button, "scale", Vector2(0.9, 0.9), 0.05)
	tween.tween_property(click_button, "scale", Vector2(1.0, 1.0), 0.05)
	
	var score_tween = create_tween()
	score_tween.tween_property(score_label, "scale", Vector2(1.1, 1.1), 0.05)
	score_tween.tween_property(score_label, "scale", Vector2(1.0, 1.0), 0.05)

func victory():
	game_active = false
	showing_result = true
	var case = cases[current_case]
	var fish_name = case[0]
	
	if get_tree().root.has_node("GameData"):
		var game_data = get_tree().root.get_node("GameData")
		game_data.fish_caught[fish_name] += 1
		var caught_count = game_data.fish_caught[fish_name]
		
		result_label.text = "ЙООООООУУУУУ! 🏆\nРыбка '%s' поймана!\nВсего поймано: %d\nОсталось времени: %d сек\n\n(Автоматический возврат через 3 сек)" % [fish_name, caught_count, time_left]
		update_fish_counter_display()
	else:
		result_label.text = "ЙООООООУУУУУ! 🏆\nРыбка '%s' поймана!\nОсталось времени: %d сек\n\n(Автоматический возврат через 3 сек)" % [fish_name, time_left]
	
	result_label.add_theme_color_override("font_color", Color.GREEN)
	result_label.visible = true
	
	await get_tree().create_timer(3.0).timeout
	show_start_screen()

func end_game():
	game_active = false
	showing_result = true
	result_label.text = "МУХЕХЕХЕХЕ! ⏰\nТы накликал: %d/%d\n\n(Автоматический возврат через 3 сек)" % [score, target_score]
	result_label.add_theme_color_override("font_color", Color.RED)
	result_label.visible = true
	
	await get_tree().create_timer(3.0).timeout
	show_start_screen()

func save_game_data():
	update_coins_display()
	update_fish_counter_display()

func load_game_data():
	if get_tree().root.has_node("GameData"):
		update_coins_display()
		update_fish_counter_display()
