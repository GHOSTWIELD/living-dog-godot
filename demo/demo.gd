extends Node2D
## Click a dog to pet it. The slider sets the mood of all three.

@onready var dogs: Array[LivingDog] = [$Golden, $Chocolate, $Grey]


func _ready() -> void:
	$UI/Mood.value_changed.connect(_on_mood_changed)


func _on_mood_changed(value: float) -> void:
	for dog in dogs:
		dog.happiness = value


func _draw() -> void:
	draw_rect(Rect2(-2000, -2000, 5000, 2380), Color("bfe8d6"))
	draw_rect(Rect2(-2000, 380, 5000, 2000), Color("8ccf9b"))
