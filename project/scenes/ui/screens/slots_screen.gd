## Vagas e venda: buy the next slot, and sell dragons to free a slot (vault/llm/Progressão.md, Rancho and Venda).
class_name SlotsScreen
extends Screen


func open() -> void:
	clear_content()
	add_label(SCREENS["slots"], 28)
	add_label("Dinheiro: %d   Vagas: %d (livres: %d)" % [game.money, game.slots, game.free_slots()])
	show_refusal()
	var buy := Components.card(content)
	var price := game.next_slot_price()
	if price == -1:
		add_label("O rancho já tem o máximo de vagas.", 16, buy)
	else:
		add_button("Comprar a %dª vaga por %d" % [game.slots + 1, price], on_buy_slot, buy)
	add_label("Dragões", 22)
	if game.dragons.is_empty():
		add_label("Você não tem dragões.")
	for dragon in game.dragons:
		var row := HBoxContainer.new()
		Components.card(content).add_child(row)
		add_wrapping_label("%s — %s" % [dragon.name, game.rules.phase_names[game.rules.phase_of(dragon.age)]], row)
		Components.danger_button(row, "Vender por %d" % game.dragon_sale_price(dragon), on_sell_dragon.bind(dragon.id, open))
	add_button("Voltar", show_week).grab_focus()


func on_buy_slot() -> void:
	refusal = game.buy_slot()
	if refusal == "":
		save_now()
	open()
