extends Control

const GAME_SCENE := "res://Game/scenes/main.tscn"
const SAVE_PATH := "user://supercell_profile.json"
const EMERSON_MODEL_PATH := "res://assets/characters/emerson/emerson.glb"
const STUDIO_ICON_PATH := "res://Assets/Art/Branding/GilesTechStudios_AppIcon.svg"

const HEROES := [
	{"id":"emerson","name":"EMERSON","role":"LIGHTNING STRIKER","rarity":"LEGENDARY","power":100,"cost":0,"description":"A high-mobility lightning fighter. Your custom likeness is the canonical hero model."},
	{"id":"diamond","name":"DIAMOND","role":"CRYSTAL GUARDIAN","rarity":"LEGENDARY","power":96,"cost":0,"description":"Defensive crystal powers and area control."},
	{"id":"lawrencia","name":"LAWRENCIA","role":"SUPPORT","rarity":"EPIC","power":84,"cost":900,"description":"Team sustain and protective fields."},
	{"id":"mary_ann","name":"MARY-ANN","role":"ASSASSIN","rarity":"EPIC","power":88,"cost":900,"description":"Fast repositioning and precision strikes."},
	{"id":"tony","name":"TONY","role":"TANK","rarity":"RARE","power":82,"cost":600,"description":"Front-line defence and crowd control."},
	{"id":"patrick","name":"PATRICK","role":"DAMAGE","rarity":"RARE","power":80,"cost":600,"description":"Heavy close-range pressure."},
	{"id":"patrice","name":"PATRICE","role":"CONTROL","rarity":"RARE","power":79,"cost":600,"description":"Area denial and disruption."},
	{"id":"hubert","name":"HUBERT","role":"RANGER","rarity":"RARE","power":78,"cost":600,"description":"Ranged pressure and tracking."},
	{"id":"harrison","name":"HARRISON","role":"DUELIST","rarity":"RARE","power":81,"cost":600,"description":"Balanced duelling and counterattacks."}
]
const MODES := [
	{"id":"arena","name":"ARENA 1v1","detail":"First fighter to 5 KOs","reward":120},
	{"id":"team","name":"TEAM CLASH 3v3","detail":"Capture the zone against bots","reward":180},
	{"id":"survival","name":"SURVIVAL WAVES","detail":"Outlast escalating enemy waves","reward":220},
	{"id":"boss","name":"BOSS FIGHT","detail":"Defeat a multi-phase boss","reward":300}
]

var profile := {"guest":false,"level":1,"xp":0,"coins":1200,"gems":30,"energy":100,"selected_hero":"emerson","unlocked":["emerson","diamond"],"hero_levels":{"emerson":1,"diamond":1},"skins":[],"daily_claimed":"","missions_claimed":[],"settings":{"quality":"AUTO","music":true,"sfx":true,"vibration":true,"camera_sensitivity":1.0,"joystick_size":1.0}}
var current_page := "welcome"
var selected_hero_id := "emerson"
var selected_mode := "arena"
var page_body: VBoxContainer
var nav_bar: HBoxContainer
var top_bar: HBoxContainer
var detail_panel: PanelContainer
var hero_preview: SubViewportContainer
var status_label: Label
var settings := {"quality":"AUTO","music":true,"sfx":true,"vibration":true,"camera_sensitivity":1.0,"joystick_size":1.0}

func _ready() -> void:
	_load_profile()
	_build_shell()
	_show_page("welcome" if not bool(profile.get("guest", false)) else "home")

func _build_shell() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#07111d")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var glow := ColorRect.new()
	glow.color = Color(0.0, 0.45, 0.62, 0.10)
	glow.anchor_right = 1.0
	glow.anchor_bottom = 0.46
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)
	var shell := VBoxContainer.new()
	shell.name = "SafeAreaShell"
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.add_theme_constant_override("separation", 8)
	shell.offset_left = 22
	shell.offset_top = 18
	shell.offset_right = -22
	shell.offset_bottom = -18
	add_child(shell)
	top_bar = HBoxContainer.new()
	top_bar.custom_minimum_size.y = 48
	top_bar.add_theme_constant_override("separation", 8)
	shell.add_child(top_bar)
	page_body = VBoxContainer.new()
	page_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_body.add_theme_constant_override("separation", 10)
	shell.add_child(page_body)
	nav_bar = HBoxContainer.new()
	nav_bar.custom_minimum_size.y = 54
	nav_bar.add_theme_constant_override("separation", 5)
	shell.add_child(nav_bar)

