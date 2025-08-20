extends RigidBody2D
class_name PlayerShip

var selection_scene: PackedScene = ResourceLoader.load("res://selection/selection.tscn")
var drone_scene: PackedScene = ResourceLoader.load("res://drone/drone.tscn")

@export var thrust_force = 300.0
@export var dampening_force = 1.0
@export var rotation_speed = 3.0
@export var max_health: float = 1000.0
@export var max_storage: float = 1000.0

var damagable = Damagable.new(self, max_health)
var inventory = Inventory.new(max_storage)

# engines indexes
#    0   1   
# 5         2
#    4   3

var engineMasks: Array[int] = [0x000001, 0x000010, 0x000100, 0x001000, 0x010000, 0x100000]
var engineNodes: Array[Node]

var turning_left: int = 0x001001
var turning_right: int = 0x010010
var thrusting_up: int = 0x011000
var thrusting_down: int = 0x000011
var thrusting_left: int = 0x000100
var thrusting_right: int = 0x100000
	
var engines_thrusting: int = 0x000000

var is_dampening_toggle: bool = false

var marker: Selection = null
#var inventory_ui: Control = preload("res://inventory_ui.tscn").instantiate()
	
func _ready():
	engineNodes = [$EngineTopLeft, $EngineTopRight, $EngineRight, $EngineBottomRight, $EngineBottomLeft, $EngineLeft]
	$DroneSpawner.body_entered.connect(_on_drone_spawner_body_endeter)
	
	inventory.add_resource(Inventory.ResourceType.IRON_ORE, 10)
	inventory.add_resource(Inventory.ResourceType.COPPER_ORE, 10)
	inventory.add_resource(Inventory.ResourceType.PLATINUM_ORE, 10)

func node_is_on_screen(node: Node2D) -> bool:
	var camera = get_viewport().get_camera_2d()
	var viewport_rect = Rect2(camera.global_position - get_viewport_rect().size / 2, get_viewport_rect().size)
	var global_pos = node.get_global_position()

	return viewport_rect.has_point(global_pos)

func get_closest_object() -> Node2D:
	var closest_object = null
	var min_distance = INF
	var my_pos = global_position
	var interactive = get_tree().get_nodes_in_group("interactive")

	for interactiveObject in interactive:
		if node_is_on_screen(interactiveObject):
			var dist = my_pos.distance_to(interactiveObject.global_position)
			if dist < min_distance:
				min_distance = dist
				closest_object = interactiveObject

	return closest_object

func show_marker(target: Node2D) -> void:
	if !is_instance_valid(marker):
		marker = selection_scene.instantiate()
		marker.visible = false
		get_tree().current_scene.add_child(marker)

	marker.target = target
	marker.update_corners(50.0)
	await get_tree().process_frame
	marker.visible = true

func hide_marker() -> void:
	if is_instance_valid(marker):
		marker.target = null
		marker.visible = false

func process_marker():
	if(Input.is_action_just_pressed("gsme_select_target_nearest")):
		show_marker(get_closest_object())
		
	if(Input.is_action_just_pressed("game_select_deselect")):
		hide_marker()
		
	if(Input.is_action_just_pressed("game_interact")):
		spawn_drone()

func _process(delta: float) -> void:
	process_marker()

func process_movement():
	engines_thrusting = 0x000000
	
	if Input.is_action_pressed("game_up"):
		# Apply force in the direction the spaceship is facing
		apply_force(transform.y * -thrust_force)
		engines_thrusting = engines_thrusting | thrusting_up
		
	if Input.is_action_pressed("game_down"):
		# Apply force in the direction the spaceship is facing
		apply_force(transform.y * thrust_force)
		engines_thrusting = engines_thrusting | thrusting_down

	if Input.is_action_pressed("game_left"):
		# Apply force in the direction the spaceship is facing
		apply_force(transform.x * -thrust_force)
		engines_thrusting = engines_thrusting | thrusting_left

	if Input.is_action_pressed("game_right"):
		# Apply force in the direction the spaceship is facing
		apply_force(transform.x * thrust_force)
		engines_thrusting = engines_thrusting | thrusting_right

	if Input.is_action_pressed("game_roll_left"):
		# Apply force in the direction the spaceship is facing
		apply_torque(-thrust_force)
		engines_thrusting = engines_thrusting | turning_left

	if Input.is_action_pressed("game_roll_right"):
		# Apply force in the direction the spaceship is facing
		apply_torque(thrust_force)
		engines_thrusting = engines_thrusting | turning_right

