extends CharacterBody2D

## Life of the entity.  
## It will be reduced in each hit 
@export var life: int = 3

## Once the the target enters the detection range
## follows it even outside the detection range
@export var follow_lost_target: bool = false

## Movement speed
@export var speed: float = 60.0

## When an entity explodes, afects nearby entities.
## Turning that off in an instance, doesn't make it immune
## to other instances explosions.
@export var cascade_explosion: bool = true

## If cascade_explosion is on,
## it will have effect in anny other instance
## in this range
@export var cascade_explosion_distance: int = 30

## Scene group
@export var group: String = "Drones"

## Move horizontally 
@export var move_horizontally: bool = false

## Move vertically
@export var move_vertically: bool = false

## Patrol distance
@export var patrol_distance: float = 60.0

@onready var idle_sprite := $IdleAnimation
@onready var explosion_sprite := $ExplosionAnimation
@onready var patrol_origin: Vector2

var patrol_direction: int = 1 # right = 1, left = -1
var direction: Vector2
var target: CharacterBody2D

func _ready() -> void:
	explosion_sprite.hide()
	patrol_origin = position


func _physics_process(_delta: float) -> void:
	if target:
		var dir = (target.position - position).normalized()
		velocity = dir * speed
	else:
		watch_cycle()
	
	idle_sprite.flip_h = velocity.x > 0
		
	if not life:
		explode()
	
	move_and_slide()

func explode() -> void:
	explosion_sprite.show()
	explosion_sprite.play("Explosion")
	speed = 0
	
	idle_sprite.hide()
	
	await explosion_sprite.animation_finished
	
	chain_reaction()	
	queue_free()


func _on_detection_area_body_entered(target_found: CharacterBody2D) -> void:
	target = target_found


func _on_detection_area_body_exited(_target_lost: CharacterBody2D) -> void:
	if (!follow_lost_target):
		target = null
		_recompose_patrol()


func _on_explosion_zone_body_entered(_target_got: CharacterBody2D) -> void:
	explode()


func _get_drones_on_same_group() -> Array[Node]:
	return get_tree().get_nodes_in_group(group)

func _recompose_patrol() -> void:
	var dir = Vector2.ZERO
	
	if move_horizontally: dir.x = patrol_direction
	if move_vertically: dir.y = patrol_direction
	
	velocity = dir.normalized() * speed


func _patrol_horizontal() -> void:
	var offset: float = position.x - patrol_origin.x
	
	if patrol_direction == 1 and offset >= patrol_distance:
		patrol_direction = -1
	
	if patrol_direction == -1 and offset <= -patrol_distance:
		patrol_direction = 1
	
	velocity = Vector2(patrol_direction * speed, 0)


func _patrol_vertical() -> void:
	var offset: float = position.y - patrol_origin.y
	
	if patrol_direction == 1 and offset >= patrol_distance:
		patrol_direction = -1
	
	if patrol_direction == -1 and offset <= -patrol_distance:
		patrol_direction = 1
		
	velocity = Vector2(0, patrol_direction * speed)


func hit(damage: int = 1) -> void:
	life -= damage


func chain_reaction() -> void:
	if not cascade_explosion:
		return
			
	for drone in _get_drones_on_same_group():
		if position.distance_to(drone.position) < cascade_explosion_distance:
			drone.explode()


func watch_cycle() -> void:
	if move_horizontally:
		_patrol_horizontal()
	
	elif move_vertically:
		_patrol_vertical()
