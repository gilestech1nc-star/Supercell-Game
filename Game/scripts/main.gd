extends Node3D

const PLAYER_SPEED := 5.2
const SPRINT_SPEED := 8.0
const JUMP_VELOCITY := 5.0
const LOOK_SENSITIVITY := 0.0048
const DODGE_SPEED := 10.5
const DODGE_DURATION := 0.52
const DODGE_COOLDOWN := 1.15

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var move_touch := -1
var look_touch := -1
var move_vector := Vector2.ZERO
var jump_requested := false
var sprint_touch := false
var mouse_look_active := false
var dodge_time_left := 0.0
var dodge_cooldown_left := 0.0
var dodge_direction := Vector3.ZERO
var touch_start := Vector2.ZERO
var yaw := 0.0
var pitch := -0.16
var camera_yaw_target := 0.0
var camera_pitch_target := -0.16
var hud: CanvasLayer
var safe_root: Control
var joystick_base: Panel
var joystick_knob: Panel
var jump_button: Button
var pause_button: Button
var pause_panel: PanelContainer
var settings_panel: PanelContainer
var objective_distance_label: Label
var objective_arrow: Label
var compass_label: Label
var minimap_marker: Label
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var ability_bar: ProgressBar
var stamina_value := 100.0
var health_value := 100.0
var camera_sensitivity := LOOK_SENSITIVITY
var joystick_radius := 76.0
var look_last_position := Vector2.ZERO
var character_visual: Node3D
var player_action_controller: CharacterActionController
var diamond_animation: AnimationPlayer

const CHARACTER_CATALOG = preload("res://Game/scripts/character_catalog.gd")
const CHARACTER_ACTION_CONTROLLER = preload("res://Game/scripts/character_action_controller.gd")
const CALDER_PROPS: Dictionary = {
	"kiosk": preload("res://Assets/ThirdParty/Environment/StreetProps/Calder_Kiosk_07.fbx"),
	"bench": preload("res://Assets/ThirdParty/Environment/StreetProps/Calder_Transit_Bench.fbx"),
	"streetlight": preload("res://Assets/ThirdParty/Environment/StreetProps/Calder_Streetlight.fbx"),
	"planter": preload("res://Assets/ThirdParty/Environment/StreetProps/Calder_Planter.fbx"),
	"water_tank": preload("res://Assets/ThirdParty/Environment/StreetProps/Calder_Water_Tank.fbx"),
	"rooftop_ac": preload("res://Assets/ThirdParty/Environment/StreetProps/Calder_Rooftop_AC.fbx")
}
var diamond_character: Node3D
var diamond_in_range := false
var dialogue_active := false
var dialogue_followup := false
var diamond_trust := 50
var mission_stage := 0
const SAVE_PATH := "user://supercell_save.json"
var mission_objective_label: Label
var interaction_prompt: Label
var dialogue_panel: PanelContainer
var dialogue_text: Label
var dialogue_choice_buttons: Array[Button] = []
var dialogue_continue_button: Button
var pulse_button: Button
var pulse_unlocked := false
var signal_revealed := false
var signal_receiver: Node3D
var signal_core: MeshInstance3D
var settings_button: Button
var interact_button: Button
var dodge_button: Button
var health_warning: Label
var fps_label: Label
var world_environment: WorldEnvironment
var last_safe_position := Vector3.ZERO
var joystick_size_scale := 1.0
var button_opacity := 0.86
var brightness_value := 1.0
var graphics_quality := 1
var fps_counter_enabled := false
var button_size_scale := 1.0
var master_volume := 1.0
var music_volume := 0.8
var sfx_volume := 1.0
var vibration_enabled := true
var subtitles_enabled := true
const SETTINGS_PATH := "user://supercell_settings.json"

func _ready() -> void:
	_load_settings()
	get_window().mode = Window.MODE_FULLSCREEN
	_load_game()
	_build_city()
	_build_signal_receiver()
	_build_player()
	_build_diamond()
	_build_hud()
	_apply_mission_state()
	_apply_settings()
	get_viewport().size_changed.connect(_on_viewport_resized)

