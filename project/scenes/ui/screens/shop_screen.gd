## The Loja: the eggs for sale and the week of the next change (vault/llm/Ovo.md).
class_name ShopScreen
extends Screen


func open() -> void:
	clear_content()
	add_label("Loja", 28)
	add_label("Dinheiro: %d   Próxima troca dos ovos: semana %d" % [game.money, game.shop_refresh_week])
	show_refusal()
	if game.shop.is_empty():
		add_label("A loja está vazia.")
	for i in game.shop.size():
		var egg := game.shop[i]
		var card := Components.card(content)
		add_egg(egg, "Ovo %s — %d" % [SEX_NAMES[egg.sex], egg.price], card)
		add_button("Comprar", on_buy_egg.bind(i), card)
	add_button("Voltar", show_week).grab_focus()


func on_buy_egg(shop_index: int) -> void:
	refusal = game.buy_egg(shop_index)
	if refusal == "":
		save_now()
	open()
