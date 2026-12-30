extends Node3D

const GAME_SCENE: PackedScene = preload("res://Game/scenes/main.tscn")
const EVIDENCE_DIR := "res://Review/evidence"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(EVIDENCE_DIR))
	var game := GAME_SCENE.instantiate()
	game.name = "CalderGame"
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	# Hold the existing third-person camera at a repeatable review angle.
	var player := game.get_node_or_null("Emerson_Player") as CharacterBody3D
	if player != null:
		var camera := game.find_child("Camera3D", true, false) as Camera3D
		if camera != null and camera.get_parent() != null and camera.get_parent().get_parent() is Node3D:
			var pivot := camera.get_parent().get_parent() as Node3D
			pivot.global_position = player.global_position + Vector3(0.0, 1.55, 0.0)
			pivot.rotation = Vector3(-0.12, deg_to_rad(12.0), 0.0)
			camera.current = true

	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var output_path := EVIDENCE_DIR.path_join("01-calder-gameplay.png")
	var save_error := image.save_png(output_path)
	if save_error != OK:
		push_error("Could not save Calder gameplay screenshot: %s" % error_string(save_error))
	else:
		print("SCREENSHOT_SAVED: ", output_path)
	get_tree().quit()
