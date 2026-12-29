extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var packed_scene := load("res://Game/scenes/main.tscn") as PackedScene
	if packed_scene == null:
		_fail("Could not load Calder main scene.")
		return
	var game := packed_scene.instantiate()
	root.add_child(game)
	await process_frame
	await physics_frame

	var player := game.get("player") as CharacterBody3D
	var controller := game.get("player_action_controller") as CharacterActionController
	if player == null or controller == null:
		_fail("Emerson player or CharacterActionController was not created.")
		return
	if controller.animation_player == null:
		_fail("Emerson AnimationPlayer was not found.")
		return
	if controller.skeleton == null:
		_fail("Emerson Skeleton3D was not found.")
		return

	var required_states := ["idle", "walk", "run", "jump", "fall", "land"]
	for state in required_states:
		var state_name := StringName(state)
		if not controller.has_locomotion(state_name):
			_fail("Missing runtime locomotion state: " + state)
			return
		controller.play_locomotion(state_name)
		await process_frame
		var clip := controller.animation_player.get_animation(controller.animation_player.current_animation)
		if clip == null or clip.get_track_count() == 0:
			_fail("Locomotion state has no playable animation tracks: " + state)
			return

	var start_position := player.global_position
	game.set("move_vector", Vector2(0, -1))
	await physics_frame
	if player.global_position.distance_to(start_position) < 0.001:
		_fail("Emerson did not move in the Calder test scene.")
		return

	game.set("move_vector", Vector2.ZERO)
	game.set("jump_requested", true)
	await physics_frame
	if player.velocity.y <= 0.0:
		_fail("Emerson jump input did not produce upward velocity.")
		return

	print("EMERSON_MOVEMENT_SMOKE_PASS")
	print("Source FBX clips: ", controller.get_source_animation_names())
	print("Generated runtime movement clips: ", controller.generated_locomotion)
	print("Verified states: ", required_states)
	game.queue_free()
	quit(0)

func _fail(message: String) -> void:
	push_error("EMERSON_MOVEMENT_SMOKE_FAIL: " + message)
	quit(1)
