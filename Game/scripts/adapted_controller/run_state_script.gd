extends State
class_name RunState

var state_name := "Run"
var play_char: SupercellPlayerCharacter

func enter(char_ref: CharacterBody3D) -> void:
	play_char = char_ref as SupercellPlayerCharacter
	play_char.play_locomotion(&"run")

func physics_update(delta: float) -> void:
	play_char.update_timers(delta)
	play_char.apply_gravity(delta)
	if play_char.try_consume_jump():
		transitioned.emit(self, "JumpState")
	elif not play_char.is_on_floor():
		transitioned.emit(self, "InairState")
	elif play_char.move_vector.length() <= 0.12:
		transitioned.emit(self, "IdleState")
	elif not play_char.run_requested:
		transitioned.emit(self, "WalkState")
	play_char.move_ground(delta, play_char.run_speed)
	play_char.finish_physics_frame()
