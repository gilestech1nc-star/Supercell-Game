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
		_fail("Stage 1B contextual interaction, dodge control or settings panel is missing.")
		return

	# Verify that the movement control is visible before the player touches the screen.
	var joystick := game.get("joystick_base") as Control
	if joystick == null or not joystick.visible or joystick.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		_fail("The fixed movement joystick must be visible and must not block touch input.")
		return
	var joystick_center := joystick.global_position + joystick.size * 0.5
	var look_position := Vector2(960.0, 324.0)
	var move_press := InputEventScreenTouch.new()
	move_press.index = 10
	move_press.pressed = true
	move_press.position = joystick_center
	game.call("_unhandled_input", move_press)
	var look_press := InputEventScreenTouch.new()
	look_press.index = 11
	look_press.pressed = true
	look_press.position = look_position
	game.call("_unhandled_input", look_press)
	var move_drag := InputEventScreenDrag.new()
	move_drag.index = 10
	move_drag.position = joystick_center + Vector2(0.0, -58.0)
	game.call("_unhandled_input", move_drag)
	var look_drag := InputEventScreenDrag.new()
	look_drag.index = 11
	look_drag.position = look_position + Vector2(36.0, 0.0)
	game.call("_unhandled_input", look_drag)
	if Vector2(game.get("move_vector")).y > -0.5:
		_fail("The fixed joystick did not generate forward movement input.")
		return
	if absf(float(game.get("camera_yaw_target"))) < 0.001:
		_fail("The independent right-side camera touch did not rotate the view.")
		return

	# Movement + jump must remain active at the same time.
	game.call("_on_jump_pressed")
	if Vector2(game.get("move_vector")).length() < 0.5 or float(game.get("jump_buffer_remaining")) <= 0.0:
		_fail("Movement + jump did not remain independently active.")
		return
	var move_release := InputEventScreenTouch.new()
	move_release.index = 10
	move_release.pressed = false
	move_release.position = joystick_center + Vector2(0.0, -58.0)
	game.call("_unhandled_input", move_release)
	var look_release := InputEventScreenTouch.new()
	look_release.index = 11
	look_release.pressed = false
	look_release.position = look_position + Vector2(36.0, 0.0)
	game.call("_unhandled_input", look_release)
	if Vector2(game.get("move_vector")).length() > 0.001:
		_fail("Movement input did not reset when the joystick finger was released.")
		return

	# Jump must be buffered while the movement finger is held.
	var jump_control := game.get("jump_button") as Button
	if jump_control == null or jump_control.disabled:
		_fail("The jump control must be available.")
		return
	game.call("_on_jump_pressed")
	if float(game.get("jump_buffer_remaining")) <= 0.0:
		_fail("Jump press did not create a short input buffer.")
		return

	# Camera drag and jump remain independent while the right thumb is active.
	var camera_press := InputEventScreenTouch.new()
	camera_press.index = 12
	camera_press.pressed = true
	camera_press.position = look_position
	game.call("_unhandled_input", camera_press)
	var camera_drag := InputEventScreenDrag.new()
	camera_drag.index = 12
	camera_drag.position = look_position + Vector2(-42.0, 18.0)
	game.call("_unhandled_input", camera_drag)
	game.call("_on_jump_pressed")
	if absf(float(game.get("camera_yaw_target"))) < 0.001 or float(game.get("jump_buffer_remaining")) <= 0.0:
		_fail("Camera + jump did not remain independently active.")
		return
	var camera_release := InputEventScreenTouch.new()
	camera_release.index = 12
	camera_release.pressed = false
	camera_release.position = look_position + Vector2(-42.0, 18.0)
	game.call("_unhandled_input", camera_release)

	# Dodge is a real action, not a disabled placeholder button.
	var dodge_control := game.get("dodge_button") as Button
	if dodge_control == null or dodge_control.disabled:
		_fail("Dodge control is missing or disabled.")
		return
	game.call("_on_dodge_pressed")
	if float(game.get("dodge_remaining")) <= 0.0 or float(game.get("dodge_cooldown_remaining")) <= 0.0:
		_fail("Dodge press did not start its movement and cooldown.")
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

	print("EMERSON_MOVEMENT_SMOKE_PASS")
	print("Emerson source FBX clips: ", source_clips)
	print("Generated fallback movement clips: ", controller.generated_locomotion)
	print("Skeleton bone count: ", controller.skeleton.get_bone_count())
	print("Verified live states: ", required_states)
	print("Stage 1B HUD/control nodes: safe area, fixed joystick, buffered jump, interact, dodge, pause/settings, objective, compass, health, stamina and pulse status")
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