func _physics_process(delta: float) -> void:
	if not player:
		return
	if dialogue_active or get_tree().paused:
		player.velocity = Vector3.ZERO
		return

	var was_on_floor := player.is_on_floor()
	var started_jump := was_on_floor and jump_requested
	var input_vector := move_vector
	var keyboard_input := Vector2(
		float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
		float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	).limit_length(1.0)
	if input_vector.length() < 0.05:
		input_vector = keyboard_input

	var input_strength := clampf(input_vector.length(), 0.0, 1.0)
	var basis := Basis(Vector3.UP, yaw)
	var direction := (basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var wants_run := sprint_touch or Input.is_key_pressed(KEY_SHIFT) or input_strength >= 0.78
	if wants_run and input_strength > 0.12 and stamina_value > 0.0:
		stamina_value = maxf(0.0, stamina_value - 27.0 * delta)
	else:
		stamina_value = minf(100.0, stamina_value + 19.0 * delta)
	if stamina_value <= 0.0:
		wants_run = false

	var speed := 0.0
	if input_strength > 0.14:
		if wants_run:
			speed = SPRINT_SPEED
		else:
			speed = lerpf(2.0, PLAYER_SPEED, clampf((input_strength - 0.14) / 0.64, 0.0, 1.0))
	var target_velocity := direction * speed
	if dodge_cooldown_left > 0.0:
		dodge_cooldown_left = maxf(0.0, dodge_cooldown_left - delta)
	if dodge_time_left > 0.0:
		dodge_time_left = maxf(0.0, dodge_time_left - delta)
		var dodge_fade := clampf(dodge_time_left / DODGE_DURATION, 0.0, 1.0)
		var dodge_velocity := dodge_direction * DODGE_SPEED * (0.72 + 0.28 * dodge_fade)
		player.velocity.x = dodge_velocity.x
		player.velocity.z = dodge_velocity.z
	else:
		player.velocity.x = move_toward(player.velocity.x, target_velocity.x, 19.0 * delta)
		player.velocity.z = move_toward(player.velocity.z, target_velocity.z, 19.0 * delta)

	if not was_on_floor:
		player.velocity.y -= 9.8 * delta
	elif started_jump:
		player.velocity.y = JUMP_VELOCITY
	jump_requested = false

	var facing_direction := dodge_direction if dodge_time_left > 0.0 else direction
	if facing_direction.length() > 0.08:
		player.rotation.y = lerp_angle(player.rotation.y, atan2(-facing_direction.x, -facing_direction.z), minf(1.0, delta * 15.0 if dodge_time_left > 0.0 else delta * 11.0))
	player.move_and_slide()
	if player.is_on_floor():
		last_safe_position = player.global_position
	elif player.global_position.y < -4.0 or absf(player.global_position.x) > 48.0 or absf(player.global_position.z) > 78.0:
		player.global_position = last_safe_position + Vector3(0.0, 0.18, 0.0)
		player.velocity = Vector3.ZERO
	_update_player_animation(input_strength, Vector2(player.velocity.x, player.velocity.z).length(), was_on_floor, started_jump)
	_update_interaction_state()
	if mission_stage == 2 and signal_revealed and player.global_position.distance_to(signal_receiver.global_position) <= 3.2:
		_complete_first_mission()

	yaw = lerp_angle(yaw, camera_yaw_target, minf(1.0, delta * 13.0))
	pitch = lerp(pitch, camera_pitch_target, minf(1.0, delta * 13.0))
	camera_pivot.rotation.y = yaw
	camera_pivot.rotation.x = pitch
	camera_pivot.global_position = camera_pivot.global_position.lerp(player.global_position + Vector3(0.0, 1.55, 0.0), minf(1.0, delta * 8.5))
	_update_hud(delta)

func _unhandled_input(event: InputEvent) -> void:
	var size := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < size.x * 0.48 and event.position.y > size.y * 0.30 and move_touch == -1:
				move_touch = event.index
				touch_start = event.position
				move_vector = Vector2.ZERO
				sprint_touch = false
				_joystick_show(event.position)
			elif event.position.x >= size.x * 0.48 and look_touch == -1:
				look_touch = event.index
				look_last_position = event.position
		else:
			if event.index == move_touch:
				move_touch = -1
				move_vector = Vector2.ZERO
				sprint_touch = false
				_joystick_hide()
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch:
			var offset: Vector2 = (event.position - touch_start).limit_length(joystick_radius)
			var strength := offset.length() / maxf(joystick_radius, 1.0)
			move_vector = Vector2.ZERO if strength < 0.14 else offset / maxf(joystick_radius, 1.0)
			sprint_touch = strength >= 0.82
			_joystick_update(offset)
		elif event.index == look_touch:
			var drag: Vector2 = event.position - look_last_position
			look_last_position = event.position
			camera_yaw_target -= drag.x * camera_sensitivity
			camera_pitch_target = clampf(camera_pitch_target - drag.y * camera_sensitivity, -0.78, 0.24)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		mouse_look_active = event.pressed
	elif event is InputEventMouseMotion and mouse_look_active:
		camera_yaw_target -= event.relative.x * camera_sensitivity
		camera_pitch_target = clampf(camera_pitch_target - event.relative.y * camera_sensitivity, -0.78, 0.24)
	elif event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE: _toggle_pause()
		if event.pressed and event.keycode == KEY_SPACE: jump_requested = true
		if event.pressed and event.keycode == KEY_E and not dialogue_active: _interact_with_diamond()
		if event.pressed and event.keycode == KEY_CTRL: _request_dodge()
		if event.keycode == KEY_SHIFT: sprint_touch = event.pressed

func _request_dodge() -> void:
	if dialogue_active or get_tree().paused or dodge_time_left > 0.0 or dodge_cooldown_left > 0.0:
		return
	var input_vector := move_vector
	if input_vector.length() < 0.05:
		input_vector = Vector2(
			float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
			float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
		).limit_length(1.0)
	if input_vector.length() < 0.05:
		dodge_direction = -player.global_transform.basis.z
	else:
		dodge_direction = (Basis(Vector3.UP, yaw) * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	dodge_time_left = DODGE_DURATION
	dodge_cooldown_left = DODGE_COOLDOWN
	if player_action_controller != null:
		player_action_controller.request_action(&"dodge", true)
	if vibration_enabled:
		Input.vibrate_handheld(24)

func _joystick_show(pos: Vector2) -> void:
	if joystick_base == null or safe_root == null: return
	joystick_base.visible = true
	joystick_base.position = pos - safe_root.global_position - Vector2.ONE * joystick_radius
	joystick_knob.position = Vector2(joystick_radius - joystick_knob.size.x * 0.5, joystick_radius - joystick_knob.size.y * 0.5)
	joystick_knob.visible = true

func _joystick_update(offset: Vector2) -> void:
	if joystick_knob == null: return
	joystick_knob.position = Vector2(joystick_radius - joystick_knob.size.x * 0.5, joystick_radius - joystick_knob.size.y * 0.5) + offset * 0.62

func _joystick_hide() -> void:
	if joystick_base != null: joystick_base.visible = true
	if joystick_knob != null:
		joystick_knob.visible = true
		joystick_knob.position = (joystick_base.size - joystick_knob.size) * 0.5

func _toggle_pause() -> void:
	if pause_panel == null:
		return
	pause_panel.visible = not pause_panel.visible
	get_tree().paused = pause_panel.visible
	if pause_button != null:
		pause_button.text = "RESUME" if pause_panel.visible else "Ⅱ"

func _resume_game() -> void:
	if settings_panel != null:
		settings_panel.visible = false
	if pause_panel != null:
		pause_panel.visible = false
	get_tree().paused = false
	if pause_button != null:
		pause_button.text = "Ⅱ"

func _show_settings_panel() -> void:
	if settings_panel != null:
		settings_panel.visible = not settings_panel.visible

func _apply_safe_area() -> void:
	if safe_root == null: return
	var rect := DisplayServer.get_display_safe_area()
	var screen := DisplayServer.screen_get_size()
	if rect.size.x <= 0 or rect.size.y <= 0 or screen.x <= 0 or screen.y <= 0:
		safe_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		return
	safe_root.anchor_left = clampf(float(rect.position.x) / screen.x, 0.0, 1.0)
	safe_root.anchor_top = clampf(float(rect.position.y) / screen.y, 0.0, 1.0)
	safe_root.anchor_right = clampf(float(rect.position.x + rect.size.x) / screen.x, safe_root.anchor_left, 1.0)
	safe_root.anchor_bottom = clampf(float(rect.position.y + rect.size.y) / screen.y, safe_root.anchor_top, 1.0)
	safe_root.offset_left = 0
	safe_root.offset_top = 0
	safe_root.offset_right = 0
	safe_root.offset_bottom = 0

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		move_touch = -1
		look_touch = -1
		move_vector = Vector2.ZERO
		sprint_touch = false
		jump_requested = false
		_joystick_hide()

func _find_character_animation_player(character: Node3D) -> AnimationPlayer:
	return character.find_child("AnimationPlayer", true, false) as AnimationPlayer

func _play_animation(animation_player: AnimationPlayer, animation_key: String) -> void:
	if animation_player == null:
		return
	for animation_name in animation_player.get_animation_list():
		if animation_name.to_lower().contains(animation_key.to_lower()):
			if animation_player.current_animation != animation_name:
				animation_player.play(animation_name)
			return

func _update_player_animation(move_amount: float, speed: float, was_on_floor: bool, started_jump: bool) -> void:
	if player_action_controller == null:
		return
	if dodge_time_left > 0.0:
		return
	if started_jump:
		player_action_controller.play_locomotion(&"jump")
		return
	if not player.is_on_floor():
		if player.velocity.y < -0.12:
			player_action_controller.play_locomotion(&"fall")
		elif player_action_controller.current_locomotion != &"jump":
			player_action_controller.play_locomotion(&"jump")
		return
	if not was_on_floor:
		player_action_controller.play_locomotion(&"land")
		return
	if player_action_controller.current_locomotion == &"land" and player_action_controller.animation_player != null and player_action_controller.animation_player.is_playing():
		return
	if move_amount > 0.08:
		var running := (sprint_touch or Input.is_key_pressed(KEY_SHIFT) or move_amount >= 0.78) and stamina_value > 0.0
		player_action_controller.play_locomotion(&"run" if running else &"walk")
		if player_action_controller.animation_player != null:
			player_action_controller.animation_player.speed_scale = clampf(speed / (SPRINT_SPEED if running else PLAYER_SPEED), 0.65, 1.25)
	else:
		player_action_controller.play_locomotion(&"idle")
		if player_action_controller.animation_player != null:
			player_action_controller.animation_player.speed_scale = 1.0

func _update_interaction_state() -> void:
	if diamond_character == null or dialogue_active:
		if interact_button != null:
			interact_button.visible = false
		return
	var distance := player.global_position.distance_to(diamond_character.global_position)
	diamond_in_range = distance <= 4.8
	if diamond_in_range:
		interaction_prompt.text = "DIAMOND  •  TAP INTERACT"
	else:
		interaction_prompt.text = "EXPLORE CALDER SECTOR"
	interaction_prompt.visible = true
	if interact_button != null:
		interact_button.visible = diamond_in_range

func _interact_with_diamond() -> void:
	if not diamond_in_range or dialogue_active:
		return
	dialogue_active = true
	if vibration_enabled: Input.vibrate_handheld(18)
	dialogue_followup = false
	dialogue_panel.visible = true
	dialogue_text.text = "DIAMOND\nEmerson, I found something about our families. Both names appear in an old research record."
	for button in dialogue_choice_buttons:
		button.visible = true
	dialogue_continue_button.visible = false

func _on_dialogue_choice(choice_index: int) -> void:
	if not dialogue_active or dialogue_followup:
		return
	match choice_index:
		0:
			diamond_trust = mini(100, diamond_trust + 5)
			dialogue_text.text = "DIAMOND\nI knew you'd want the full story. The record links our families to a project that was closed years ago."
		1:
			diamond_trust = mini(100, diamond_trust + 2)
			dialogue_text.text = "DIAMOND\nThe family records are incomplete, but both our names appear beside the same research file."
		2:
			diamond_trust = mini(100, diamond_trust + 3)
			dialogue_text.text = "DIAMOND\nThe signal appeared on the same night I found the record. I think the two are connected."
	dialogue_text.visible = subtitles_enabled
	dialogue_followup = true
	for button in dialogue_choice_buttons:
		button.visible = false
	dialogue_continue_button.visible = true

func _finish_diamond_dialogue() -> void:
	dialogue_active = false
	dialogue_panel.visible = false
	mission_stage = maxi(mission_stage, 1)
	_save_game()
	_apply_mission_state()
	interaction_prompt.text = "PULSE ABILITY UNLOCKED"
	interaction_prompt.visible = true

func _complete_first_mission() -> void:
	if mission_stage >= 3:
		return
	mission_stage = 3
	_save_game()
	_apply_mission_state()
	interaction_prompt.text = "CHAPTER 01 COMPLETE  •  SIGNAL SECURED"
	interaction_prompt.visible = true

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		mission_stage = clampi(int(parsed.get("mission_stage", 0)), 0, 3)
		diamond_trust = clampi(int(parsed.get("diamond_trust", 50)), 0, 100)
		signal_revealed = mission_stage >= 2

func _save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SUPERCELL could not open its local save file.")
		return
	var save_data := {
		"version": 1,
		"mission_stage": mission_stage,
		"diamond_trust": diamond_trust
	}
	file.store_string(JSON.stringify(save_data))
	file.close()

func _apply_mission_state() -> void:
	if mission_objective_label == null:
		return
	match mission_stage:
		0:
			mission_objective_label.text = "OBJECTIVE  •  FIND DIAMOND"
			pulse_unlocked = false
			pulse_button.visible = false
		1:
			mission_objective_label.text = "OBJECTIVE  •  USE PULSE TO TRACE THE SIGNAL"
			pulse_unlocked = true
			pulse_button.visible = true
			pulse_button.disabled = false
		2:
			mission_objective_label.text = "OBJECTIVE  •  REACH THE SIGNAL SOURCE"
			pulse_unlocked = true
			pulse_button.visible = true
			pulse_button.disabled = true
			if signal_core != null:
				var core_material := signal_core.material_override as StandardMaterial3D
				if core_material != null:
					core_material.emission = Color(0.08, 0.78, 1.0)
					core_material.emission_energy_multiplier = 2.8
		3:
			mission_objective_label.text = "CHAPTER 01 COMPLETE  •  THE SIGNAL IS SECURED"
			pulse_unlocked = true
			pulse_button.visible = true
			pulse_button.disabled = true
			if signal_core != null:
				var core_material := signal_core.material_override as StandardMaterial3D
				if core_material != null:
					core_material.emission = Color(0.08, 0.78, 1.0)
					core_material.emission_energy_multiplier = 2.8

func _build_signal_receiver() -> void:
	signal_receiver = Node3D.new()
	signal_receiver.name = "First_Signal_Receiver"
	signal_receiver.position = Vector3(0.0, 0.0, -22.0)
	add_child(signal_receiver)
	var pedestal := MeshInstance3D.new()
	var pedestal_mesh := CylinderMesh.new()
	pedestal_mesh.top_radius = 0.34
	pedestal_mesh.bottom_radius = 0.48
	pedestal_mesh.height = 0.9
	pedestal.mesh = pedestal_mesh
	pedestal.position.y = 0.45
	var pedestal_material := StandardMaterial3D.new()
	pedestal_material.albedo_color = Color(0.08, 0.13, 0.17)
	pedestal_material.metallic = 0.68
	pedestal_material.roughness = 0.36
	pedestal.material_override = pedestal_material
	signal_receiver.add_child(pedestal)
	signal_core = MeshInstance3D.new()
	var core_mesh := SphereMesh.new()
	core_mesh.radius = 0.32
	core_mesh.height = 0.64
	signal_core.mesh = core_mesh
	signal_core.position.y = 1.18
	var core_material := StandardMaterial3D.new()
	core_material.albedo_color = Color(0.05, 0.20, 0.25)
	core_material.emission_enabled = true
	core_material.emission = Color(0.02, 0.16, 0.22)
	core_material.emission_energy_multiplier = 0.25
	signal_core.material_override = core_material
	signal_receiver.add_child(signal_core)

func _build_pulse_button() -> void:
	pulse_button = _make_hud_button("PULSE")
	pulse_button.name = "PulseAbilityButton"
	pulse_button.anchor_left = 0.74
	pulse_button.anchor_right = 0.855
	pulse_button.anchor_top = 0.83
	pulse_button.anchor_bottom = 0.96
	pulse_button.visible = false
	pulse_button.pressed.connect(_on_pulse_pressed)
	safe_root.add_child(pulse_button)

func _on_pulse_pressed() -> void:
	if not pulse_unlocked or signal_revealed:
		return
	if player.global_position.distance_to(signal_receiver.global_position) > 18.0:
		interaction_prompt.text = "MOVE CLOSER TO THE SIGNAL"
		return
	signal_revealed = true
	mission_stage = maxi(mission_stage, 2)
	_save_game()
	var core_material := signal_core.material_override as StandardMaterial3D
	if core_material != null:
		core_material.emission = Color(0.08, 0.78, 1.0)
		core_material.emission_energy_multiplier = 2.8
	var pulse_light := OmniLight3D.new()
	pulse_light.name = "Signal_Revealed_Light"
	pulse_light.position = Vector3(0.0, 1.2, 0.0)
	pulse_light.light_color = Color(0.08, 0.78, 1.0)
	pulse_light.light_energy = 1.8
	pulse_light.omni_range = 8.0
	signal_receiver.add_child(pulse_light)
	_apply_mission_state()
	interaction_prompt.text = "SIGNAL TRACE REVEALED"
	pulse_button.disabled = true

func _build_dialogue_ui() -> void:
	dialogue_panel = PanelContainer.new()
	dialogue_panel.name = "DialoguePanel"
	dialogue_panel.anchor_left = 0.08
	dialogue_panel.anchor_right = 0.92
	dialogue_panel.anchor_top = 0.60
	dialogue_panel.anchor_bottom = 0.96
	dialogue_panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.045, 0.065, 0.94)
	panel_style.border_color = Color(0.10, 0.68, 0.82, 0.85)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(14)
	panel_style.content_margin_left = 18
	panel_style.content_margin_right = 18
	panel_style.content_margin_top = 14
	panel_style.content_margin_bottom = 14
	dialogue_panel.add_theme_stylebox_override("panel", panel_style)
	safe_root.add_child(dialogue_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	dialogue_panel.add_child(layout)
	dialogue_text = Label.new()
	dialogue_text.text = ""
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.add_theme_font_size_override("font_size", 17)
	dialogue_text.add_theme_color_override("font_color", Color(0.91, 0.95, 0.98))
	layout.add_child(dialogue_text)
	var choices := [
		"Tell me what you found.",
		"Start with the family records.",
		"Explain the signal first."
	]
	for i in range(choices.size()):
		var choice_button := Button.new()
		choice_button.text = choices[i]
		choice_button.custom_minimum_size = Vector2(0, 42)
		choice_button.add_theme_font_size_override("font_size", 15)
		choice_button.pressed.connect(_on_dialogue_choice.bind(i))
		layout.add_child(choice_button)
		dialogue_choice_buttons.append(choice_button)
	dialogue_continue_button = Button.new()
	dialogue_continue_button.text = "CONTINUE"
	dialogue_continue_button.custom_minimum_size = Vector2(0, 44)
	dialogue_continue_button.pressed.connect(_finish_diamond_dialogue)
	dialogue_continue_button.visible = false
	layout.add_child(dialogue_continue_button)

func _build_city() -> void:
	world_environment = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.56, 0.68)
	env.ambient_light_energy = 0.7
	world_environment.environment = env
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	_add_box("Street", Vector3(0, -0.18, 0), Vector3(42, 0.35, 70), Color(0.13, 0.16, 0.19), true)
	_add_box("Walkway_Left", Vector3(-8.2, 0.02, 0), Vector3(4.0, 0.4, 70), Color(0.31, 0.32, 0.30), true)
	_add_box("Walkway_Right", Vector3(8.2, 0.02, 0), Vector3(4.0, 0.4, 70), Color(0.31, 0.32, 0.30), true)
	for z in range(-30, 36, 8):
		_add_box("Road_Marking", Vector3(0, 0.012, z), Vector3(0.18, 0.025, 3.2), Color(0.83, 0.76, 0.48), false)
	var palette := [Color(0.19,0.25,0.29), Color(0.28,0.30,0.32), Color(0.36,0.29,0.23), Color(0.16,0.28,0.31)]
	for i in range(8):
		var z := -27.0 + float(i) * 8.0
		var h := 5.0 + float((i * 7) % 5)
		_add_building(Vector3(-13.0, h * 0.5, z), Vector3(7.0, h, 6.0), palette[i % palette.size()], i)
		_add_building(Vector3(13.0, h * 0.5, z + 3.0), Vector3(7.0, h + 2.0, 6.0), palette[(i + 2) % palette.size()], i + 1)
	_add_box("Calder_Plaza", Vector3(0, 0.02, -18), Vector3(9, 0.12, 8), Color(0.25,0.29,0.30), true)
	_add_box("Plaza_Sign", Vector3(-3.8, 2.0, -18), Vector3(0.16, 3.8, 0.16), Color(0.1,0.75,0.86), false)
	_place_calder_props()
	_add_collision_box("Street_Boundary_Left", Vector3(-21.4, 1.5, 0.0), Vector3(0.6, 3.0, 70.0))
	_add_collision_box("Street_Boundary_Right", Vector3(21.4, 1.5, 0.0), Vector3(0.6, 3.0, 70.0))
	_add_collision_box("Street_Boundary_North", Vector3(0.0, 1.5, -35.4), Vector3(42.0, 3.0, 0.6))
	_add_collision_box("Street_Boundary_South", Vector3(0.0, 1.5, 35.4), Vector3(42.0, 3.0, 0.6))

func _add_collision_box(label: String, pos: Vector3, dimensions: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	shape_node.shape = shape
	body.add_child(shape_node)
	add_child(body)

func _place_calder_props() -> void:
	_place_prop("kiosk", Vector3(-4.5, 0.0, -17.0), 90.0)
	_place_prop("bench", Vector3(4.1, 0.0, -17.5), 180.0)
	_place_prop("planter", Vector3(-3.0, 0.0, -12.0), 0.0)
	_place_prop("planter", Vector3(3.0, 0.0, -12.0), 0.0)
	_place_prop("streetlight", Vector3(-7.2, 0.0, -8.0), 0.0)
	_place_prop("streetlight", Vector3(7.2, 0.0, -8.0), 180.0)
	_place_prop("water_tank", Vector3(-13.0, 10.0, -27.0), 0.0)
	_place_prop("rooftop_ac", Vector3(13.0, 11.0, -24.0), 25.0)

func _place_prop(prop_id: String, world_position: Vector3, yaw_degrees: float) -> void:
	var prop_scene := CALDER_PROPS.get(prop_id) as PackedScene
	if prop_scene == null:
		push_warning("Calder prop is not registered: " + prop_id)
		return
	var prop := prop_scene.instantiate() as Node3D
	prop.name = "Calder_" + prop_id
	prop.position = world_position
	prop.rotation.y = deg_to_rad(yaw_degrees)
	add_child(prop)
	if prop_id == "kiosk" or prop_id == "planter":
		var obstacle := StaticBody3D.new()
		obstacle.name = "Calder_" + prop_id + "_Collision"
		var obstacle_shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(2.4, 1.8, 1.8) if prop_id == "kiosk" else Vector3(1.6, 0.9, 1.6)
		obstacle_shape.shape = box
		obstacle.position.y = box.size.y * 0.5
		obstacle.add_child(obstacle_shape)
		prop.add_child(obstacle)

func _add_building(pos: Vector3, dimensions: Vector3, tint: Color, seed: int) -> void:
	_add_box("Calder_Building", pos, dimensions, tint, true)
	for floor_index in range(maxi(1, int(dimensions.y / 2.2))):
		for side in [-1.0, 1.0]:
			var window_pos := pos + Vector3(side * (dimensions.x * 0.5 + 0.012), -dimensions.y * 0.5 + 1.4 + floor_index * 2.0, 0)
			_add_box("Window", window_pos, Vector3(0.04, 0.72, 1.05), Color(0.08,0.32,0.40) if seed % 2 == 0 else Color(0.11,0.20,0.27), false)

func _add_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color, solid: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.86
	mesh_instance.material_override = material
	mesh_instance.position = pos
	add_child(mesh_instance)
	if solid:
		var body := StaticBody3D.new()
		body.position = pos
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)
		add_child(body)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Emerson_Player"
	player.floor_snap_length = 0.35
	player.floor_max_angle = deg_to_rad(50.0)
	player.position = Vector3(0, 0.92, 7)
	last_safe_position = player.position
	add_child(player)
	character_visual = CHARACTER_CATALOG.instantiate_character("emerson")
	character_visual.name = "Emerson_Imported_Character"
	player.add_child(character_visual)
	player_action_controller = CHARACTER_ACTION_CONTROLLER.new() as CharacterActionController
	player_action_controller.name = "CharacterActionController"
	player.add_child(player_action_controller)
	if not player_action_controller.bind_character(character_visual):
		push_error("SUPERCELL could not bind Emerson's animation controller.")
	var collision := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.42
	capsule_shape.height = 1.8
	collision.shape = capsule_shape
	collision.position.y = 0.9
	player.add_child(collision)
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	camera_pivot.global_position = player.global_position + Vector3(0.0, 1.55, 0.0)
	var arm := SpringArm3D.new()
	arm.spring_length = 6.2
	arm.margin = 0.25
	camera_pivot.add_child(arm)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0, 0)
	camera.current = true
	arm.add_child(camera)

