# BattleManager.gd
extends Node

enum BattleState { START_BATTLE, PLAYER_TURN, ENEMY_TURN, WIN, LOSE }
var current_state: BattleState

@export var hand: Node # Ссылка на твой узел Hand
@export var enemy: Enemy # Позже сделаем массив для нескольких врагов

func _ready():
	start_battle()

func start_battle():
	# Находим кнопку по группе
	enemy = get_tree().get_first_node_in_group("enemies")
	var btn = get_tree().get_first_node_in_group("end_turn_button")
	if btn:
		# Если сигнал уже был подключен (например, при перезапуске боя), 
		# отключаем старый, чтобы не было двойного срабатывания
		if btn.pressed.is_connected(end_player_turn):
			btn.pressed.disconnect(end_player_turn)
			
		btn.pressed.connect(end_player_turn)
	current_state = BattleState.START_BATTLE
	print("Бой начался!")
	# Здесь можно перемешать колоду и добрать карты
	start_player_turn()

func start_player_turn():
	current_state = BattleState.PLAYER_TURN
	print("Ход игрока")
	# 1. Восстанавливаем энергию игрока (например, 3)
	# 2. Добираем 5 карт
	# 3. Активируем возможность перетаскивания карт
	
func end_player_turn():
	if current_state != BattleState.PLAYER_TURN: return
	
	print("Конец хода игрока")
	# 1. Сбрасываем оставшиеся карты из руки
	# 2. Переходим к ходу врага
	start_enemy_turn()

func start_enemy_turn():
	current_state = BattleState.ENEMY_TURN
	print("Ход врага")
	
	# Ждем небольшую паузу для красоты
	await get_tree().create_timer(1.0).timeout
	
	# Враг выполняет свое намерение
	if is_instance_valid(enemy):
		await enemy.execute_turn() 
	
	# После всех врагов — снова ход игрока
	start_player_turn()
