extends RefCounted
## DarkLands local setup: two hero loadouts (base or custom), an overlord, and a difficulty.

const Main = preload("res://scripts/ui/main.gd")
const DarkGame = preload("res://scripts/darklands/darklands_game.gd")
const DarkCustomSetup = preload("res://scripts/darklands/darklands_custom_setup.gd")
const DarkBriefing = preload("res://scripts/ui/darklands_briefing.gd")
const DarkTheme = preload("res://scripts/ui/darklands_theme.gd")
const CardDB = preload("res://scripts/core/card_db.gd")
const CardView = preload("res://scripts/ui/card_view.gd")
const UI = preload("res://scripts/ui/ui_kit.gd")
const WoodUI = preload("res://scripts/ui/wood_ui.gd")
const Phone = preload("res://scripts/ui/phone.gd")
const CATALOG_PATH := "res://data/darklands.json"
const OVERLORDS := ["captain_ratbeard", "crushasaurus", "experiment_quark", "skyklor", "three_little_fates"]
const DIFFICULTIES := ["novices", "tough_guys", "super_tough_guys", "mythic_tough_guys"]

var m: Main


func _init(main: Main) -> void:
	m = main


func show_setup(heroes: Array) -> void:
	if m._overlay_open:
		return
	var problem := _validate_heroes(heroes)
	var catalog: Dictionary = {}
	if problem == "":
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
		if not parsed is Dictionary:
			problem = "Не удалось прочитать каталог DarkLands: " + CATALOG_PATH
		else:
			catalog = parsed
			problem = _validate_catalog(catalog)
	if problem != "":
		_show_error(problem)
		return

	var root := m._overlay_root(Color(0.03, 0.02, 0.07, 0.78))
	root.name = "DarklandsSetup"
	var frame := Control.new()
	frame.name = "DarklandsSetupFrame"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(frame)
	var content := VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 12)
	frame.add_child(content)
	var title := m._title("Настройка DarkLands")
	DarkTheme.style_title(title)
	content.add_child(title)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)
	var overlord_column := _setup_column("Повелитель")
	var difficulty_column := _setup_column("Сложность")
	var team_column := _setup_column("Команда")
	for column: Dictionary in [overlord_column, difficulty_column, team_column]:
		columns.add_child(column["panel"])

	var state := {
		"overlord": String(m._load_setting("darklands", "overlord", "captain_ratbeard")),
		"difficulty": String(m._load_setting("darklands", "difficulty", "novices")),
	}
	if not OVERLORDS.has(state["overlord"]):
		state["overlord"] = "captain_ratbeard"
	if not DIFFICULTIES.has(state["difficulty"]):
		state["difficulty"] = "novices"

	var overlord_tiles := {}
	var overlord_grid := GridContainer.new()
	overlord_grid.columns = 3
	overlord_grid.add_theme_constant_override("h_separation", 5)
	overlord_grid.add_theme_constant_override("v_separation", 8)
	overlord_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	overlord_column["content"].add_child(overlord_grid)
	for overlord: Dictionary in catalog["overlords"]:
		var id := String(overlord["id"])
		var tile := _selection_tile(String(overlord["name"]), String(overlord["image"]), Vector2(150, 255))
		tile.name = "Overlord_" + id
		overlord_tiles[id] = tile
		overlord_grid.add_child(tile)

	var overlord_details := HBoxContainer.new()
	overlord_details.add_theme_constant_override("separation", 12)
	overlord_details.size_flags_vertical = Control.SIZE_EXPAND_FILL
	overlord_column["content"].add_child(overlord_details)
	var overlord_image := _picture("", Vector2(170, 260))
	overlord_image.name = "DarklandsSetupOverlordImage"
	overlord_details.add_child(overlord_image)
	var overlord_text := WoodUI.text("", 19, DarkTheme.TEXT)
	overlord_text.name = "DarklandsSetupOverlordDetails"
	overlord_text.custom_minimum_size.x = 205
	overlord_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	overlord_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlord_details.add_child(overlord_text)

	var difficulty_tiles := {}
	var difficulty_grid := GridContainer.new()
	difficulty_grid.name = "DarklandsDifficultyGrid"
	difficulty_grid.columns = 2
	difficulty_grid.add_theme_constant_override("h_separation", 8)
	difficulty_grid.add_theme_constant_override("v_separation", 8)
	difficulty_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	difficulty_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	difficulty_column["content"].add_child(difficulty_grid)
	for difficulty: Dictionary in catalog["difficulty_cards"]:
		var id := String(difficulty["id"])
		var tile := _selection_tile(String(difficulty["name"]), String(difficulty["image"]), Vector2(220, 300))
		tile.name = "Difficulty_" + id
		tile.size_flags_vertical = Control.SIZE_EXPAND_FILL
		difficulty_tiles[id] = tile
		difficulty_grid.add_child(tile)

	for i in heroes.size():
		var pick: String = heroes[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		team_column["content"].add_child(row)
		row.add_child(_picture(CardDB.hero_thumb(CardDB.loadout_card(pick)), Vector2(115, 165)))
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 5)
		row.add_child(info)
		var hero: Dictionary = CardDB.hero_card(CardDB.loadout_card(pick))
		var deck_id: String = CardDB.loadout_deck(pick)
		var hero_title := WoodUI.text("Игрок %d: %s" % [i + 1, hero["name"]], 22, DarkTheme.TEXT, true)
		hero_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(hero_title)
		var deck := WoodUI.text("%s (%s)" % [CardDB.hero(deck_id)["name"],
			"Кастомная" if CardDB.is_custom(deck_id) else "Базовая"], 18, DarkTheme.TEXT)
		deck.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(deck)
		var change := WoodUI.button("Сменить колоду", WoodUI.BACK, 17, Vector2(220, 48))
		change.name = "DarklandsChangeDeck%d" % (i + 1)
		info.add_child(change)
		var seat := i
		change.pressed.connect(func():
			m._close_overlay(root)
			m.show_hero_select("darklands", seat, "deck"))

	var update_selection := func():
		for id in overlord_tiles:
			_style_selection(overlord_tiles[id], id == state["overlord"])
		for id in difficulty_tiles:
			_style_selection(difficulty_tiles[id], id == state["difficulty"])
		var overlord: Dictionary = _by_id(catalog["overlords"], state["overlord"])
		overlord_image.texture = load(String(overlord["image"]))
		var descriptions := PackedStringArray()
		for effect: Dictionary in catalog["card_effect_summaries"]["overlords"].get(state["overlord"], []):
			if effect.get("trigger", "") == "signature_move":
				var prefix := ""
				if effect["condition"] == "threat":
					prefix = "Угроза: "
				elif effect["condition"] == "dire_threat":
					prefix = "Грозная угроза: "
				descriptions.append(prefix + String(effect["summary"]))
		overlord_text.text = "%s\n99 HP\n\nКоронный приём:\n%s" \
			% [overlord["name"], "\n".join(descriptions)]
	for id in overlord_tiles:
		var selected_id: String = id
		overlord_tiles[id].pressed.connect(func():
			state["overlord"] = selected_id
			m._save_setting("darklands", "overlord", selected_id)
			update_selection.call()
			UI.sfx("select"))
	for id in difficulty_tiles:
		var selected_id: String = id
		difficulty_tiles[id].pressed.connect(func():
			state["difficulty"] = selected_id
			m._save_setting("darklands", "difficulty", selected_id)
			update_selection.call()
			UI.sfx("select"))
	update_selection.call()

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	content.add_child(buttons)
	var back := WoodUI.button("Назад", WoodUI.BACK, 24, Vector2(190, Phone.TOUCH if Phone.active else 58))
	buttons.add_child(back)
	back.pressed.connect(func():
		m._close_overlay(root)
		m.show_hero_select("darklands"))
	var prepare := WoodUI.button("Подготовить партию", WoodUI.GO, 24,
		Vector2(340, Phone.TOUCH if Phone.active else 58))
	buttons.add_child(prepare)
	prepare.set_meta("kn_primary", true)
	prepare.pressed.connect(func():
		prepare.disabled = true
		await _prepare_game(root, heroes, catalog, state["overlord"], state["difficulty"]))
	m._fill_screen(root, frame)


