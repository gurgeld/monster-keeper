## The common pieces of the screens. They have no game rules and do not read the game.
## The look comes from the theme (res://ui/theme.tres): a piece picks a type variation of it.
class_name Components
extends RefCounted

## The meaning of a card or a text: green = good, orange = warning, red = danger.
enum Kind { NEUTRAL, GOOD, WARNING, DANGER }
## Kind → type variation of PanelContainer in the theme.
const CARD_VARIATIONS := {Kind.NEUTRAL: &"CardNeutral", Kind.GOOD: &"CardGood", Kind.WARNING: &"CardWarning",
	Kind.DANGER: &"CardDanger"}
## Kind → type variation of Label in the theme. A neutral text has the normal colour.
const LABEL_VARIATIONS := {Kind.NEUTRAL: &"", Kind.GOOD: &"GoodLabel", Kind.WARNING: &"WarningLabel",
	Kind.DANGER: &"DangerLabel"}
## The labels of this size or more (titles) are bold.
const HEADER_FONT_SIZE := 18

## All font sizes are 2× the sizes of the prototype, and the button height too (vault/llm/Fluxo de telas.md, v0.4).
const FONT_SCALE := 2
const BUTTON_MIN_HEIGHT := 32 * FONT_SCALE
## The longest line of a hint. The tooltip of Godot does not wrap, so a long definition would go
## out of the screen.
const HINT_LINE_LENGTH := 48


static func label(parent: Node, text: String, font_size := 16) -> Label:
	var new_label := Label.new()
	new_label.text = text
	new_label.add_theme_font_size_override("font_size", font_size * FONT_SCALE)
	if font_size >= HEADER_FONT_SIZE:
		new_label.theme_type_variation = &"HeaderLabel"
	# With the 2× font, a long line wraps instead of going out of the screen.
	if parent is VBoxContainer:
		new_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(new_label)
	return new_label


## A label with the colour of its kind, for example a warning in orange.
static func kind_label(parent: Node, text: String, kind: Kind, font_size := 16) -> Label:
	var new_label := label(parent, text, font_size)
	new_label.theme_type_variation = LABEL_VARIATIONS[kind]
	return new_label


## A label of a term of the Glossário, with its definition in a hint (tooltip) under the mouse.
## With no term, the text is the term. For example term(box, "Fadiga 52", "Fadiga").
static func term(parent: Node, text: String, glossary_term := "", font_size := 16) -> Label:
	var new_label := label(parent, text, font_size)
	set_hint(new_label, [glossary_term if glossary_term != "" else text])
	return new_label


## Gives a control the hint of some terms: each term with its definition (vault/llm/Glossário.md).
## A term that is not in the Glossário has no hint.
static func set_hint(control: Control, terms: Array[String]) -> void:
	var parts := PackedStringArray()
	for glossary_term in terms:
		var definition := Glossary.definition(glossary_term)
		if definition != "":
			parts.append(wrap_text("%s: %s" % [glossary_term, definition]))
	if parts.is_empty():
		return
	control.tooltip_text = "\n\n".join(parts)
	# A label ignores the mouse by default, and then it shows no tooltip.
	if control.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		control.mouse_filter = Control.MOUSE_FILTER_PASS


## The text in lines of HINT_LINE_LENGTH characters or less, broken between words.
static func wrap_text(text: String) -> String:
	var lines := PackedStringArray()
	var line := ""
	for word in text.split(" "):
		if line != "" and line.length() + 1 + word.length() > HINT_LINE_LENGTH:
			lines.append(line)
			line = word
		else:
			line = word if line == "" else line + " " + word
	lines.append(line)
	return "\n".join(lines)


## A label in a row with a button: it takes the free width and wraps, so the button stays on the screen.
static func wrapping_label(row: HBoxContainer, text: String) -> Label:
	var new_label := label(row, text)
	new_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	new_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return new_label


static func button(parent: Node, text: String, on_pressed: Callable) -> Button:
	var new_button := Button.new()
	new_button.text = text
	new_button.custom_minimum_size.y = BUTTON_MIN_HEIGHT
	new_button.pressed.connect(on_pressed)
	parent.add_child(new_button)
	return new_button


