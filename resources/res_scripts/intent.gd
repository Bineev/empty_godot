# Intent.gd
extends Resource

class_name Intent


@export var intent_type: DataManager.IntentType
@export var icon: Texture2D
@export var title: String = "Атака"
@export_multiline var description: String = "Враг собирается нанести урон."

# Функция для генерации текста подсказки с учетом чисел (например, урона)
func get_description(value: int = 0) -> String:
	if intent_type == DataManager.IntentType.ATTACK:
		return "Враг нанесет [color=red]%d[/color] урона." % value
	return description
