extends State
class_name LandState

var state_name := "Land"
var play_char: SupercellPlayerCharacter
var elapsed := 0.0

func enter(char_ref: CharacterBody3D) -> void:
	play_char = char_ref as SupercellPlayerCharacter
	elapsed = 0.0
	play_char.play_locomotion(&"land")

func physics_update(delta: float) -> void:
	elapsed += delta
	play_char.update_timers(delta)
	play_char.apply_gravity(delta)
	play_char.move_ground(delta, 0.0)
	play_char.finish_physics_frame()
	if elapsed >= 0.22:
		if play_char.move_vector.length() > 0.12:
			transitioned.emit(self, "RunState" if play_char.run_requested else "WalkState")
		else:
			transitioned.emit(self, "IdleState")
