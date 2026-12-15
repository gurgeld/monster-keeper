## The common pieces of the screens. They have no game rules and do not read the game.
class_name Components
extends RefCounted

## All font sizes are 2× the sizes of the prototype, and the button height too (vault/llm/Fluxo de telas.md, v0.4).
const FONT_SCALE := 2
const BUTTON_MIN_HEIGHT := 32 * FONT_SCALE


static func label(parent: Node, text: String, font_size := 16) -> Label:
	var new_label := Label.new()
	new_label.text = text
	new_label.add_theme_font_size_override("font_size", font_size * FONT_SCALE)
	# With the 2× font, a long line wraps instead of going out of the screen.
	if parent is VBoxContainer:
		new_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(new_label)
	return new_label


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
static func card(parent: Node) -> VBoxContainer:
	var panel := PanelContainer.new()
	parent.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	return box


## A dialog with "Sim" and "Cancelar". It frees itself when it closes.
static func confirm(parent: Node, text: String, on_confirmed: Callable) -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "Confirmação"
	dialog.dialog_text = text
	dialog.dialog_autowrap = true
	dialog.ok_button_text = "Sim"
	dialog.cancel_button_text = "Cancelar"
	dialog.confirmed.connect(on_confirmed)
	dialog.visibility_changed.connect(func() -> void:
		if not dialog.visible:
			dialog.queue_free())
	parent.add_child(dialog)
	dialog.popup_centered(Vector2i(480, 0))
