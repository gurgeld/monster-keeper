## The Campeonato: the Inscrição of the player, the tables of the 3 divisions of a kingdom and the
## results of each week, with the stats of each Rival (vault/llm/Campeonato.md, vault/llm/Rivais.md).
class_name ChampionshipScreen
extends Screen

## The kingdom the screen shows. -1 is the kingdom of the player. It stays between visits.
var kingdom_shown := -1


func open(kingdom := kingdom_shown) -> void:
	var championship := game.championship
	var rules := championship.rules
	kingdom_shown = kingdom if kingdom >= 0 else rules.player_kingdom
	clear_content()
	add_label(SCREENS["championship"], 28)
	if championship.tables.is_empty():
		add_label("Esta partida não tem o mundo dos Rivais. Comece um novo jogo na tela Jogo.")
		add_button("Voltar", show_week).grab_focus()
		return
	add_label("Temporada do ano %d. Partidas nas semanas ímpares de %d a %d." % [championship.year,
		rules.match_weeks()[0], rules.last_match_week()])
	show_refusal()
	EntryScreen.new(main).draw()
	var kingdoms := HBoxContainer.new()
	content.add_child(kingdoms)
	for index in rules.kingdom_names.size():
		add_button("Reino do %s" % rules.kingdom_names[index], open.bind(index), kingdoms) \
			.disabled = index == kingdom_shown
	for division in rules.division_names.size():
		var box := Components.card(content)
		add_label("Divisão %s" % rules.division_names[division], 22, box)
		var table := championship.standings(kingdom_shown, division)
		for place in table.size():
			var row: Dictionary = table[place]
			var line := HBoxContainer.new()
			box.add_child(line)
			var label := add_wrapping_label("%dº  C%d  %s — %d pts (%dV %dE %dD) — Vitalidade %d" % [place + 1,
				row["label"] + 1, competitor_name(row["rival"]), row["points"], row["wins"], row["draws"], row["losses"],
				roundi(row["vitality"])], line)
			Components.set_hint(label, ["Vitalidade", "Rounds2die"])
			if row["rival"] == Championship.PLAYER:
				label.theme_type_variation = &"GoodLabel"
			else:
				add_button("Ver Rival", main.open_screen.bind("rival", [row["rival"]]), line)
				var rival: Rival = championship.rivals[row["rival"]]
				Components.set_hint(add_label("    %s — %s" % [power_text(rival.genome), rival_stats_text(rival)], 14, box),
					["Poder", "Stat"])
				Components.set_hint(add_label("    %s" % resistance_text(rival.genome), 14, box), ["Resistência"])
	add_label("Resultados", 22)
	var any := false
	for week in rules.match_weeks():
		var bouts := championship.results.filter(func(bout: Dictionary) -> bool:
			return bout["week"] == week and bout["kingdom"] == kingdom_shown)
		if bouts.is_empty():
			continue
		any = true
		var box := Components.card(content)
		add_label("Semana %d" % week, 18, box)
		for bout: Dictionary in bouts:
			add_label("Divisão %s: %s" % [rules.division_names[bout["division"]], bout_text(bout)], 16, box)
	if not any:
		add_label("Nenhuma partida desta temporada ainda.")
	add_button("Voltar", show_week).grab_focus()


## "Fulano vence Beltrano" or "Fulano empata com Beltrano".
func bout_text(bout: Dictionary) -> String:
	var a := competitor_name(bout["a"])
	var b := competitor_name(bout["b"])
	if bout.get("walkover", false):
		return "%s vence por W.O." % (b if bout["a"] == Championship.PLAYER else a)
	match bout["result"]:
		FightRules.X_WINS:
			return "%s vence %s" % [a, b]
		FightRules.Y_WINS:
			return "%s vence %s" % [b, a]
	return "%s empata com %s" % [a, b]
