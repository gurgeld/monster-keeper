## The Inscrição of the player in the Campeonato: the division, the window, the fee, the dragon, and
## the commands (vault/llm/Campeonato.md, A posição do jogador, Inscrição). It draws inside the
## Campeonato screen, and each command opens the Campeonato again.
class_name EntryScreen
extends Screen


func draw() -> void:
	var championship := game.championship
	var rules := championship.rules
	var division := championship.player_division()
	var box := Components.card(content)
	add_label("Sua inscrição", 22, box)
	add_label("Sua posição: %s. A janela de inscrição vai da semana %d à semana %d. Taxa: %d." % [
		"Divisão %s" % rules.division_names[division] if division != -1 else "nenhuma (a primeira inscrição é na Divisão C)",
		rules.entry_first_week, rules.entry_last_week, game.championship_fee()], 16, box)
	var entry := game.championship_entry
	if not entry.is_empty():
		var dragon: String = dragon_name(entry["dragon"]) if entry["dragon"] != 0 else "nenhum (escolha um substituto)"
		add_label("Inscrito na temporada %d: %s (taxa paga %d)." % [entry["season"], dragon, entry["fee"]], 16, box)
		if game.championship_window_open():
			add_button("Cancelar inscrição (devolve %d)" % entry["fee"], func() -> void:
				on_championship_command(game.cancel_championship_entry()), box)
	add_picker(entry, box)
	# The preparation of the fight: the Foco and the Guarda, then the 2 histories.
	if entry.get("dragon", 0) != 0:
		add_fight_choice(entry["dragon"], show_championship)
	var match := game.championship_match()
	if not match.is_empty():
		add_label("Partida nesta semana contra %s." % competitor_name(match["opponent"]), 20)
		if entry.get("dragon", 0) != 0:
			add_histories(entry["dragon"], championship.rivals[match["opponent"]])


## The dragon picker of the Inscrição, or the reason the player cannot enter.
func add_picker(entry: Dictionary, box: VBoxContainer) -> void:
	var can_pick: bool = entry.is_empty() or entry["dragon"] == 0 or game.championship_window_open()
	if not can_pick or game.dragons.is_empty():
		return
	var block := game.championship_entry_block()
	if entry.is_empty() and block != "":
		add_label(block, 16, box)
		return
	var names: Array[String] = []
	for dragon in game.dragons:
		names.append(dragon_with_vitality(dragon))
	var row := HBoxContainer.new()
	box.add_child(row)
	var picker := add_options(names, 0, row)
	var text := "Inscrever (taxa %d)" % game.championship_fee()
	if not entry.is_empty():
		text = "Escolher substituto" if entry["dragon"] == 0 else "Trocar o dragão"
	add_button(text, func() -> void:
		on_championship_command(game.enter_championship(game.dragons[picker.selected].id)), row)


func show_championship() -> void:
	show_screen("championship")


func on_championship_command(result: String) -> void:
	refusal = result
	if refusal == "":
		save_now()
	show_championship()
