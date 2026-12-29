extends Control

const MENU_SCENE := "res://Game/scenes/main_menu.tscn"
const STUDIO_LOGO_PATH := "res://Assets/Art/Branding/GilesTechStudios_Logo.svg"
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
	logo.anchor_left = 0.08
	logo.anchor_right = 0.92
	logo.anchor_top = 0.16
	logo.anchor_bottom = 0.78
	logo.modulate.a = 0.0
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(logo)
	var title := Label.new()
	title.name = "GameTitle"
	title.text = "AFTER THE SIRENS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.anchor_left = 0.05
	title.anchor_right = 0.95
	title.anchor_top = 0.40
	title.anchor_bottom = 0.57
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color("#F2F4F7"))
	title.add_theme_color_override("font_shadow_color", Color("#E10600"))
	title.add_theme_constant_override("shadow_offset_x", 1)
	title.add_theme_constant_override("shadow_offset_y", 2)
	title.modulate.a = 0.0
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title)
	var subtitle := Label.new()
	subtitle.text = "A SUPERCELL SURVIVAL EXPERIENCE  •  CALDER SECTOR"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.anchor_left = 0.04
	subtitle.anchor_right = 0.96
	subtitle.anchor_top = 0.57
	subtitle.anchor_bottom = 0.64
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color("#AAB2BC"))
	subtitle.modulate.a = 0.0
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(subtitle)
	var skip := Label.new()
	skip.text = "TAP ANYWHERE TO SKIP"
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
	var title: Label = get_node("GameTitle")
	var subtitle: Label = get_child(3)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(logo, "modulate:a", 1.0, 0.8)
	tw.tween_interval(1.6)
	tw.tween_property(logo, "modulate:a", 0.0, 0.55)
	tw.tween_property(title, "modulate:a", 1.0, 0.75)
	tw.parallel().tween_property(subtitle, "modulate:a", 1.0, 0.75)
	tw.tween_interval(1.8)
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