func process_dampening():
	if Input.is_action_pressed("game_momentum_dump_toggle"):
		is_dampening_toggle = !is_dampening_toggle

	if Input.is_action_pressed("game_momentum_dump") or is_dampening_toggle:
		linear_damp = dampening_force
		angular_damp = dampening_force
	else:
		linear_damp = 0
		angular_damp = 0

func process_engines():
	engineNodes[0].set_thrust(int((engineMasks[0] & engines_thrusting) != 0))
	engineNodes[1].set_thrust(int((engineMasks[1] & engines_thrusting) != 0))
	engineNodes[2].set_thrust(int((engineMasks[2] & engines_thrusting) != 0))
	engineNodes[3].set_thrust(int((engineMasks[3] & engines_thrusting) != 0))
	engineNodes[4].set_thrust(int((engineMasks[4] & engines_thrusting) != 0))
	engineNodes[5].set_thrust(int((engineMasks[5] & engines_thrusting) != 0))

func _physics_process(delta):
	process_movement()
	process_dampening()
	process_engines()
	process_drone()

func take_collision_damage(speed: float, position: Vector2) -> void:
	var collision_damage = damagable.create_collision_attack(speed)
	damagable.recieve_attack(collision_damage, position, Color(1, 0, 0))

var contacted_colliders = {}

func collided_already(collider_id: Variant) -> bool:
	return contacted_colliders.has(collider_id)

func register_collision(collider_id: Variant) -> void:
	contacted_colliders[collider_id] = true
	await get_tree().create_timer(1.0).timeout;
	contacted_colliders.erase(collider_id)

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var count = state.get_contact_count()
	for i in range(count):
		var collider = state.get_contact_collider_object(i)
		if collider:
			var collider_id = collider.get_instance_id()
			if not collided_already(collider_id):
				var shipSpeed = state.linear_velocity
				var obstacleSpeed = state.get_contact_collider_velocity_at_position(i)
				var velocity = obstacleSpeed - shipSpeed
				var damage: float = velocity.distance_to(Vector2.ZERO)
				var damagePosition: Vector2 = state.get_contact_local_position(i)
				take_collision_damage(damage, damagePosition)
				register_collision(collider_id)
				#health -= randf()*10.0
				#prevColliders.append(collider.name)
				# Reset after cooldown

# drone spawning
var drones_in_field: Array[Drone] = []
var drones_going_home: Array[Drone] = []

func spawn_drone():
	if(marker and marker.target):
		var drone: Drone = drone_scene.instantiate()
		drone.position = Vector2($DroneSpawner.global_position)
		get_tree().current_scene.add_child(drone)
		drone.initialize($DroneSpawner, marker.target)
		drones_in_field.append(drone)
		
func object_dot(node: Node2D) -> float:
	var from = global_position
	var to = node.global_position

	var local_down = transform.y.normalized()  # "Down" direction of node_a
	var direction = (to - from).normalized()

	var dot = direction.dot(local_down)

	return dot;

func process_drone():
	for drone in drones_in_field:
		if drone.target == $DroneSpawner:
			drones_in_field.erase(drone)
			drones_going_home.append(drone)

func _on_drone_spawner_body_endeter(body: Node) -> void:
	if body is Drone and drones_going_home.find(body) != -1:
		var drone = body as Drone
		var new_resources = drone.inventory.retrive_all_resources()
		for type in new_resources:
			inventory.add_resource(type, new_resources[type])
		drones_going_home.erase(drone)
		drone.queue_free()
