## The screen of a Rival: its Poder, Vitalidade, stats and resistances (vault/llm/Rivais.md).
class_name RivalScreen
extends Screen


func open(id: int) -> void:
	var rival: Rival = game.championship.rivals[id]
	clear_content()
	add_label(rival.name, 28)
	add_label("%s — Vitalidade %d" % [power_text(rival.genome),
		roundi(FightRules.vitality(rival.duelist(game.rules.championship_rules.rival_age)))], 20)
	add_label(rival_stats_text(rival))
	add_label(resistance_text(rival.genome))
	add_label("Temperamento: %s" % RivalChoice.NAMES[rival.temperament])
	add_history(rival.name, rival.history)
	# The Campeonato opens again in the kingdom it showed.
	add_button("Voltar", show_screen.bind("championship")).grab_focus()
