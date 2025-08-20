class_name Drone
extends RigidBody2D

enum DroneState {FLY_TO_TARGET, EXTRACT, FLY_TO_MOTHERSHIP}

var attacker = Attacker.new(self, [DamageInfo.new(10.0, 1.0, DamageInfo.DamageType.DRILL)])

@export var reach: float = 20.0

@export var max_speed: float = 150.0
@export var min_speed: float = 30.0
@export var speed_factor: float = 0.8
@export var acceleration: float = .05
@export var rotation_speed: float = 1.0
@export var fire_cooldown: float = 0.5
@export var max_target_distance: float = 30.0

@onready var drill: RayCast2D = $Drill
@onready var drilling_cooldown_timer: Timer = $DrillingCooldown

@export var max_storage = 100
var inventory = Inventory.new(max_storage)

var current_state: DroneState = DroneState.FLY_TO_TARGET
var target: Node2D
var parent_ship: Node2D
var anchor: Node2D
var velocity := Vector2.ZERO

#
func _ready():
	# Set up laser beam
	drill.enabled = false

	## Set up timers
	drilling_cooldown_timer.one_shot = true
	drilling_cooldown_timer.wait_time = fire_cooldown

func initialize(parent: Node2D, initial_target: Node2D = null):
	await get_tree().process_frame
	parent_ship = parent
	if initial_target:
		set_target(initial_target)
#
func set_target(new_target: Node2D):
	target = new_target
	if target:
		# Start moving to target
		current_state = DroneState.FLY_TO_TARGET

func _physics_process(delta):
	match current_state:
		DroneState.FLY_TO_TARGET:
			_handle_fly_to_target(delta)
		DroneState.EXTRACT:
			_handle_drilling(delta)
#
func _handle_fly_to_target(delta):
	if !target:
		return_to_parent()
		return

	var target_position = target.global_position
	var direction = global_position.direction_to(target_position)
	var distance = global_position.distance_to(target_position)
	
	# Calculate path to target
	if distance < max_target_distance:
		# If we've reached the target or are close enough
		transition_to_state(DroneState.EXTRACT)
		return
	else:
		var to_target = target.global_position - global_position

		if distance > 1.0:
			var desired_speed = clamp(distance * speed_factor, min_speed, max_speed)
			var desired_velocity = to_target.normalized() * desired_speed

			# Smoothly steer velocity
			linear_velocity = linear_velocity.lerp(desired_velocity, acceleration)

			# Calculate desired angle
			var desired_angle = linear_velocity.angle()

			# Compute angle difference
			var angle_diff = wrapf(desired_angle - rotation, -PI, PI)

			# If missile is facing backwards, increase turning speed
			var forward = Vector2.RIGHT.rotated(rotation)
			var left = Vector2.UP.rotated(rotation)
			var right = Vector2.DOWN.rotated(rotation)
			var facing_dot = forward.dot(linear_velocity.normalized())

			var turn_speed = rotation_speed
			if facing_dot < 0.0:
				# Going backwards → turn faster
				turn_speed *= 3.0

			# Clamp how much we can turn this frame
			var max_step = turn_speed * delta
			angle_diff = clamp(angle_diff, -max_step, max_step)

			rotation += angle_diff

			# Force velocity purely forward to avoid drift
			#forward = Vector2.RIGHT.rotated(rotation)
			linear_velocity = forward * linear_velocity.length()
			
			$EngineMain.set_thrust(forward.dot(linear_velocity) / max_speed)
			$EngineLeft.set_thrust(right.dot(linear_velocity) / max_speed)
			$EngineRight.set_thrust(left.dot(linear_velocity) / max_speed)
		else:
			linear_velocity = linear_velocity.lerp(Vector2.ZERO, acceleration)
			
		

func _handle_drilling(delta):
	if !target or global_position.distance_to(target.global_position) > max_target_distance:
		return_to_parent()
		return

	linear_velocity = linear_velocity.lerp(Vector2.ZERO, acceleration) # slow down to zero
	$EngineMain.set_thrust(0)
	$EngineLeft.set_thrust(0)
	$EngineRight.set_thrust(0)
	# Aim at target
	var direction = global_position.direction_to(target.global_position)
	_face_direction(direction, delta)

	# Update laser beam direction
	drill.target_position = drill.to_local(target.global_position)

	# Fire laser if cooled down
	if drilling_cooldown_timer.is_stopped():
		_drilling()

func create_anchor():
	var distance_ratio = 0.5 #TODO: later change to value based on scanning data
	var joint = PinJoint2D.new()
	joint.node_a = self.get_path()
	joint.node_b = target.get_path()
	joint.position = Vector2(
		lerpf(self.position.x, target.position.x, distance_ratio),
		lerpf(self.position.y, target.position.y, distance_ratio)
	)
	anchor = joint
	get_tree().root.add_child(joint)  # or add to a common parent node

func remove_anchor():
	if anchor:
		anchor.queue_free()
		anchor = null

func transition_to_state(new_state: DroneState):
	# Clean up current state
	match current_state:
		DroneState.EXTRACT:
			drill.enabled = false

	# Set new state
	current_state = new_state

	# Initialize new state
	match current_state:
		DroneState.EXTRACT:
			create_anchor()
			drill.enabled = true
		DroneState.FLY_TO_TARGET:
			drill.enabled = false
			remove_anchor()
#
func _drilling():
	if drill.is_colliding():
		var collider = drill.get_collider()
		if collider == target and "damagable" in target:
			var damagable: Damagable = target.damagable
			if !inventory.is_full():
				var damage_dealt = attacker.attack(damagable)
				
				var names = Inventory.ResourceType.keys()
				
				var collected = 0
				while collected < damage_dealt:
					var current = RandomNumberGenerator.new().randi_range(0, damage_dealt)
					if collected + current > damage_dealt:
						current = damage_dealt - collected
					var random_name = names.pick_random()
					inventory.add_resource(Inventory.ResourceType[random_name], current)
					collected += current
				
				$AsteroidFragments.emitting = false
				$AsteroidFragments.restart()
				$AsteroidFragments.emitting = true
			else:
				return_to_parent()
	# Start cooldown
	drilling_cooldown_timer.start()
#
func return_to_parent():
	if parent_ship:

		transition_to_state(DroneState.FLY_TO_TARGET)

		# Set navigation to parent ship
		target = parent_ship

func _face_direction(direction: Vector2, delta: float):
	if direction == Vector2.ZERO:
		return

	var target_transform = transform.looking_at(global_position + direction)
	transform = transform.interpolate_with(target_transform, rotation_speed * delta)
	
func apply_initial_force(force: Vector2) -> void:
	apply_central_force(force)
