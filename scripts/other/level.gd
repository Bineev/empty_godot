extends Node2D

class_name Level

@export var card_scene: PackedScene = preload("res://scenes/card.tscn")
@export var test_card_data: Resource = preload("res://resources/strike.tres") # Выбери любой готовый ресурс карты

@onready var hand: Node2D = %Hand


func _ready() -> void:
	# Ждем один кадр, чтобы всё инициализировалось
	await get_tree().process_frame
	test_spawn_cards(5) # Создаем 5 карт для теста

func test_spawn_cards(count: int) -> void:
	for i in range(count):
		var new_card = card_scene.instantiate()
		hand.add_child(new_card)
		
		# Передаем данные в карту, чтобы она не была пустой
		if new_card.has_method("set_card_data"):
			new_card.card_data = test_card_data
		
		# Даем руке команду пересчитать позиции
		# (Предположим, твоя функция называется именно так)
		hand.update_hand_positions() 
		
		# Маленькая задержка, чтобы увидеть, как они вылетают по одной
		await get_tree().create_timer(0.1).timeout
