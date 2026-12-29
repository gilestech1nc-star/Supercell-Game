extends Node
class_name CharacterActionController

## Reusable animation state controller for SUPERCELL characters.
## Animation names are discovered by aliases so different imported rigs can
## use their own naming conventions without changing gameplay code.

signal action_started(action_name: StringName)
signal action_finished(action_name: StringName)

@export var locomotion_blend_time := 0.12
@export var action_blend_time := 0.08
@export var action_cooldown := 0.35

var animation_player: AnimationPlayer
var current_locomotion: StringName = &"idle"
var current_action: StringName = &""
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

func bind_character(character_root: Node) -> bool:
	animation_player = character_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player == null:
		push_warning("CharacterActionController: no AnimationPlayer found under %s." % character_root.name)
		return false
	current_locomotion = &""
	current_action = &""
	_action_active = false
	play_locomotion(&"idle")
	return true

func _process(delta: float) -> void:
	if _action_timer > 0.0:
		_action_timer = maxf(0.0, _action_timer - delta)
	if _action_active and animation_player != null and not animation_player.is_playing():
		var finished := current_action
		_action_active = false
		current_action = &""
		action_finished.emit(finished)
		_play_alias(current_locomotion, locomotion_blend_time)

func play_locomotion(state: StringName) -> void:
	if animation_player == null or state == current_locomotion:
		return
	current_locomotion = state
	if not _action_active:
		_play_alias(state, locomotion_blend_time)

func request_action(action: StringName, force := false) -> bool:
	if animation_player == null or action == &"":
		return false
	if _action_active and not force:
		return false
	if _action_timer > 0.0 and not force:
		return false
	if not _has_alias(action):
		push_warning("CharacterActionController: animation action '%s' is not available on this rig." % action)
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
				if animation_player.current_animation != clip:
					animation_player.play(clip, blend_time)
				return true
	return false
