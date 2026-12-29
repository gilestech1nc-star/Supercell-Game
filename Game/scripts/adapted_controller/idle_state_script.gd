extends State
class_name IdleState

var state_name := "Idle"
var play_char: SupercellPlayerCharacter

func enter(char_ref: CharacterBody3D) -> void:
	play_char = char_ref as SupercellPlayerCharacter
	play_char.play_locomotion(&"idle")

func physics_update(delta: float) -> void:
	play_char.update_timers(delta)
	play_char.apply_gravity(delta)
	if not play_char.is_on_floor():
		transitioned.emit(self, "InairState")
	elif play_char.try_consume_jump():
		transitioned.emit(self, "JumpState")
	elif play_char.move_vector.length() > 0.12:
		transitioned.emit(self, "RunState" if play_char.run_requested else "WalkState")
	play_char.move_ground(delta, 0.0)
	play_char.finish_physics_frame()
