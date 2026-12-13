extends CheckButton

# Rotten toggle with a small, readable hover tip (white text, smaller font).
const TIP_FONT_SIZE := 22


func _make_custom_tooltip(for_text: String) -> Control:
	var label := Label.new()
	label.text = for_text
	label.add_color_override("font_color", Color(1, 1, 1))
	label.add_color_override("font_color_shadow", Color(0, 0, 0, 0.8))
	label.add_constant_override("shadow_offset_x", 1)
	label.add_constant_override("shadow_offset_y", 1)
	var base_font = get_font("font")
	if base_font is DynamicFont:
		var small: DynamicFont = base_font.duplicate()
		small.size = TIP_FONT_SIZE
		label.add_font_override("font", small)
	var box := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.08, 0.95)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	box.add_stylebox_override("panel", style)
	box.add_child(label)
	return box
