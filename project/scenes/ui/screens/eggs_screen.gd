## The Ovos: the eggs in incubation and the stored eggs, with the Encantamento word at the
## incubation (vault/llm/Ovo.md, vault/llm/Encantamento.md).
class_name EggsScreen
extends Screen


func open() -> void:
	clear_content()
	add_label("Ovos", 28)
	add_label("Dinheiro: %d" % game.money)
	show_refusal()
	add_label("Vagas livres: %d" % game.free_slots())
	for egg in game.incubations:
		add_egg(egg, "Em incubação: ovo %s — choca em %d semana(s)" % [SEX_NAMES[egg.sex], egg.weeks_left])
		if egg.enchantment_word != "":
			add_label("Encantamento: %s (base %s)" % [egg.enchantment_word, egg.enchantment_base])
	if game.eggs.is_empty():
		add_label("Você não tem ovos guardados.")
	else:
		add_label("Ao incubar, você pode lançar 1 palavra de 5 letras (%d). Depois não dá mais." % game.rules.enchantment_cast_price)
	for egg in game.eggs:
		add_egg(egg, "Ovo %s" % SEX_NAMES[egg.sex])
		var row := HBoxContainer.new()
		content.add_child(row)
		var field := add_word_field(row)
		add_button("Estudar (%d)" % game.rules.enchantment_study_price,
			func() -> void: on_study_word(field.text, open), row)
		add_button("Incubar", func() -> void: on_start_incubation(egg.id, field.text), row).disabled = game.free_slots() <= 0
		add_button("Vender por %d" % game.rules.egg_sale_price(egg.price), on_sell_egg.bind(egg.id), row)
	add_button("Voltar", show_week).grab_focus()


func on_sell_egg(egg_id: int) -> void:
	refusal = game.sell_egg(egg_id)
	if refusal == "":
		save_now()
	open()


func on_start_incubation(egg_id: int, word: String) -> void:
	refusal = game.start_incubation(egg_id, word.strip_edges())
	if refusal == "":
		save_now()
		if word.strip_edges() != "":
			result_text = base_text(word)
	open()
