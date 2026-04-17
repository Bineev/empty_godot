extends Node2D

class_name Enemy

@export var max_hp: int = 50
var current_hp: int
# В Enemy.gd

@export var data: EnemyData = preload("res://resources/rat.tres")

@export var attack_intent: Intent # Закинь сюда ресурс "Атака"
@export var block_intent: Intent  # Закинь сюда ресурс "Броня"


@onready var art_sprite: Sprite2D = %art_sprite
@onready var collision_enemy: CollisionShape2D = %collision_enemy
@onready var health_bar: ProgressBar = %health_bar
@onready var health_label: Label = %health_label
@onready var intention_texture: TextureRect = %intention_texture
@onready var status_container: HBoxContainer = %status_container
@onready var intention_label: Label = %intention_label

func _ready():
	if data:
		apply_enemy_data()
	add_to_group("enemies") # На всякий случай дублируем кодом
	current_hp = max_hp
	await get_tree().process_frame 
	update_hp_ui()
	setup_collision_from_sprite()
	setup_ui_positions()
	decide_move()

func apply_enemy_data():
	art_sprite.texture = data.sprite_texture
	art_sprite.scale = Vector2(data.scale, data.scale)
	max_hp = data.max_hp
	current_hp = max_hp
	# Можно добавить изменение цвета или других параметров


func take_damage(amount: int):
	current_hp = clampi(current_hp - amount, 0, max_hp)
	update_hp_ui()
	
	# "Сочная" анимация получения урона (тряска)
	var tween = create_tween()
	tween.tween_property(art_sprite, "position:x", 5, 0.05)
	tween.tween_property(art_sprite, "position:x", -5, 0.05)
	tween.tween_property(art_sprite, "position:x", 0, 0.05)
	
	if current_hp <= 0:
		die()

func update_hp_ui():
	health_bar.max_value = max_hp
	health_bar.value = current_hp
	health_label.text = str(current_hp) + " / " + str(max_hp)

func die():
	# Анимация смерти (растворение)
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	await tween.finished
	queue_free()


func setup_collision_from_sprite() -> void:
	if art_sprite.texture:
		# 1. Получаем размер текстуры с учетом масштаба (scale) спрайта
		var texture_size = art_sprite.texture.get_size() * art_sprite.scale
		
		# 2. Создаем или получаем прямоугольную форму
		# ВАЖНО: Мы создаем уникальный ресурс (.duplicate()), 
		# чтобы изменение одного врага не меняло всех остальных
		var rect_shape = RectangleShape2D.new()
		rect_shape.size = texture_size
		
		# 3. Назначаем форму коллизии
		collision_enemy.shape = rect_shape
		
		# 4. Если спрайт смещен (Offset), смещаем и коллизию
		if art_sprite.centered:
			collision_enemy.position = Vector2.ZERO
		else:
			collision_enemy.position = texture_size / 2

func decide_move():
	if data.possible_intents.size() > 0:
		# Выбираем случайное намерение из списка ресурса
		var random_intent = data.possible_intents.pick_random()
		# Для примера ставим фиксированный урон 10, 
		# позже добавим расчет урона в самом ресурсе Intent
		intention_texture.update_intent(random_intent, data.base_damage)


# В Enemy.gd
func execute_turn():
	# Проигрываем анимацию атаки (например, рывок вперед)
	var tween = create_tween()
	tween.tween_property(self, "position:x", position.x - 40, 0.2)
	tween.tween_property(self, "position:x", position.x, 0.2)
	
	await tween.finished
	
	# Наносим урон игроку (логику игрока сделаем следующим шагом)
	print("Враг наносит урон!")
	
	# Выбираем новое намерение на следующий ход
	decide_move()


func setup_ui_positions() -> void:
	if not art_sprite.texture: return
	
	# Ждем, чтобы размеры Control-узлов обновились
	await get_tree().process_frame
	
	var sprite_size = art_sprite.texture.get_size() * art_sprite.scale
	var hp_bar = health_bar
	var intent = intention_texture
	hp_bar.custom_minimum_size = Vector2(sprite_size.x, 20)
	
	# Определяем Y-координаты верха и низа спрайта
	var top_y: float
	var bottom_y: float
	
	if art_sprite.centered:
		top_y = -(sprite_size.y / 2.0)
		bottom_y = (sprite_size.y / 2.0)
	else:
		top_y = -sprite_size.y
		bottom_y = 0 # Спрайт растет от 0 вниз
	
	# --- ХП-БАР (ПОД ВРАГОМ) ---
	# Ставим под подошву с небольшим отступом
	hp_bar.position.y = bottom_y + 30 
	hp_bar.position.x = -hp_bar.custom_minimum_size.x / 2.0
	
	# --- НАМЕРЕНИЕ (НАД ВРАГОМ) ---
	# Ставим над макушкой
	intent.position.y = top_y - intent.custom_minimum_size.y - 10
	intent.position.x = -intent.custom_minimum_size.x / 2.0


# Enemy.gd

func set_highlight(active: bool):
	var tween = create_tween()
	if active:
		# Делаем врага ярко-белым или просто светлее
		tween.tween_property(art_sprite, "modulate", Color(1.5, 1.5, 1.5), 0.1)
	else:
		# Возвращаем обычный цвет
		tween.tween_property(art_sprite, "modulate", Color(1, 1, 1), 0.1)
