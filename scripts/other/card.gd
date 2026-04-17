extends Node2D

class_name Card

@export var target_pos: Vector2 = Vector2.ZERO  # Сюда рука записывает позицию в веере
@export var lift_height: float = 30.0           # На сколько пикселей поднимать карту
@export var is_dragging: bool = false
var is_hovered: bool = false
var return_tween: Tween
var last_hovered_enemy: Enemy = null
# Порог розыгрыша (координата Y на экране). 
# Для экрана 540px значение 300-350 — это примерно середина.
var play_line_y: float = 350 

@onready var visual: Control = %visual
@export var data: CardData:
	set(value):
		data = value
		if is_node_ready():
			_update_ui()


@onready var shadow_texture: TextureRect = %shadow_texture
@onready var background_texture: NinePatchRect = %background_texture
@onready var title_label: Label = %title_label
@onready var cost_label: Label = %cost_label
@onready var art_texture: TextureRect = %art_texture
@onready var description_label: RichTextLabel = %description_label
@onready var type_label: Label = %type_label



func _ready() -> void:
	# Подключаем сигналы от Visual (так как это Control, он ловит мышь)
	visual.mouse_entered.connect(_on_mouse_entered)
	visual.mouse_exited.connect(_on_mouse_exited)
	visual.gui_input.connect(_on_gui_input)
	_update_ui()


func _on_gui_input(event: InputEvent) -> void:
	# Проверяем состояние менеджера через синглтон или ссылку
	if BattleManager.current_state != BattleManager.BattleState.PLAYER_TURN:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			start_dragging()
		else:
			stop_dragging()


func _input(event: InputEvent) -> void:
	if not is_dragging:
		return
		
	# Ловим отпускание кнопки ВЕЗДЕ, даже если мышь не над картой
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			stop_dragging()



func start_dragging():
	# Если кто-то уже тащит другую карту (мало ли), не даем схватить вторую
	if get_parent().dragging_card != null:
		return
		
	is_dragging = true
	z_index = 500 # Поднимаем очень высоко (у врага обычно 0-10)
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_parent().dragging_card = self # Сообщаем руке, что мы заняты
	get_parent().set_all_cards_interactive(false, self)
	if return_tween: return_tween.kill() # Прерываем возврат, если он шел


func set_inactive(disabled: bool):
	var tween = create_tween()
	if disabled:
		# Слегка затемняем и делаем прозрачнее
		tween.tween_property(visual, "modulate", Color(0.5, 0.5, 0.5, 0.7), 0.2)
	else:
		# Возвращаем в нормальное состояние
		tween.tween_property(visual, "modulate", Color(1, 1, 1, 1), 0.2)





# Card.gd

func _process(_delta: float) -> void:
	if is_dragging:
		global_position = get_global_mouse_position()
		
		# Проверяем, есть ли под нами враг
		var enemy = get_enemy_under_mouse()
		if enemy != last_hovered_enemy:
			# Убираем подсветку со старого врага
			if last_hovered_enemy:
				last_hovered_enemy.set_highlight(false)
			
			# Подсвечиваем нового
			if enemy:
				enemy.set_highlight(true)
			
			last_hovered_enemy = enemy

		if enemy:
			# Если над врагом — делаем карту полупрозрачной
			visual.modulate.a = lerp(visual.modulate.a, 0.4, 0.2)
			# Можно еще немного уменьшить, чтобы лучше видеть цель
			visual.scale = visual.scale.lerp(Vector2(0.6, 0.6), 0.2)
		else:
			# Если в пустом месте — возвращаем обычный вид
			visual.modulate.a = lerp(visual.modulate.a, 1.0, 0.2)
			visual.scale = visual.scale.lerp(Vector2(1.1, 1.1), 0.2)




