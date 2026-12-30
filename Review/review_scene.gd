extends Node3D

const GAME_SCENE: PackedScene = preload("res://Game/scenes/main.tscn")
const OUTPUT_DIR := "res://Review/output"
var output_path := ""

func _ready() -> void:
	var capture_name := OS.get_environment("SUPERCELL_CAPTURE_NAME")
	if capture_name.is_empty(): capture_name = "default"
	output_path = OUTPUT_DIR + "/gameplay-" + capture_name + ".png"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	var game := GAME_SCENE.instantiate()
	game.name = "CalderGame"
	add_child(game)

	# Let the gameplay scene and its rendered frame settle before capture.
	for frame_index in range(30):
		await get_tree().process_frame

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
	if image == null or image.is_empty():
		push_error("Gameplay viewport image is null or empty")
		get_tree().quit(1)
		return

	var save_error := image.save_png(output_path)
	if save_error != OK:
		push_error("Could not save gameplay screenshot: %s" % error_string(save_error))
		get_tree().quit(1)
		return

	var file_bytes := FileAccess.get_file_as_bytes(output_path)
	print("SCREENSHOT_SAVED: ", output_path,
		" width=", image.get_width(),
		" height=", image.get_height(),
		" bytes=", file_bytes.size())
	get_tree().quit(0)