func _setup_column(title: String) -> Dictionary:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(450, 590)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", DarkTheme.column_style())
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)
	var heading := WoodUI.text(title.to_upper(), 27, DarkTheme.TEXT, true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(heading)
	return {"panel": panel, "content": content}


func _picture(path: String, minimum: Vector2) -> TextureRect:
	var image := TextureRect.new()
	image.custom_minimum_size = minimum
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.material = CardView.SHARP
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if path != "":
		if ResourceLoader.exists(path):
			image.texture = load(path)
		else:
			push_warning("DarkLands setup artwork is missing: " + path)
	return image


func _selection_tile(title: String, image_path: String, minimum: Vector2) -> Button:
	var button := Button.new()
	button.custom_minimum_size = minimum
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.toggle_mode = true
	button.tooltip_text = title
	for style in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = WoodUI.BLUE
	focus.set_border_width_all(3)
	button.add_theme_stylebox_override("focus", focus)
	var image := _picture(image_path, Vector2.ZERO)
	image.name = "SelectionCardImage"
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.add_child(image)
	button.draw.connect(func():
		if button.button_pressed and image.texture != null:
			var texture_size := Vector2(image.texture.get_size())
			var scale_factor := minf(button.size.x / texture_size.x, button.size.y / texture_size.y)
			var image_size := texture_size * scale_factor
			button.draw_rect(Rect2((button.size - image_size) * 0.5, image_size).grow(3),
				WoodUI.GOLD, false, 5.0))
	return button


func _style_selection(button: Button, selected: bool) -> void:
	button.set_pressed_no_signal(selected)
	button.queue_redraw()


func _validate_heroes(heroes: Array) -> String:
	var issues := DarkCustomSetup.validate_heroes(heroes)
	if not issues.is_empty():
		return "\n".join(issues)
	return ""


func _validate_catalog(catalog: Dictionary) -> String:
	for key in ["overlords", "difficulty_cards", "army_creatures", "darklings", "barriers"]:
		if not catalog.get(key) is Array:
			return "В каталоге DarkLands отсутствует список: " + key
	for id in OVERLORDS:
		if _by_id(catalog["overlords"], id).is_empty():
			return "В каталоге DarkLands отсутствует Повелитель: " + id
	for id in DIFFICULTIES:
		if _by_id(catalog["difficulty_cards"], id).is_empty():
			return "В каталоге DarkLands отсутствует сложность: " + id
	return ""


func _by_id(entries: Array, id: String) -> Dictionary:
	for entry: Dictionary in entries:
		if entry.get("id", "") == id:
			return entry
	return {}


func _prepare_game(root: Control, heroes: Array, catalog: Dictionary, overlord_id: String,
		difficulty_id: String) -> void:
	if not OVERLORDS.has(overlord_id) or not DIFFICULTIES.has(difficulty_id):
		_show_error("Выбранные параметры DarkLands недопустимы.")
		return
	m._save_setting("darklands", "overlord", overlord_id)
	m._save_setting("darklands", "difficulty", difficulty_id)
	m.darklands_game = DarkGame.new()
	m.darklands_game.setup_darklands(heroes, randi())
	m.darklands_game.configure_overlord(catalog, overlord_id, difficulty_id)
	m._last_heroes = heroes.duplicate()
	m.darklands_setup = {
		"heroes": heroes.duplicate(),
		"overlord": overlord_id,
		"difficulty": difficulty_id,
	}
	m._close_overlay(root)
	_show_prepared(catalog)


func _show_prepared(catalog: Dictionary) -> void:
	var game = m.darklands_game
	var overlord: Dictionary = _by_id(catalog["overlords"], String(m.darklands_setup["overlord"]))
	var root := m._overlay_root(Color(0.03, 0.02, 0.07, 0.85))
	var briefing := DarkBriefing.new()
	briefing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(briefing)
	var frame: Control = briefing.setup(game, m.darklands_setup["heroes"], overlord, game.dark_difficulty)
	m._fill_screen(root, frame)
	briefing.start_requested.connect(func():
		m._close_overlay(root)
		m.start_darklands_game())
	briefing.back_requested.connect(func():
		m._close_overlay(root)
		m.show_darklands_setup(m.darklands_setup["heroes"]))

func _show_error(text: String) -> void:
	var root := m._message_overlay("Не удалось настроить DarkLands", text)
	var buttons: CenterContainer = root.get_meta("box")
	var back := WoodUI.button("Назад", WoodUI.BACK, 22,
		Vector2(220, Phone.TOUCH if Phone.active else 56))
	buttons.add_child(back)
	back.pressed.connect(func():
		m._close_overlay(root)
		m.show_hero_select("darklands"))
