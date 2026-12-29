extends Control

const MENU_SCENE := "res://Game/scenes/main_menu.tscn"
const STUDIO_LOGO_PATH := "res://Assets/Art/Branding/GilesTechStudios_AppIcon.svg"
var _finished := false

func _ready() -> void:
	_build_intro()
	_play_intro()

func _build_intro() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color("#0B0D12")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var logo := TextureRect.new()
	logo.name = "StudioLogo"
	logo.texture = load(STUDIO_LOGO_PATH) as Texture2D
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.anchor_left = 0.31
	logo.anchor_right = 0.69
	logo.anchor_top = 0.12
	logo.anchor_bottom = 0.68
	logo.modulate.a = 0.0
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(logo)

	# Keep the studio wordmark as native UI text: SVG text rendering is not
	# consistent across Android SVG importers and must not hide the studio name.
	var studio_name := Label.new()
	studio_name.name = "StudioName"
	studio_name.text = "GILES TECH STUDIOS"
	studio_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	studio_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	studio_name.anchor_left = 0.08
	studio_name.anchor_right = 0.92
	studio_name.anchor_top = 0.70
	studio_name.anchor_bottom = 0.84
	studio_name.add_theme_font_size_override("font_size", 32)
	studio_name.add_theme_color_override("font_color", Color("#F4F6F8"))
	studio_name.add_theme_constant_override("outline_size", 2)
	studio_name.add_theme_color_override("font_outline_color", Color("#0B0D12"))
	studio_name.modulate.a = 0.0
	studio_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(studio_name)

	var skip := Label.new()
	skip.text = "TAP ANYWHERE TO CONTINUE"
	skip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	skip.offset_top = -48
	skip.offset_bottom = -16
	skip.add_theme_font_size_override("font_size", 12)
	skip.add_theme_color_override("font_color", Color(0.7, 0.73, 0.78, 0.7))
	skip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(skip)

func _play_intro() -> void:
	var logo: TextureRect = get_node("StudioLogo")
	var studio_name: Label = get_node("StudioName")
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(logo, "modulate:a", 1.0, 0.9)
	tw.parallel().tween_property(studio_name, "modulate:a", 1.0, 0.9)
	tw.tween_interval(2.0)
	tw.tween_property(logo, "modulate:a", 0.0, 0.45)
	tw.parallel().tween_property(studio_name, "modulate:a", 0.0, 0.45)
	tw.tween_callback(_finish_intro)

func _input(event: InputEvent) -> void:
	if _finished:
		return
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed and not event.echo):
		_finish_intro()

func _finish_intro() -> void:
	if _finished:
		return
	_finished = true
	get_tree().change_scene_to_file(MENU_SCENE)
