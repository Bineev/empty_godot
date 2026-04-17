# IntentDisplay.gd
extends TextureRect

@onready var intention_label: Label = %intention_label

var current_intent: Intent
var current_value: int = 0

func update_intent(intent: Intent, value: int = 0):
	current_intent = intent
	current_value = value
	
	texture = intent.icon
	
	if value > 0:
		intention_label.text = str(value)
		intention_label.show()
	else:
		intention_label.hide()

# Логика подсказки
func _ready():
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _on_mouse_entered():
	if current_intent:
		var full_desc = current_intent.get_description(current_value)
		TooltipManager.show_tooltip(current_intent.title, full_desc, global_position)

func _on_mouse_exited():
	TooltipManager.hide_tooltip()
