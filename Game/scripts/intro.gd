extends Control

const MENU_SCENE := "res://Game/scenes/main_menu.tscn"
const GAME_ICON_PATH := "res://Assets/Art/Branding/SUPERCELL_GameIcon_Master.svg"
const GAME_WORDMARK_PATH := "res://Assets/Art/Branding/SUPERCELL_Wordmark.svg"

var _finished := false

func _ready() -> void:
	_build_intro()
	_play_intro()

func _build_intro() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var background := ColorRect.new()
	background.color = Color("#071426")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var glow := ColorRect.new()
	glow.color = Color(0.035, 0.30, 0.43, 0.10)
	glow.position = Vector2(0, 0)
	glow.size = Vector2(1280, 360)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)

	var studio := Label.new()
	studio.name = "StudioIdentity"
	studio.text = "GILES TECH"
	studio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	studio.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	studio.add_theme_font_size_override("font_size", 38)
	studio.add_theme_color_override("font_color", Color("#B8F5FF"))
	studio.add_theme_constant_override("outline_size", 1)
	studio.add_theme_color_override("font_outline_color", Color("#24BDE9"))
	studio.set_anchors_preset(Control.PRESET_CENTER)
	studio.position = Vector2(-360, -52)
	studio.size = Vector2(720, 80)
	studio.modulate.a = 0.0
	add_child(studio)

	var studio_tagline := Label.new()
	studio_tagline.text = "CREATIVE INNOVATION"
	studio_tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	studio_tagline.add_theme_font_size_override("font_size", 15)
	studio_tagline.add_theme_color_override("font_color", Color("#83A9C1"))
	studio_tagline.set_anchors_preset(Control.PRESET_CENTER)
	studio_tagline.position = Vector2(-360, 24)
	studio_tagline.size = Vector2(720, 34)
	studio_tagline.modulate.a = 0.0
	add_child(studio_tagline)

	var icon := TextureRect.new()
	icon.name = "SupercellCrest"
	icon.texture = load(GAME_ICON_PATH) as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.set_anchors_preset(Control.PRESET_CENTER)
	icon.position = Vector2(-112, -170)
	icon.size = Vector2(224, 224)
	icon.pivot_offset = Vector2(112, 112)
	icon.modulate.a = 0.0
	icon.scale = Vector2(0.82, 0.82)
	add_child(icon)

	var wordmark := TextureRect.new()
	wordmark.name = "SupercellWordmark"
	wordmark.texture = load(GAME_WORDMARK_PATH) as Texture2D
	wordmark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wordmark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	wordmark.set_anchors_preset(Control.PRESET_CENTER)
	wordmark.position = Vector2(-330, 78)
	wordmark.size = Vector2(660, 215)
	wordmark.modulate.a = 0.0
	add_child(wordmark)

	var skip := Label.new()
	skip.text = "TAP ANYWHERE TO SKIP"
	skip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	skip.offset_top = -58
	skip.offset_bottom = -22
	skip.add_theme_font_size_override("font_size", 13)
	skip.add_theme_color_override("font_color", Color(0.62, 0.76, 0.84, 0.72))
	add_child(skip)

func _play_intro() -> void:
	var studio: Label = get_node("StudioIdentity")
	var studio_tagline: Label = get_child(3)
	var icon: TextureRect = get_node("SupercellCrest")
	var wordmark: TextureRect = get_node("SupercellWordmark")
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(studio, "modulate:a", 1.0, 0.65)
	tween.parallel().tween_property(studio_tagline, "modulate:a", 1.0, 0.65)
	tween.tween_interval(1.0)
	tween.tween_property(studio, "modulate:a", 0.0, 0.45)
	tween.parallel().tween_property(studio_tagline, "modulate:a", 0.0, 0.45)
	tween.tween_property(icon, "modulate:a", 1.0, 0.65)
	tween.parallel().tween_property(icon, "scale", Vector2.ONE, 0.85)
	tween.tween_property(wordmark, "modulate:a", 1.0, 0.7)
	tween.tween_interval(1.0)
	tween.tween_callback(_finish_intro)

func _input(event: InputEvent) -> void:
	if _finished:
		return
	if event is InputEventScreenTouch and event.pressed:
		_finish_intro()
	elif event is InputEventMouseButton and event.pressed:
		_finish_intro()
	elif event is InputEventKey and event.pressed and not event.echo:
		_finish_intro()

func _finish_intro() -> void:
	if _finished:
		return
	_finished = true
	get_tree().change_scene_to_file(MENU_SCENE)
