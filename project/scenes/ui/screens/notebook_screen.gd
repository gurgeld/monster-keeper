## The Caderno de palavras: every word cast or studied, with its base and uses. The player can also
## study a word here (vault/llm/Encantamento.md).
class_name NotebookScreen
extends Screen


func open() -> void:
	clear_content()
	add_label("Caderno de palavras", 28)
	add_label("Dinheiro: %d" % game.money)
	show_refusal()
	var words := Components.card(content)
	if game.notebook.is_empty():
		add_label("Nenhuma palavra ainda. Lance uma palavra ao incubar um ovo, ou estude uma aqui.", 16, words)
	for word: String in game.notebook:
		add_label("%s — base %s — %d uso(s)" % [word, game.notebook[word]["base"], game.notebook[word]["uses"]], 16, words)
	var study := Components.card(content)
	add_label("Estudar uma palavra", 20, study)
	var row := HBoxContainer.new()
	study.add_child(row)
	var field := add_word_field(row)
	field.placeholder_text = "Palavra"
	add_button("Estudar (%d)" % game.rules.enchantment_study_price,
		func() -> void: on_study_word(field.text, open), row)
	add_button("Voltar", show_week).grab_focus()