func _build_diamond() -> void:
	diamond_character = CHARACTER_CATALOG.instantiate_character("diamond")
	diamond_character.name = "Diamond_Story_Character"
	diamond_character.position = Vector3(3.2, 0.0, -1.5)
	add_child(diamond_character)
	diamond_animation = _find_character_animation_player(diamond_character)
	_play_animation(diamond_animation, "Idle")
	var marker := OmniLight3D.new()
	marker.name = "Diamond_Signal_Marker"
	marker.position = Vector3(0.0, 2.2, 0.0)
	marker.light_color = Color(0.12, 0.78, 0.95)
	marker.light_energy = 0.65
	marker.omni_range = 4.0
	diamond_character.add_child(marker)
	var label := Label3D.new()
	label.name = "Character_Name"
	label.text = "DIAMOND"
	label.position = Vector3(0.0, 2.15, 0.0)
	label.font_size = 32
	label.modulate = Color(0.55, 0.9, 1.0)
	diamond_character.add_child(label)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	hud.name = "SUPERCELL_HUD"
	hud.layer = 10
	add_child(hud)
	safe_root = Control.new()
	safe_root.name = "SafeAreaRoot"
	safe_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(safe_root)
	_apply_safe_area()
	var objective := PanelContainer.new()
	objective.name = "ObjectiveCard"
	objective.anchor_left = 0.02
	objective.anchor_right = 0.40
	objective.anchor_top = 0.025
	objective.anchor_bottom = 0.205
	objective.add_theme_stylebox_override("panel", _hud_panel_style(Color(0.025, 0.045, 0.065, 0.90)))
	safe_root.add_child(objective)
	var objective_layout := VBoxContainer.new()
	objective.add_child(objective_layout)
	var heading := Label.new()
	heading.text = "SUPERCELL  /  CALDER • 2038"
	heading.add_theme_font_size_override("font_size", 15)
	heading.add_theme_color_override("font_color", Color("#8CEBFA"))
	objective_layout.add_child(heading)
	mission_objective_label = Label.new()
	mission_objective_label.name = "ObjectiveText"
	mission_objective_label.text = "OBJECTIVE  •  FIND DIAMOND"
	mission_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mission_objective_label.add_theme_font_size_override("font_size", 14)
	objective_layout.add_child(mission_objective_label)
	var direction_row := HBoxContainer.new()
	objective_layout.add_child(direction_row)
	objective_arrow = Label.new()
	objective_arrow.text = "↑"
	objective_arrow.add_theme_font_size_override("font_size", 20)
	objective_arrow.add_theme_color_override("font_color", Color("#E10600"))
	direction_row.add_child(objective_arrow)
	objective_distance_label = Label.new()
	objective_distance_label.text = "TARGET -- m"
	objective_distance_label.add_theme_font_size_override("font_size", 13)
	direction_row.add_child(objective_distance_label)
	var compass_panel := PanelContainer.new()
	compass_panel.name = "Compass"
	compass_panel.anchor_left = 0.43
	compass_panel.anchor_right = 0.57
	compass_panel.anchor_top = 0.025
	compass_panel.anchor_bottom = 0.105
	compass_panel.add_theme_stylebox_override("panel", _hud_panel_style(Color(0.025, 0.045, 0.065, 0.84)))
	safe_root.add_child(compass_panel)
	compass_label = Label.new()
	compass_label.text = "N • 000°"
	compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	compass_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	compass_panel.add_child(compass_label)
	var radar := Panel.new()
	radar.name = "CompassRadar"
	radar.anchor_left = 0.445
	radar.anchor_right = 0.555
	radar.anchor_top = 0.13
	radar.anchor_bottom = 0.31
	radar.add_theme_stylebox_override("panel", _hud_panel_style(Color(0.025, 0.045, 0.065, 0.80), true))
	safe_root.add_child(radar)
	var cross_h := ColorRect.new()
	cross_h.color = Color(0.16, 0.42, 0.49, 0.55)
	cross_h.anchor_left = 0.12
	cross_h.anchor_right = 0.88
	cross_h.anchor_top = 0.49
	cross_h.anchor_bottom = 0.51
	radar.add_child(cross_h)
	var cross_v := ColorRect.new()
	cross_v.color = Color(0.16, 0.42, 0.49, 0.55)
	cross_v.anchor_left = 0.49
	cross_v.anchor_right = 0.51
	cross_v.anchor_top = 0.12
	cross_v.anchor_bottom = 0.88
	radar.add_child(cross_v)
	minimap_marker = Label.new()
	minimap_marker.text = "▲"
	minimap_marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	minimap_marker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	minimap_marker.anchor_left = 0.35
	minimap_marker.anchor_right = 0.65
	minimap_marker.anchor_top = 0.35
	minimap_marker.anchor_bottom = 0.65
	minimap_marker.add_theme_color_override("font_color", Color("#E10600"))
	radar.add_child(minimap_marker)
	var stats := PanelContainer.new()
	stats.name = "PlayerStatus"
	stats.anchor_left = 0.62
	stats.anchor_right = 0.98
	stats.anchor_top = 0.025
	stats.anchor_bottom = 0.235
	stats.add_theme_stylebox_override("panel", _hud_panel_style(Color(0.025, 0.045, 0.065, 0.90)))
	safe_root.add_child(stats)
	var stats_layout := VBoxContainer.new()
	stats_layout.add_theme_constant_override("separation", 3)
	stats.add_child(stats_layout)
	health_bar = _add_status_bar(stats_layout, "♥ HEALTH", 100.0, Color("#E65C66"))
	stamina_bar = _add_status_bar(stats_layout, "⚡ STAMINA", 100.0, Color("#E9C66A"))
	ability_bar = _add_status_bar(stats_layout, "◈ PULSE", 0.0, Color("#58DDF5"))
	health_warning = Label.new()
	health_warning.text = "LOW HEALTH"
	health_warning.visible = false
	health_warning.add_theme_color_override("font_color", Color("#FF6B72"))
	stats_layout.add_child(health_warning)
	pause_button = _make_hud_button("Ⅱ")
	pause_button.name = "PauseButton"
	pause_button.anchor_left = 0.86
	pause_button.anchor_right = 0.925
	pause_button.anchor_top = 0.255
	pause_button.anchor_bottom = 0.355
	pause_button.pressed.connect(_toggle_pause)
	safe_root.add_child(pause_button)
	settings_button = _make_hud_button("⚙")
	settings_button.name = "SettingsButton"
	settings_button.anchor_left = 0.93
	settings_button.anchor_right = 0.995
	settings_button.anchor_top = 0.255
	settings_button.anchor_bottom = 0.355
	settings_button.pressed.connect(_open_settings)
	safe_root.add_child(settings_button)
	interaction_prompt = Label.new()
	interaction_prompt.name = "InteractionPrompt"
	interaction_prompt.text = "EXPLORE CALDER SECTOR"
	interaction_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_prompt.anchor_left = 0.28
	interaction_prompt.anchor_right = 0.72
	interaction_prompt.anchor_top = 0.88
	interaction_prompt.anchor_bottom = 0.97
	interaction_prompt.add_theme_font_size_override("font_size", 15)
	interaction_prompt.add_theme_color_override("font_color", Color("#F2F4F7"))
	safe_root.add_child(interaction_prompt)
	joystick_base = Panel.new()
	joystick_base.name = "DynamicJoystickBase"
	joystick_base.size = Vector2.ONE * joystick_radius * 2.0
	joystick_base.visible = true
	joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick_base.add_theme_stylebox_override("panel", _hud_panel_style(Color(0.08, 0.15, 0.20, 0.52), true))
	safe_root.add_child(joystick_base)
	joystick_knob = Panel.new()
	joystick_knob.name = "DynamicJoystickKnob"
	joystick_knob.size = Vector2(56, 56)
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick_knob.add_theme_stylebox_override("panel", _hud_panel_style(Color(0.40, 0.83, 0.92, 0.84), true))
	joystick_base.add_child(joystick_knob)
	jump_button = _make_hud_button("JUMP")
	jump_button.name = "JumpButton"
	jump_button.anchor_left = 0.875
	jump_button.anchor_right = 0.99
	jump_button.anchor_top = 0.76
	jump_button.anchor_bottom = 0.96
	jump_button.button_down.connect(_on_jump_pressed)
	safe_root.add_child(jump_button)
	interact_button = _make_hud_button("INTERACT")
	interact_button.name = "InteractButton"
	interact_button.anchor_left = 0.74
	interact_button.anchor_right = 0.855
	interact_button.anchor_top = 0.67
	interact_button.anchor_bottom = 0.80
	interact_button.visible = false
	interact_button.pressed.connect(_interact_with_diamond)
	safe_root.add_child(interact_button)
	dodge_button = _make_hud_button("DODGE")
	dodge_button.name = "DodgeButton"
	dodge_button.anchor_left = 0.74
	dodge_button.anchor_right = 0.855
	dodge_button.anchor_top = 0.51
	dodge_button.anchor_bottom = 0.64
	dodge_button.disabled = false
	dodge_button.tooltip_text = "Dodge roll (cooldown)"
	dodge_button.pressed.connect(_request_dodge)
	safe_root.add_child(dodge_button)
	_build_dialogue_ui()
	_build_pulse_button()
	_build_pause_overlay()
	_update_touch_settings()
	_apply_mobile_hud_layout()


