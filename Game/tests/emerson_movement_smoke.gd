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

	var source_clips := controller.get_source_animation_names()
	var has_idle := false
	for clip_name in source_clips:
		if clip_name.to_lower().contains("idle"):
			has_idle = true
			break
	if not has_idle:
		_fail("Emerson source FBX did not import an Idle clip.")
		return

	# Inspect every clip without playing one-shot states before the live movement test.
	var expected_clips := {
		"idle": "Idle",
		"walk": "GeneratedWalk",
		"run": "GeneratedRun",
		"jump": "GeneratedJump",
		"fall": "GeneratedFall",
		"land": "GeneratedLand"
	}
	var required_states := ["idle", "walk", "run", "jump", "fall", "land"]
	for state in required_states:
		var expected_name: String = expected_clips[state]
		var matched_name := _find_clip_name(controller.animation_player, expected_name)
		if matched_name == &"":
			_fail("Missing runtime animation clip for state: " + state)
			return
		var clip := controller.animation_player.get_animation(matched_name)
		if clip == null or clip.get_track_count() == 0:
			_fail("Locomotion state has no animation tracks: " + state)
			return

	# Wait for the initial spawn landing transition to finish before checking movement selection.
	var settled := false
	for frame_index in range(180):
		if player.is_on_floor() and controller.current_locomotion == &"idle":
			settled = true
			break
		await physics_frame
	if not settled:
		_fail("Emerson did not settle into idle on the Calder street floor.")
		return

	game.set("move_vector", Vector2(0, -1))
	game.set("sprint_touch", false)
	var walk_start := player.global_position
	await physics_frame
	await physics_frame
	if player.global_position.distance_to(walk_start) < 0.001:
		_fail("Emerson did not move in the Calder test scene.")
		return
	if controller.current_locomotion != &"walk":
		print("Walk diagnostic: state=", controller.current_locomotion, " floor=", player.is_on_floor(), " velocity=", player.velocity, " input=", game.get("move_vector"), " animation=", controller.animation_player.current_animation)
		_fail("Live movement input did not select the walk state.")
		return
	if not controller.animation_player.is_playing():
		_fail("Emerson walk animation did not start playing.")
		return

	game.set("sprint_touch", true)
	await physics_frame
	await physics_frame
	if controller.current_locomotion != &"run":
		_fail("Sprint input did not select the run state.")
		return

	game.set("move_vector", Vector2.ZERO)
	game.set("sprint_touch", false)
	await physics_frame
	await physics_frame
	if controller.current_locomotion != &"idle":
		_fail("Releasing movement did not return Emerson to idle.")
		return

	# Exercise the complete jump -> fall -> land transition in the live scene.
	game.set("jump_requested", true)
	await physics_frame
	await physics_frame
	if player.velocity.y <= 0.0 or controller.current_locomotion != &"jump":
		_fail("Emerson jump input did not start the jump state.")
		return

	var fall_seen := false
	var land_seen := false
	for frame_index in range(150):
		await physics_frame
		if controller.current_locomotion == &"fall":
			fall_seen = true
		if controller.current_locomotion == &"land":
			land_seen = true
		if land_seen and player.is_on_floor():
			break
	if not fall_seen:
		_fail("The live jump did not transition into the fall state.")
		return
	if not land_seen:
		_fail("The live jump did not transition into the land state.")
		return

	print("EMERSON_MOVEMENT_SMOKE_PASS")
	print("Source FBX clips: ", source_clips)
	print("Generated runtime movement clips: ", controller.generated_locomotion)
	print("Skeleton bone count: ", controller.skeleton.get_bone_count())
	print("Verified live states: ", required_states)
	game.queue_free()
	quit(0)

func _find_clip_name(animation_player: AnimationPlayer, fragment: String) -> StringName:
	for clip_name in animation_player.get_animation_list():
		if String(clip_name).to_lower().contains(fragment.to_lower()):
			return StringName(clip_name)
	return &""

func _fail(message: String) -> void:
	push_error("EMERSON_MOVEMENT_SMOKE_FAIL: " + message)
	quit(1)
