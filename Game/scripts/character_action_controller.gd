extends Node
class_name CharacterActionController

signal action_started(action_name: StringName)
signal action_finished(action_name: StringName)

@export var locomotion_blend_time := 0.12
@export var action_blend_time := 0.08
@export var action_cooldown := 0.35

var animation_player: AnimationPlayer
var skeleton: Skeleton3D
var current_locomotion: StringName = &""
var current_action: StringName = &""
var generated_locomotion: Array[StringName] = []
var _action_timer := 0.0
var _action_active := false

const ANIMATION_ALIASES := {
	"idle": ["idle", "stand", "breathing"],
	"walk": ["walk", "walking", "move"],
	"run": ["run", "running", "sprint", "jog"],
	"jump": ["jump", "takeoff"],
	"fall": ["fall", "airborne"],
	"land": ["land", "landing"],
	"dodge": ["dodge", "evade", "roll"],
	"primary": ["primary", "attack", "strike", "swing"],
	"secondary": ["secondary", "combo", "heavy"],
	"ability": ["ability", "special", "pulse", "power"],
	"hit": ["hit", "react", "stagger"],
	"victory": ["victory", "celebrate"]
}
const TRACKED_BONES := ["Hips", "Spine", "Neck", "Head", "LeftShoulder", "RightShoulder", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot"]

func bind_character(character_root: Node) -> bool:
	animation_player = character_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	skeleton = _find_skeleton(character_root)
	if animation_player == null:
		push_warning("CharacterActionController: no AnimationPlayer found under %s." % character_root.name)
		return false
	if skeleton != null:
		_install_generated_locomotion()
	else:
		push_warning("CharacterActionController: no Skeleton3D found; imported clips only.")
	current_locomotion = &""
	current_action = &""
	_action_active = false
	play_locomotion(&"idle")
	return true

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _process(delta: float) -> void:
	_action_timer = maxf(0.0, _action_timer - delta)
	if animation_player == null:
		return
	if _action_active and not animation_player.is_playing():
		var finished := current_action
		_action_active = false
		current_action = &""
		action_finished.emit(finished)
		_play_alias(current_locomotion, locomotion_blend_time)
	elif not _action_active and current_locomotion == &"land" and not animation_player.is_playing():
		current_locomotion = &""

func play_locomotion(state: StringName) -> void:
	if animation_player == null:
		return
	if state == current_locomotion and animation_player.is_playing():
		return
	current_locomotion = state
	if not _action_active and not _play_alias(state, locomotion_blend_time):
		push_warning("CharacterActionController: locomotion clip is unavailable: %s" % state)

func request_action(action: StringName, force := false) -> bool:
	if animation_player == null or action == &"" or (_action_active and not force) or (_action_timer > 0.0 and not force):
		return false
	if not _has_alias(action):
		push_warning("CharacterActionController: animation action '%s' is not available." % action)
		return false
	current_action = action
	_action_active = true
	_action_timer = action_cooldown
	_play_alias(action, action_blend_time)
	action_started.emit(action)
	return true

func cancel_action() -> void:
	if not _action_active:
		return
	var cancelled := current_action
	_action_active = false
	current_action = &""
	_play_alias(current_locomotion, locomotion_blend_time)
	action_finished.emit(cancelled)

func has_action(action: StringName) -> bool:
	return _has_alias(action)

func has_locomotion(state: StringName) -> bool:
	return _has_alias(state)

func get_source_animation_names() -> PackedStringArray:
	var result := PackedStringArray()
	if animation_player != null:
		for clip in animation_player.get_animation_list():
			if not String(clip).begins_with("Generated"):
				result.append(String(clip))
	return result

func _install_generated_locomotion() -> void:
	var library: AnimationLibrary
	if animation_player.has_animation_library(&""):
		library = animation_player.get_animation_library(&"")
	else:
		library = AnimationLibrary.new()
		if animation_player.add_animation_library(&"", library) != OK:
			push_error("CharacterActionController: could not create animation library.")
			return
	for state in ["Walk", "Run", "Jump", "Fall", "Land", "Dodge"]:
		var state_key := StringName(state.to_lower())
		if _has_alias(state_key):
			continue
		var clip_name: String = "Generated" + state
		if library.has_animation(clip_name):
			continue
		var clip := _make_bone_clip(state)
		if clip != null and library.add_animation(clip_name, clip) == OK:
			generated_locomotion.append(StringName(state.to_lower()))

func _make_bone_clip(state: String) -> Animation:
	if skeleton == null:
		return null
	var animation_root := animation_player.get_node_or_null(animation_player.root_node)
	if animation_root == null or not animation_root.is_ancestor_of(skeleton):
		animation_root = skeleton.get_parent()
	if animation_root == null:
		return null
	var animation := Animation.new()
	animation.resource_name = "Generated" + state
	var duration := 1.6
	var looping := true
	match state:
		"Run":
			duration = 0.88
		"Jump":
			duration = 0.52
			looping = false
		"Fall":
			duration = 0.72
		"Land":
			duration = 0.34
			looping = false
		"Dodge":
			duration = 0.52
			looping = false
	animation.length = duration
	animation.loop_mode = Animation.LOOP_LINEAR if looping else Animation.LOOP_NONE
	var phases := [0.0, 0.25, 0.5, 0.75, 1.0]
	for bone_name in TRACKED_BONES:
		var bone_index := skeleton.find_bone(bone_name)
		if bone_index < 0:
			continue
		var track := animation.add_track(Animation.TYPE_VALUE)
		animation.track_set_path(track, NodePath("%s:bone_pose/%d/rotation" % [str(animation_root.get_path_to(skeleton)), bone_index]))
		animation.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
		var base_rotation := skeleton.get_bone_pose_rotation(bone_index)
		for phase in phases:
			var time: float = duration * phase
			var offset := _bone_rotation(state, bone_name, phase)
			animation.track_insert_key(track, time, base_rotation * Quaternion.from_euler(offset))
	return animation

func _bone_rotation(state: String, bone_name: String, phase: float) -> Vector3:
	var side := -1.0 if bone_name.begins_with("Left") else 1.0
	var is_leg := "Leg" in bone_name
	var is_arm := "Arm" in bone_name or "Shoulder" in bone_name or "Hand" in bone_name
	match state:
		"Walk", "Run":
			var amplitude := 0.40 if state == "Walk" else 0.70
			var swing := sin(phase * TAU + (0.0 if side < 0.0 else PI))
			if bone_name.ends_with("UpperLeg"):
				return Vector3(swing * amplitude, 0, 0)
			if bone_name.ends_with("UpperArm"):
				return Vector3(-swing * amplitude * 0.62, 0, 0)
			if bone_name.ends_with("LowerLeg"):
				return Vector3(maxf(0.0, -swing) * -0.22, 0, 0)
			if bone_name.ends_with("Shoulder"):
				return Vector3(-swing * amplitude * 0.18, 0, side * 0.04)
			if bone_name == "Spine":
				return Vector3(0.025 if state == "Run" else 0.01, 0, 0)
			return Vector3.ZERO
		"Jump":
			var amount := sin(phase * PI)
			if bone_name.ends_with("UpperLeg"):
				return Vector3(-0.22 * amount, 0, 0)
			if bone_name.ends_with("UpperArm"):
				return Vector3(0.50 * amount, 0, 0)
			if bone_name.ends_with("LowerArm"):
				return Vector3(-0.28 * amount, 0, 0)
			if bone_name.ends_with("Shoulder") or bone_name.ends_with("Hand"):
				return Vector3(0.12 * amount, 0, side * 0.08 * amount)
			if bone_name == "Spine":
				return Vector3(-0.10 * amount, 0, 0)
			return Vector3.ZERO
		"Fall":
			if is_leg:
				return Vector3(-0.10, 0, 0)
			if is_arm:
				return Vector3(0.18, 0, side * 0.12)
			if bone_name == "Spine":
				return Vector3(0.08, 0, 0)
			return Vector3.ZERO
		"Land":
			var amount := sin(phase * PI)
			if bone_name.ends_with("UpperLeg"):
				return Vector3(-0.34 * amount, 0, 0)
			if bone_name.ends_with("LowerLeg"):
				return Vector3(0.48 * amount, 0, 0)
			if bone_name == "Spine":
				return Vector3(-0.08 * amount, 0, 0)
			return Vector3.ZERO
		"Dodge":
			var amount := sin(phase * PI)
			if bone_name == "Spine":
				return Vector3(0.42 * amount, 0.0, 0.0)
			if bone_name == "Hips":
				return Vector3(0.18 * amount, 0.0, 0.0)
			if bone_name.ends_with("UpperLeg"):
				return Vector3(-0.52 * amount, 0.0, 0.0)
			if bone_name.ends_with("LowerLeg"):
				return Vector3(0.68 * amount, 0.0, 0.0)
			if bone_name.ends_with("UpperArm"):
				return Vector3(-0.32 * amount, 0.0, side * 0.10 * amount)
			return Vector3.ZERO
	return Vector3.ZERO

func _has_alias(key: StringName) -> bool:
	if animation_player == null:
		return false
	var aliases: Array = ANIMATION_ALIASES.get(String(key), [String(key)])
	for clip in animation_player.get_animation_list():
		var normalized := String(clip).to_lower().replace(" ", "_").replace("-", "_")
		for alias_name in aliases:
			if normalized.contains(String(alias_name).to_lower()):
				return true
	return false

func _play_alias(key: StringName, blend_time: float) -> bool:
	if animation_player == null:
		return false
	var aliases: Array = ANIMATION_ALIASES.get(String(key), [String(key)])
	for clip in animation_player.get_animation_list():
		var normalized := String(clip).to_lower().replace(" ", "_").replace("-", "_")
		for alias_name in aliases:
			if normalized.contains(String(alias_name).to_lower()):
				var animation := animation_player.get_animation(clip)
				if animation != null:
					animation.loop_mode = Animation.LOOP_LINEAR if key in [&"idle", &"walk", &"run", &"fall"] else Animation.LOOP_NONE
				if animation_player.current_animation != clip or not animation_player.is_playing():
					animation_player.play(clip, blend_time)
				return true
	return false