func _on_viewport_resized() -> void:
	_apply_safe_area()
	_apply_mobile_hud_layout()

func _apply_mobile_hud_layout() -> void:
	if safe_root == null:
		return
	var view_size := get_viewport().get_visible_rect().size
	if view_size.x <= 0.0 or view_size.y <= 0.0:
		return
	var ui_scale := clampf(minf(view_size.x / 1920.0, view_size.y / 1080.0), 0.72, 1.0)
	var margin := 22.0 * ui_scale
	var objective := safe_root.get_node_or_null("ObjectiveCard") as Control
	if objective != null:
		objective.anchor_left = 0.0
		objective.anchor_right = 0.0
		objective.anchor_top = 0.0
		objective.anchor_bottom = 0.0
		objective.position = Vector2(margin, margin)
		objective.size = Vector2(minf(view_size.x * 0.28, 520.0 * ui_scale), 0.0)
		objective.custom_minimum_size.y = 0.0
		objective.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		objective.add_theme_constant_override("margin_left", 10)
		objective.add_theme_constant_override("margin_right", 10)
		objective.add_theme_constant_override("margin_top", 5)
		objective.add_theme_constant_override("margin_bottom", 5)
	var compass := safe_root.get_node_or_null("Compass") as Control
	if compass != null:
		compass.anchor_left = 0.5
		compass.anchor_right = 0.5
		compass.anchor_top = 0.0
		compass.anchor_bottom = 0.0
		compass.position = Vector2(-82.0 * ui_scale, margin)
		compass.size = Vector2(164.0 * ui_scale, 34.0 * ui_scale)
	var radar := safe_root.get_node_or_null("CompassRadar") as Control
	if radar != null:
		radar.anchor_left = 1.0
		radar.anchor_right = 1.0
		radar.anchor_top = 0.0
		radar.anchor_bottom = 0.0
		radar.position = Vector2(-154.0 * ui_scale - margin, 64.0 * ui_scale + margin)
		radar.size = Vector2(140.0 * ui_scale, 140.0 * ui_scale)
	var stats := safe_root.get_node_or_null("PlayerStatus") as Control
	if stats != null:
		stats.anchor_left = 1.0
		stats.anchor_right = 1.0
		stats.anchor_top = 0.0
		stats.anchor_bottom = 0.0
		stats.position = Vector2(-370.0 * ui_scale - margin, 64.0 * ui_scale + margin)
		stats.size = Vector2(195.0 * ui_scale, 112.0 * ui_scale)
	var small_button := 44.0 * ui_scale
	for pair in [[pause_button, Vector2(-104.0 * ui_scale - margin, margin)], [settings_button, Vector2(-52.0 * ui_scale - margin, margin)]]:
		var control: Control = pair[0]
		if control != null:
			control.anchor_left = 1.0
			control.anchor_right = 1.0
			control.anchor_top = 0.0
			control.anchor_bottom = 0.0
			control.position = pair[1]
			control.size = Vector2(small_button, small_button)
			control.custom_minimum_size = Vector2(small_button, small_button)
			control.add_theme_font_size_override("font_size", 17)
	var action_size := clampf(84.0 * ui_scale, 72.0, 88.0)
	var bottom_y := view_size.y - action_size - margin
	var right_x := view_size.x - action_size - margin
	for pair in [[dodge_button, Vector2(right_x - action_size - 12.0 * ui_scale, bottom_y)], [jump_button, Vector2(right_x, bottom_y)]]:
		var control: Control = pair[0]
		if control != null:
			control.anchor_left = 0.0
			control.anchor_right = 0.0
			control.anchor_top = 0.0
			control.anchor_bottom = 0.0
			control.position = pair[1]
			control.size = Vector2(action_size, action_size)
			control.custom_minimum_size = Vector2(action_size, action_size)
			control.add_theme_stylebox_override("normal", _hud_panel_style(Color(0.035, 0.09, 0.12, 0.88), true))
			control.add_theme_stylebox_override("hover", _hud_panel_style(Color(0.08, 0.22, 0.28, 0.96), true))
			control.add_theme_stylebox_override("pressed", _hud_panel_style(Color(0.13, 0.38, 0.45, 0.98), true))
			control.add_theme_font_size_override("font_size", 12)
	for control in [interact_button, pulse_button]:
		if control != null:
			control.anchor_left = 0.0
			control.anchor_right = 0.0
			control.anchor_top = 0.0
			control.anchor_bottom = 0.0
			control.position = Vector2(right_x - action_size - 12.0 * ui_scale, bottom_y - action_size - 12.0 * ui_scale)
			control.size = Vector2(action_size, action_size)
			control.custom_minimum_size = Vector2(action_size, action_size)
			control.add_theme_stylebox_override("normal", _hud_panel_style(Color(0.035, 0.09, 0.12, 0.88), true))
	if interaction_prompt != null:
		interaction_prompt.anchor_left = 0.30
		interaction_prompt.anchor_right = 0.70
		interaction_prompt.anchor_top = 0.82
		interaction_prompt.anchor_bottom = 0.90
	if joystick_base != null:
		joystick_base.visible = true
		joystick_knob.visible = true
		joystick_base.anchor_left = 0.0
		joystick_base.anchor_right = 0.0
		joystick_base.anchor_top = 1.0
		joystick_base.anchor_bottom = 1.0
		joystick_base.position = Vector2(margin, -176.0 * ui_scale - margin)
		joystick_base.size = Vector2(144.0 * ui_scale, 144.0 * ui_scale)
		joystick_knob.size = Vector2(52.0 * ui_scale, 52.0 * ui_scale)
		joystick_knob.position = (joystick_base.size - joystick_knob.size) * 0.5

