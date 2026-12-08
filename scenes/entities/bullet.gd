extends Area2D

var direction: Vector2

## Movement speed
@export var speed: float = 300.0

@onready var sprite := $Sprite

func setup(pos: Vector2, dir: Vector2):
	position = pos
	direction = dir


func _ready() -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.5).from(Vector2.ZERO)


func _physics_process(delta: float) -> void:
	position += speed * direction * delta


func _on_collision(body: Node2D) -> void:
	if body.has_method('hit'):
		body.hit()
		
	queue_free()