func _show_page(page: String) -> void:
	current_page = page
	_clear_container(page_body)
	_clear_container(top_bar)
	_clear_container(nav_bar)
	if page != "welcome":
		_build_top_bar()
		match page:
			"home": _build_home()
			"heroes": _build_heroes()
			"hero_detail": _build_hero_detail()
			"battle": _build_battle()
			"shop": _build_shop()
			"profile": _build_profile()
			"settings": _build_settings()
			"daily": _build_daily()
			"missions": _build_missions()
		_build_navigation()
	else:
		_build_welcome()

func _build_welcome() -> void:
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_body.add_child(spacer)
	var title := _label("SUPERCELL", 42, Color("#bcefff"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_body.add_child(title)
	var sub := _label("CALDER  •  2038", 15, Color("#55cde5"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_body.add_child(sub)
	var tagline := _label("One discovery will connect two families.", 14, Color("#b8c5d1"))
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_body.add_child(tagline)
	var panel := _panel()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_body.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 10)
	panel.add_child(stack)
	stack.add_child(_button("PLAY AS GUEST", _start_guest, true))
	stack.add_child(_button("SETTINGS", func(): _show_page("settings")))
	var footer := _label("GILES TECH STUDIOS  •  ORIGINAL ACTION GAME", 11, Color("#8da8b4"))
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_body.add_child(footer)
	var bottom := Control.new()
	bottom.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_body.add_child(bottom)

func _build_top_bar() -> void:
	var brand := _label("SUPERCELL", 18, Color("#bcefff"))
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(brand)
	top_bar.add_child(_chip("LV " + str(profile.level)))
	top_bar.add_child(_chip("◈ " + str(profile.coins)))
	top_bar.add_child(_chip("◆ " + str(profile.gems)))
	top_bar.add_child(_chip("⚡ " + str(profile.energy)))

func _build_home() -> void:
	page_body.add_child(_heading("CALDER OPERATIONS", "Your hero. Your arena. Your legacy."))
	var preview := _panel()
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_body.add_child(preview)
	var preview_col := VBoxContainer.new()
	preview_col.add_theme_constant_override("separation", 8)
	preview.add_child(preview_col)
	var hero_title := _label("EMERSON  /  LIGHTNING STRIKER", 20, Color("#bcefff"))
	hero_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_col.add_child(hero_title)
	hero_preview = SubViewportContainer.new()
	hero_preview.custom_minimum_size = Vector2(0, 190)
	hero_preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_preview.stretch = true
	preview_col.add_child(hero_preview)
	_build_emerson_preview()
	var note := _label("YOUR CUSTOM EMERSON MODEL IS THE ONLY PROTAGONIST MODEL. FACE/TEXTURE RIG PIPELINE IN PROGRESS.", 10, Color("#d8b86a"))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	preview_col.add_child(note)
	preview_col.add_child(_button("HERO DETAILS", func(): _show_page("hero_detail")))
	page_body.add_child(_button("PLAY BATTLE", func(): _show_page("battle"), true))
	var quick := HBoxContainer.new()
	quick.add_theme_constant_override("separation", 8)
	page_body.add_child(quick)
	quick.add_child(_button("DAILY REWARD", func(): _show_page("daily")))
	quick.add_child(_button("MISSIONS", func(): _show_page("missions")))

func _build_emerson_preview() -> void:
	if not ResourceLoader.exists(EMERSON_MODEL_PATH):
		var pending := _label("EMERSON MODEL IMPORT REQUIRED\nNo substitute character will be shown.", 14, Color("#9fb5c2"))
		pending.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pending.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pending.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hero_preview.add_child(pending)
		return
	var viewport := SubViewport.new()
	viewport.size = Vector2i(640, 420)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	hero_preview.add_child(viewport)
	var world := Node3D.new()
	viewport.add_child(world)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.3, 3.4)
	camera.look_at(Vector3(0, 0.95, 0), Vector3.UP)
	world.add_child(camera)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, -25, 0)
	light.light_energy = 1.6
	world.add_child(light)
	var model := (load(EMERSON_MODEL_PATH) as PackedScene).instantiate()
	world.add_child(model)
	model.position = Vector3.ZERO
	var spin := Node3D.new()
	spin.name = "HeroSpin"
	world.remove_child(model)
	world.add_child(spin)
	spin.add_child(model)
	var anim := AnimationPlayer.new()
	anim.name = "LobbyTurntable"
	var lib := AnimationLibrary.new()
	var clip := Animation.new()
	clip.length = 12.0
	var track := clip.add_track(Animation.TYPE_VALUE)
	clip.track_set_path(track, NodePath(".:rotation:y"))
	clip.track_insert_key(track, 0.0, 0.0)
	clip.track_insert_key(track, 12.0, TAU)
	lib.add_animation("rotate", clip)
	anim.add_animation_library("", lib)
	spin.add_child(anim)
	anim.play("rotate")

func _build_heroes() -> void:
	page_body.add_child(_heading("HERO ROSTER", "Select a fighter and inspect their role and power."))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_body.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(grid)
	for hero in HEROES:
		var card := _panel()
		card.custom_minimum_size = Vector2(0, 104)
		grid.add_child(card)
		var col := VBoxContainer.new()
		card.add_child(col)
		var owned := profile.unlocked.has(hero.id)
		col.add_child(_label(hero.name, 15, Color("#bcefff") if owned else Color("#8495a3")))
		col.add_child(_label(hero.role, 10, Color("#a7bac5")))
		col.add_child(_label(hero.rarity + "  •  POWER " + str(hero.power), 10, Color("#d9b66b")))
		col.add_child(_button("VIEW" if owned else "UNLOCK  " + str(hero.cost), func(): _select_hero(hero.id)))

func _build_hero_detail() -> void:
	var hero := _hero(selected_hero_id)
	page_body.add_child(_heading(hero.name, hero.role + "  •  " + hero.rarity))
	var card := _panel()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_body.add_child(card)
	var col := VBoxContainer.new()
	card.add_child(col)
	col.add_child(_label("POWER  " + str(hero.power + (int(profile.hero_levels.get(hero.id, 1)) - 1) * 8), 20, Color("#bcefff")))
	col.add_child(_label("LEVEL  " + str(profile.hero_levels.get(hero.id, 1)), 14, Color("#d9b66b")))
	col.add_child(_label(hero.description, 13, Color("#b8c5d1")))
	col.add_child(_label("SKILL 1  •  LIGHTNING DASH", 12, Color("#5bd8f0")))
	col.add_child(_label("SKILL 2  •  THUNDER SHIELD", 12, Color("#5bd8f0")))
	col.add_child(_label("ULTIMATE  •  METEOR SLAM", 12, Color("#e3b65c")))
	if hero.id == "emerson":
		col.add_child(_label("EMERSON FACE / BODY MODEL: CUSTOM OWNER ASSET — IMPORT PENDING", 10, Color("#e3b65c")))
	col.add_child(_button("UPGRADE  •  250 COINS", func(): _upgrade_hero(hero.id), true))
	col.add_child(_button("BACK TO HEROES", func(): _show_page("heroes")))

func _build_battle() -> void:
	page_body.add_child(_heading("SELECT BATTLE MODE", "Offline combat against AI opponents."))
	for mode in MODES:
		var card := _panel()
		page_body.add_child(card)
		var row := HBoxContainer.new()
		card.add_child(row)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		info.add_child(_label(mode.name, 15, Color("#bcefff")))
		info.add_child(_label(mode.detail, 11, Color("#aab9c5")))
		var play := _button("SELECT", func(): _launch_mode(mode.id))
		row.add_child(play)
	page_body.add_child(_button("BACK TO LOBBY", func(): _show_page("home")))

func _launch_mode(mode_id: String) -> void:
	selected_mode = mode_id
	_save_profile()
	get_tree().change_scene_to_file(GAME_SCENE)

func _build_shop() -> void:
	page_body.add_child(_heading("GILES TECH ARMOURY", "Earned currency only. No real-money purchases."))
	var wallet := _panel()
	page_body.add_child(wallet)
	wallet.add_child(_label("COINS  " + str(profile.coins) + "     GEMS  " + str(profile.gems), 17, Color("#e3c36d")))
	for item in [{"name":"CYAN CIRCUIT SUIT","price":500,"currency":"coins"},{"name":"GOLD STORM SKIN","price":20,"currency":"gems"},{"name":"ENERGY REFILL","price":150,"currency":"coins"}]:
		var card := _panel()
		page_body.add_child(card)
		var row := HBoxContainer.new()
		card.add_child(row)
		row.add_child(_label(item.name + "  •  " + str(item.price) + " " + item.currency, 12, Color("#bcefff")))
		var buy := _button("BUY", func(): _buy_item(item))
		row.add_child(buy)

func _build_profile() -> void:
	page_body.add_child(_heading("PLAYER PROFILE", "Local guest profile stored on this device."))
	var card := _panel()
	page_body.add_child(card)
	card.add_child(_label("GUEST OPERATOR", 18, Color("#bcefff")))
	card.add_child(_label("LEVEL  " + str(profile.level) + "     XP  " + str(profile.xp), 14))
	card.add_child(_label("UNLOCKED HEROES  " + str(profile.unlocked.size()) + " / " + str(HEROES.size()), 14))
	card.add_child(_label("SELECTED HERO  " + str(profile.selected_hero).to_upper(), 14))
	page_body.add_child(_button("SETTINGS", func(): _show_page("settings")))
	page_body.add_child(_button("RESET LOCAL PROFILE", _reset_profile))

func _build_settings() -> void:
	page_body.add_child(_heading("SETTINGS", "Controls, performance and accessibility."))
	var quality := OptionButton.new()
	quality.add_item("AUTO")
	quality.add_item("LOW")
	quality.add_item("MEDIUM")
	quality.add_item("HIGH")
	quality.select(["AUTO","LOW","MEDIUM","HIGH"].find(settings.quality))
	quality.item_selected.connect(func(i): settings.quality = quality.get_item_text(i); _save_profile())
	page_body.add_child(_setting_row("GRAPHICS QUALITY", quality))
	page_body.add_child(_setting_toggle("MUSIC", "music"))
	page_body.add_child(_setting_toggle("SOUND EFFECTS", "sfx"))
	page_body.add_child(_setting_toggle("VIBRATION", "vibration"))
	var sensitivity := HSlider.new()
	sensitivity.min_value = 0.5
	sensitivity.max_value = 2.0
	sensitivity.step = 0.1
	sensitivity.value = settings.camera_sensitivity
	sensitivity.value_changed.connect(func(v): settings.camera_sensitivity = v; _save_profile())
	page_body.add_child(_setting_row("CAMERA SENSITIVITY", sensitivity))
	var size := HSlider.new()
	size.min_value = 0.8
	size.max_value = 1.4
	size.step = 0.05
	size.value = settings.joystick_size
	size.value_changed.connect(func(v): settings.joystick_size = v; _save_profile())
	page_body.add_child(_setting_row("JOYSTICK SIZE", size))
	page_body.add_child(_button("BACK", func(): _show_page("home")))

func _build_daily() -> void:
	page_body.add_child(_heading("DAILY REWARD", "A new reward can be claimed once per day."))
	var today := Time.get_date_string_from_system()
	var claimed := str(profile.daily_claimed) == today
	page_body.add_child(_panel_label("DAILY SUPPLY DROP", "250 coins  •  10 gems  •  100 XP"))
	page_body.add_child(_button("CLAIM REWARD" if not claimed else "ALREADY CLAIMED TODAY", _claim_daily, true))
	page_body.add_child(_button("BACK", func(): _show_page("home")))

func _build_missions() -> void:
	page_body.add_child(_heading("MISSIONS", "Complete activities to earn progression rewards."))
	for mission in [{"id":"first_battle","title":"FIRST DEPLOYMENT","detail":"Enter any battle mode","coins":150},{"id":"hero_upgrade","title":"FIELD IMPROVEMENT","detail":"Upgrade a hero","coins":200},{"id":"daily_supply","title":"SUPPLY CHECK","detail":"Claim a daily reward","coins":100}]:
		var done := profile.missions_claimed.has(mission.id)
		page_body.add_child(_panel_label(mission.title, mission.detail + "  •  " + str(mission.coins) + " coins"))
		page_body.add_child(_button("CLAIM" if done else "MARK COMPLETE", func(): _claim_mission(mission.id, mission.coins)))
	page_body.add_child(_button("BACK", func(): _show_page("home")))

func _build_navigation() -> void:
	for entry in [{"id":"home","name":"HOME"},{"id":"heroes","name":"HEROES"},{"id":"battle","name":"BATTLE"},{"id":"shop","name":"SHOP"},{"id":"profile","name":"PROFILE"}]:
		var button := _button(entry.name, func(): _show_page(entry.id))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 11)
		nav_bar.add_child(button)