func _on_mouse_entered() -> void:
	if is_dragging: return
	# Если в руке КТО-ТО уже тащится и это НЕ я — игнорируем наведение
	if get_parent().dragging_card != null and get_parent().dragging_card != self:
		return
	is_hovered = true
	# Поднимаем только визуальную часть
	var tween = create_tween().set_parallel(true)
	# Локальная позиция Visual относительно Card (Node2D)
	# Изначально она была -105, делаем -155, чтобы поднялась на 50 пикселей
	tween.tween_property(visual, "position:y", -155, 0.2).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(visual, "scale", Vector2(1.1, 1.1), 0.2)
	
	z_index = 10 # Выводим на передний план

func _on_mouse_exited() -> void:
	if is_dragging: return
	is_hovered = false
	var tween = create_tween().set_parallel(true)
	# Возвращаем в исходную точку (-105 — это половина высоты карты 210)
	tween.tween_property(visual, "position:y", -105, 0.2).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(visual, "scale", Vector2(1.0, 1.0), 0.2)
	
	z_index = 0


func _update_ui():
	if not data: return
	title_label.text = data.title
	description_label.text = data.description
	cost_label.text = str(data.cost)
	# Здесь же можно менять цвет рамки в зависимости от типа (атака/навык)
# Вызывается из скрипта руки


func return_to_hand(target_pos: Vector2, target_rot: float):
	# Убиваем старый твин, если он есть, чтобы не было конфликтов
	var tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(self, "global_position", target_pos, 0.2)
	tween.tween_property(self, "rotation_degrees", target_rot, 0.2)
	# Возвращаем визуал в центр, если он был поднят при наведении
	tween.tween_property(visual, "position", Vector2(-75, -105), 0.2)



func return_to_hand_and_update():
	if get_parent().has_method("update_hand_positions"):
		get_parent().update_hand_positions()

func play_card(target = null):
	# Если карта требует цель (врага) и цель передана
	if data.card_target_type == DataManager.CardTargetType.ENEMY and target:
		if target.has_method("take_damage"):
			# Берем значение урона из ресурса CardData
			target.take_damage(data.damage)
			print("Нанесено урона: ", data.damage, " врагу: ", target.name)
	
	# Если карта типа SELF (например, дает броню игроку)
	elif data.card_target_type == DataManager.CardTargetType.SELF:
		# Сюда добавим логику брони чуть позже
		print("Применен эффект на себя")

	# Анимация исчезновения карты (как мы делали раньше)
	var tween = create_tween().set_parallel(true)
	tween.tween_property(self, "global_position", global_position - Vector2(0, 100), 0.3)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.3)
	
	await tween.finished
	
	# Удаляем карту из руки и обновляем позиции оставшихся
	var parent_hand = get_parent()
	queue_free()
	
	if parent_hand and parent_hand.has_method("update_hand_positions"):
		# Используем call_deferred, чтобы рука обновилась после того, как узел удалится
		parent_hand.call_deferred("update_hand_positions")



func stop_dragging():
	if last_hovered_enemy:
		last_hovered_enemy.set_highlight(false)
		last_hovered_enemy = null
	is_dragging = false
	z_index = 0
	visual.mouse_filter = Control.MOUSE_FILTER_STOP # Возвращаем обратно
	get_parent().dragging_card = null
	get_parent().set_all_cards_interactive(true)
	
	if data.card_target_type == DataManager.CardTargetType.ENEMY:
		# Ищем врага под мышкой
		var enemy = get_enemy_under_mouse()
		if enemy:
			play_card(enemy)
		else:
			return_to_hand_and_update()
	else:
		# Для карт без цели оставляем проверку по высоте (линии розыгрыша)
		if global_position.y < play_line_y:
			play_card()
		else:
			return_to_hand_and_update()


func get_enemy_under_mouse():
	# Создаем параметры для физического луча (Raycast)
	var space_state = get_world_2d().direct_space_state
	var mouse_pos = get_global_mouse_position()
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = mouse_pos
	parameters.collide_with_areas = true # Важно, если враг — это Area2D
	
	var results = space_state.intersect_point(parameters)
	for result in results:
		var collider = result.collider
		# Проверяем, в группе ли врагов этот объект или его родитель
		if collider.is_in_group("enemies") or collider.get_parent().is_in_group("enemies"):
			return collider.get_parent() # Возвращаем самого врага
	return null
