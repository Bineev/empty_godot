extends CanvasLayer

# Ссылка на сцену подсказки (создадим её следующим шагом)
@onready var tooltip_scene = preload("res://scenes/tooltip.tscn")
var current_tooltip = null

func _ready():
	# TooltipManager всегда должен быть выше всех остальных интерфейсов
	layer = 100 

func show_tooltip(title: String, description: String, pos: Vector2):
	# Если подсказка уже есть, просто обновляем её
	if not current_tooltip:
		current_tooltip = tooltip_scene.instantiate()
		add_child(current_tooltip)
	
	current_tooltip.set_text(title, description)
	current_tooltip.show()
	
	# Размещаем подсказку с небольшим смещением от курсора/иконки
	_update_position(pos)

func hide_tooltip():
	if current_tooltip:
		current_tooltip.hide()

func _update_position(pos: Vector2):
	if not current_tooltip: return
	
	# Сдвигаем подсказку вправо-вверх относительно объекта
	var offset = Vector2(20, -20)
	var final_pos = pos + offset
	
	# ОГРАНИЧЕНИЕ ЭКРАНА (960x540)
	# Чтобы подсказка не улетала за правый или верхний край
	var screen_size = get_viewport().get_visible_rect().size
	
	# Если упираемся в правый край — перекидываем подсказку влево от объекта
	if final_pos.x + current_tooltip.size.x > screen_size.x:
		final_pos.x = pos.x - current_tooltip.size.x - 20
		
	# Если упираемся в верх — сдвигаем вниз
	if final_pos.y < 0:
		final_pos.y = 10
		
	current_tooltip.global_position = final_pos