func _select_hero(hero_id: String) -> void:
	var hero := _hero(hero_id)
	if not profile.unlocked.has(hero_id):
		if int(profile.coins) < int(hero.cost):
			_notice("Not enough coins to unlock " + hero.name + ".")
			return
		profile.coins = int(profile.coins) - int(hero.cost)
		profile.unlocked.append(hero_id)
	selected_hero_id = hero_id
	profile.selected_hero = hero_id
	_save_profile()
	_show_page("hero_detail")

func _upgrade_hero(hero_id: String) -> void:
	if int(profile.coins) < 250:
		_notice("You need 250 coins for this upgrade.")
		return
	profile.coins = int(profile.coins) - 250
	profile.hero_levels[hero_id] = int(profile.hero_levels.get(hero_id, 1)) + 1
	profile.xp = int(profile.xp) + 50
	_save_profile()
	_show_page("hero_detail")

func _buy_item(item: Dictionary) -> void:
	var currency := str(item.currency)
	var key := "coins" if currency == "coins" else "gems"
	if int(profile.get(key, 0)) < int(item.price):
		_notice("Insufficient " + currency + ".")
		return
	profile[key] = int(profile[key]) - int(item.price)
	profile.skins.append(item.name)
	_save_profile()
	_notice(item.name + " unlocked.")