func _hud_panel_style(color: Color, circular := false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(0.18, 0.68, 0.78, 0.72)
	style.set_border_width_all(1)
	style.set_corner_radius_all(64 if circular else 12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 48)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", Color("#F2F4F7"))
	button.add_theme_stylebox_override("normal", _hud_panel_style(Color(0.035, 0.09, 0.12, 0.90)))
	button.add_theme_stylebox_override("hover", _hud_panel_style(Color(0.08, 0.22, 0.28, 0.96)))
	button.add_theme_stylebox_override("pressed", _hud_panel_style(Color(0.13, 0.38, 0.45, 0.98)))
	return button

func _make_hud_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(64, 58)
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color("#F2F4F7"))
	button.add_theme_stylebox_override("normal", _hud_panel_style(Color(0.035, 0.09, 0.12, 0.82), true))
	button.add_theme_stylebox_override("hover", _hud_panel_style(Color(0.08, 0.22, 0.28, 0.92), true))
	button.add_theme_stylebox_override("pressed", _hud_panel_style(Color(0.13, 0.38, 0.45, 0.96), true))
	return button

func _add_status_bar(parent: VBoxContainer, caption: String, initial_value: float, tint: Color) -> ProgressBar:
	var label := Label.new()
	label.text = caption + "  100"
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color("#E1E7EC"))
	parent.add_child(label)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 9)
	bar.min_value = 0
	bar.max_value = 100
	bar.value = initial_value
	bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = tint
	fill.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("fill", fill)
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.12, 0.16, 0.19, 0.95)
	background.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background", background)
	parent.add_child(bar)
	bar.set_meta("caption_label", label)
	return bar

