extends Resource
class_name CardData


@export_group("Visuals")
@export var title: String = "Новая карта"
@export_multiline var description: String = ""
@export var icon: Texture2D


@export_group("Stats")
@export var cost: int = 1
@export var damage: int = 0
@export var block: int = 0


@export_group("Special")
@export var card_type: DataManager.CardType
@export var card_target_type: DataManager.CardTargetType
@export var card_status_types: Array[DataManager.CardStatusType]
