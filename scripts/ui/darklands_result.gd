extends PanelContainer
## Summary of the completed DarkLands game, displayed over the table.

signal view_requested
signal new_game_requested
signal menu_requested

const CardDB = preload("res://scripts/core/card_db.gd")
const CardView = preload("res://scripts/ui/card_view.gd")
const Briefing = preload("res://scripts/ui/darklands_briefing.gd")
const WoodUI = preload("res://scripts/ui/wood_ui.gd")

const INK := Color(0.25, 0.18, 0.12)
const PAPER := Color(0.94, 0.88, 0.75)
const INSET := Color(0.89, 0.82, 0.68)
const GOLD := Color(0.77, 0.61, 0.36)


func setup(game, winner: int) -> void:
	name = "DarklandsResult"
	custom_minimum_size.x = 1120
	var frame := WoodUI.paper(Color(0.17, 0.19, 0.26), 16, 8, 5, GOLD)
	frame.radius = 18
	frame.shadow = Vector2(5, 8)
	add_theme_stylebox_override("panel", frame)
	var content := _column(self, 10)
	var heroes_won := winner == 0 or winner == 1
	var banner := _panel(content, Color(0.25, 0.43, 0.27) if heroes_won else Color(0.43, 0.16, 0.22), GOLD, 10)
	var heading := _label("Герои победили!" if heroes_won else "Повелитель победил!", 42, Color(1.0, 0.92, 0.74), true)
	heading.name = "ResultHeading"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_child(heading)

	var overlord = game.players[2]
	var subtitle := _label("%s · Раунд %d" % [overlord.name, game.turn_number], 20, Color(1.0, 0.91, 0.74), true)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)

	var paper := _panel(content, PAPER, GOLD, 14)
	var body := _column(paper, 12)
	var overview := _panel(body, INSET, GOLD, 12)
	var overview_row := _row(overview, 14)
	var overlord_picture := _picture(Briefing.OVERLORD_ART % game.dark_overlord_id, Vector2(132, 132))
	overlord_picture.name = "ResultOverlordPortrait"
	overview_row.add_child(overlord_picture)
	var overlord_info := _column(overview_row, 4)
	overlord_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	overlord_info.add_child(_label("ПОВЕЛИТЕЛЬ", 18, INK, true))
	var overlord_name := _label(overlord.name, 25, INK, true)
	overlord_name.name = "ResultOverlordName"
	overlord_info.add_child(overlord_name)
	var overlord_hp := _label("%d / %d HP" % [maxi(0, overlord.hp), overlord.max_hp], 22, INK, true)
	overlord_hp.name = "ResultOverlordHP"
	overlord_info.add_child(overlord_hp)
	var difficulty := _label("Сложность: %s" % game.dark_difficulty["name"], 19, INK)
	difficulty.name = "ResultDifficulty"
	overlord_info.add_child(difficulty)
	var outcome := _panel(overview_row, Color(0.25, 0.42, 0.27) if heroes_won else Color(0.53, 0.19, 0.20), GOLD, 12)
	outcome.custom_minimum_size.x = 360
	outcome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var outcome_text := _column(outcome, 6)
	outcome_text.add_child(_label("ПОБЕДА ГЕРОЕВ" if heroes_won else "ПРИЧИНА ПОРАЖЕНИЯ", 20, Color(1.0, 0.92, 0.79), true))
	var reason := _label(_reason(game, heroes_won), 20, Color(1.0, 0.95, 0.85))
	reason.name = "ResultReason"
	outcome_text.add_child(reason)

	var columns := _row(body, 12)
	var heroes_panel := _panel(columns, INSET, GOLD, 12)
	heroes_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heroes_panel.size_flags_stretch_ratio = 1.0
	var heroes := _column(heroes_panel, 9)
	heroes.add_child(_label("ГЕРОИ ОБОРОНЫ", 21, INK, true))
	for i in 2:
		var player = game.players[i]
		var hero_row := _row(heroes, 10)
		hero_row.name = "ResultHero%d" % (i + 1)
		var portrait := _picture(CardDB.hero_thumb(player.hero_card), Vector2(72, 96))
		portrait.name = "ResultHeroPortrait"
		hero_row.add_child(portrait)
		var info := _column(hero_row, 2)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(_label("Игрок %d: %s" % [i + 1, player.name], 20, INK, true))
		info.add_child(_label("♥ %d / %d HP%s" % [maxi(0, player.hp), player.max_hp,
			" · ПАЛ" if player.hp <= 0 else ""], 19,
			Color(0.58, 0.12, 0.13) if player.hp <= 0 else Color(0.30, 0.40, 0.19), true))
		info.add_child(_label("Колода: %s · Сброс: %d" % [
			CardDB.hero(player.hero)["name"], player.discard.size()], 18, INK))
	var health_lost := _label("Потеряно HP Повелителя: %d" % maxi(0, overlord.max_hp - overlord.hp), 18, INK, true)
	health_lost.name = "ResultHealthLost"
	heroes.add_child(health_lost)

	var stats_panel := _panel(columns, INSET, GOLD, 12)
	stats_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_panel.size_flags_stretch_ratio = 1.0
	var stats := _column(stats_panel, 9)
	stats.name = "ResultStatistics"
	stats.add_child(_label("СТАТИСТИКА DARKLANDS", 21, INK, true))
	_stat(stats, "◷", Color(0.66, 0.46, 0.24), "Раунд: %d" % game.turn_number)
	_stat(stats, "◆", Color(0.35, 0.46, 0.61), "Осталось Барьеров: %d / %d" % [
		game.dark_barriers.size(), game.dark_difficulty["barrier_count"]])
	_stat(stats, "✦", Color(0.49, 0.31, 0.57), "Проклятий в сбросе: %d" % game.dark_curse_discard.size())
	var creatures := 0
	for creature in game.dark_lanes:
		if creature != null:
			creatures += 1
	_stat(stats, "☠", Color(0.46, 0.34, 0.40), "Существ Тьмы на поле: %d" % creatures)
	_stat(stats, "▣", Color(0.38, 0.35, 0.55), "Карт в колоде Армии: %d" % overlord.deck.size())

	var actions := _row(content, 10)
	actions.name = "ResultActions"
	_action(actions, "Посмотреть поле", Color(0.55, 0.37, 0.22), view_requested)
	_action(actions, "Новая партия", WoodUI.GO, new_game_requested)
	_action(actions, "Главное меню", Color(0.55, 0.37, 0.22), menu_requested)