func _claim_daily() -> void:
	var today := Time.get_date_string_from_system()
	if str(profile.daily_claimed) == today:
		_notice("Daily reward already claimed.")
		return
	profile.daily_claimed = today
	profile.coins = int(profile.coins) + 250
	profile.gems = int(profile.gems) + 10
	profile.xp = int(profile.xp) + 100
	_save_profile()
	_show_page("daily")

func _claim_mission(mission_id: String, reward: int) -> void:
	if profile.missions_claimed.has(mission_id):
		_notice("Mission already claimed.")
		return
	profile.missions_claimed.append(mission_id)
	profile.coins = int(profile.coins) + reward
	_save_profile()
	_show_page("missions")

func _start_guest() -> void:
	profile.guest = true
	_save_profile()
	_show_page("home")

func _reset_profile() -> void:
	profile = {"guest":false,"level":1,"xp":0,"coins":1200,"gems":30,"energy":100,"selected_hero":"emerson","unlocked":["emerson","diamond"],"hero_levels":{"emerson":1,"diamond":1},"skins":[],"daily_claimed":"","missions_claimed":[],"settings":{"quality":"AUTO","music":true,"sfx":true,"vibration":true,"camera_sensitivity":1.0,"joystick_size":1.0}}
	_save_profile()
	_show_page("welcome")

