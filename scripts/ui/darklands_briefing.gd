extends Control
## Pre-battle briefing for a prepared local DarkLands game.

signal back_requested
signal start_requested

const CardDB = preload("res://scripts/core/card_db.gd")
const CardView = preload("res://scripts/ui/card_view.gd")
const DarkLandArt = preload("res://scripts/ui/darklands_land_art.gd")
const DarkTheme = preload("res://scripts/ui/darklands_theme.gd")
const UI = preload("res://scripts/ui/ui_kit.gd")
const WoodUI = preload("res://scripts/ui/wood_ui.gd")
const Phone = preload("res://scripts/ui/phone.gd")

const CARD_FILL := DarkTheme.CARD
const CARD_EDGE := DarkTheme.EDGE
const OVERLORD_ART := "res://assets/darklands/briefing/%s.png"


func setup(game, heroes: Array, overlord: Dictionary, difficulty: Dictionary) -> Control:
	name = "DarklandsBriefing"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame := Control.new()
	frame.name = "DarklandsBriefingFrame"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	var content := VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.add_theme_constant_override("separation", 8)
	frame.add_child(content)

	var title := WoodUI.title_tag("DARKLANDS: БРИФИНГ И ОБУЧЕНИЕ", 34)
	DarkTheme.style_title(title)
	title.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(title)
	var subtitle := WoodUI.label("Как устроен этот режим · Подготовка перед боем", 22)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)

	var columns := HBoxContainer.new()
	columns.name = "BriefingColumns"
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	content.add_child(columns)
	var defense := _column(columns, "1. ГЕРОИ И ЦЕЛЬ", 1.0, "BriefingDefenseColumn")
	var invasion := _column(columns, "2. ВТОРЖЕНИЕ И ЛИНИЯ ФРОНТА", 2.0, "BriefingInvasionColumn")

	for i in heroes.size():
		var pick: String = heroes[i]
		var hero_id := CardDB.loadout_card(pick)
		var deck_id := CardDB.loadout_deck(pick)
		var hero_card := _card(defense)
		hero_card.name = "BriefingHeroCard%d" % (i + 1)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		hero_card.add_child(row)
		row.add_child(_picture(CardDB.hero_thumb(hero_id), Vector2(82, 116)))
		var hero_info := VBoxContainer.new()
		hero_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hero_info.add_theme_constant_override("separation", 3)
		row.add_child(hero_info)
		var text := _text("Игрок %d: %s\n%d HP · Колода: %s (%s)" % [
			i + 1, CardDB.hero_card(hero_id)["name"], game.players[i].hp,
			CardDB.hero(deck_id)["name"], "Кастомная" if CardDB.is_custom(deck_id) else "Базовая"], 20, true)
		text.name = "BriefingHero%d" % (i + 1)
		hero_info.add_child(text)
		var lands := HBoxContainer.new()
		lands.name = "BriefingHeroLands%d" % (i + 1)
		lands.add_theme_constant_override("separation", 4)
		hero_info.add_child(lands)
		for land: Dictionary in game.players[i].lands:
			lands.add_child(_picture("res://assets/lands/%s_%d.png" % [land["type"], land["art"]],
				Vector2(40, 56)))
	var goal_card := _card(defense, Color(0.28, 0.24, 0.17))
	goal_card.name = "BriefingGoalCard"
	var goal_content := _card_content(goal_card)
	var goal := _text("ПОБЕДА: снизить жизни Повелителя с %d HP до 0." \
		% game.players[2].hp, 21, true)
	goal.name = "BriefingVictory"
	goal_content.add_child(goal)
	var defeat := _callout(defense, "!", "ПОРАЖЕНИЕ: у любого героя 0 HP или враг прошёл Ров без Барьеров.",
		Color(0.31, 0.16, 0.18), WoodUI.RED, true)
	defeat.name = "BriefingDefeat"

	var route := HBoxContainer.new()
	route.name = "BriefingRoute"
	route.size_flags_vertical = Control.SIZE_EXPAND_FILL
	route.add_theme_constant_override("separation", 4)
	invasion.add_child(route)
	for step in 4:
		var lane := 3 - step
		var route_step := HBoxContainer.new()
		route_step.name = "BriefingLand%d" % (step + 1)
		route_step.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		route_step.size_flags_vertical = Control.SIZE_EXPAND_FILL
		route_step.add_theme_constant_override("separation", 4)
		route.add_child(route_step)
		var land := VBoxContainer.new()
		land.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		land.size_flags_vertical = Control.SIZE_EXPAND_FILL
		land.add_theme_constant_override("separation", 4)
		route_step.add_child(land)
		var land_art := _picture(DarkLandArt.ART_ROOT + "lands/" + DarkLandArt.IMAGES[lane],
			Vector2(130, 185))
		land_art.name = "LandArt"
		land_art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		land_art.size_flags_vertical = Control.SIZE_EXPAND_FILL
		land.add_child(land_art)
		var land_name := _text("%d. %s" % [step + 1, DarkLandArt.NAMES[lane]], 20, true)
		land_name.name = "LandName"
		land_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		land.add_child(land_name)
		if step < 3:
			var arrow := _text("→", 24, true)
			arrow.custom_minimum_size.x = 24
			arrow.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			route_step.add_child(arrow)
	var front_text := HBoxContainer.new()
	front_text.name = "BriefingReminders"
	front_text.add_theme_constant_override("separation", 9)
	invasion.add_child(front_text)
	_callout(front_text, "→", "Армия выходит на Портале и продвигается ко Рву.",
		CARD_FILL, WoodUI.VIOLET)
	var barrier_card := _card(front_text, Color(0.17, 0.22, 0.29))
	var barriers := _text("Барьеры: %d\nПрорыв за Ров открывает Барьер. Если их уже нет — поражение." \
		% game.dark_barriers.size(), 20, true)
	barriers.name = "BriefingBarriers"
	barrier_card.add_child(barriers)
	_callout(front_text, "!", "В фазу проклятий открывается Проклятие Повелителя.",
		Color(0.26, 0.18, 0.30), WoodUI.VIOLET)
	var selected_card := _card(invasion)
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 12)
	selected_card.add_child(cards)
	var overlord_art := _picture(OVERLORD_ART % String(overlord["id"]), Vector2(200, 180))
	overlord_art.name = "BriefingOverlordArt"
	overlord_art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards.add_child(overlord_art)
	var difficulty_card := _picture(String(difficulty["image"]), Vector2(100, 145))
	difficulty_card.name = "BriefingDifficultyCard"
	cards.add_child(difficulty_card)
	var selection_info := VBoxContainer.new()
	selection_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selection_info.alignment = BoxContainer.ALIGNMENT_CENTER
	selection_info.add_theme_constant_override("separation", 8)
	cards.add_child(selection_info)
	var selection := _text("%s\n%s" % [overlord["name"], difficulty["name"]], 19, true)
	selection.name = "BriefingSelection"
	selection_info.add_child(selection)
	var threat := "всегда активна" if difficulty["threat_always_active"] \
		else "≤ %d HP" % int(difficulty["threat_hp"])
	var thresholds := _text("Угроза: %s\nГрозная угроза: ≤ %d HP" \
		% [threat, int(difficulty["dire_threat_hp"])], 20, true)
	thresholds.name = "BriefingThresholds"
	selection_info.add_child(thresholds)

	var tip := WoodUI.label("Совет: враги продвигаются ко Рву; бой идёт от Рва к Порталу. Прикрывайте линии обоих героев.", 21)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(tip)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	content.add_child(buttons)
	var back := WoodUI.button("Назад к настройкам", WoodUI.BACK, 24,
		Vector2(290, Phone.TOUCH if Phone.active else 58))
	back.name = "BriefingBack"
	buttons.add_child(back)
	back.pressed.connect(func(): back_requested.emit())
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(spacer)
	var start := WoodUI.button("ВСЁ ПОНЯТНО, В БОЙ!", WoodUI.GO, 24,
		Vector2(340, Phone.TOUCH if Phone.active else 58))
	start.name = "BriefingStart"
	start.set_meta("kn_primary", true)
	buttons.add_child(start)
	start.pressed.connect(func():
		start.disabled = true
		start_requested.emit())
	return frame


