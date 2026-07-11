extends CharacterBody2D

@export var speed: float = 300.0
@onready var interaction_pivot: Node2D = $InteractionPivot
@onready var interaction_ray: RayCast2D = $InteractionPivot/InteractionRay

const RAY_LENGTH: float = 128.0

func _ready() -> void:
	if Global.next_spawn_point != "":
		var spawn_node = get_tree().current_scene.find_child(Global.next_spawn_point, true, false)
		if spawn_node and spawn_node is Marker2D:
			global_position = spawn_node.global_position
		Global.next_spawn_point = ""

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()
	_update_interaction_ray_direction(direction)
	#Обработка взаимодействия лицом к лицу по ПКМ
	if Input.is_action_just_pressed("mouse_click") and interaction_ray.is_colliding():
		var target = interaction_ray.get_collider()
		if target and target.has_method("interact"):
			target.interact()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory") and Global.ui_manager:
		Global.ui_manager.toggle_backpack()


func _update_interaction_ray_direction(dir: Vector2) -> void:
	if dir == Vector2.ZERO: 
		return
	# Жесткий поворот луча на 4 стороны в зависимости от вектора движения
	if abs(dir.x) > abs(dir.y):
		interaction_ray.target_position = Vector2(RAY_LENGTH, 0) if dir.x > 0 else Vector2(-RAY_LENGTH, 0)
	else:
		interaction_ray.target_position = Vector2(0, RAY_LENGTH) if dir.y > 0 else Vector2(0, -RAY_LENGTH)
