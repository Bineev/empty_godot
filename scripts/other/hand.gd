extends Node2D

@export var hand_width: float = 400.0  # Ширина веера
@export var max_rotation_degree: float = 15.0  # Макс. наклон крайних карт
@export var vertical_curve: float = 20.0 # Насколько сильно "прогибается" дуга
@export var card_width = 150
@export var spacing = 50 # Расстояние между центрами карт
# Hand.gd
var dragging_card = null # Сюда будем записывать карту при захвате


func update_hand_positions():
	var cards = get_children()
	var count = cards.size()
	if count == 0: return

	# Расчет ширины и шага (как мы делали раньше)
	var current_spacing = spacing
	if (count - 1) * spacing > hand_width:
		current_spacing = hand_width / (count - 1)
	var total_width = (count - 1) * current_spacing
	var start_x = -total_width / 2.0

	for i in range(count):
		var card = cards[i]
			# Устанавливаем базовый порядок, ТОЛЬКО если карта в покое
		# КРИТИЧНО: Если карту тащат, не мешаем ей двигаться за мышью
		if card.is_dragging:
			continue

		# Вычисляем целевые значения
		var target_x = start_x + (i * current_spacing)
		var distance_from_center = abs(i - (count - 1) / 2.0)
		var target_y = distance_from_center * 15 
		var target_rot = (i - (count - 1) / 2.0) * 5

		# Превращаем локальные координаты руки в глобальные для карты
		var global_target_pos = global_position + Vector2(target_x, target_y)
		#card.z_index = i
		# Отправляем команде карте: "Лети сюда"
		card.return_to_hand(global_target_pos, target_rot)


# Hand.gd

# Эту функцию будем вызывать из карты
func set_all_cards_interactive(active: bool, exception_card: Node2D = null):
	for card in get_children():
		if card == exception_card:
			continue # Эту карту (которую тащим) не трогаем
		
		if card.has_method("set_inactive"):
			card.set_inactive(!active)
