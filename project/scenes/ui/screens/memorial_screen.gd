## The dead dragons, the oldest first. A sold dragon does not enter (vault/llm/Progressão.md, Venda).
class_name MemorialScreen
extends Screen


func open() -> void:
	clear_content()
	add_label(SCREENS["memorial"], 28)
	if game.memorial.is_empty():
		add_label("Nenhum dragão morreu ainda.")
	for record: Dictionary in game.memorial:
		var card := Components.card(content)
		add_label(record["name"], 20, card)
		add_memorial_record(record, card)
	add_button("Voltar", show_week).grab_focus()
