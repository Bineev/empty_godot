extends PanelContainer

class_name Tooltip

@onready var title_label: Label = %title_label
@onready var description_label: Label = %description_label

func set_text(title: String, desc: String):
	title_label.text = title
	description_label.text = desc
	# В Godot 4 Control-узлам нужно время на пересчет размера
	await get_tree().process_frame
	pivot_offset = Vector2(0, size.y) # Чтобы она "росла" вверх
