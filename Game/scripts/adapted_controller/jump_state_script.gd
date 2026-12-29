extends State
class_name JumpState

var state_name := "Jump"
var play_char: SupercellPlayerCharacter

func enter(char_ref: CharacterBody3D) -> void:
	play_char = char_ref as SupercellPlayerCharacter
	play_char.play_locomotion(&"jump")

func physics_update(delta: float) -> void:
	play_char.update_timers(delta)
	play_char.apply_gravity(delta)
	play_char.move_air(delta)
	play_char.finish_physics_frame()
	if play_char.is_on_floor():
		transitioned.emit(self, "LandState")
	elif play_char.velocity.y <= 0.0:
		transitioned.emit(self, "InairState")
