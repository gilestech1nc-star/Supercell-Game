extends SceneTree

const CHARACTER_ROSTER := ["Emerson", "Diamond", "Harrison", "Hubert", "Lawrencia", "Mary-Ann", "Patrice", "Patrick", "Tony"]

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	# Audit animation names from Godot's imported FBX scenes, not raw binary string guesses.
	for character_name in CHARACTER_ROSTER:
		var character_path: String = "res://Assets/ThirdParty/Characters/GameReady/" + String(character_name) + ".fbx"
		var character_scene := load(character_path) as PackedScene
		if character_scene == null:
			_fail("Could not load source FBX scene for " + character_name)
			return
		var character_instance := character_scene.instantiate()
		var source_player := _find_animation_player(character_instance)
		if source_player == null:
			_fail("No AnimationPlayer found in source FBX scene for " + character_name)
			character_instance.free()
			return
		print("CHARACTER_ANIMATION_AUDIT|", character_name, "|", source_player.get_animation_list())
		character_instance.free()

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
	if game.get("safe_root") == null or game.get("joystick_base") == null or game.get("jump_button") == null or game.get("pause_button") == null or game.get("settings_button") == null:
		_fail("Stage 1B safe-area root, dynamic joystick, jump, pause or settings control is missing.")
		return
	if game.get("interact_button") == null or game.get("dodge_button") == null or game.get("settings_panel") == null:
		_fail("Stage 1B contextual interaction, reserved dodge control or settings panel is missing.")
		return
	if ProjectSettings.get_setting("display/window/stretch/aspect") != "expand" or int(ProjectSettings.get_setting("display/window/handheld/orientation")) != 0:
		_fail("Stage 1B fullscreen landscape expand configuration is missing.")
		return
	if game.get("objective_distance_label") == null or game.get("objective_arrow") == null or game.get("compass_label") == null:
		_fail("Stage 1B objective distance/direction or compass HUD is missing.")
		return
	if game.get("health_bar") == null or game.get("stamina_bar") == null or game.get("ability_bar") == null:
		_fail("Stage 1B player status bars are missing.")
		return
	if player == null or controller == null:
		_fail("Emerson player or CharacterActionController was not created.")
		return
	if controller.animation_player == null:
		_fail("Emerson AnimationPlayer was not found.")
		return
	if controller.skeleton == null:
		_fail("Emerson Skeleton3D was not found.")
		return

	var camera_pivot := game.get("camera_pivot") as Node3D
	var spring_arm := camera_pivot.get_node_or_null("SpringArm3D") as SpringArm3D
	if spring_arm == null or spring_arm.spring_length < 3.0 or spring_arm.margin <= 0.0 or spring_arm.collision_mask == 0:
		_fail("Third-person camera spring arm collision protection is missing.")
		return
	var yaw_before := float(game.get("camera_yaw_target"))
	var pitch_before := float(game.get("camera_pitch_target"))
	var mouse_press := InputEventMouseButton.new()
	mouse_press.button_index = MOUSE_BUTTON_RIGHT
	mouse_press.pressed = true
	game.call("_unhandled_input", mouse_press)
	var mouse_motion := InputEventMouseMotion.new()
	mouse_motion.relative = Vector2(42.0, -18.0)
	game.call("_unhandled_input", mouse_motion)
	mouse_press.pressed = false
	game.call("_unhandled_input", mouse_press)
	if is_equal_approx(float(game.get("camera_yaw_target")), yaw_before) or is_equal_approx(float(game.get("camera_pitch_target")), pitch_before):
		_fail("Desktop right-mouse drag did not orbit the camera.")
		return
	if not controller.has_action(&"dodge"):
		_fail("Emerson dodge animation or generated fallback is missing.")
		return

	var source_clips := controller.get_source_animation_names()
	var selected_clips := {}
	var required_states := ["idle", "walk", "run", "jump", "fall", "land"]
	for state in required_states:
		var matched_name := _find_clip_name(controller.animation_player, state)
		if matched_name == &"":
			_fail("Missing runtime animation clip for state: " + state)
			return
		var clip := controller.animation_player.get_animation(matched_name)
		if clip == null or clip.get_track_count() == 0:
			_fail("Locomotion state has no animation tracks: " + state)
			return
		selected_clips[state] = matched_name
		print("EMERSON_CLIP_MAP|", state, "|", matched_name)

	# The controller should use authored source clips when available and synthesize only missing states.
	if controller.generated_locomotion.has(&"walk") or controller.generated_locomotion.has(&"run") or controller.generated_locomotion.has(&"jump"):
		_fail("Emerson generated a placeholder despite having imported source locomotion clips.")
		return
	if not controller.generated_locomotion.has(&"fall") or not controller.generated_locomotion.has(&"land"):
		_fail("Emerson fall and land fallback clips were not generated.")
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

	game.set("move_vector", Vector2(0, -0.5))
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
	if controller.animation_player.current_animation != selected_clips["walk"] or not controller.animation_player.is_playing():
		_fail("Emerson did not play the imported Walk animation.")
		return

	game.set("move_vector", Vector2(0, -1))
	game.set("sprint_touch", false)
	await physics_frame
	await physics_frame
	if controller.current_locomotion != &"run" or controller.animation_player.current_animation != selected_clips["run"]:
		_fail("Sprint input did not select and play the imported Run animation.")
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
	if player.velocity.y <= 0.0 or controller.current_locomotion != &"jump" or controller.animation_player.current_animation != selected_clips["jump"]:
		_fail("Emerson jump input did not start the imported Jump animation.")
		return

	var fall_seen := false
	var land_seen := false
	for frame_index in range(150):
		await physics_frame
		if controller.current_locomotion == &"fall":
			fall_seen = true
			if controller.animation_player.current_animation != selected_clips["fall"]:
				_fail("Emerson fall state did not play its generated fallback clip.")
				return
		if controller.current_locomotion == &"land":
			land_seen = true
			if controller.animation_player.current_animation != selected_clips["land"]:
				_fail("Emerson land state did not play its generated fallback clip.")
				return
		if land_seen and player.is_on_floor():
			break
	if not fall_seen:
		_fail("The live jump did not transition into the fall state.")
		return
	if not land_seen:
		_fail("The live jump did not transition into the land state.")
		return

	game.set("move_vector", Vector2(0.0, -1.0))
	var dodge_start := player.global_position
	game.call("_request_dodge")
	await physics_frame
	await physics_frame
	if float(game.get("dodge_time_left")) <= 0.0 or controller.current_action != &"dodge":
		_fail("Dodge input did not start the timed dodge animation.")
		return
	var dodge_distance := player.global_position.distance_to(dodge_start)
	game.call("_request_dodge")
	await physics_frame
	if player.global_position.distance_to(dodge_start) <= dodge_distance:
		_fail("Dodge movement did not advance the player.")
		return
	if float(game.get("dodge_cooldown_left")) <= 0.0:
		_fail("Dodge cooldown was not applied.")
		return

	print("EMERSON_MOVEMENT_SMOKE_PASS")
	print("Emerson source FBX clips: ", source_clips)
	print("Generated fallback movement clips: ", controller.generated_locomotion)
	print("Skeleton bone count: ", controller.skeleton.get_bone_count())
	print("Verified live states: ", required_states, " + dodge")
	print("M3 controls: WASD, right-mouse camera orbit, mobile joystick/touch orbit, jump, stamina sprint, dodge/cooldown, pause/settings")
	game.queue_free()
	quit(0)

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _find_clip_name(animation_player: AnimationPlayer, fragment: String) -> StringName:
	for clip_name in animation_player.get_animation_list():
		if String(clip_name).to_lower().contains(fragment.to_lower()):
			return StringName(clip_name)
	return &""

func _fail(message: String) -> void:
	push_error("EMERSON_MOVEMENT_SMOKE_FAIL: " + message)
	quit(1)