func _update_hud(_delta: float) -> void:
	if health_bar != null:
		health_bar.value = health_value
		var l := health_bar.get_meta("caption_label") as Label
		if l != null: l.text = "♥ HEALTH %d" % int(round(health_value))
	if stamina_bar != null:
		stamina_bar.value = stamina_value
		var l := stamina_bar.get_meta("caption_label") as Label
		if l != null: l.text = "⚡ STAMINA %d" % int(round(stamina_value))
	if ability_bar != null:
		ability_bar.value = 100.0 if pulse_unlocked else 0.0
		var l := ability_bar.get_meta("caption_label") as Label
		if l != null: l.text = "◈ PULSE %s" % ("READY" if pulse_unlocked else "LOCKED")
	if health_warning != null: health_warning.visible = health_value <= 25.0
	if fps_label != null:
		fps_label.visible = fps_counter_enabled
		fps_label.text = "%d FPS" % int(Engine.get_frames_per_second())
	var target: Node3D
	if mission_stage == 0: target = diamond_character
	elif mission_stage < 3: target = signal_receiver
	if target != null and is_instance_valid(target) and player != null:
		var offset := target.global_position - player.global_position
		objective_distance_label.text = "TARGET %d m" % int(round(offset.length()))
		var relative := wrapf(atan2(offset.x, offset.z) - yaw, -PI, PI)
		objective_arrow.rotation = -relative
		minimap_marker.rotation = -relative
	else:
		objective_distance_label.text = "AREA SECURED"
		objective_arrow.text = "✓"
		minimap_marker.text = "✓"
	compass_label.text = "N • %03d°" % posmod(int(round(rad_to_deg(wrapf(yaw, -PI, PI)))), 360)