func _reason(game, heroes_won: bool) -> String:
	if heroes_won:
		if game.players[2].hp <= 0:
			return "Жизни Повелителя исчерпаны."
		return "Герои одержали победу."
	var fallen: Array[String] = []
	for i in 2:
		if game.players[i].hp <= 0:
			fallen.append(game.players[i].name)
	if not fallen.is_empty():
		return "Герой пал: %s. Жизни героя закончились." % ", ".join(fallen)
	if game.dark_barriers.is_empty():
		return "Существо Повелителя прорвалось за Ров, когда Барьеров не осталось."
	return "Герои потерпели поражение."


func _panel(parent: Control, fill: Color, edge: Color, margin: float) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := WoodUI.paper(fill, margin, 4, 2, edge)
	style.radius = 12
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel


func _column(parent: Control, separation: int) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", separation)
	parent.add_child(column)
	return column


func _row(parent: Control, separation: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", separation)
	parent.add_child(row)
	return row


func _label(text: String, font_size: int, color: Color, bold := false) -> Label:
	var label := WoodUI.text(text, font_size, color, bold)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


func _picture(path: String, minimum: Vector2) -> TextureRect:
	var image := TextureRect.new()
	image.custom_minimum_size = minimum
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.material = CardView.SHARP
	if ResourceLoader.exists(path):
		image.texture = load(path)
	else:
		push_warning("DarkLands result artwork is missing: " + path)
	return image


func _stat(parent: Control, symbol: String, color: Color, text: String) -> void:
	var row := _row(parent, 9)
	var icon := _panel(row, color, INK, 1)
	icon.custom_minimum_size = Vector2(28, 28)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var mark := _label(symbol, 18, PAPER, true)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	icon.add_child(mark)
	row.add_child(_label(text, 20, INK))


func _action(parent: Control, text: String, color: Color, action: Signal) -> void:
	var button := WoodUI.button(text, color, 20, Vector2(0, 58))
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func(): action.emit())
	parent.add_child(button)
