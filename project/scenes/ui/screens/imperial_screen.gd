## The Torneio Imperial: the qualified, the matches with their results, and the dragon of the player
## (vault/llm/Torneio Imperial.md).
class_name ImperialScreen
extends Screen


func open() -> void:
	var imperial := game.imperial
	var rules := game.championship.rules
	clear_content()
	add_label(SCREENS["imperial"], 28)
	if not imperial.is_complete():
		add_label("Esta partida não tem o Torneio Imperial. Comece um novo jogo na tela Jogo.")
		add_button("Voltar", show_week).grab_focus()
		return
	add_label("Torneio Imperial do ano %d. Mata-mata entre os 2 primeiros da Divisão A de cada reino." % imperial.year)
	add_label("Prêmios: 1º %d e um ovo, 2º %d, 3º %d." % [rules.imperial_prizes[0], rules.imperial_prizes[1],
		rules.imperial_prizes[2]])
	show_refusal()
	add_imperial_entry()
	var box := Components.card(content)
	add_label("Classificados", 22, box)
	for kingdom in imperial.qualified.size():
		add_label("Reino do %s: 1º %s, 2º %s" % [rules.kingdom_names[kingdom], imperial_competitor_name(imperial.qualified[kingdom][0]),
			imperial_competitor_name(imperial.qualified[kingdom][1])], 16, box)
	box = Components.card(content)
	add_label("Chaves", 22, box)
	for match in rules.imperial_weeks.size():
		var sides := imperial.sides(match)
		var text := "a definir"
		if not sides.is_empty():
			text = "%s × %s" % [imperial_competitor_name(sides[0]), imperial_competitor_name(sides[1])]
		var result := imperial.result_of(match)
		if not result.is_empty():
			text += " — vence %s%s" % [imperial_competitor_name(result["winner"]),
				" por W.O." if result.get("walkover", false) else (" no desempate" if result["result"] == FightRules.DRAW else "")]
		add_label("Semana %d — %s: %s" % [rules.imperial_weeks[match], IMPERIAL_MATCH_NAMES[match], text], 16, box)
	add_button("Voltar", show_week).grab_focus()


## The dragon of the player in the Imperial, and the choice of a substitute after a death.
func add_imperial_entry() -> void:
	var entry := game.imperial_entry
	if entry.is_empty():
		return
	var box := Components.card(content)
	add_label("Sua participação", 22, box)
	add_label("Dragão: %s." % (dragon_name(entry["dragon"]) if entry["dragon"] != 0 else "nenhum (escolha um substituto)"), 16, box)
	if entry["dragon"] == 0 and not game.dragons.is_empty():
		var names: Array[String] = []
		for dragon in game.dragons:
			names.append(dragon_with_vitality(dragon))
		var row := HBoxContainer.new()
		box.add_child(row)
		var picker := add_options(names, 0, row)
		add_button("Escolher substituto", func() -> void:
			refusal = game.choose_imperial_substitute(game.dragons[picker.selected].id)
			if refusal == "":
				save_now()
			open(), row)
	# The preparation of the fight: the Foco and the Guarda, then the 2 histories.
	if entry["dragon"] != 0:
		add_fight_choice(entry["dragon"], open)
	var match := game.imperial_match()
	if not match.is_empty():
		add_label("Partida nesta semana contra %s." % imperial_competitor_name(match["opponent"]), 20)
		if entry["dragon"] != 0:
			add_histories(entry["dragon"], game.championship.rivals[match["opponent"]])
