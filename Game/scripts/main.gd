extends Node3D

const PLAYER_SPEED := 5.2
const SPRINT_SPEED := 8.0
const JUMP_VELOCITY := 5.0
const LOOK_SENSITIVITY := 0.006

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var move_touch := -1
var look_touch := -1
var move_vector := Vector2.ZERO
var jump_requested := false
var sprint_touch := false
var touch_start := Vector2.ZERO
var yaw := 0.0
var pitch := -0.16
var hud: CanvasLayer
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

func _ready() -> void:
	_load_game()
	_build_city()
	_build_signal_receiver()
	_build_player()
	_build_diamond()
	_build_hud()
	_apply_mission_state()

func _physics_process(delta: float) -> void:
	if not player:
		return
	if dialogue_active:
		player.velocity = Vector3.ZERO
		return
	var was_on_floor := player.is_on_floor()
	var started_jump := was_on_floor and jump_requested
	var input_vector := move_vector
	if input_vector.length() < 0.05:
		input_vector = Vector2(
			float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
			float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
		).normalized()
	var basis := Basis(Vector3.UP, yaw)
	var direction := (basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var speed := SPRINT_SPEED if sprint_touch or Input.is_key_pressed(KEY_SHIFT) else PLAYER_SPEED
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not was_on_floor:
		player.velocity.y -= 9.8 * delta
	elif started_jump:
		player.velocity.y = JUMP_VELOCITY
	jump_requested = false
	if direction.length() > 0.08:
		player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
	player.move_and_slide()
	_update_player_animation(direction.length(), speed, was_on_floor, started_jump)
	_update_interaction_state()
	if mission_stage == 2 and signal_revealed and player.global_position.distance_to(signal_receiver.global_position) <= 3.2:
		_complete_first_mission()
	camera_pivot.rotation.y = yaw
	camera_pivot.rotation.x = pitch

func _unhandled_input(event: InputEvent) -> void:
	var size := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < size.x * 0.43 and event.position.y > size.y * 0.42 and move_touch == -1:
				move_touch = event.index
				touch_start = event.position
				move_vector = Vector2.ZERO
			elif event.position.x > size.x * 0.68 and event.position.y > size.y * 0.58:
				if diamond_in_range:
					_interact_with_diamond()
				else:
					jump_requested = true
					sprint_touch = event.position.x < size.x * 0.84
			elif event.position.x > size.x * 0.43 and look_touch == -1:
				look_touch = event.index
				touch_start = event.position
		else:
			if event.index == move_touch:
				move_touch = -1
				move_vector = Vector2.ZERO
			if event.index == look_touch:
				look_touch = -1
			if event.position.x > size.x * 0.68:
				sprint_touch = false
	elif event is InputEventScreenDrag:
		if event.index == move_touch:
			var offset: Vector2 = (event.position - touch_start) / Vector2(size.x, size.y)
			move_vector = Vector2(clampf(offset.x * 3.2, -1.0, 1.0), clampf(offset.y * 3.2, -1.0, 1.0))
		elif event.index == look_touch:
			yaw -= event.relative.x * LOOK_SENSITIVITY
			pitch = clampf(pitch - event.relative.y * LOOK_SENSITIVITY, -0.75, 0.22)
	elif event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE:
			get_tree().quit()
		if event.pressed and event.keycode == KEY_SPACE:
			jump_requested = true
		if event.pressed and event.keycode == KEY_E and not dialogue_active:
			_interact_with_diamond()
		if event.keycode == KEY_SHIFT:
			sprint_touch = event.pressed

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
		player_action_controller.play_locomotion(&"run" if speed >= SPRINT_SPEED else &"walk")
	else:
		player_action_controller.play_locomotion(&"idle")

func _update_interaction_state() -> void:
	if diamond_character == null or dialogue_active:
		return
	diamond_in_range = player.global_position.distance_to(diamond_character.global_position) <= 4.8
	interaction_prompt.text = "TAP TO TALK" if diamond_in_range else "TAP: JUMP"
	interaction_prompt.visible = true

func _interact_with_diamond() -> void:
	if not diamond_in_range or dialogue_active:
		return
	dialogue_active = true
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
	pulse_button = Button.new()
	pulse_button.name = "PulseAbilityButton"
	pulse_button.text = "PULSE"
	pulse_button.anchor_left = 1.0
	pulse_button.anchor_right = 1.0
	pulse_button.position = Vector2(-150, 28)
	pulse_button.size = Vector2(120, 48)
	pulse_button.visible = false
	pulse_button.add_theme_font_size_override("font_size", 17)
	pulse_button.pressed.connect(_on_pulse_pressed)
	hud.add_child(pulse_button)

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
	hud.add_child(dialogue_panel)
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
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.56, 0.68)
	env.ambient_light_energy = 0.7
	world_env.environment = env
	add_child(world_env)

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
	player.position = Vector3(0, 0.92, 7)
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
	player.add_child(camera_pivot)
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
	add_child(hud)
	var title := Label.new()
	title.text = "SUPERCELL  /  CALDER 2038"
	title.position = Vector2(28, 22)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.65, 0.92, 0.98))
	hud.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "CHAPTER 01  •  FIND DIAMOND"
	subtitle.position = Vector2(30, 52)
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.78, 0.84, 0.88))
	hud.add_child(subtitle)
	mission_objective_label = Label.new()
	mission_objective_label.text = "OBJECTIVE  •  FIND DIAMOND"
	mission_objective_label.position = Vector2(30, 82)
	mission_objective_label.add_theme_font_size_override("font_size", 15)
	mission_objective_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.65))
	hud.add_child(mission_objective_label)
	interaction_prompt = Label.new()
	interaction_prompt.text = ""
	interaction_prompt.anchor_left = 1.0
	interaction_prompt.anchor_top = 1.0
	interaction_prompt.anchor_right = 1.0
	interaction_prompt.anchor_bottom = 1.0
	interaction_prompt.position = Vector2(-190, -150)
	interaction_prompt.add_theme_font_size_override("font_size", 18)
	interaction_prompt.add_theme_color_override("font_color", Color(0.45, 0.9, 0.98))
	hud.add_child(interaction_prompt)
	var controls := Label.new()
	controls.text = "LEFT: MOVE     RIGHT: LOOK     E / LOWER-RIGHT: INTERACT"
	controls.anchor_left = 0.0
	controls.anchor_top = 1.0
	controls.anchor_bottom = 1.0
	controls.position = Vector2(26, -42)
	controls.add_theme_font_size_override("font_size", 14)
	controls.add_theme_color_override("font_color", Color(0.88, 0.92, 0.94))
	hud.add_child(controls)
	var jump := Label.new()
	jump.text = "ACTION"
	jump.anchor_left = 1.0
	jump.anchor_top = 1.0
	jump.anchor_right = 1.0
	jump.anchor_bottom = 1.0
	jump.position = Vector2(-132, -116)
	jump.add_theme_font_size_override("font_size", 20)
	jump.add_theme_color_override("font_color", Color(0.45, 0.9, 0.98))
	hud.add_child(jump)
	_build_dialogue_ui()
	_build_pulse_button()