## The most visible button of a screen (green), for example "Passar 1 semana".
static func primary_button(parent: Node, text: String, on_pressed: Callable) -> Button:
	var new_button := button(parent, text, on_pressed)
	new_button.theme_type_variation = &"PrimaryButton"
	return new_button


## A red button for an action that cannot be undone, for example "Vender".
static func danger_button(parent: Node, text: String, on_pressed: Callable) -> Button:
	var new_button := button(parent, text, on_pressed)
	new_button.theme_type_variation = &"DangerButton"
	return new_button


## A row with a wrapping label and a button at its end. Returns the label.
static func label_button_row(parent: Node, text: String, button_text: String, on_pressed: Callable) -> Label:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var new_label := wrapping_label(row, text)
	button(row, button_text, on_pressed)
	return new_label


static func options(parent: Node, names: Array[String], selected: int) -> OptionButton:
	var new_options := OptionButton.new()
	new_options.custom_minimum_size.y = BUTTON_MIN_HEIGHT
	for option_name in names:
		new_options.add_item(option_name)
	new_options.select(selected)
	parent.add_child(new_options)
	return new_options


## A panel with a column inside. Returns the column, where the content of the card goes.
## A card of a kind has its colour (bom / atenção / perigo); a neutral card is light wood.
static func card(parent: Node, kind := Kind.NEUTRAL) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = CARD_VARIATIONS[kind]
	parent.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	return box


## A state attribute as a row: the text (for example "Fadiga 52 · Cansada"), a bar from min_value to
## max_value in the colour of the kind, and the change of the week (for example "▲12"). Returns the row.
## The text and the bar share the width of the row (2 : 1), so the bars of a column line up; in a narrow
## column the text wraps.
static func state_bar(parent: Node, text: String, value: int, min_value: int, max_value: int, kind: Kind,
		change: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var text_label := label(row, text)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_label.size_flags_stretch_ratio = 2
	var bar := ProgressBar.new()
	bar.min_value = min_value
	bar.max_value = max_value
	bar.value = value
	bar.show_percentage = false
	# The hint of the row shows over the bar too.
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.custom_minimum_size = Vector2(80, 20)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# The colours of the bar are the colours of the texts of the same kind in the theme. The row finds them in
	# the themes it can see, or in the default theme.
	var text_colour := row.get_theme_color(&"font_color", &"Label")
	var fill_colour := text_colour if kind == Kind.NEUTRAL else row.get_theme_color(&"font_color", LABEL_VARIATIONS[kind])
	bar.add_theme_stylebox_override("background", _bar_style(Color(text_colour, 0.15)))
	bar.add_theme_stylebox_override("fill", _bar_style(fill_colour))
	row.add_child(bar)
	label(row, change).custom_minimum_size.x = 64
	return row


static func _bar_style(colour: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = colour
	style.set_corner_radius_all(6)
	return style


## A panel over the whole screen with a question, "Cancelar" and a red button (confirm_text) for an
## action that cannot be undone. Only the red button runs on_confirmed. The panel blocks the screen
## under it and frees itself when it closes. Esc is "Cancelar". Returns the panel.
static func confirm(parent: Node, text: String, on_confirmed: Callable, confirm_text := "Sim") -> Control:
	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.4)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var box := card(center, Kind.WARNING)
	box.custom_minimum_size.x = 640
	label(box, "Confirmação", 20)
	label(box, text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(row)
	var cancel := button(row, "Cancelar", overlay.queue_free)
	var cancel_shortcut := InputEventAction.new()
	cancel_shortcut.action = &"ui_cancel"
	cancel.shortcut = Shortcut.new()
	cancel.shortcut.events = [cancel_shortcut]
	danger_button(row, confirm_text, func() -> void:
		overlay.queue_free()
		on_confirmed.call())
	# The safe choice has the focus, so Enter does not run the action by accident.
	cancel.grab_focus.call_deferred()
	return overlay
