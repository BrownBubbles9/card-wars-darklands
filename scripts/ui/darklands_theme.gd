extends RefCounted

const WoodUI = preload("res://scripts/ui/wood_ui.gd")
const SURFACE := Color(0.13, 0.11, 0.17)
const CARD := Color(0.21, 0.18, 0.25)
const EDGE := Color(0.50, 0.43, 0.53)
const TEXT := Color(0.98, 0.97, 0.99)


static func column_style() -> StyleBox:
	var style := WoodUI.card(SURFACE, 14)
	style.line = EDGE
	return style


static func style_title(title: Control) -> void:
	var panel := title as PanelContainer
	var style = panel.get_theme_stylebox("panel").duplicate()
	style.fill = SURFACE
	style.line = EDGE
	panel.add_theme_stylebox_override("panel", style)
	var label := panel.get_child(0) as Label
	label.label_settings.font_color = TEXT
