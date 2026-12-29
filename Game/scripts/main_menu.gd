extends Control

const GAME_SCENE := "res://Game/scenes/main.tscn"
const SAVE_PATH := "user://supercell_save.json"
const CREDITS_SCENE := "res://Game/scenes/credits.tscn"
const STUDIO_ICON_PATH := "res://Assets/Art/Branding/GilesTechStudios_AppIcon.svg"
var continue_button: Button
var settings_panel: PanelContainer

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color(0.018, 0.035, 0.055)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var glow := ColorRect.new()
	glow.color = Color(0.02, 0.20, 0.27, 0.22)
	glow.size = Vector2(1280, 400)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)
	var title := Label.new()
	title.text = "SUPERCELL"
	title.anchor_left = 0.08
	title.anchor_top = 0.12
	title.anchor_bottom = 0.22
	title.anchor_right = 0.92
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", Color(0.72, 0.94, 1.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	var subtitle := Label.new()
	subtitle.text = "CALDER  •  2038"
	subtitle.anchor_left = 0.08
	subtitle.anchor_top = 0.24
	subtitle.anchor_bottom = 0.31
	subtitle.anchor_right = 0.92
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color(0.48, 0.75, 0.82))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(subtitle)
	var tagline := Label.new()
	tagline.text = "One discovery will connect two families."
	tagline.anchor_left = 0.08
	tagline.anchor_top = 0.32
	tagline.anchor_bottom = 0.40
	tagline.anchor_right = 0.92
	tagline.add_theme_font_size_override("font_size", 16)
	tagline.add_theme_color_override("font_color", Color(0.72, 0.78, 0.84))
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(tagline)
	var menu_panel := PanelContainer.new()
	menu_panel.anchor_left = 0.18
	menu_panel.anchor_right = 0.82
	menu_panel.anchor_top = 0.45
	menu_panel.anchor_bottom = 0.88
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.065, 0.09, 0.92)
	style.border_color = Color(0.12, 0.48, 0.58, 0.75)
	style.set_border_width_all(1)
	style.set_corner_radius_all(18)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	menu_panel.add_theme_stylebox_override("panel", style)
	add_child(menu_panel)
	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	menu_panel.add_child(buttons)
	var new_game := _make_button("NEW GAME")
	new_game.pressed.connect(_start_new_game)
	buttons.add_child(new_game)
	continue_button = _make_button("CONTINUE")
	continue_button.disabled = not FileAccess.file_exists(SAVE_PATH)
	continue_button.pressed.connect(_continue_game)
	buttons.add_child(continue_button)
	var settings := _make_button("SETTINGS")
	settings.pressed.connect(_show_settings)
	buttons.add_child(settings)
	var credits := _make_button("CREDITS")
	credits.pressed.connect(func() -> void: get_tree().change_scene_to_file(CREDITS_SCENE))
	buttons.add_child(credits)
	settings_panel = PanelContainer.new()
	settings_panel.anchor_left = 0.14
	settings_panel.anchor_right = 0.86
	settings_panel.anchor_top = 0.34
	settings_panel.anchor_bottom = 0.82
	settings_panel.visible = false
	settings_panel.add_theme_stylebox_override("panel", style)
	add_child(settings_panel)
	var settings_layout := VBoxContainer.new()
	settings_layout.add_theme_constant_override("separation", 16)
	settings_panel.add_child(settings_layout)
	var settings_title := Label.new()
	settings_title.text = "SETTINGS"
	settings_title.add_theme_font_size_override("font_size", 26)
	settings_title.add_theme_color_override("font_color", Color(0.72, 0.94, 1.0))
	settings_layout.add_child(settings_title)
	var settings_info := Label.new()
	settings_info.text = "Touch controls are enabled. Audio, graphics and accessibility settings are being integrated."
	settings_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	settings_layout.add_child(settings_info)
	var back := _make_button("BACK")
	back.pressed.connect(func() -> void: settings_panel.visible = false)
	settings_layout.add_child(back)
	var footer := TextureRect.new()
	footer.name = "StudioFooterLogo"
	footer.texture = load(STUDIO_ICON_PATH) as Texture2D
	footer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	footer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	footer.anchor_left = 0.43
	footer.anchor_right = 0.57
	footer.anchor_top = 0.84
	footer.anchor_bottom = 0.95
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(footer)
	var footer_wordmark := Label.new()
	footer_wordmark.name = "StudioFooterWordmark"
	footer_wordmark.text = "GILES TECH STUDIOS"
	footer_wordmark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer_wordmark.anchor_left = 0.22
	footer_wordmark.anchor_right = 0.78
	footer_wordmark.anchor_top = 0.95
	footer_wordmark.anchor_bottom = 0.995
	footer_wordmark.add_theme_font_size_override("font_size", 13)
	footer_wordmark.add_theme_color_override("font_color", Color("#DDE2E8"))
	footer_wordmark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(footer_wordmark)

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 48)
	button.add_theme_font_size_override("font_size", 18)
	return button

func _start_new_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	get_tree().change_scene_to_file(GAME_SCENE)

func _continue_game() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)

func _show_settings() -> void:
	settings_panel.visible = true
