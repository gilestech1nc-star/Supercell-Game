extends CharacterBody3D
class_name SupercellPlayerCharacter

@export_group("Movement")
@export var walk_speed := 5.2
@export var run_speed := 8.0
@export var ground_acceleration := 19.0
@export var ground_deceleration := 23.0
@export var air_acceleration := 7.0
@export var air_speed_multiplier := 0.72
@export var jump_velocity := 5.0
@export var gravity_strength := 9.8
@export var coyote_time := 0.12
@export var jump_buffer_duration := 0.14

var move_vector := Vector2.ZERO
var run_requested := false
var jump_buffer_time := 0.0
var coyote_time_left := 0.0
var camera_yaw := 0.0
var move_direction := Vector3.ZERO
var action_controller: CharacterActionController
var visual_root: Node3D
var _state_machine: StateMachine

const STATE_MACHINE_SCRIPT = preload("res://Game/scripts/adapted_controller/state_machine_script.gd")
const STATE_SCRIPTS := {
	"IdleState": preload("res://Game/scripts/adapted_controller/idle_state_script.gd"),
	"WalkState": preload("res://Game/scripts/adapted_controller/walk_state_script.gd"),
	"RunState": preload("res://Game/scripts/adapted_controller/run_state_script.gd"),
	"JumpState": preload("res://Game/scripts/adapted_controller/jump_state_script.gd"),
	"InairState": preload("res://Game/scripts/adapted_controller/inair_state_script.gd"),
	"LandState": preload("res://Game/scripts/adapted_controller/land_state_script.gd")
}

func _ready() -> void:
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50.0)
	var machine_node := Node.new()
	machine_node.name = "AdaptedThirdPersonStateMachine"
	machine_node.set_script(STATE_MACHINE_SCRIPT)
	machine_node.process_physics_priority = 1
	var idle_state: State
	for state_name in STATE_SCRIPTS:
		var state_node := Node.new()
		state_node.name = state_name
		state_node.set_script(STATE_SCRIPTS[state_name])
		machine_node.add_child(state_node)
		if state_name == "IdleState":
			idle_state = state_node as State
	machine_node.set("initial_state", idle_state)
	_state_machine = machine_node as StateMachine
	add_child(machine_node)

func set_control(input_vector: Vector2, sprinting: bool, jump_pressed: bool, camera_rotation_y: float) -> void:
	move_vector = input_vector.limit_length(1.0)
	run_requested = sprinting
	camera_yaw = camera_rotation_y
	if jump_pressed:
		jump_buffer_time = jump_buffer_duration

func update_timers(delta: float) -> void:
	if is_on_floor():
		coyote_time_left = coyote_time
	else:
		coyote_time_left = maxf(0.0, coyote_time_left - delta)
	jump_buffer_time = maxf(0.0, jump_buffer_time - delta)

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

func try_consume_jump() -> bool:
	if jump_buffer_time <= 0.0 or (not is_on_floor() and coyote_time_left <= 0.0):
		return false
	velocity.y = jump_velocity
	jump_buffer_time = 0.0
	coyote_time_left = 0.0
	return true

func move_ground(delta: float, speed: float) -> void:
	var strength := clampf(move_vector.length(), 0.0, 1.0)
	move_direction = (Basis(Vector3.UP, camera_yaw) * Vector3(move_vector.x, 0.0, move_vector.y)).normalized()
	var target := move_direction * speed * strength
	var acceleration := ground_acceleration if strength > 0.12 else ground_deceleration
	velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, acceleration * delta)

func move_air(delta: float) -> void:
	var strength := clampf(move_vector.length(), 0.0, 1.0)
	move_direction = (Basis(Vector3.UP, camera_yaw) * Vector3(move_vector.x, 0.0, move_vector.y)).normalized()
	var target := move_direction * walk_speed * air_speed_multiplier * strength
	velocity.x = move_toward(velocity.x, target.x, air_acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, air_acceleration * delta)

func apply_visual_rotation(delta: float) -> void:
	if visual_root == null or move_direction.length() < 0.08:
		return
	var target_angle := atan2(-move_direction.x, -move_direction.z)
	visual_root.rotation.y = rotate_toward(visual_root.rotation.y, target_angle, 11.0 * delta)

func play_locomotion(state: StringName) -> void:
	if action_controller != null:
		action_controller.play_locomotion(state)

func finish_physics_frame() -> void:
	move_and_slide()

func _process(delta: float) -> void:
	apply_visual_rotation(delta)
