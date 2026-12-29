extends Control

const MENU_SCENE := "res://Game/scenes/main_menu.tscn"

func _ready() -> void:
	_build_screen()

func _build_screen() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#071426")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 28)
	outer.add_theme_constant_override("margin_right", 28)
	outer.add_theme_constant_override("margin_top", 26)
	outer.add_theme_constant_override("margin_bottom", 26)
	add_child(outer)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	outer.add_child(layout)

	var heading := Label.new()
	heading.text = "THE PEOPLE BEHIND SUPERCELL"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 27)
	heading.add_theme_color_override("font_color", Color("#B8F5FF"))
	layout.add_child(heading)

	var subtitle := Label.new()
	subtitle.text = "A GILES TECH GAME  •  CALDER, 2038"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color("#83A9C1"))
	layout.add_child(subtitle)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)

	var credits := VBoxContainer.new()
	credits.add_theme_constant_override("separation", 13)
	credits.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(credits)

	_add_credit(credits, "CREATED BY", "Giles Emerson Oppong", "Creator • Owner, Giles Tech • Game concept and creative direction")
	_add_credit(credits, "STUDIO", "GILES TECH", "Creative Innovation • Game development and production")
	_add_credit(credits, "STORY & SCREENPLAY", "Giles Tech", "Original game concept, Calder setting, story structure and screenplay development")
	_add_credit(credits, "GAME DESIGN & DEVELOPMENT", "Giles Tech", "Game direction, systems design, programming integration and production")
	_add_credit(credits, "CHARACTERS & ANIMATION", "SUPERCELL Character Team", "Character roster, model integration and animation implementation. Individual source-asset creators will be credited after licence and authorship verification.")
	_add_credit(credits, "WORLD & ENVIRONMENT", "Calder World Team", "Environment design, world building, level layout and asset integration")
	_add_credit(credits, "MUSIC & SOUND", "Audio Production", "Original score and sound effects are in production. Individual composers and sound contributors will be credited when their work is added and verified.")
	_add_credit(credits, "TECHNOLOGY", "Godot Engine", "Built with Godot. Third-party assets and tools will be listed in the in-game legal notices and project asset register.")
	_add_credit(credits, "THIRD-PARTY CONTROLLER CODE", "Jeh3no — Godot Third Person Controller", "Adapted state-machine controller architecture. MIT License. https://github.com/Jeh3no/Godot-Third-Person-Controller")
	_add_credit(credits, "MOBILE INPUT ADDON", "CF Studios — Virtual Joystick CF 2.0.1", "Dynamic mobile joystick. MIT License. https://github.com/CfStudiosDev/Virtual-Joystick-CF")

	var note := Label.new()
	note.text = "Credits are updated as verified contributors and licensed assets join production."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", Color("#83A9C1"))
	layout.add_child(note)

	var back := Button.new()
	back.text = "BACK TO MAIN MENU"
	back.custom_minimum_size = Vector2(0, 52)
	back.pressed.connect(func() -> void: get_tree().change_scene_to_file(MENU_SCENE))
	layout.add_child(back)

func _add_credit(parent: VBoxContainer, role: String, name: String, detail: String) -> void:
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation", 3)
	parent.add_child(group)

	var role_label := Label.new()
	role_label.text = role
	role_label.add_theme_font_size_override("font_size", 12)
	role_label.add_theme_color_override("font_color", Color("#24BDE9"))
	group.add_child(role_label)

	var name_label := Label.new()
	name_label.text = name
	name_label.add_theme_font_size_override("font_size", 19)
	name_label.add_theme_color_override("font_color", Color("#E9F4FB"))
	group.add_child(name_label)

	var detail_label := Label.new()
	detail_label.text = detail
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_label.add_theme_font_size_override("font_size", 13)
	detail_label.add_theme_color_override("font_color", Color("#A9C1D2"))
	group.add_child(detail_label)