func _build_pause_overlay() -> void:
	pause_panel = PanelContainer.new()
	pause_panel.name = "PauseOverlay"
	pause_panel.anchor_left = 0.32
	pause_panel.anchor_right = 0.68
	pause_panel.anchor_top = 0.24
	pause_panel.anchor_bottom = 0.76
	pause_panel.visible = false
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.add_theme_stylebox_override("panel", _hud_panel_style(Color(0.025, 0.045, 0.065, 0.97)))
	safe_root.add_child(pause_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	pause_panel.add_child(layout)
	var heading := Label.new()
	heading.text = "PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 24)
	layout.add_child(heading)
	var resume := _make_button("RESUME")
	resume.pressed.connect(_resume_game)
	layout.add_child(resume)
	var settings := _make_button("SETTINGS")
	settings.pressed.connect(_show_settings_panel)
	layout.add_child(settings)

	settings_panel = PanelContainer.new()
	settings_panel.name = "SettingsPanel"
	settings_panel.anchor_left = 0.20
	settings_panel.anchor_right = 0.80
	settings_panel.anchor_top = 0.10
	settings_panel.anchor_bottom = 0.90
	settings_panel.visible = false
	settings_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	settings_panel.add_theme_stylebox_override("panel", _hud_panel_style(Color(0.025, 0.045, 0.065, 0.99)))
	safe_root.add_child(settings_panel)
	var scroll := ScrollContainer.new()
	settings_panel.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	scroll.add_child(box)
	var title := Label.new()
	title.text = "GAME SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	box.add_child(title)

	var graphics := OptionButton.new()
	graphics.add_item("LOW", 0)
	graphics.add_item("MEDIUM", 1)
	graphics.add_item("HIGH", 2)
	graphics.add_item("AUTO", 3)
	graphics.select(graphics_quality)
	graphics.item_selected.connect(func(i: int) -> void: graphics_quality = i; _apply_settings(); _save_settings())
	box.add_child(graphics)
	_add_settings_slider(box, "BRIGHTNESS", 0.7, 1.3, 0.05, brightness_value, func(v: float) -> void: brightness_value = v; _apply_brightness(); _save_settings())
	_add_settings_slider(box, "CAMERA SENSITIVITY", 0.002, 0.010, 0.0005, camera_sensitivity, func(v: float) -> void: camera_sensitivity = v; _save_settings())
	_add_settings_slider(box, "JOYSTICK SIZE", 0.75, 1.35, 0.05, joystick_size_scale, func(v: float) -> void: joystick_size_scale = v; _update_touch_settings(); _save_settings())
	_add_settings_slider(box, "BUTTON SIZE", 0.80, 1.25, 0.05, button_size_scale, func(v: float) -> void: button_size_scale = v; _update_touch_settings(); _save_settings())
	_add_settings_slider(box, "BUTTON OPACITY", 0.4, 1.0, 0.05, button_opacity, func(v: float) -> void: button_opacity = v; _update_touch_settings(); _save_settings())
	_add_settings_slider(box, "MASTER VOLUME", 0.0, 1.0, 0.05, master_volume, func(v: float) -> void: master_volume = v; _apply_audio_settings(); _save_settings())
	_add_settings_slider(box, "MUSIC VOLUME", 0.0, 1.0, 0.05, music_volume, func(v: float) -> void: music_volume = v; _apply_audio_settings(); _save_settings())
	_add_settings_slider(box, "SFX VOLUME", 0.0, 1.0, 0.05, sfx_volume, func(v: float) -> void: sfx_volume = v; _apply_audio_settings(); _save_settings())
	var vibration := CheckButton.new()
	vibration.text = "VIBRATION"
	vibration.button_pressed = vibration_enabled
	vibration.toggled.connect(func(v: bool) -> void: vibration_enabled = v; _save_settings())
	box.add_child(vibration)
	var subtitles := CheckButton.new()
	subtitles.text = "DIALOGUE SUBTITLES"
	subtitles.button_pressed = subtitles_enabled
	subtitles.toggled.connect(func(v: bool) -> void:
		subtitles_enabled = v
		if dialogue_text != null:
			dialogue_text.visible = v
		_save_settings()
	)
	box.add_child(subtitles)
	var fps := CheckButton.new()
	fps.text = "FPS COUNTER"
	fps.button_pressed = fps_counter_enabled
	fps.toggled.connect(func(v: bool) -> void: fps_counter_enabled = v; _save_settings())
	box.add_child(fps)
	var back := _make_button("BACK")
	back.pressed.connect(func() -> void: settings_panel.visible = false)
	box.add_child(back)

	fps_label = Label.new()
	fps_label.name = "FPSCounter"
	fps_label.anchor_left = 0.42
	fps_label.anchor_right = 0.58
	fps_label.anchor_top = 0.94
	fps_label.anchor_bottom = 0.99
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fps_label.visible = fps_counter_enabled
	safe_root.add_child(fps_label)

func _add_settings_slider(parent: VBoxContainer, caption: String, minimum: float, maximum: float, step: float, initial: float, callback: Callable) -> void:
	var label := Label.new()
	label.text = caption
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = initial
	slider.custom_minimum_size = Vector2(0, 28)
	slider.value_changed.connect(callback)
	parent.add_child(slider)

func _load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH): return
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null: return
	var data: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if data is Dictionary:
		camera_sensitivity = clampf(float(data.get("sensitivity", camera_sensitivity)), 0.002, 0.010)
		joystick_size_scale = clampf(float(data.get("joystick_size", joystick_size_scale)), 0.75, 1.35)
		button_size_scale = clampf(float(data.get("button_size", button_size_scale)), 0.80, 1.25)
		button_opacity = clampf(float(data.get("button_opacity", button_opacity)), 0.4, 1.0)
		brightness_value = clampf(float(data.get("brightness", brightness_value)), 0.7, 1.3)
		graphics_quality = clampi(int(data.get("graphics", graphics_quality)), 0, 3)
		master_volume = clampf(float(data.get("master_volume", master_volume)), 0.0, 1.0)
		music_volume = clampf(float(data.get("music_volume", music_volume)), 0.0, 1.0)
		sfx_volume = clampf(float(data.get("sfx_volume", sfx_volume)), 0.0, 1.0)
		vibration_enabled = bool(data.get("vibration", vibration_enabled))
		subtitles_enabled = bool(data.get("subtitles", subtitles_enabled))
		fps_counter_enabled = bool(data.get("fps", false))