func _hero(hero_id: String) -> Dictionary:
	for hero in HEROES:
		if hero.id == hero_id: return hero
	return HEROES[0]

func _load_profile() -> void:
	if not FileAccess.file_exists(SAVE_PATH): return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null: return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		for key in parsed: profile[key] = parsed[key]
	selected_hero_id = str(profile.get("selected_hero", "emerson"))
	var stored_settings: Variant = profile.get("settings", {})
	if stored_settings is Dictionary:
		for key in stored_settings: settings[key] = stored_settings[key]

func _save_profile() -> void:
	profile["settings"] = settings.duplicate(true)
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not write local player profile.")
		return
	file.store_string(JSON.stringify(profile, "\t"))
	file.close()

func _setting_toggle(caption: String, key: String) -> Control:
	var check := CheckButton.new()
	check.text = caption
	check.button_pressed = bool(settings[key])
	check.toggled.connect(func(value): settings[key] = value; _save_profile())
	return check

func _setting_row(caption: String, control: Control) -> Control:
	var row := HBoxContainer.new()
	row.add_child(_label(caption, 11, Color("#bcefff")))
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(control)
	return row

func _panel_label(title_text: String, body_text: String) -> PanelContainer:
	var panel := _panel()
	var col := VBoxContainer.new()
	panel.add_child(col)
	col.add_child(_label(title_text, 15, Color("#bcefff")))
	col.add_child(_label(body_text, 11, Color("#b6c3ce")))
	return panel

func _heading(title_text: String, subtitle_text: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_child(_label(title_text, 22, Color("#bcefff")))
	col.add_child(_label(subtitle_text, 11, Color("#91aab7")))
	return col

func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.065, 0.09, 0.92)
	style.border_color = Color(0.08, 0.62, 0.72, 0.55)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _label(value: String, size: int = 14, color: Color = Color("#dce8ef")) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _chip(value: String) -> Label:
	var label := _label(value, 11, Color("#e2c16d"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label

func _button(caption: String, action: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 42
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 13)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#123044") if primary else Color("#101d2a")
	normal.border_color = Color("#28c8e8") if primary else Color("#285267")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.pressed.connect(action)
	return button

func _notice(message: String) -> void:
	if status_label != null and is_instance_valid(status_label):
		status_label.text = message
		return
	status_label = _label(message, 12, Color("#e3b65c"))
	page_body.add_child(status_label)

func _clear_container(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()