func _column(parent: Control, heading: String, ratio: float, node_name: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.name = node_name
	panel.custom_minimum_size = Vector2(470, 0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = ratio
	panel.add_theme_stylebox_override("panel", DarkTheme.column_style())
	parent.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 9)
	panel.add_child(column)
	var title := _text(heading, 23, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 9)
	scroll.add_child(body)
	return body


func _text(value: String, size: int, bold := false) -> Label:
	var label := WoodUI.text(value, size, DarkTheme.TEXT, bold)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _card(parent: Control, fill := CARD_FILL) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style := UI.box(fill, 10, 2, CARD_EDGE)
	style.set_content_margin_all(9)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel


func _card_content(panel: PanelContainer) -> VBoxContainer:
	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 5)
	panel.add_child(content)
	return content


func _callout(parent: Control, icon: String, value: String, fill: Color, accent: Color,
		bold := false) -> PanelContainer:
	var panel := _card(parent, fill)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	var badge := PanelContainer.new()
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var badge_style := UI.box(accent.darkened(0.25), 14)
	badge_style.set_content_margin_all(3)
	badge.add_theme_stylebox_override("panel", badge_style)
	row.add_child(badge)
	var marker := WoodUI.text(icon, 19, Color.WHITE, true)
	marker.custom_minimum_size.x = 24
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_child(marker)
	var text := _text(value, 20, bold)
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(text)
	return panel


func _picture(path: String, minimum: Vector2) -> TextureRect:
	var image := TextureRect.new()
	image.custom_minimum_size = minimum
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.material = CardView.SHARP
	if ResourceLoader.exists(path):
		image.texture = load(path)
	else:
		push_warning("DarkLands briefing artwork is missing: " + path)
	return image
