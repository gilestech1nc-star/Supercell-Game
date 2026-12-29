extends State
class_name InairState

var state_name := "InAir"
var play_char: SupercellPlayerCharacter

func enter(char_ref: CharacterBody3D) -> void:
	play_char = char_ref as SupercellPlayerCharacter
	play_char.play_locomotion(&"fall")

func physics_update(delta: float) -> void:
	play_char.update_timers(delta)
	play_char.apply_gravity(delta)
	play_char.move_air(delta)
	play_char.finish_physics_frame()
	if play_char.is_on_floor():
		transitioned.emit(self, "LandState")