func _save_settings() -> void:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file == null: return
	file.store_string(JSON.stringify({
		"sensitivity": camera_sensitivity,
		"joystick_size": joystick_size_scale,
		"button_size": button_size_scale,
		"button_opacity": button_opacity,
		"brightness": brightness_value,
		"graphics": graphics_quality,
		"master_volume": master_volume,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"vibration": vibration_enabled,
		"subtitles": subtitles_enabled,
		"fps": fps_counter_enabled
	}))
	file.close()

func _apply_brightness() -> void:
	if world_environment != null and world_environment.environment != null:
		world_environment.environment.adjustment_enabled = true
		world_environment.environment.adjustment_brightness = brightness_value

func _apply_settings() -> void:
	_apply_brightness()
	var viewport := get_viewport()
	if viewport != null:
		var scale_3d := 0.85
		match graphics_quality:
			0: scale_3d = 0.72
			1: scale_3d = 0.85
			2: scale_3d = 1.0
			3: scale_3d = 0.72 if OS.get_name() == "Android" and OS.get_processor_count() <= 6 else 0.85
		viewport.scaling_3d_scale = scale_3d
	_apply_audio_settings()
	_update_touch_settings()

func _ensure_audio_bus(bus_name: String) -> int:
	var index := AudioServer.get_bus_index(bus_name)
	if index >= 0: return index
	AudioServer.add_bus()
	index = AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	return index

func _apply_audio_settings() -> void:
	var master_index := AudioServer.get_bus_index("Master")
	if master_index >= 0: AudioServer.set_bus_volume_linear(master_index, master_volume)
	var music_index := _ensure_audio_bus("Music")
	var sfx_index := _ensure_audio_bus("SFX")
	AudioServer.set_bus_volume_linear(music_index, music_volume)
	AudioServer.set_bus_volume_linear(sfx_index, sfx_volume)

func _update_touch_settings() -> void:
	joystick_radius = 76.0 * joystick_size_scale
	if joystick_base != null:
		joystick_base.size = Vector2.ONE * joystick_radius * 2.0
		joystick_base.modulate.a = button_opacity
	if joystick_knob != null: joystick_knob.modulate.a = button_opacity
	for control in [jump_button, interact_button, pulse_button, dodge_button, pause_button, settings_button]:
		if control != null:
			control.modulate.a = button_opacity
			control.scale = Vector2.ONE * button_size_scale

func _on_jump_pressed() -> void:
	jump_requested = true
	if vibration_enabled: Input.vibrate_handheld(18)

func _open_settings() -> void:
	if pause_panel != null: pause_panel.visible = true
	if settings_panel != null: settings_panel.visible = true
	get_tree().paused = true

