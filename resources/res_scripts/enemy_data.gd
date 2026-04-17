# EnemyData.gd
extends Resource

class_name EnemyData

@export_group("Visuals")
@export var name: String = "Враг"
@export var sprite_texture: Texture2D
@export var scale: float = 1.0
@export var base_damage : float

@export_group("Stats")
@export var max_hp: int = 50

@export_group("AI")
# Список ресурсов Intent, которые этот враг может использовать
@export var possible_intents: Array[Intent] = []
